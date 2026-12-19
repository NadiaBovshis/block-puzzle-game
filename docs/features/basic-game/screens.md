---
status: draft
feature_size: "M"
tool: "code"
updated_at: "2026-12-19"
---

# Screens — basic-game

> The canonical **screen manifest**: every screen in every state. `tasks` cites its screen IDs and states, `implement` builds to them, and `review` checks the built screens against them. States come from the acceptance criteria (AC) in [spec](spec.md) §5 and the branches in [SAD](sad.md) §6. The screen list comes from [UX flows](ux-flows.md).

## Source

- **Tool:** code. `docs/design-system.md` does not exist yet, so there is no chosen design tool and no component inventory.
- **File:** inline wireframes below.
- **Components:** until an inventory exists, SwiftUI's own `Button` and `Text` count as the existing components, because SAD §4 chose plain SwiftUI and system controls. Everything else is listed under [New components](#new-components).
- **Contract errors:** none. The game has no network and no `contracts/` folder, so no state comes from an API error.

In the wireframes, `[ ]` is a button that works and `( )` is a button that looks disabled and does not react.

## Screens

### SCR-01 — Start

| State | Trigger / condition | Components (from the inventory) | Source-ref |
|---|---|---|---|
| default | The app was opened and no game exists (AC-01), also after it was closed during a game (AC-18) | `Text` (title), `Button` (Start) | wireframe SCR-01 default |
| loading | N/A: nothing is loaded, and the game starts at once on the tap | — | — |
| empty | N/A: the screen shows no data | — | — |
| error | N/A: starting a game cannot fail, and there is no saved game that could fail to load (AC-18) | — | — |
| success | N/A: tapping Start leads straight to SCR-02 playing | — | — |
| validation | N/A: there is nothing to fill in | — | — |

**Content**

- The title is "Falling Blocks", the working name. It changes when the public name is chosen.
- Nothing falls or moves on this screen.
- Start is an ordinary button, at least 44 by 44 points, with the spoken name "Start".

```text
SCR-01 default
+-------------------------------+
|                               |
|                               |
|                               |
|        Falling Blocks         |
|                               |
|           [ Start ]           |
|                               |
|                               |
|                               |
+-------------------------------+
```

### SCR-02 — Game

| State | Trigger / condition | Components (from the inventory) | Source-ref |
|---|---|---|---|
| default (playing) | A game is in progress: after Start (AC-01), Resume (AC-14) or Restart (AC-21) | `Button` (Pause; Restart, disabled), NEW: `BoardView`, NEW: `HoldButton` ×5 | wireframe SCR-02 playing |
| empty (new game) | A game has just started: no locked blocks, first piece at the top (AC-01, AC-21) | Same as playing | Layout of SCR-02 playing |
| button pressed | The Player is holding one or more of the five game buttons (AC-03 to AC-06, AC-08, AC-10) | Same as playing; each held `HoldButton` shows its pressed look | Layout of SCR-02 playing |
| validation (move refused) | A move or rotation does not fit (AC-07; SAD §6, critical flow 1) | Same as button pressed. The board does not change, and there is no message or special look | Layout of SCR-02 playing |
| paused | The Player tapped Pause (AC-14, AC-15), or an interruption paused the game (AC-16, AC-17). Both look the same | `Button` (Resume, Restart), `Text` ("Paused"), NEW: `BoardView`, NEW: `HoldButton` ×5, disabled | wireframe SCR-02 paused |
| over | The next piece had no room (AC-19, AC-20) | `Button` (Pause, disabled; Restart), `Text` ("Game over"), NEW: `BoardView` without the new piece, NEW: `HoldButton` ×5, disabled | wireframe SCR-02 over |
| loading | N/A: a game starts at once and nothing is loaded | — | — |
| error | N/A: a move that does not fit is a normal result (see validation), and there is no network or storage that could fail | — | — |
| success | N/A: the game has no winning end. Cleared rows appear at once as a board change, with no message or delay (AC-13) | — | — |

```text
SCR-02 playing
+-------------------------------+
| [Pause]             (Restart) |
|     +-------------------+     |
|     |        ##         |     |
|     |         ##        |     |
|     |                   |     |
|     |  board, 10 by 20  |     |
|     |                   |     |
|     |#                 #|     |
|     |####  ######  #####|     |
|     +-------------------+     |
| [left]  [right]      [rotate] |
|     [soft]       [hard]       |
+-------------------------------+
```

```text
SCR-02 paused
+-------------------------------+
| [Resume]   Paused   [Restart] |
|     +-------------------+     |
|     |        ##         |     |
|     |         ##        |     |
|     |                   |     |
|     |  board, 10 by 20  |     |
|     |                   |     |
|     |#                 #|     |
|     |####  ######  #####|     |
|     +-------------------+     |
| (left)  (right)      (rotate) |
|     (soft)       (hard)       |
+-------------------------------+
```

```text
SCR-02 over
+-------------------------------+
| (Pause)  Game over  [Restart] |
|     +-------------------+     |
|     |   ##  ####        |     |
|     |  #### ###         |     |
|     |  ########  ###    |     |
|     |    final board    |     |
|     | ####### ####      |     |
|     |####  ######  #####|     |
|     |## #########  #####|     |
|     +-------------------+     |
| (left)  (right)      (rotate) |
|     (soft)       (hard)       |
+-------------------------------+
```

**Layout**

- The three parts are a top bar, the board and the game buttons. They keep their places in every state, and nothing ever covers the board.
- The game buttons form two groups, like on a game controller, so each thumb has its own job:
  - **Left thumb, moving:** left and right are side by side, with soft drop below and between them. There is no "up" button, because the game has no such action.
  - **Right thumb, actions:** rotate is the largest button, at the top right. Hard drop is smaller, diagonally below it to the left, and away from soft drop, so that it is harder to press by mistake.
- The touch areas never overlap, and the space between the buttons reacts to nothing.
- VoiceOver reads the game buttons in this order: left, right, soft drop, hard drop, rotate.
- The cells are square and as large as the space allows. Everything stays inside the safe area.
- The spec's smallest screen, 375 by 667 points, fits like this (§6 asks for the whole board and every button, each at least 44 by 44):

| Part, from top to bottom | Height in points |
|---|---|
| Status bar | 20 |
| Top bar | 44 |
| Gap | 8 |
| Board, 20 rows of 24-point cells (240 wide) | 480 |
| Gap | 8 |
| Game buttons, two rows of 44 with a gap of 8 | 96 |
| Space below | 11 |
| **Total** | **667** |

On that screen the game buttons have these sizes and places. "Across" is measured from the left edge of the screen and "down" from the top of the button area. The side margins are 16.

| Button | Width by height | Across | Down |
|---|---|---|---|
| Left | 56 by 44 | 16 to 72 | 0 to 44 |
| Right | 56 by 44 | 128 to 184 | 0 to 44 |
| Soft drop | 56 by 44 | 72 to 128 | 52 to 96 |
| Hard drop | 56 by 44 | 223 to 279 | 52 to 96 |
| Rotate | 72 by 64 | 287 to 359 | 0 to 64 |

On larger screens the buttons keep this arrangement and may grow. The groups stay at the left and right margins.

**Top bar**

| State | Left | Middle | Right |
|---|---|---|---|
| playing | Pause | empty | Restart, disabled |
| paused | Resume | "Paused" | Restart |
| over | Pause, disabled | "Game over" | Restart |

Pause, Resume and Restart are ordinary buttons. Restart acts at once and asks for no confirmation (AC-21).

**Game buttons**

| Button | Picture | Spoken name |
|---|---|---|
| Left | arrow to the left | "Move left" |
| Right | arrow to the right | "Move right" |
| Soft drop | arrow down | "Soft drop" |
| Hard drop | arrow down to a line | "Hard drop" |
| Rotate | clockwise arrow | "Rotate" |

- The top bar buttons show their names as text, and VoiceOver reads the same words.
- A game button looks pressed from the touch until the Player lets go, as spec §5 defines it. When several are held, each one looks pressed.
- A button that is still held when the next piece appears keeps its pressed look, although it does nothing until it is pressed again (AC-11). The spec does not describe this look. It follows from the rule that the Player has not let go yet.
- A pause releases every button, so none looks pressed when the game is paused or after it resumes (AC-14, AC-16).

## New components

| Component | Why no existing primitive fits | Registered in design-system |
|---|---|---|
| `BoardView` | No SwiftUI control draws a grid of game cells. SAD §5 paints them all in one `Canvas` | pending: `docs/design-system.md` does not exist yet |
| `HoldButton` | SwiftUI's `Button` presses again when the finger slides back, which spec §5 forbids. This one also reports press and release, and has a pressed and a disabled look (SAD §5) | pending: `docs/design-system.md` does not exist yet |
