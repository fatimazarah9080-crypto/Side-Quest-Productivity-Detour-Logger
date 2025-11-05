# Side-Quest-Productivity-Detour-Logger

A blockchain-based productivity tracking system that quantifies how a 5-minute inbox check becomes a 2-hour Wikipedia pilgrimage.

## Overview

Side-Quest-Productivity-Detour-Logger is a Clarity smart contract system designed to track and manage productivity disruptions in real-time. It provides on-chain mechanisms to identify task blackholes and control tab multiplication, helping users understand and combat the modern workplace's most insidious productivity killers.

## Problem Statement

In today's digital workspace, small tasks have a gravitational pull that can collapse entire afternoons. A quick email check spirals into social media browsing, which leads to reading articles, which opens dozens of tabs, until suddenly hours have vanished. This system provides transparent, immutable tracking of these productivity patterns.

## Architecture

The system consists of two core smart contracts:

### 1. Micro-Task-Blackhole-Mapper
Maps and tracks entry points where small tasks gravitationally collapse entire afternoons. This contract:
- Records task initiation timestamps
- Tracks task duration and completion status
- Identifies patterns in task derailment
- Maintains historical data for productivity analysis
- Provides metrics on task expansion rates

### 2. Tab-Multiplication-Governor
Caps the rate at which 1 tab becomes 37, then 108. This contract:
- Monitors tab creation events
- Enforces configurable tab limits
- Tracks tab multiplication velocity
- Implements cooldown periods for tab creation
- Provides alerts when approaching limits

## Features

- **Immutable Tracking**: All productivity events are recorded on-chain
- **Pattern Recognition**: Identifies recurring productivity traps
- **Configurable Limits**: Set personal boundaries for tab creation
- **Historical Analysis**: Review past productivity patterns
- **Privacy-Focused**: User controls their own data
- **No External Dependencies**: Pure Clarity implementation

## Smart Contract Structure

```
Side-Quest-Productivity-Detour-Logger/
├── contracts/
│   ├── micro-task-blackhole-mapper.clar
│   └── tab-multiplication-governor.clar
├── tests/
├── settings/
└── Clarinet.toml
```

## Use Cases

1. **Personal Productivity Tracking**: Monitor your own detour patterns
2. **Team Analytics**: Aggregate anonymous productivity metrics
3. **Time Management**: Identify high-risk distraction periods
4. **Habit Formation**: Use data to build better work habits
5. **Focus Sessions**: Enforce tab limits during deep work periods

## Technical Specifications

- **Language**: Clarity
- **Platform**: Stacks Blockchain
- **Development Tool**: Clarinet
- **Testing Framework**: Clarinet Test Suite
- **Contract Standard**: SIP-009 compliant data structures

## Getting Started

### Prerequisites

- Clarinet installed
- Basic understanding of Clarity language
- Stacks wallet for deployment

### Installation

```bash
git clone https://github.com/fatimazarah9080-crypto/Side-Quest-Productivity-Detour-Logger.git
cd Side-Quest-Productivity-Detour-Logger
clarinet check
```

### Running Tests

```bash
clarinet test
```

### Deployment

```bash
clarinet deploy
```

## Contract Functions

### Micro-Task-Blackhole-Mapper
- `log-task-start`: Record the beginning of a task
- `log-task-end`: Mark task completion
- `get-task-duration`: Calculate time spent on task
- `identify-blackhole`: Flag tasks that exceeded expected duration
- `get-user-stats`: Retrieve user productivity metrics

### Tab-Multiplication-Governor
- `register-tab-open`: Record new tab creation
- `register-tab-close`: Record tab closure
- `set-tab-limit`: Configure personal tab maximum
- `check-tab-count`: Query current open tab count
- `enforce-cooldown`: Implement tab creation rate limiting

## Data Privacy

All user data is stored on-chain but associated with wallet addresses only. Users maintain complete control over their data and can choose whether to share aggregated statistics.

## Roadmap

- [ ] V1: Core contracts deployment
- [ ] V2: Browser extension integration
- [ ] V3: Analytics dashboard
- [ ] V4: Social features and challenges
- [ ] V5: AI-powered productivity suggestions

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.

## License

MIT License - See LICENSE file for details

## Support

For issues, questions, or suggestions, please open a GitHub issue.

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.

---

**Note**: This is a productivity tool designed to help, not to judge. Everyone's work style is different, and understanding your patterns is the first step to optimizing them.
