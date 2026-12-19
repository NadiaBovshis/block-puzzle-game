---
status: Draft
owner: "Nadezhda Bovshis"
reviewers: ["Tech Lead", "Security Lead"]
updated_at: "2026-12-19"
feature_size: "M"
---

# Spec — basic-game

> **Glossary:** [CONTEXT](../../../CONTEXT.md)
> **Inputs:** [idea brief](../../idea-brief.md) §2, §3, §5 and §7, [roadmap](../../roadmap.md) step 2, [architecture map](../../architecture-map.md), and the owner's answers on 2026-12-19. A short web check of comparable games on 2026-12-19 used mainly [NES Tetris](https://harddrop.com/wiki/NES_Tetris) and [top-out rules](https://tetris.wiki/Top_out). It found no timings, pause behaviour or game-over rule for a touch game.

## 1. Context

The project is a portfolio piece: iOS hiring managers should open the repo and find sound architecture and tests, and see the game working in a demo video ([idea brief](../../idea-brief.md) §2 and §3). Today the app only shows a placeholder screen. There are no game rules to read or test, and nothing to film.

No outside deadline drives this. The basic game comes now because it is next on the [roadmap](../../roadmap.md), and score, next piece, ghost and hold all build on it.

This step delivers a small but complete game. One of seven pieces falls on a 10 by 20 board, the player moves, rotates and drops it with on-screen buttons, full rows clear, and the game can be paused, ends and restarts. Every rule is written precisely enough to test. The owner accepted this direction in the idea brief §7. A short check of comparable games on 2026-12-19 found timing figures only for games played with physical buttons, and no documented pause or game-over rules for touch games, so this spec sets those itself.

## 2. Goals

- A player can play a full game from the first piece to game over, then start another.
- Each game rule is stated clearly enough that two developers would build the same game, and each has a test. No player story covers this goal; the first measure in §7 does.
- The game behaves predictably when play is interrupted, so a player never loses a piece while away from it, as long as the app stays open.

## 3. Non-goals

- Score, levels and rising speed: roadmap step 3. Pieces fall at one constant speed here.
- Next-piece preview, ghost piece, hold and a saved high score: roadmap steps 4, 5 and 6.
- The game's own visual look: roadmap step 7. That step may also change the board size, because a US court treated board size as a protected part of Tetris's look.
- Wall kicks, T-spins and combos: excluded from the whole project in the idea brief §5. A rotation that does not fit is refused.
- Swipe and tap gestures: the owner chose on-screen buttons, which show clearly in the video and need no gesture tuning.
- Landscape: the screen stays in portrait when the phone is turned, because the tall board suits it and one layout is enough.

## 4. User stories

### US-01: Start a game

**As a** Player
**I want** to start a game when I am ready
**So that** pieces do not fall before I am looking

### US-02: Move and rotate the piece

**As a** Player
**I want** to move the current piece left and right and rotate it
**So that** it lands where I want

### US-03: Drop the piece faster

**As a** Player
**I want** to make the current piece fall faster or drop it to the bottom
**So that** I do not have to wait for it

### US-04: Clear full rows

**As a** Player
**I want** to have full rows disappear
**So that** I free space and can keep playing

### US-05: Pause and resume

**As a** Player
**I want** to pause the game and continue later
**So that** I can stop without losing my game

### US-06: Survive an interruption

**As a** Player
**I want** to have the game pause itself when something interrupts it
**So that** I never lose a piece while I am away and the app stays open

### US-07: End and restart

**As a** Player
**I want** to see that the game is over and start again
**So that** I know where I stand and can try once more

## 5. Acceptance criteria

The criteria rely on these shared rules.

**Speeds**

| What | Value |
|---|---|
| Normal fall | one row every 0.8 seconds |
| Soft drop | one row every 0.05 seconds (20 rows a second) |
| Held left or right | first move at once, next after 0.2 seconds, then one column every 0.1 seconds |

**Letting go.** This rule covers the move, rotate, soft drop and hard drop buttons. Start, pause, resume and restart are ordinary taps. The Player lets go of a button when the finger lifts or leaves the button's touch area. Sliding back, or onto another button, presses nothing until the finger lifts and touches again.

**Fall clock.** One clock counts the 0.8 seconds to the next fall step. It starts again from the full 0.8 seconds when a piece appears and each time the piece moves down a row. Moving sideways or rotating never restarts it, so a piece that slides onto a ledge or off an edge keeps the time that was left.

**Order of events.** Everything that is due is handled in time order, and nothing is skipped if the phone falls behind. At the same moment, the Player's moves and rotations, including repeats of a held button, come before the piece falls (normally or by soft drop) or locks.

**Locking is one step.** Locking a piece, clearing full rows, and then either the next piece appearing or the game ending happen together, with no delay in between.

**Pieces.** Rows are counted from the top and columns from the left, both starting at 1. Each piece turns clockwise, a quarter turn at a time, inside a fixed square that moves with it. The square may extend past the edges of the board, but the piece's blocks may not.

| Piece | Cells where it appears (row: columns) | Square it turns in |
|---|---|---|
| I | 1: 4, 5, 6, 7 | 4 by 4; columns 4 to 7; its second row is board row 1 |
| O | 1: 5, 6 and 2: 5, 6 | does not change when rotated |
| T | 1: 5 and 2: 4, 5, 6 | 3 by 3; columns 4 to 6; its top row is board row 1 |
| S | 1: 5, 6 and 2: 4, 5 | same as T |
| Z | 1: 4, 5 and 2: 5, 6 | same as T |
| J | 1: 4 and 2: 4, 5, 6 | same as T |
| L | 1: 6 and 2: 4, 5, 6 | same as T |

**Board invariant.** Every block is inside the board, and no two blocks share a cell.

### AC-01 (US-01) — happy path

**Given** the app has just been opened and no game is in progress
**When** the Player taps start
**Then** an empty board appears, the first piece appears at the top, and it moves down one row at each fall step

### AC-02 (US-01) — happy path: piece order

**Given** any new game, including a restarted one
**When** pieces appear
**Then** each one is picked at random with the same chance for all seven shapes, whatever came before, and the new game does not reuse the order of the previous one

### AC-03 (US-02) — happy path: move

**Given** the current piece has free cells beside it
**When** the Player presses left or right once
**Then** the piece moves one column that way

### AC-04 (US-02) — happy path: hold to move

**Given** a game is in progress
**When** the Player holds left or right
**Then** the piece tries to move at once and then again at the speeds above until the Player lets go; a blocked try leaves the piece where it is and does not stop the repeat, so the piece moves on the next try after the way is free

### AC-05 (US-02) — happy path: two buttons at once

**Given** the Player is holding one button
**When** the Player presses another
**Then** moving, rotating and dropping work together, and if left and right are both held, only the one pressed last moves the piece; when the Player lets go of that one, the other starts again as if just pressed, unless it has been held since before the current piece appeared (AC-11)

### AC-06 (US-02) — happy path: rotate

**Given** the turned piece would fit
**When** the Player presses rotate
**Then** the piece makes one quarter turn clockwise, and holding the button does not turn it again

### AC-07 (US-02) — error: the move does not fit

**Given** a move or rotation would put a block outside the board or on a locked block
**When** the Player tries it
**Then** the button shows the same pressed look as for a move that works, the piece stays exactly as it was, and it is not shifted to make room

### AC-08 (US-03) — happy path: soft drop

**Given** the current piece has not landed
**When** the Player presses and holds soft drop
**Then** the piece moves down one row at once and then keeps falling at the soft drop speed; when the Player lets go, or a pause releases the button, the next fall step comes 0.8 seconds after the last row it moved

### AC-09 (US-03) — domain invariant: soft drop never locks a piece

**Given** the Player is holding soft drop
**When** the piece lands
**Then** soft drop ends, the piece stays movable until the next fall step, 0.8 seconds after the last row it moved, and holding or pressing soft drop while it is landed does not lock it sooner; if the piece then slides off an edge, it falls at normal speed until the Player presses soft drop again while it is falling

### AC-10 (US-03) — happy path: hard drop

**Given** the current piece is falling or has landed
**When** the Player presses hard drop
**Then** the piece goes straight down as far as it can and locks at once, and one press drops only one piece

### AC-11 (US-03) — happy path: held buttons and the next piece

**Given** the Player is holding any button when a piece locks
**When** the next piece appears
**Then** the held button does not affect it until the Player lets go and presses again

### AC-12 (US-04) — domain invariant: locking

**Given** the current piece has landed
**When** the next fall step comes
**Then** the piece locks if it still cannot fall, or falls one row if the Player has moved it over free cells, and the board invariant still holds

### AC-13 (US-04) — happy path: line clear

**Given** a piece locks and one or more rows are now full
**When** the rows clear
**Then** all full rows disappear together, each row above moves down as a whole by the number of cleared rows below it, and blocks do not fall separately into gaps

### AC-14 (US-05) — happy path: pause and resume

**Given** a game is in progress
**When** the Player taps pause and later taps resume
**Then** the piece stops, every held button counts as released, the board stays visible, and after resume the game continues from the same position with the same time left until the next fall step

### AC-15 (US-05) — authorization: no moves while paused

There are no accounts or roles in this game, so this type covers what the Player is not allowed to do at a given moment.

**Given** the game is paused
**When** the Player tries to move, rotate or drop the piece
**Then** nothing on the board changes, and only resume and restart are available; the move, rotate and drop buttons look disabled and do not react

### AC-16 (US-06) — cross-context: interruption

**Given** a game is in progress
**When** the phone puts something else in front of the game or sends it to the background, for example a full-screen call, another app, a locked screen, Control Center, notifications or a system alert, but not a banner that leaves the game active
**Then** the game pauses itself at once, treats every held button as released, and counts no time while the Player is away

### AC-17 (US-06) — cross-context: coming back

**Given** an interruption paused the game and the app is still open
**When** the Player returns
**Then** the same board is shown, still paused, until the Player taps resume

### AC-18 (US-06) — cross-context: the app was closed

**Given** the app was closed while a game was in progress, by the Player or by the phone
**When** the Player opens it again
**Then** the start screen appears, because this version does not save games

### AC-19 (US-07) — domain invariant: game over

**Given** a piece has locked and any full rows have already cleared
**When** the next piece would appear on a cell that holds a locked block
**Then** the game ends, the final board stays visible without the new piece, and the Player is told the game is over

### AC-20 (US-07) — authorization: no moves after game over

**Given** the game is over
**When** the Player tries to move, rotate, drop or pause
**Then** nothing changes, and only restart is available; the move, rotate, drop and pause buttons look disabled and do not react

### AC-21 (US-07) — happy path: restart

**Given** the game is paused or over
**When** the Player taps restart
**Then** a new game starts at once with an empty board, without asking for confirmation; while a game is running, restart is not available

## 6. Non-functional requirements

| Aspect | Target | Measurement |
|---|---|---|
| Response to a button | board changes ≤ 100 ms after the press | 60 frames-per-second screen recording on an iPhone, 20 presses |
| Fall speed accuracy | on an empty board, an untouched piece other than I locks 15.2 s ± 0.3 s after it appears (19 fall steps) | screen recording on an iPhone |
| Repeatability | the same piece order, moves and timing give the same board in 100 of 100 runs | automated test |
| Rule test speed | all game rule tests finish in ≤ 10 s | CI log |
| Stability | 0 crashes in 10 full games in a row | manual play on an iPhone |
| Screen fit | the whole board and all buttons visible on a 375 by 667 point screen in portrait, the only orientation; each button ≥ 44 by 44 points | manual check in the simulator |
| Accessibility | 100% of buttons have a spoken name in VoiceOver | manual check with VoiceOver on |

## 6.1 Security / privacy

- **Data classification:** public. The game handles no data about the Player.
- **Personal data touched:** none.
- **AuthZ/AuthN impact:** none. There are no accounts, and the only limits are the game states in AC-15 and AC-20.
- **Abuse cases:** other people's data, data leaks, injected text and request flooding do not apply, because the game has no accounts, text input, network use or saved data. Pausing to plan a move is possible and accepted, because there is no score yet.
- **Security review:** N/A. Nothing is collected, stored or sent.

## 7. Metrics / KPIs

All are due when this step ships.

- **Criteria covered** — baseline: 0 of 21, target: 21 of 21 have an automated test, or a written manual check where the result is only visible on screen.
- **Game rule code run by tests** — baseline: no rules exist, target: ≥ 95% of lines.
- **Full games without a rule mistake** — baseline: 0, target: 10 in a row, played by the owner.

## 8. Open questions

- [ ] Do the speeds in §5 feel right on a real iPhone? Default now: the values in §5. — owner: Nadezhda Bovshis, due: before `/sdd:review basic-game`
- [ ] Does the 10 by 20 board stay once the game gets its own look? Default now: yes, with the size defined in one place so it is easy to change. — owner: Nadezhda Bovshis, due: before roadmap step 7 is specified
