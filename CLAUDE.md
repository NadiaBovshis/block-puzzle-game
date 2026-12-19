# Falling Blocks

A native iOS falling-block game, built to show sound architecture and tests. `FallingBlocks` is a working name.

`docs/architecture-map.md` is the full reference and `docs/adr/` explains the decisions. If this file and the map disagree, the map wins.

## Commands

```sh
# Generate the Xcode project (needs `brew install xcodegen`)
xcodegen generate

# Build
xcodebuild -project FallingBlocks.xcodeproj -scheme FallingBlocks -destination 'generic/platform=iOS Simulator' build

# Test the game rules (no simulator), then the app
swift test --package-path Packages/GameEngine
xcodebuild test -project FallingBlocks.xcodeproj -scheme FallingBlocks -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.2'

# Lint
swiftlint lint --strict
```

`FallingBlocks.xcodeproj` is generated from `project.yml` and ignored by git. Never edit it by hand or commit it. Generate it after cloning or creating a worktree, after pulling, and after changing `project.yml` or adding, moving or deleting a file in `App` or `AppTests`.

## Where code goes

| Layer | Path | Contains | May depend on |
|---|---|---|---|
| Domain | `Packages/GameEngine` | game rules and state | nothing else in the project |
| Application | `App/Application` | use cases and the protocols they need | Domain |
| Presentation | `App/Presentation` | SwiftUI views and view models | Application, Domain |
| Infrastructure | `App/Infrastructure` | UserDefaults storage | Application, Domain |
| Composition root | `App/Composition` | the `@main` type, which creates and connects everything | all layers |

Presentation and Infrastructure do not know about each other. Inside the app the compiler does not enforce the layers, so check them in review.

## Conventions

- **Stack:** Swift 6 language mode in every target, SwiftUI only, iOS 18 and later, no third-party libraries in the app.
- **Use cases:** add one only when it coordinates something. Simple moves go from the view model straight to the engine.
- **Flow:** views send actions to an `@Observable` view model and draw the resulting state. Views contain no game rules.
- **Repeatable engine:** no clock and no hidden randomness. The app tells the engine when time passes, and the random source is passed in.
- **Concurrency:** engine types are `Sendable` value types, view models are marked `@MainActor`, and the game loop is a cancellable `Task` with an injected `Clock`. Do not use `Timer`, `DispatchQueue`, `@unchecked Sendable`, `nonisolated(unsafe)` or `@preconcurrency` without a comment giving the reason.
- **Wiring:** pass dependencies through initializers and create them in `App/Composition`. No singletons.
- **Errors:** an illegal move is a normal result that leaves the state unchanged, not a thrown error. A missing saved score reads as 0.
- **Persistence:** one integer, the high score, in UserDefaults behind a storage protocol in `App/Application`. There is no database and there are no migrations.
- **Tests:** Swift Testing. Engine tests go in the package; use case, view model and storage tests go in `AppTests`, with a fake for storage. No UI tests.
- **CI:** `.github/workflows/ci.yml` builds, tests and lints on every push and pull request.
