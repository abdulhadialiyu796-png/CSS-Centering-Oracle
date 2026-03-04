# CSS-Centering-Oracle

A mystical blockchain oracle that determines the correct incantation to center a div through ancient RNG rituals and dark CSS magic.

## Overview

The CSS-Centering-Oracle is a decentralized smart contract system built on the Stacks blockchain using Clarity. It provides two powerful contracts that help developers make critical CSS decisions through cryptographic randomness and community wisdom.

## Contracts

### 1. flexbox-vs-grid-coin-flip
Makes definitive decisions through ancient RNG ritual. This contract uses blockchain-based randomness to determine whether you should use Flexbox or CSS Grid for your centering needs. No more analysis paralysis - let the blockchain decide your fate.

**Features:**
- Provably random decision-making using block hashes
- Historical tracking of all centering decisions
- Community voting on preferred centering methods
- Reputation system for centering wisdom

### 2. ie11-compatibility-necromancy
Resurrects support for browsers that should stay dead. This contract maintains a registry of IE11 compatibility fixes and polyfills, allowing developers to summon the dark arts of legacy browser support when absolutely necessary.

**Features:**
- Registry of IE11 compatibility spells (polyfills)
- Compatibility voting and verification system
- Deprecated browser warning system
- Emergency fallback mechanisms

## Smart Contract Architecture

Both contracts are standalone and operate independently without cross-contract calls. They utilize:
- Clarity data structures (maps, lists, tuples)
- Principal-based authentication
- Block height-based randomness
- Read-only query functions
- State-modifying public functions

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/abdulhadialiyu796-png/CSS-Centering-Oracle.git

# Navigate to project directory
cd CSS-Centering-Oracle

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Start Clarinet console
clarinet console

# Deploy to testnet
clarinet deploy --testnet
```

## Usage Examples

### Flexbox vs Grid Decision
```clarity
;; Request a centering method decision
(contract-call? .flexbox-vs-grid-coin-flip request-decision u42)

;; Check the result
(contract-call? .flexbox-vs-grid-coin-flip get-decision u42)
```

### IE11 Compatibility Check
```clarity
;; Register a polyfill
(contract-call? .ie11-compatibility-necromancy register-polyfill 
  "flexbox-fallback" 
  "display: -ms-flexbox;")

;; Query compatibility status
(contract-call? .ie11-compatibility-necromancy check-compatibility "flexbox")
```

## Project Structure

```
CSS-Centering-Oracle/
├── contracts/
│   ├── flexbox-vs-grid-coin-flip.clar
│   └── ie11-compatibility-necromancy.clar
├── tests/
│   ├── flexbox-vs-grid-coin-flip_test.ts
│   └── ie11-compatibility-necromancy_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Testing

Run the full test suite:
```bash
clarinet test
```

Run specific tests:
```bash
clarinet test --filter flexbox-vs-grid-coin-flip
```

## Deployment

### Testnet Deployment
```bash
clarinet deploy --testnet
```

### Mainnet Deployment
```bash
clarinet deploy --mainnet
```

## Security Considerations

- All contracts have been designed to prevent reentrancy attacks
- Principal-based access control ensures proper authorization
- Input validation on all public functions
- No external contract dependencies to minimize attack surface

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-centering-method`)
3. Commit your changes (`git commit -m 'Add some amazing centering method'`)
4. Push to the branch (`git push origin feature/amazing-centering-method`)
5. Open a Pull Request

## License

MIT License - feel free to use this project for your own mystical CSS decisions.

## Acknowledgments

- Built with Clarity and Clarinet
- Powered by the Stacks blockchain
- Inspired by the eternal struggle of centering divs
- Dedicated to all developers who have fought with IE11

## Support

For questions, issues, or mystical guidance:
- Open an issue on GitHub
- Check existing documentation
- Consult the Clarity documentation at [docs.stacks.co](https://docs.stacks.co)

---

**Warning:** This oracle's decisions are cryptographically random but not necessarily good. Use responsibly. The necromancy contract should only be invoked when all hope is lost and legacy support is truly required.
