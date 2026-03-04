;; title: ie11-compatibility-necromancy
;; version: 1.0.0
;; summary: Resurrects support for browsers that should stay dead
;; description: A registry of IE11 compatibility fixes and polyfills that allows
;;              developers to summon the dark arts of legacy browser support.
;;              Features polyfill registry, compatibility voting, and warnings.

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-POLYFILL-EXISTS (err u201))
(define-constant ERR-POLYFILL-NOT-FOUND (err u202))
(define-constant ERR-INVALID-SEVERITY (err u203))
(define-constant ERR-ALREADY-VERIFIED (err u204))
(define-constant ERR-BROWSER-DEPRECATED (err u205))
(define-constant ERR-INVALID-BROWSER (err u206))

;; Severity levels
(define-constant SEVERITY-LOW u1)
(define-constant SEVERITY-MEDIUM u2)
(define-constant SEVERITY-HIGH u3)
(define-constant SEVERITY-CRITICAL u4)

;; Browser types
(define-constant BROWSER-IE11 u1)
(define-constant BROWSER-IE10 u2)
(define-constant BROWSER-IE9 u3)
(define-constant BROWSER-EDGE-LEGACY u4)

;; Data Variables
(define-data-var polyfill-counter uint u0)
(define-data-var total-polyfills-registered uint u0)
(define-data-var total-verifications uint u0)
(define-data-var necromancy-enabled bool true)
(define-data-var warning-shown-count uint u0)

;; Data Maps

;; Polyfill registry
(define-map polyfills
  { polyfill-id: uint }
  {
    name: (string-ascii 64),
    description: (string-utf8 256),
    css-code: (string-utf8 512),
    creator: principal,
    created-at: uint,
    severity: uint,
    browser-target: uint,
    verification-count: uint,
    is-deprecated: bool
  }
)

;; Polyfill name to ID mapping
(define-map polyfill-names
  { name: (string-ascii 64) }
  { polyfill-id: uint }
)

;; Compatibility verification records
(define-map verifications
  { verifier: principal, polyfill-id: uint }
  {
    verified: bool,
    works-in-ie11: bool,
    verification-date: uint,
    notes: (string-utf8 256)
  }
)

;; Browser compatibility matrix
(define-map browser-compatibility
  { polyfill-id: uint, browser: uint }
  {
    compatible: bool,
    tested-count: uint,
    success-count: uint,
    last-tested: uint
  }
)

;; User contribution tracking
(define-map user-contributions
  { user: principal }
  {
    polyfills-created: uint,
    verifications-made: uint,
    reputation: uint,
    warnings-acknowledged: uint
  }
)

;; Deprecated browser warnings
(define-map browser-warnings
  { browser: uint }
  {
    warning-message: (string-utf8 256),
    severity: uint,
    is-active: bool,
    views: uint
  }
)

;; Emergency fallback registry
(define-map emergency-fallbacks
  { feature: (string-ascii 64) }
  {
    fallback-code: (string-utf8 512),
    priority: uint,
    last-updated: uint
  }
)

;; Private Functions

;; Validate severity level
(define-private (is-valid-severity (severity uint))
  (or
    (is-eq severity SEVERITY-LOW)
    (or
      (is-eq severity SEVERITY-MEDIUM)
      (or (is-eq severity SEVERITY-HIGH) (is-eq severity SEVERITY-CRITICAL))
    )
  )
)

;; Validate browser type
(define-private (is-valid-browser (browser uint))
  (or
    (is-eq browser BROWSER-IE11)
    (or
      (is-eq browser BROWSER-IE10)
      (or (is-eq browser BROWSER-IE9) (is-eq browser BROWSER-EDGE-LEGACY))
    )
  )
)

;; Update user contributions
(define-private (update-contributions (user principal) (polyfill-created bool))
  (let
    (
      (current-contrib (default-to
        { polyfills-created: u0, verifications-made: u0, reputation: u0, warnings-acknowledged: u0 }
        (map-get? user-contributions { user: user })
      ))
    )
    (map-set user-contributions
      { user: user }
      {
        polyfills-created: (if polyfill-created (+ (get polyfills-created current-contrib) u1) (get polyfills-created current-contrib)),
        verifications-made: (if polyfill-created (get verifications-made current-contrib) (+ (get verifications-made current-contrib) u1)),
        reputation: (+ (get reputation current-contrib) (if polyfill-created u20 u5)),
        warnings-acknowledged: (get warnings-acknowledged current-contrib)
      }
    )
  )
)

;; Calculate compatibility score
(define-private (calculate-compatibility-score (tested uint) (successful uint))
  (if (is-eq tested u0)
    u0
    (/ (* successful u100) tested)
  )
)

;; Public Functions

;; Register a new polyfill
(define-public (register-polyfill (name (string-ascii 64)) (description (string-utf8 256)) 
                                  (css-code (string-utf8 512)) (severity uint) (browser-target uint))
  (let
    (
      (polyfill-id (+ (var-get polyfill-counter) u1))
      (existing-polyfill (map-get? polyfill-names { name: name }))
    )
    (asserts! (var-get necromancy-enabled) ERR-NOT-AUTHORIZED)
    (asserts! (is-none existing-polyfill) ERR-POLYFILL-EXISTS)
    (asserts! (is-valid-severity severity) ERR-INVALID-SEVERITY)
    (asserts! (is-valid-browser browser-target) ERR-INVALID-BROWSER)
    
    (map-set polyfills
      { polyfill-id: polyfill-id }
      {
        name: name,
        description: description,
        css-code: css-code,
        creator: tx-sender,
        created-at: stacks-block-height,
        severity: severity,
        browser-target: browser-target,
        verification-count: u0,
        is-deprecated: false
      }
    )
    
    (map-set polyfill-names { name: name } { polyfill-id: polyfill-id })
    (var-set polyfill-counter polyfill-id)
    (var-set total-polyfills-registered (+ (var-get total-polyfills-registered) u1))
    (update-contributions tx-sender true)
    
    (ok polyfill-id)
  )
)

;; Verify a polyfill's compatibility
(define-public (verify-polyfill (polyfill-id uint) (works bool) (notes (string-utf8 256)))
  (let
    (
      (polyfill (unwrap! (map-get? polyfills { polyfill-id: polyfill-id }) ERR-POLYFILL-NOT-FOUND))
      (existing-verification (map-get? verifications { verifier: tx-sender, polyfill-id: polyfill-id }))
    )
    (asserts! (is-none existing-verification) ERR-ALREADY-VERIFIED)
    
    (map-set verifications
      { verifier: tx-sender, polyfill-id: polyfill-id }
      {
        verified: true,
        works-in-ie11: works,
        verification-date: stacks-block-height,
        notes: notes
      }
    )
    
    (map-set polyfills
      { polyfill-id: polyfill-id }
      (merge polyfill {
        verification-count: (+ (get verification-count polyfill) u1)
      })
    )
    
    (var-set total-verifications (+ (var-get total-verifications) u1))
    (update-contributions tx-sender false)
    
    (ok true)
  )
)

;; Update browser compatibility matrix
(define-public (update-browser-compatibility (polyfill-id uint) (browser uint) (compatible bool))
  (begin
    (asserts! (is-valid-browser browser) ERR-INVALID-BROWSER)
    (asserts! (is-some (map-get? polyfills { polyfill-id: polyfill-id })) ERR-POLYFILL-NOT-FOUND)
    
    (let
      (
        (current-compat (default-to
          { compatible: false, tested-count: u0, success-count: u0, last-tested: u0 }
          (map-get? browser-compatibility { polyfill-id: polyfill-id, browser: browser })
        ))
      )
      (map-set browser-compatibility
        { polyfill-id: polyfill-id, browser: browser }
        {
          compatible: compatible,
          tested-count: (+ (get tested-count current-compat) u1),
          success-count: (if compatible (+ (get success-count current-compat) u1) (get success-count current-compat)),
          last-tested: stacks-block-height
        }
      )
    )
    (ok true)
  )
)

;; Register emergency fallback
(define-public (register-emergency-fallback (feature (string-ascii 64)) 
                                            (fallback-code (string-utf8 512)) 
                                            (priority uint))
  (begin
    (map-set emergency-fallbacks
      { feature: feature }
      {
        fallback-code: fallback-code,
        priority: priority,
        last-updated: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Show deprecation warning
(define-public (show-browser-warning (browser uint))
  (begin
    (asserts! (is-valid-browser browser) ERR-INVALID-BROWSER)
    (var-set warning-shown-count (+ (var-get warning-shown-count) u1))
    
    (let
      (
        (warning (map-get? browser-warnings { browser: browser }))
      )
      (match warning
        existing-warning
          (begin
            (map-set browser-warnings
              { browser: browser }
              (merge existing-warning { views: (+ (get views existing-warning) u1) })
            )
            (ok (get warning-message existing-warning))
          )
        (ok u"Please consider upgrading to a modern browser. IE11 support is deprecated.")
      )
    )
  )
)

;; Deprecate a polyfill (owner only)
(define-public (deprecate-polyfill (polyfill-id uint))
  (let
    (
      (polyfill (unwrap! (map-get? polyfills { polyfill-id: polyfill-id }) ERR-POLYFILL-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set polyfills
      { polyfill-id: polyfill-id }
      (merge polyfill { is-deprecated: true })
    )
    (ok true)
  )
)

;; Toggle necromancy system (owner only)
(define-public (toggle-necromancy)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set necromancy-enabled (not (var-get necromancy-enabled)))
    (ok (var-get necromancy-enabled))
  )
)

;; Read-Only Functions

;; Get polyfill by ID
(define-read-only (get-polyfill (polyfill-id uint))
  (map-get? polyfills { polyfill-id: polyfill-id })
)

;; Get polyfill by name
(define-read-only (get-polyfill-by-name (name (string-ascii 64)))
  (match (map-get? polyfill-names { name: name })
    name-record (map-get? polyfills { polyfill-id: (get polyfill-id name-record) })
    none
  )
)

;; Check browser compatibility
(define-read-only (check-compatibility (polyfill-id uint) (browser uint))
  (map-get? browser-compatibility { polyfill-id: polyfill-id, browser: browser })
)

;; Get user contributions
(define-read-only (get-user-contributions (user principal))
  (map-get? user-contributions { user: user })
)

;; Get emergency fallback
(define-read-only (get-emergency-fallback (feature (string-ascii 64)))
  (map-get? emergency-fallbacks { feature: feature })
)

;; Get verification status
(define-read-only (get-verification (verifier principal) (polyfill-id uint))
  (map-get? verifications { verifier: verifier, polyfill-id: polyfill-id })
)

;; Get total statistics
(define-read-only (get-statistics)
  (ok {
    total-polyfills: (var-get total-polyfills-registered),
    total-verifications: (var-get total-verifications),
    warnings-shown: (var-get warning-shown-count),
    system-enabled: (var-get necromancy-enabled)
  })
)

;; Check if necromancy is enabled
(define-read-only (is-necromancy-enabled)
  (ok (var-get necromancy-enabled))
)

;; Get browser warning
(define-read-only (get-browser-warning (browser uint))
  (map-get? browser-warnings { browser: browser })
)

