---
status: living
updated_at: "2026-12-19"
---

# Roadmap — tetris

> **A decomposition, not a promise.** The overall idea broken into incremental steps: what each
> step is, where it comes from, how big it is — or that nobody has looked at it yet — and in which
> order, and parallel lanes, we walk them. **No dates** (except shipped history), **no scores** —
> order is the prioritization. The *solution* for any step lives in its `docs/features/<slug>/`
> spec, not here.

## Destination

An iOS hiring manager who opens the repo quickly finds sound architecture and tests, and sees a complete falling-block game working in the demo video.

## Steps

| # | Step | Source | Size | Status |
|---|---|---|:---:|---|
| 1 | Project skeleton: the app builds, launches to a placeholder screen, and is tested and linted in CI ([tasks](features/_scaffold/)) | `docs/architecture-map.md` "Module inventory" | S | spec'd |
| 2 | Play a basic game: pieces fall, move, rotate and drop, full lines clear, the game can be paused, and it ends and restarts ([spec](features/basic-game/)) | `docs/idea-brief.md` "7. Recommendation" | M | spec'd |
| 3 | Score and speeding levels: clearing lines earns points and raises the level, and pieces fall faster | `docs/idea-brief.md` "7. Recommendation" | S | idea |
| 4 | Next piece and ghost: the player sees which piece comes next and where the current one will land | `docs/idea-brief.md` "7. Recommendation" | S | idea |
| 5 | Hold: the player can set a piece aside and use it later | `docs/idea-brief.md` "7. Recommendation" | S | idea |
| 6 | Saved high score: the best score is still there after the app restarts | `docs/idea-brief.md` "7. Recommendation" | S | idea |
| 7 | Own visual look: the game no longer looks like a Tetris copy → see [Not yet specified](#not-yet-specified) | `docs/idea-brief.md` "6. Risks" | fog | idea |
| 8 | Repo ready for reviewers: a README leads to the architecture and tests, the public name is in place, and a demo video shows the game | `docs/idea-brief.md` "6. Risks" | S | idea |

## Not yet specified

| Area | What we'd have to learn | Blocks | How it gets sharpened |
|---|---|:---:|---|
| Own visual look | Which parts should differ from Tetris (piece style, colours, board size, ghost, next-piece display), and what the game should look like instead. A US court treated these as protected in [Tetris v. Xio](https://hallapproved.com/nj/cases/federal/district/2012/8715588/), while leaving the rules free to use; it was one district court's ruling on a near-exact copy. | 8 | Recon pass: compare the playable game with the elements the court listed, then choose a direction with the owner in `/sdd:design-system` |

## Out of scope

- App Store and TestFlight release: the project is delivered as a GitHub repo and a demo video.
- Wall kicks, T-spins and combos: more rules than the first version needs.
- Online features and widgets: breadth of Apple frameworks is not the priority.

## Open decisions

| # | Question | Type | Owner | Blocks |
|---|---|:---:|:---:|:---:|
| D2 | What is the public name of the game and the repo? | grilling | human | 8 |
| D3 | What do iOS hiring managers look at first in a portfolio repo? Needs a conversation with one, or with a recruiter. | grilling | human | 8 |

## Decisions so far

- The UI is SwiftUI on iOS 18 and later → [`ADR 0001`](adr/0001-build-the-ui-with-swiftui-on-ios-18.md)
- Game rules live in a separate Swift package → [`ADR 0002`](adr/0002-keep-game-rules-in-a-separate-swift-package.md)
- The high score is stored in UserDefaults → [`ADR 0003`](adr/0003-store-the-high-score-in-userdefaults.md)
- The code is organized in Clean Architecture layers → [`ADR 0004`](adr/0004-organize-the-code-in-clean-architecture-layers.md)
- Strict concurrency checking is on everywhere → [`ADR 0005`](adr/0005-use-strict-concurrency-checking-everywhere.md)
- The player controls pieces with on-screen buttons, no gestures (was D1) → [`basic-game spec`](features/basic-game/spec.md)
- Architecture and tests come first, visual polish second → [`idea brief, section 2`](idea-brief.md)

## Dependency graph

```mermaid
flowchart LR
  s1["1 · Project skeleton"] -->|needs the app, package and tests set up| s2["2 · Basic game"]
  s2 -->|points come from cleared lines| s3["3 · Score and levels"]
  s2 -->|needs falling pieces and the board| s4["4 · Next piece and ghost"]
  s2 -->|needs a current piece to swap| s5["5 · Hold"]
  s3 -->|needs a score to save| s6["6 · Saved high score"]
  s4 -->|preview and ghost need the new look| s7["7 · Own visual look"]
  s5 -->|the held piece needs the new look| s7
  s6 -->|the video shows the saved score| s8["8 · Repo ready for reviewers"]
  s7 -->|the video shows the final look| s8
```

## Execution path

Steps 3, 4 and 5 do not depend on each other. They sit in separate waves because all three change the
engine's game state and the game screen.

| Wave | Steps | Zone per step (why parallel-safe) | Unlocks |
|:---:|---|---|---|
| 1 | 1 | whole repo: `project.yml` (new), `App` (new), `Packages/GameEngine` (new) | 2 |
| 2 | 2 | `Packages/GameEngine` (new), `App/Presentation` (new) | 3, 4, 5 |
| 3 | 3 | `Packages/GameEngine` (new), `App/Presentation` (new) | 6 |
| 4 | 4 ∥ 6 | 4: `Packages/GameEngine` (new) and board drawing in `App/Presentation` (new) · 6: `App/Application` (new) and `App/Infrastructure` (new). Both may make a small edit to the game screen, so expect a minor merge there. | 8 (with 7) |
| 5 | 5 | `Packages/GameEngine` (new), `App/Presentation` (new) | 7 |
| 6 | Recon pass for 7, then 7 once it has a size | recon: `docs` · 7: `App/Presentation` (new), plus `Packages/GameEngine` (new) if the board size changes | 8 |
| 7 | 8 | `README.md` (new) | — |

## Shipped

| Step | Shipped | Link |
|---|---|---|
| — | — | — |
