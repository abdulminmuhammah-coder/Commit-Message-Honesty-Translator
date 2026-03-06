# Commit Message Honesty Translator

A blockchain-based system that brings transparency and humor to developer commit history. This smart contract platform converts vague commit messages into honest reflections of what actually happened during late-night coding sessions.

## Overview

The Commit Message Honesty Translator is a decentralized application built on the Stacks blockchain using Clarity smart contracts. It provides two core functionalities:

1. **Work-in-Progress Commit Archaeology** - Tracks and analyzes consecutive "WIP", "temp", and "asdf" commits before developers finally squash them
2. **Merge Conflict Rage Detector** - Analyzes commit timestamps after merge conflicts to measure developer frustration levels

## Features

### Work-in-Progress Commit Archaeology
- Records commit patterns and lazy commit messages
- Tracks consecutive WIP-style commits per developer
- Provides statistical analysis of procrastination patterns
- Immutable record of commit message honesty (or lack thereof)

### Resolve Merge Conflict Rage Detector
- Monitors post-merge-conflict commit timestamps
- Calculates frustration metrics based on commit frequency
- Detects rage-commit patterns
- Provides insights into developer stress levels

## Smart Contracts

This project consists of two main Clarity smart contracts:

1. **work-in-progress-commit-archaeology.clar** - Handles WIP commit tracking and analysis
2. **resolve-merge-conflict-rage-detector.clar** - Manages merge conflict frustration detection

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Project Structure

```
Commit-Message-Honesty-Translator/
├── contracts/           # Clarity smart contracts
├── tests/              # Contract test files
├── settings/           # Network configuration
├── Clarinet.toml       # Project configuration
├── package.json        # Node dependencies
└── README.md          # Project documentation
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- Node.js and npm (for testing)

### Installation

1. Clone this repository
2. Navigate to the project directory
3. Run `clarinet check` to verify contract syntax
4. Run `npm install` to install test dependencies

### Development

Check contract syntax:
```bash
clarinet check
```

Run tests:
```bash
npm test
```

Open Clarinet console:
```bash
clarinet console
```

## Use Cases

- **Developer Teams**: Track and gamify commit message quality
- **Code Review Processes**: Add humor to commit history analysis
- **Developer Analytics**: Understand team coding patterns and stress indicators
- **Blockchain Portfolio**: Demonstrate smart contract development skills

## Smart Contract Design Principles

- **Simplicity**: Clean, maintainable code without unnecessary complexity
- **Security**: Proper authorization checks and data validation
- **Transparency**: All actions are publicly verifiable on-chain
- **Gas Efficiency**: Optimized for minimal transaction costs

## Contributing

Contributions are welcome! Please ensure:
- All contracts pass `clarinet check`
- Code follows Clarity best practices
- Tests are included for new features

## License

MIT License - feel free to use this project as a learning resource or foundation for your own blockchain applications.

## Contact

For questions or suggestions, please open an issue in this repository.

---

*Built with Clarity on Stacks blockchain*
