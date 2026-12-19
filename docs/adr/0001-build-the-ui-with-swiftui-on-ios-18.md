---
status: Accepted
owner: "Nadezhda Bovshis"
reviewers: []
updated_at: "2026-12-19"
feature_size: "n/a (repo foundation)"
ticket: "n/a"
---

# 0001 — Build the UI with SwiftUI only, supporting iOS 18 and later

- **Status:** Accepted
- **Date:** 2026-12-19
- **Deciders:** Nadezhda Bovshis

## Context

The app is a native iOS falling-block game for a portfolio aimed at hiring managers for iOS roles and senior/lead iOS developers. The board is a 10×20 grid that changes a few times per second, so drawing speed does not decide the framework. The repo is empty, so the choice is open.

## Decision drivers

- The code should be relevant evidence for iOS app roles
- Architecture and tests take priority over visual effects
- Reviewers should be able to build the project without the very latest Xcode

## Considered options

1. **SwiftUI only**: one declarative framework for the board and all screens.
2. **SwiftUI with a SpriteKit board**: a 2D game engine for the board, SwiftUI for menus.
3. **UIKit**: the older framework, still common in large existing apps.

## Decision outcome

**Chosen:** SwiftUI only, with a minimum of iOS 18. It suits a state-driven grid, needs the least code and is directly relevant to app roles. iOS 18 includes `@Observable`. Minimums of iOS 26 and iOS 27 were considered and rejected because they narrow who can build the project.

## Consequences

**Positive**
- One UI framework to learn, test and explain
- `@Observable` view models work without compatibility code

**Negative**
- Rich effects such as particles take more work than in SpriteKit
- Features newer than iOS 18 need availability checks

**Neutral**
- Raising the minimum version later is easy; lowering it may mean rewriting code

## Links

- Brief: [idea-brief.md](../idea-brief.md)
- Architecture map: [architecture-map.md](../architecture-map.md)
- Related ADRs: [0002](0002-keep-game-rules-in-a-separate-swift-package.md), [0003](0003-store-the-high-score-in-userdefaults.md)
