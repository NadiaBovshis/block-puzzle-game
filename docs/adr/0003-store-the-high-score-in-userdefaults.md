---
status: Accepted
owner: "Nadezhda Bovshis"
reviewers: []
updated_at: "2026-12-19"
feature_size: "n/a (repo foundation)"
ticket: "n/a"
---

# 0003 — Store the high score in UserDefaults behind a protocol

- **Status:** Accepted
- **Date:** 2026-12-19
- **Deciders:** Nadezhda Bovshis

## Context

The first version saves one value, the high score, which must survive closing the app. Game history and online features are not in scope.

## Decision drivers

- Use the simplest tool that meets the need
- Tests must not depend on real stored data

## Considered options

1. **UserDefaults**: the built-in store for small values.
2. **SwiftData**: Apple's database framework, suited to game history or statistics.
3. **JSON file**: a small file in the app's folder.

## Decision outcome

**Chosen:** UserDefaults, accessed through a storage protocol in the app. One integer needs no database, and the protocol lets tests use a fake.

## Consequences

**Positive**
- A few lines of code, with no migrations
- View models can be tested without touching real storage

**Negative**
- Not suited to a growing history of games

**Neutral**
- Moving to SwiftData or a file later means writing a new implementation of the protocol and copying over one value

## Links

- Brief: [idea-brief.md](../idea-brief.md)
- Architecture map: [architecture-map.md](../architecture-map.md)
- Related ADRs: [0001](0001-build-the-ui-with-swiftui-on-ios-18.md), [0002](0002-keep-game-rules-in-a-separate-swift-package.md)
