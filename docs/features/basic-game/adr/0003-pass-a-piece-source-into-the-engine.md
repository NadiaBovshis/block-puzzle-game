---
status: Accepted
owner: "Nadezhda Bovshis"
reviewers: []
updated_at: "2026-12-19"
feature_size: "M"
ticket: "roadmap step 2"
---

# 0003 — Pass a piece source into the engine

- **Status:** Accepted
- **Date:** 2026-12-19
- **Deciders:** Nadezhda Bovshis

## Context

Each piece is picked at random with the same chance for all seven shapes, and a new game does not reuse the previous order (AC-02). The engine may not hide any randomness, so the random source is passed in. Many rule tests need a specific piece, for example four I pieces. Roadmap step 4 will also need to look one piece ahead.

## Decision drivers

- Repeatable, testable rules are the first quality goal (SAD §1)
- The same piece order must give the same board in 100 of 100 runs (spec §6)
- The random source is passed into the engine (architecture map)

## Considered options

1. **A piece source**: a small protocol, `PieceSource`, that returns the next piece; random in the app, a fixed list in tests.
2. **A seed**: the engine contains a small random number generator that starts from a number.
3. **Swift's generator**: the engine accepts any `RandomNumberGenerator` and picks a shape with it.

## Decision outcome

**Chosen:** A piece source. A test can name the exact pieces it needs, so it reads like the acceptance criterion it covers. With a seed or a raw generator, a test would have to search for numbers that happen to give the right pieces.

The random source lives in the package too and uses the system's random numbers. Restarting a game keeps asking the same source, so the order is never reused.

## Consequences

**Positive**
- Rule tests state their pieces directly
- The next-piece preview can ask the source one piece ahead

**Negative**
- One more public protocol and type
- The equal chance for all seven shapes needs its own test of the random source

**Neutral**
- A whole game cannot be replayed from a single number; a replay needs the list of pieces

## Links

- Spec: [spec.md](../spec.md) §5, AC-02
- SAD: [sad.md](../sad.md) §4
- Related ADRs: [0001](0001-put-all-timing-rules-in-the-engine.md), project [0002](../../../adr/0002-keep-game-rules-in-a-separate-swift-package.md)
