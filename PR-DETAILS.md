## Overview

This PR introduces two Clarity smart contracts that track and analyze developer commit patterns with humor and insight. The system provides blockchain-based transparency into developer behavior during coding sessions.

## Changes

### New Contracts

#### 1. Work-in-Progress Commit Archaeology (`work-in-progress-commit-archaeology.clar`)

**Lines of Code**: 297

**Purpose**: Tracks consecutive "WIP", "temp", and "asdf" commits before developers finally squash them, providing insights into procrastination patterns.

**Key Features**:
- Records individual commit events with message type classification
- Tracks commit sequences per developer
- Maintains developer statistics including total WIP/temp/asdf commits
- Calculates honesty scores based on commit message quality
- Supports marking sequences as squashed
- Provides comprehensive read-only functions for data retrieval

**Data Structures**:
- `commits` map: Stores individual commit records with metadata
- `developer-stats` map: Aggregates statistics per developer
- `commit-sequences` map: Tracks related commit sequences
- `active-sequences` map: Links developers to their current sequences

**Public Functions**:
- `record-commit`: Log a new commit with message type
- `mark-sequence-squashed`: Mark a commit sequence as squashed

**Read-Only Functions**:
- `get-commit`: Retrieve commit details
- `get-developer-stats`: View developer statistics
- `get-sequence`: Get sequence information
- `calculate-honesty-score`: Calculate developer honesty metric

#### 2. Resolve Merge Conflict Rage Detector (`resolve-merge-conflict-rage-detector.clar`)

**Lines of Code**: 372

**Purpose**: Analyzes commit timestamps after merge conflicts to measure developer frustration levels during conflict resolution.

**Key Features**:
- Records merge conflict events with timestamps
- Tracks post-conflict commit patterns
- Calculates rage levels based on commit intervals (Calm, Annoyed, Frustrated, Angry, Rage)
- Maintains developer rage statistics over time
- Monitors fastest/slowest conflict resolutions
- Provides stress percentage calculations

**Rage Level Thresholds**:
- Calm: > 1 hour between commits
- Annoyed: 30 minutes - 1 hour
- Frustrated: 10 - 30 minutes
- Angry: 5 - 10 minutes
- Rage Mode: < 5 minutes

**Data Structures**:
- `merge-conflicts` map: Stores conflict event details
- `post-conflict-commits` map: Individual commit records during resolution
- `developer-rage-stats` map: Aggregated rage metrics per developer
- `active-conflicts` map: Current active conflicts per developer

**Public Functions**:
- `record-merge-conflict`: Initialize a new conflict event
- `record-post-conflict-commit`: Log commits during resolution
- `resolve-conflict`: Mark conflict resolved and calculate rage metrics

**Read-Only Functions**:
- `get-conflict`: Retrieve conflict details
- `get-developer-rage-stats`: View developer rage statistics
- `calculate-stress-percentage`: Calculate stress level (0-100%)

### Configuration

- Updated `Clarinet.toml` with both contract definitions
- Added TypeScript test scaffolding for both contracts
- Maintained proper .clar file extensions throughout

## Technical Details

**Language**: Clarity 2.0  
**Blockchain**: Stacks  
**Development Tool**: Clarinet  
**Total Contract Lines**: 669 lines of production Clarity code

**Design Principles**:
- No cross-contract calls or trait dependencies
- Clean separation of concerns
- Proper error handling with descriptive error codes
- Gas-efficient data structures
- Authorization checks for sensitive operations

## Testing

Both contracts pass `clarinet check` with only minor analyzer warnings about unchecked data (acceptable for this use case).

Test scaffolding has been created for:
- `tests/work-in-progress-commit-archaeology.test.ts`
- `tests/resolve-merge-conflict-rage-detector.test.ts`

## Security Considerations

- Authorization checks ensure only contract owners can modify their data
- Input validation on all public functions
- Timestamp validation to prevent backdating
- Sequence ownership verification before squashing

## Future Enhancements

Potential improvements for future iterations:
- Integration with GitHub webhooks for automatic commit tracking
- Dashboard visualization of statistics
- Leaderboard functionality for team competitions
- NFT badges for achievement milestones
- Cross-contract analytics combining both systems

## Checklist

- [x] Contracts implement core functionality
- [x] Code is syntactically valid (passes `clarinet check`)
- [x] Contracts exceed 150 lines each
- [x] No cross-contract calls or traits used
- [x] Proper .clar file extensions
- [x] Clean, readable code with comments
- [x] Error handling implemented
- [x] Authorization checks in place
- [x] Test files created

## Related Documentation

See `README.md` for comprehensive project documentation including:
- Project overview and features
- Installation instructions
- Development workflow
- Use cases and examples
