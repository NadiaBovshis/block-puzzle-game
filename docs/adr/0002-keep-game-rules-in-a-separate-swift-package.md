---
status: Accepted
owner: "Nadezhda Bovshis"
reviewers: []
updated_at: "2026-12-19"
feature_size: "n/a (repo foundation)"
ticket: "n/a"
---

# 0002 — Keep the game rules in a separate Swift package

- **Status:** Accepted
- **Date:** 2026-12-19
- **Deciders:** Nadezhda Bovshis

## Context

Sound architecture and tests are the first thing the repo should show a reviewer. The game rules are the most test-worthy part of the app, and they do not need any UI code.

## Decision drivers

- Rules must be testable quickly and without a simulator
- The separation between rules and UI should be enforced, not just agreed
- The structure should match the size of the project

## Considered options

1. **App plus a GameEngine package**: rules in a local Swift package, everything else in the app target.
2. **Single app target with folders**: separation by convention only.
3. **Many feature modules**: separate packages for engine, storage, design system and each screen.

## Decision outcome

**Chosen:** App plus a GameEngine package. Because the package does not depend on the app, app code cannot leak into the rules, and its tests run with `swift test` on the Mac. Many modules would be too much for a game this small.

## Consequences

**Positive**
- Rule tests run without a simulator
- A reviewer can read the rules on their own

**Negative**
- Types the app uses need `public` access
- Slightly more project setup

**Neutral**
- The compiler does not block `import SwiftUI` inside the package; that stays a rule checked in review or by lint
- More modules can be split out later if the app grows

## Links

- Brief: [idea-brief.md](../idea-brief.md)
- Architecture map: [architecture-map.md](../architecture-map.md)
- Related ADRs: [0001](0001-build-the-ui-with-swiftui-on-ios-18.md), [0003](0003-store-the-high-score-in-userdefaults.md)
