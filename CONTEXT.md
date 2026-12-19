---
status: Living
updated_at: "2026-12-19"
---

# Domain Context — tetris

## Glossary

- Board — the grid of cells the game is played on, 10 columns wide and 20 rows high.
- Current piece — the one falling piece the player controls. NOT any piece already locked on the board.
- Fall step — the moment the fall clock runs out: the current piece moves down one row, or locks if it cannot. NOT a row moved by soft drop or any other move the player makes.
- Game over — the end of a game, reached when a new piece has no room to appear. NOT a pause, which can be resumed.
- Hard drop — a move that sends the current piece straight down as far as it can go and locks it at once. NOT soft drop, which only makes the piece fall faster.
- Landed — touching the floor or a locked block directly below. NOT locked: a landed piece can still move.
- Line clear — a full row disappears and the rows above it move down.
- Lock — the current piece becomes fixed on the board and can no longer move. NOT landing, which is only touching the floor or a block below.
- Piece — one of seven shapes, each made of four joined blocks. NOT a block, which is one square of a piece.
- Player — the person playing the game on an iPhone.
- Soft drop — the current piece falls faster while the player holds the button. NOT hard drop: soft drop does not lock the piece by itself.
