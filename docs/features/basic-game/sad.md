---
status: Draft
owner: "Nadezhda Bovshis"
reviewers: ["Tech Lead", "Security Lead"]
updated_at: "2026-12-19"
feature_size: "M"
target_surfaces: [mobile-app]
---

# Software Architecture Document — basic-game

> **Inputs:** [spec](spec.md), [UX flows](ux-flows.md), [glossary](../../../CONTEXT.md), [architecture map](../../architecture-map.md). Feature ADRs are in [adr/](adr/); ADRs marked "project" are in [docs/adr/](../../adr/).

## 1. Introduction and goals

**Intent.** A Player can play a full falling-block game, from the first piece to game over, and then start another. Each rule is precise enough to test, and an interruption never costs the Player a piece while the app stays open. The project is a portfolio piece, so the architecture and the tests matter as much as the game.

**Top-3 quality goals (full scenarios in §10), most important first:**

1. **Repeatable, testable rules.** The same pieces, button presses and timing always give the same board, and a test can prove it without a simulator or real waiting.
2. **Accurate, responsive timing.** The board reacts to a button at once, and pieces fall at the speed the spec sets.
3. **Safe interruptions.** When something covers the game, it pauses, counts no time and waits for the Player.

**Stakeholders.**

| Role | Interest | Sign-off owner? |
|---|---|---|
| Player | Plays the game on an iPhone | No |
| iOS hiring manager | Reads the code and tests, watches the demo video | No |
| Tech Lead (Nadezhda Bovshis) | Approves this document | Yes |

## 2. Constraints

**Technical.**
- Swift 6 language mode in every target, with strict concurrency checking ([project ADR 0005](../../adr/0005-use-strict-concurrency-checking-everywhere.md)). Built with Xcode 27.1.
- SwiftUI only, iOS 18 and later ([project ADR 0001](../../adr/0001-build-the-ui-with-swiftui-on-ios-18.md)). iPhone only, portrait only (spec §3 and §6).
- Game rules live in the `GameEngine` Swift package, which depends on nothing else in the project ([project ADR 0002](../../adr/0002-keep-game-rules-in-a-separate-swift-package.md)).
- Clean Architecture layers inside the app; a use case is added only when it coordinates something ([project ADR 0004](../../adr/0004-organize-the-code-in-clean-architecture-layers.md)).
- The engine has no clock and no hidden randomness. The game loop is a cancellable `Task` with an injected `Clock`.
- No third-party libraries in the app, and no datastore in this step.

**Organisational.**
- One developer, who is also the owner. No outside deadline (spec §1).
- Size M. Roadmap steps 3, 4 and 5 build directly on this one, so they must be able to extend the game state.

**Conventions.**
- [CLAUDE.md](../../../CLAUDE.md) and the [architecture map](../../architecture-map.md). The map wins if they disagree.
- Swift Testing. Engine tests sit in the package, view model tests in `AppTests`. No UI tests.

**Regulatory / external.**
- No personal data, accounts, network use or saved data, so no compliance controls apply (spec §6.1).
- The public name is undecided because of possible trademark issues; `FallingBlocks` is a working name.

## 3. Context and scope

The app is a complete single-player game that runs on one iPhone. The Player controls it with on-screen buttons. It talks to nothing outside the phone, and that is deliberate: the game has no accounts, network use or saved data.

<!-- brownfield: skeleton only. GameEngine holds an empty GameState, App shows a placeholder RootView. Source: docs/architecture-map.md -->

**External systems (in / out):**

| Actor or system | Type | Interaction |
|---|---|---|
| Player | Person | Presses buttons, sees the board |
| iOS | System (external) | Delivers touches, and tells the app when it stops being active, for example for a call or Control Center |

There is no trust boundary to defend: the only input is a fixed set of buttons, with no text, files or network data.

**C4 Context (L1):**

```mermaid
C4Context
    title basic-game - System Context

    Person(player, "Player", "Plays on an iPhone")
    System(game, "Falling Blocks", "A complete single-player falling-block game")
    System_Ext(ios, "iOS", "Runs the app and reports interruptions")

    Rel(player, game, "Plays with on-screen buttons", "touch")
    Rel(ios, game, "Reports when the game stops being active", "scene phase")
```

## 4. Solution strategy

**Target surface: `mobile-app`.** One native SwiftUI app, as [project ADR 0001](../../adr/0001-build-the-ui-with-swiftui-on-ios-18.md) already decided. `GameEngine` is an internal package, not a product of its own.

**UI architecture.** Each screen has a view and an `@Observable` view model. While no game exists the app shows the Start screen (SCR-01), and after that the Game screen (SCR-02), where playing, paused and over are states of the same screen. Two screens with no way back need no navigation library. There is no design system yet, so the screens use plain SwiftUI and system controls.

**Top strategic choices:**

1. **The engine owns every timed rule.** The fall clock, held-button repeats, soft drop, pause and game over are all rules in `GameEngine`. The app only reports what the Player did and how much time has passed. This serves the first quality goal: almost every acceptance criterion can be tested without a simulator, and one place decides the order of events. See [ADR 0001](adr/0001-put-all-timing-rules-in-the-engine.md).
2. **The app sleeps until the next event.** The engine says how long it is until something is due, and the game loop sleeps exactly that long. Timing is measured from the clock, so small delays never add up, and a paused game does no work. See [ADR 0002](adr/0002-sleep-until-the-next-game-event.md).
3. **Pieces come from a source passed into the engine.** The app passes a random source and tests pass a fixed list, so a rule test can ask for exactly the piece it needs. See [ADR 0003](adr/0003-pass-a-piece-source-into-the-engine.md).

A later decision that contradicts one of these belongs in §11.

## 5. Building block view

The code follows the project's Clean Architecture layers, with dependencies pointing inward: `App/Presentation` depends on `GameEngine`, and `GameEngine` depends on nothing. `App/Application` and `App/Infrastructure` stay empty in this step, because nothing is saved and no use case has several parts to coordinate.

**Internal decomposition:**

```
Packages/GameEngine/                  Domain
├── Sources/GameEngine/
│   ├── Game                the only entry point: press, release, advance, pause, resume, restart
│   ├── GameState           what the app draws: board, current piece, playing / paused / over
│   ├── Board               10 by 20 cells, locking, full rows; the size is defined here only
│   ├── Piece               the seven shapes and their quarter turns
│   └── PieceSource         the protocol and the random source
└── Tests/GameEngineTests/  rule tests with a fixed list of pieces

App/
├── Composition/            creates the clock, the piece source and the view model
└── Presentation/
    ├── GameViewModel       holds the Game, runs the game loop, forwards the Player's actions
    ├── RootView            shows Start or Game, reports interruptions
    ├── StartView           SCR-01
    ├── StartViewModel      passes the tap on start to GameViewModel
    ├── GameView            SCR-02
    ├── BoardView           draws the board
    ├── HoldButton          reports press and release, shows the pressed look
    └── Localizable.xcstrings   the String Catalog with all text

AppTests/                   view model tests with a fake clock and a fixed list of pieces
```

**What each part is responsible for:**

- **`Game`** is a value type that contains the state and the piece source. Every call carries the time passed since the previous one ([ADR 0001](adr/0001-put-all-timing-rules-in-the-engine.md)). It also reports the time until the next event, or none when the game is paused or over.
- **`GameState`** can be compared for equality, so a test can check that two runs end the same way.
- **`GameViewModel`** runs the game loop ([ADR 0004](adr/0004-run-the-game-loop-in-the-view-model.md)), turns clock readings into elapsed time and contains no rules. Before the first game it holds no `Game`, which is how `RootView` knows to show the Start screen.
- **`StartViewModel`** only passes the tap on start to `GameViewModel`. It exists so that every screen follows the same pattern.
- **`BoardView`** paints all cells in one SwiftUI `Canvas`, which keeps the view short and easy to restyle in roadmap step 7.
- **`HoldButton`** decides when a button counts as let go: the finger lifts or leaves its area, and sliding back does nothing until the finger lifts (spec §5). SwiftUI's own `Button` presses again when the finger slides back, so it cannot be used for the move, rotate and drop buttons. Start, pause, resume and restart are ordinary buttons.

**C4 Container (L2):**

```mermaid
C4Container
    title basic-game - Containers

    Person(player, "Player", "Plays on an iPhone")
    System_Ext(ios, "iOS", "Runs the app and reports interruptions")

    Container_Boundary(boundary, "Falling Blocks") {
        Container(app, "App", "SwiftUI, iOS 18+", "Screens, buttons, game loop with an injected clock")
        Container(engine, "GameEngine", "Swift package", "All game rules, timing rules and state")
    }

    Rel(player, app, "Presses buttons, sees the board", "touch")
    Rel(ios, app, "Reports when the app stops being active", "scene phase")
    Rel(app, engine, "Sends actions and elapsed time, reads state and next event", "Swift calls")
```

## 6. Runtime view

These two flows carry the design. The `sequences` stage adds the flows for the remaining acceptance criteria.

**Critical flow 1: move a piece while it falls** (US-02, US-04, US-07)

```mermaid
sequenceDiagram
    actor Player
    participant App
    participant GameEngine

    Player->>App: presses left
    App->>GameEngine: left pressed, time since the last call
    GameEngine->>GameEngine: handles everything due earlier, then tries the move
    alt the piece fits
        GameEngine-->>App: piece one column to the left, time until the next event
    else the move does not fit
        GameEngine-->>App: piece unchanged, time until the next event
    end
    App-->>Player: draws the board, button looks pressed either way
    App->>App: restarts the sleep until the next event

    loop while the game is playing
        App->>GameEngine: sleep is over, time since the last call
        alt next event is a repeat of the held button
            GameEngine-->>App: move tried again
        else next event is a fall step or a soft drop row, and the piece can fall
            GameEngine-->>App: piece one row lower
        else fall step, the piece cannot fall, the next piece has room
            GameEngine-->>App: piece locked, full rows cleared, next piece at the top
        else fall step, the piece cannot fall, the next piece has no room
            GameEngine-->>App: piece locked, full rows cleared, game over, no next event
        end
        App-->>Player: draws the board
    end
```

**Critical flow 2: pause for an interruption and resume** (US-05, US-06)

```mermaid
sequenceDiagram
    actor Player
    participant iOS
    participant App
    participant GameEngine

    iOS->>App: the game is no longer active
    App->>GameEngine: pause, time since the last call
    alt the game is playing
        GameEngine->>GameEngine: handles everything due earlier, releases held buttons, keeps the time left
        GameEngine-->>App: paused, no next event
        App->>App: stops the game loop
    else already paused or over
        GameEngine-->>App: nothing changes
    end
    Note over Player,GameEngine: No time counts while the Player is away
    iOS->>App: the game is active again
    App-->>Player: shows the same board, still paused
    Player->>App: taps resume
    App->>GameEngine: resume
    GameEngine-->>App: playing, the same time left until the next fall step
    App->>App: starts the game loop
```

If the app was closed while the Player was away, it opens on the Start screen, because nothing is saved (AC-18).

## 7. Deployment view

The feature ships inside the existing app. `GameEngine` is compiled into it, and nothing runs anywhere else. The app is installed from Xcode onto a simulator or the owner's iPhone. The repo and a demo video are the delivery, with no App Store or TestFlight release.

**Monitoring:** none in the app, because it collects and sends nothing (spec §6.1). The existing CI workflow builds, tests and lints every push and pull request. Crashes are found by playing on an iPhone (spec §6, Stability).

**Scaling thresholds:** none. There is one Player on one phone, and the board has a fixed size.

## 8. Crosscutting concepts

The project conventions apply unchanged. Rows marked "here" are new in this feature.

| Concept | Convention | Where defined |
|---|---|---|
| Error handling | A move that does not fit is a normal result that leaves the state unchanged, never a thrown error | [architecture map](../../architecture-map.md) |
| Concurrency | Engine types are `Sendable` values; the view model is `@MainActor`; the loop is a cancellable `Task` with an injected `Clock` | [project ADR 0005](../../adr/0005-use-strict-concurrency-checking-everywhere.md) |
| Wiring | Dependencies go through initializers and are created in `App/Composition` | [architecture map](../../architecture-map.md) |
| Authentication, IDs, events between modules | Not needed: no accounts, nothing stored, one direct call path | spec §6.1 |
| Logging and observability | None: the app collects nothing | §7 |
| Internationalisation | All text, including the spoken button names, goes into a String Catalog (Xcode's file for translated texts), in English only for now | here |
| Time | Lengths of time are Swift `Duration` values, so adding them up causes no rounding errors. Only the app reads a clock | here, [ADR 0001](adr/0001-put-all-timing-rules-in-the-engine.md) |
| Availability of actions | The engine decides what is allowed while playing, paused or over. The views read that state to show buttons as disabled, and the engine still ignores an action that gets through | here |
| Accessibility | Every button has a spoken name. `HoldButton` is a custom control, so it also has to tell VoiceOver that it is a button, and a VoiceOver activation counts as one short press | here |

## 9. Architecture decisions

| # | Title | Status | Section |
|---|---|---|---|
| [0001](adr/0001-put-all-timing-rules-in-the-engine.md) | Put all timing rules in the engine | Accepted | §4 |
| [0002](adr/0002-sleep-until-the-next-game-event.md) | Sleep until the next game event | Accepted | §4 |
| [0003](adr/0003-pass-a-piece-source-into-the-engine.md) | Pass a piece source into the engine | Accepted | §4 |
| [0004](adr/0004-run-the-game-loop-in-the-view-model.md) | Run the game loop in the view model | Accepted | §5 |

The five [project ADRs](../../adr/) also apply. They already settle the platform, the engine package, the layers and concurrency, so this feature adds only four.

## 10. Quality requirements

Numbers come from spec §6.

**QG-1. Repeatable, testable rules**
- **When:** the same piece order, moves and timing are played again.
- **Then:** the board is the same in 100 of 100 runs, and all game rule tests finish in ≤ 10 s.
- **How verify:** an engine test plays a fixed list of pieces and timed button presses 100 times and compares the final states. A second test splits the same time into smaller steps and expects the same board; no step may end at the exact moment of a button press or release ([ADR 0001](adr/0001-put-all-timing-rules-in-the-engine.md)). The CI log shows how long the rule tests take.

**QG-2. Accurate, responsive timing**
- **When:** the Player presses a button, or leaves a piece untouched on an empty board.
- **Then:** the board changes ≤ 100 ms after the press, and a piece other than I locks 15.2 s ± 0.3 s after it appears (19 fall steps).
- **How verify:** a 60 frames-per-second screen recording on an iPhone with 20 presses, and a screen recording of an untouched piece. View model tests with a fake clock check that a press restarts the sleep.

**QG-3. Safe interruptions**
- **When:** something covers the game or sends it to the background while a piece is falling.
- **Then:** the game pauses at once, releases held buttons and counts no time. After resume the piece has the same position and the same time left (AC-14, AC-16, AC-17). Spec §6 sets no number for this goal.
- **How verify:** an engine test pauses, reports a long elapsed time, resumes and expects the same position and time left. A view model test moves a fake clock forward during an interruption. On an iPhone, check by hand with Control Center, a full-screen call and a locked screen.

**Other requirements from spec §6**

| Aspect | Target | How verify |
|---|---|---|
| Stability | 0 crashes in 10 full games in a row | Manual play on an iPhone |
| Screen fit | The whole board and all buttons visible on a 375 by 667 point screen in portrait; each button ≥ 44 by 44 points | Manual check in the simulator |
| Accessibility | 100% of buttons have a spoken name in VoiceOver | Manual check with VoiceOver on |

## 11. Risks and technical debt

| Risk / debt | Severity | Mitigation | Owner |
|---|---|---|---|
| iOS cancels a touch without a normal end, and a button stays held | Medium | `HoldButton` treats a cancelled touch as letting go, and a pause releases everything. Check by hand on an iPhone | Nadezhda Bovshis |
| iOS reacts late to touches near the screen edges, where its own swipe gestures start, and the 100 ms target is missed | Medium | Keep the buttons inside the safe area and include the lowest button in the 20 recorded presses. If it is late, ask iOS to defer its edge gestures | Nadezhda Bovshis |
| Behaviour on iOS 18 is unverified, because tests run on iOS 27.2 | Medium | Run the app once on a final iOS 18 simulator before the step ships, if that runtime can be installed | Nadezhda Bovshis |
| A call to the engine does not restart the sleep, so the game reacts late | Low | All calls go through one method in `GameViewModel` that also restarts the sleep, covered by view model tests | Nadezhda Bovshis |
| Roadmap steps 3, 4 and 5 all change the game state and the Game screen | Low | `Game` stays the only entry point. Build the steps one after another, as the roadmap plans | Nadezhda Bovshis |
| Do the speeds in spec §5 feel right on a real iPhone? | Open question | Resolve before `/sdd:review basic-game`; until then the values in spec §5 apply, kept together in one place in the engine | Nadezhda Bovshis |
| Does the 10 by 20 board stay once the game gets its own look? | Open question | Resolve before roadmap step 7 is specified; until then yes, with the size defined only in `Board` | Nadezhda Bovshis |

**Accepted debt (acceptable in this step):**
- A game is lost when the app is closed (AC-18).
- There are no automated UI tests, so touch behaviour, layout and VoiceOver are checked by hand.
- CI does not measure test coverage. The ≥ 95% target in spec §7 is checked by hand before shipping.

## 12. Glossary

Domain terms follow the [project glossary](../../../CONTEXT.md). Terms used here:

| Term | Meaning |
|---|---|
| Board | The grid of cells the game is played on, 10 columns wide and 20 rows high |
| Current piece | The one falling piece the Player controls |
| Fall step | The moment the fall clock runs out: the current piece moves down one row, or locks if it cannot |
| Landed | Touching the floor or a locked block directly below; a landed piece can still move |
| Lock | The current piece becomes fixed on the board and can no longer move |
| Soft drop / hard drop | Falling faster while the button is held / going straight down and locking at once |
| Game over | The end of a game, reached when a new piece has no room to appear |

Design terms, used only in this document, its ADRs and the code:

| Term | Meaning |
|---|---|
| Event | Something the engine will do at a known time: a fall step, a soft drop row or a repeat of a held button |
| Elapsed time | The time since the app last called the engine, measured with the app's clock |
| Game loop | The task in the app that sleeps until the next event and then calls the engine |
| Piece source | The part that supplies the next piece: random in the app, a fixed list in tests |
