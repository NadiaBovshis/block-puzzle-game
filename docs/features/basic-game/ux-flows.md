---
status: draft
feature_size: "M"
updated_at: "2026-12-19"
---

# UX flows — basic-game

> User flows for every player story in [spec](spec.md) §4. Terms follow the [glossary](../../../CONTEXT.md), and the exact timings and piece rules stay in spec §5. `design`, `sequences`, `screens` and `plan-tests` read this file. It covers how the Player moves through the game, not how the screens look.

## Platform decisions

- **Posture:** mobile-first, iPhone only, portrait only. `docs/design-system.md` does not exist yet, so this comes from spec §3 and §6 and the iPhone-only setting in `project.yml`.
- **Input:** on-screen buttons only, no gestures (spec §3).
- **Two screens:** Start and Game. Playing, paused and over are three states of the Game screen, because the board has to stay visible in all of them (AC-14, AC-19).
- **No confirmation step:** restart acts at once (AC-21).
- **No way back to Start from a game:** a paused game offers only resume and restart, and a finished one only restart (AC-15, AC-20). Start appears again only when the app is opened after being closed.

## Screen inventory

| ID | Screen | Purpose | Entry | Exit |
|---|---|---|---|---|
| SCR-01 | Start | Wait until the Player is ready, so no piece falls early | Opening the app when it was not already running | SCR-02 playing, by tapping start |
| SCR-02 | Game | Play on the board; has the states playing, paused and over | SCR-01, by tapping start | SCR-01, only by closing the app and opening it again |

## Flows

Boxes that start with a screen ID are what the Player sees. The other boxes are steps the game takes by itself.

### Flow: US-01 — Start a game

```mermaid
flowchart TD
    A(["Player opens the app"]) --> B["SCR-01 Start"]
    B -->|does not tap start| B
    B -->|taps start| C["SCR-02 Game: playing, empty board, first piece at the top"]
    C -->|each fall step| D["SCR-02 Game: playing, piece one row lower"]
```

The app opens on the Start screen and stays there, with nothing falling, until the Player taps start. The Game screen then shows an empty board with the first piece at the top, and the piece moves down one row at each fall step.

### Flow: US-02 — Move and rotate the piece

```mermaid
flowchart TD
    A["SCR-02 Game: playing"] -->|presses left or right| B{"Free cells on that side?"}
    B -->|yes| C["SCR-02 Game: piece moves one column"]
    B -->|no| D["SCR-02 Game: piece stays, button looks pressed as usual"]
    C --> E{"Button still held at the next repeat?"}
    D --> E
    E -->|yes| B
    E -->|no| A
    A -->|presses rotate| F{"Turned piece fits?"}
    F -->|yes| G["SCR-02 Game: one quarter turn clockwise"]
    F -->|no| H["SCR-02 Game: piece stays, button looks pressed as usual"]
    G -->|holding does not turn it again| A
    H -->|holding does not try again| A
    A -->|presses a second button while holding one| I{"Are the two buttons left and right?"}
    I -->|no| J["SCR-02 Game: both buttons work together"]
    I -->|yes| K["SCR-02 Game: only the one pressed last moves the piece"]
    J --> A
    K -->|lets go of the last one| L{"Other one held since before this piece appeared?"}
    L -->|no, it starts again as if just pressed| B
    L -->|yes, it does nothing until pressed again| A
```

**Move.** Pressing left or right moves the piece one column if the cells are free. While the button is held, the game keeps trying at the repeat speed until the Player lets go. A blocked try leaves the piece where it is and does not stop the repeat, so the piece moves as soon as the way is free.

**Rotate.** Pressing rotate makes one quarter turn clockwise if the turned piece fits. If not, the piece stays and is not shifted to make room. Holding rotate does nothing more. A refused move or rotation shows the same pressed look as one that works.

**Two buttons.** Different actions work together. If left and right are both held, only the last one pressed moves the piece. Letting go of it starts the other one again, unless that one has been held since before the current piece appeared.

### Flow: US-03 — Drop the piece faster

```mermaid
flowchart TD
    A["SCR-02 Game: playing, piece falling"] -->|presses and holds soft drop| B["SCR-02 Game: piece moves down one row at once, then at soft drop speed"]
    B --> C{"What happens first?"}
    C -->|Player lets go| A
    C -->|game is paused| D["SCR-02 Game: paused, soft drop released"]
    C -->|piece lands| E["SCR-02 Game: piece landed and still movable, soft drop ended"]
    C -->|presses hard drop| F["SCR-02 Game: piece goes straight down as far as it can"]
    A -->|lands at normal speed| E
    E -->|holds or presses soft drop: no effect| E
    E -->|moves it off an edge: falls at normal speed| A
    E -->|next fall step| G["Piece locks, full rows clear"]
    A -->|presses hard drop| F
    E -->|presses hard drop| F
    F -->|at once| G
    G --> H{"Room for the next piece?"}
    H -->|no| I["SCR-02 Game: over"]
    H -->|yes| J["SCR-02 Game: next piece appears, held buttons do not affect it"]
    J -->|lets go and presses again| A
    J -->|presses nothing: falls at normal speed| A
```

**Soft drop.** Holding soft drop moves the piece down one row at once and then keeps it falling fast. It stops when the Player lets go, the game is paused or the piece lands. It never locks the piece: a landed piece can still be moved until the next fall step. If it slides off an edge, it falls at normal speed until soft drop is pressed again.

**Hard drop.** It works on a falling or landed piece, also during soft drop. The piece goes straight down and locks at once, and one press drops only one piece.

**Next piece.** A button held while the old piece locked does not affect the new one until the Player lets go and presses again. If there is no room for the new piece, the game is over (US-07).

### Flow: US-04 — Clear full rows

```mermaid
flowchart TD
    A["SCR-02 Game: playing, piece landed"] -->|next fall step| B{"Can the piece fall now?"}
    B -->|yes, it was moved over free cells| C["SCR-02 Game: piece falls one row"]
    C --> D["SCR-02 Game: playing"]
    B -->|no| E["Piece locks"]
    D -->|presses hard drop| E
    A -->|presses hard drop| E
    E --> F{"Any full rows?"}
    F -->|yes| G["SCR-02 Game: all full rows disappear together, rows above move down whole"]
    F -->|no| H{"Room for the next piece?"}
    G --> H
    H -->|yes| I["SCR-02 Game: playing, next piece at the top"]
    H -->|no| J["SCR-02 Game: over"]
```

At the next fall step a landed piece locks, unless the Player has moved it over free cells, in which case it falls one row and play goes on. Hard drop locks it straight away. After a lock, all full rows disappear together and each row above moves down as a whole by the number of cleared rows below it. Blocks never fall separately into gaps. Then the next piece appears or, if there is no room for it, the game is over. The Player sees all of this as one change, with no delay between the steps.

### Flow: US-05 — Pause and resume

```mermaid
flowchart TD
    A["SCR-02 Game: playing"] -->|taps pause| B["SCR-02 Game: paused, board visible, held buttons released"]
    B -->|tries to move, rotate or drop: buttons disabled| B
    B -->|taps resume| C["SCR-02 Game: playing, same position, same time left to the next fall step"]
    B -->|taps restart| D["SCR-02 Game: playing, new game on an empty board"]
```

Tapping pause stops the piece, releases every held button and keeps the board visible. While paused, the move, rotate and drop buttons look disabled and do nothing. Resume continues from the same position with the same time left until the next fall step. Restart starts a new game at once, without asking.

### Flow: US-06 — Survive an interruption

```mermaid
flowchart TD
    A["SCR-02 Game: playing"] -->|something else appears on the phone| B{"Does the game stay active?"}
    B -->|yes, it is only a banner| A
    B -->|no, the game is covered or in the background| C["SCR-02 Game: paused at once, held buttons released, no time counted"]
    C --> D{"App still open when the Player returns?"}
    D -->|yes| E["SCR-02 Game: paused, same board"]
    D -->|no, it was closed| F["SCR-01 Start, the old game is gone"]
    E -->|taps resume| A
    E -->|taps restart| G["SCR-02 Game: playing, new game on an empty board"]
    H["SCR-02 Game: already paused or over"] -->|interrupted| I{"App still open when the Player returns?"}
    I -->|yes, nothing has changed| H
    I -->|no, it was closed| F
```

**While playing.** A banner that leaves the game active changes nothing. Anything that covers the game or sends it to the background pauses it at once: a full-screen call, another app, a locked screen, Control Center, notifications or a system alert. Held buttons are released and no time counts. If the app is still open when the Player returns, the same board is shown, still paused, until they tap resume or restart.

**If the app was closed,** by the Player or by the phone, it opens on the Start screen and the old game is gone.

**Already paused or over.** The spec does not describe this case. These flows assume that an interruption changes nothing, and that closing the app also leads to the Start screen.

### Flow: US-07 — End and restart

```mermaid
flowchart TD
    A["SCR-02 Game: playing"] -->|piece locks and full rows clear| B{"Room for the next piece?"}
    B -->|yes| A
    B -->|no| C["SCR-02 Game: over, final board without the new piece, Player is told"]
    C -->|tries to move, rotate, drop or pause: buttons disabled| C
    C -->|taps restart| D["SCR-02 Game: playing, new game on an empty board"]
    E["SCR-02 Game: paused"] -->|taps restart| D
```

The game ends when the next piece would appear on a locked block, after any full rows have cleared. The final board stays visible without the new piece, and the Player is told the game is over. The move, rotate, drop and pause buttons look disabled and do nothing, so only restart is left. Restart starts a new game at once on an empty board, from a finished or a paused game. It is not available while a game is running.

## AC coverage

| AC | Shown by | Notes |
|---|---|---|
| AC-01 | Flow US-01 → taps start, then each fall step | |
| AC-02 | N/A: the random order is a game rule and adds no step or branch for the Player | Applies to each new game in US-01, US-05, US-06 and US-07; needs a game rule test |
| AC-03 | Flow US-02 → free cells: yes | |
| AC-04 | Flow US-02 → button still held at the next repeat: yes | Includes repeats after a blocked try |
| AC-05 | Flow US-02 → presses a second button while holding one | |
| AC-06 | Flow US-02 → turned piece fits: yes | |
| AC-07 | Flow US-02 → free cells: no, and turned piece fits: no | |
| AC-08 | Flow US-03 → presses and holds soft drop, then lets go or the game is paused | |
| AC-09 | Flow US-03 → piece landed and still movable | Includes sliding off an edge |
| AC-10 | Flow US-03 → presses hard drop | From a falling or landed piece, also during soft drop |
| AC-11 | Flow US-03 → next piece appears, held buttons do not affect it | Also the last branch of US-02 |
| AC-12 | Flow US-04 → can the piece fall now | |
| AC-13 | Flow US-04 → any full rows: yes | |
| AC-14 | Flow US-05 → taps pause, then taps resume | |
| AC-15 | Flow US-05 → tries to move, rotate or drop while paused | |
| AC-16 | Flow US-06 → does the game stay active | Both the banner and the covered branch |
| AC-17 | Flow US-06 → app still open: yes | |
| AC-18 | Flow US-06 → app still open: no | |
| AC-19 | Flow US-07 → room for the next piece: no | Also reached from US-03 and US-04 |
| AC-20 | Flow US-07 → tries to move, rotate, drop or pause after game over | |
| AC-21 | Flow US-07 → taps restart from over or paused | Also in US-05 and US-06 |
