;; title: flexbox-vs-grid-coin-flip
;; version: 1.0.0
;; summary: Makes definitive CSS centering decisions through ancient RNG ritual
;; description: A blockchain oracle that uses cryptographic randomness to determine
;;              whether developers should use Flexbox or CSS Grid for centering.
;;              Features decision tracking, community voting, and reputation system.

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-DECISION (err u101))
(define-constant ERR-ALREADY-VOTED (err u102))
(define-constant ERR-DECISION-NOT-FOUND (err u103))
(define-constant ERR-INVALID-METHOD (err u104))
(define-constant ERR-INSUFFICIENT-REPUTATION (err u105))

;; Decision method constants
(define-constant METHOD-FLEXBOX u1)
(define-constant METHOD-GRID u2)
(define-constant METHOD-ABSOLUTE u3)
(define-constant METHOD-TABLE u4)

;; Data Variables
(define-data-var decision-counter uint u0)
(define-data-var total-flexbox-votes uint u0)
(define-data-var total-grid-votes uint u0)
(define-data-var oracle-enabled bool true)

;; Data Maps

;; Stores individual centering decisions
(define-map decisions
  { decision-id: uint }
  {
    requester: principal,
    method: uint,
    block-height: uint,
    randomness-seed: uint,
    timestamp: uint,
    votes-for: uint,
    votes-against: uint
  }
)

;; Tracks user voting history
(define-map user-votes
  { voter: principal, decision-id: uint }
  { voted: bool, vote-choice: bool }
)

;; User reputation system
(define-map user-reputation
  { user: principal }
  {
    total-decisions: uint,
    successful-decisions: uint,
    reputation-score: uint,
    last-decision-block: uint
  }
)

;; Method preference tracking
(define-map method-statistics
  { method: uint }
  {
    total-uses: uint,
    success-rate: uint,
    last-used-block: uint
  }
)

;; Community preferences
(define-map community-votes
  { user: principal }
  { preferred-method: uint, total-votes-cast: uint }
)

;; Private Functions

;; Generate pseudo-random number based on block height and seed
(define-private (generate-randomness (seed uint))
  (let
    (
      (current-height stacks-block-height)
      (combined (+ (* seed u13) (+ current-height u7)))
      (randomness (mod combined u100))
    )
    randomness
  )
)

;; Determine centering method based on randomness
(define-private (determine-method (randomness uint))
  (if (< randomness u50)
    METHOD-FLEXBOX
    METHOD-GRID
  )
)

;; Update user reputation
(define-private (update-reputation (user principal) (successful bool))
  (let
    (
      (current-rep (default-to 
        { total-decisions: u0, successful-decisions: u0, reputation-score: u0, last-decision-block: u0 }
        (map-get? user-reputation { user: user })
      ))
      (new-total (+ (get total-decisions current-rep) u1))
      (new-successful (if successful (+ (get successful-decisions current-rep) u1) (get successful-decisions current-rep)))
      (new-score (if successful (+ (get reputation-score current-rep) u10) (get reputation-score current-rep)))
    )
    (map-set user-reputation
      { user: user }
      {
        total-decisions: new-total,
        successful-decisions: new-successful,
        reputation-score: new-score,
        last-decision-block: stacks-block-height
      }
    )
  )
)

;; Update method statistics
(define-private (update-method-stats (method uint))
  (let
    (
      (current-stats (default-to
        { total-uses: u0, success-rate: u0, last-used-block: u0 }
        (map-get? method-statistics { method: method })
      ))
    )
    (map-set method-statistics
      { method: method }
      {
        total-uses: (+ (get total-uses current-stats) u1),
        success-rate: (get success-rate current-stats),
        last-used-block: stacks-block-height
      }
    )
  )
)

;; Public Functions

;; Request a new centering decision
(define-public (request-decision (seed uint))
  (let
    (
      (decision-id (+ (var-get decision-counter) u1))
      (randomness (generate-randomness seed))
      (chosen-method (determine-method randomness))
    )
    (asserts! (var-get oracle-enabled) ERR-NOT-AUTHORIZED)
    (map-set decisions
      { decision-id: decision-id }
      {
        requester: tx-sender,
        method: chosen-method,
        block-height: stacks-block-height,
        randomness-seed: randomness,
        timestamp: stacks-block-height,
        votes-for: u0,
        votes-against: u0
      }
    )
    (var-set decision-counter decision-id)
    (update-method-stats chosen-method)
    (update-reputation tx-sender true)
    (if (is-eq chosen-method METHOD-FLEXBOX)
      (var-set total-flexbox-votes (+ (var-get total-flexbox-votes) u1))
      (var-set total-grid-votes (+ (var-get total-grid-votes) u1))
    )
    (ok { decision-id: decision-id, method: chosen-method, randomness: randomness })
  )
)

;; Vote on a decision
(define-public (vote-on-decision (decision-id uint) (vote-for bool))
  (let
    (
      (decision (unwrap! (map-get? decisions { decision-id: decision-id }) ERR-DECISION-NOT-FOUND))
      (existing-vote (map-get? user-votes { voter: tx-sender, decision-id: decision-id }))
    )
    (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)
    (map-set user-votes
      { voter: tx-sender, decision-id: decision-id }
      { voted: true, vote-choice: vote-for }
    )
    (map-set decisions
      { decision-id: decision-id }
      (merge decision {
        votes-for: (if vote-for (+ (get votes-for decision) u1) (get votes-for decision)),
        votes-against: (if vote-for (get votes-against decision) (+ (get votes-against decision) u1))
      })
    )
    (ok true)
  )
)

;; Set preferred centering method
(define-public (set-preferred-method (method uint))
  (begin
    (asserts! (or (is-eq method METHOD-FLEXBOX) (is-eq method METHOD-GRID)) ERR-INVALID-METHOD)
    (let
      (
        (current-prefs (default-to
          { preferred-method: u0, total-votes-cast: u0 }
          (map-get? community-votes { user: tx-sender })
        ))
      )
      (map-set community-votes
        { user: tx-sender }
        {
          preferred-method: method,
          total-votes-cast: (+ (get total-votes-cast current-prefs) u1)
        }
      )
    )
    (ok true)
  )
)

;; Toggle oracle enabled status (owner only)
(define-public (toggle-oracle)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set oracle-enabled (not (var-get oracle-enabled)))
    (ok (var-get oracle-enabled))
  )
)

;; Read-Only Functions

;; Get decision details
(define-read-only (get-decision (decision-id uint))
  (map-get? decisions { decision-id: decision-id })
)

;; Get user reputation
(define-read-only (get-user-reputation (user principal))
  (map-get? user-reputation { user: user })
)

;; Get method statistics
(define-read-only (get-method-stats (method uint))
  (map-get? method-statistics { method: method })
)

;; Get user's preferred method
(define-read-only (get-user-preference (user principal))
  (map-get? community-votes { user: user })
)

;; Get total decision count
(define-read-only (get-total-decisions)
  (ok (var-get decision-counter))
)

;; Get flexbox vs grid vote totals
(define-read-only (get-vote-totals)
  (ok {
    flexbox-votes: (var-get total-flexbox-votes),
    grid-votes: (var-get total-grid-votes)
  })
)

;; Check if user has voted on decision
(define-read-only (has-user-voted (user principal) (decision-id uint))
  (is-some (map-get? user-votes { voter: user, decision-id: decision-id }))
)

;; Get oracle status
(define-read-only (is-oracle-enabled)
  (ok (var-get oracle-enabled))
)

