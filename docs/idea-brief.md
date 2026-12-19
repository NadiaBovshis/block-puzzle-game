---
status: Draft
owner: "Nadezhda Bovshis"
updated_at: "2026-12-19"
depth: "medium"
---

# Idea brief — tetris

## 1. Raw idea

> a classic tetris game to try out the sdd workflow and use it for my portfolio

## 2. Problem

The owner wants a portfolio piece that gives iOS hiring managers evidence of engineering skill, and wants to try the SDD workflow on a real project (owner-reported).

Desired outcome: a reviewer who opens the repo sees, first of all, sound architecture and tests (owner decision). Visual polish, framework breadth and process documentation come second.

## 3. Users

- Primary: hiring managers for iOS roles, evaluating the owner through the portfolio (owner-reported).
- Secondary: the owner, using the project to try out the SDD workflow (owner-reported).

## 4. Why now

No trigger established.

## 5. Out of scope

Excluded (owner decisions):

- App Store and TestFlight release: delivery is a GitHub repo plus a demo video, which keeps release work small and puts the code first.
- Wall kicks, T-spins and combos: more rules than the first version needs.
- Online features and widgets: breadth of Apple frameworks is not the priority.

Constraint: native iOS app (owner-required).

## 6. Risks

Weakest assumption first:

1. Hiring managers may not read the code and tests, which is where the effort goes. Mitigation to specify: a README that points them to the architecture and tests quickly.
2. Reviewers cannot easily play the game without building it in Xcode, so the demo video has to show it. Accepted by the owner as the main tradeoff.
3. The name and look may raise trademark or copyright concerns even in a public repo. Reversible: the name can change before publication.

Evidence ledger (claim | class | origin | limit):

- Audience is hiring managers for iOS roles, senior/lead iOS developers | owner-reported | interview, 2026-12-19 | no hiring manager was consulted
- Reviewers will read code and tests | assumption | interviewer | untested; the owner accepted the direction knowing this
- "Tetris" is an actively protected brand | assumption | interviewer's general knowledge | not researched
- The repo has no application code | source-verified | repo root listing, 2026-12-19 | none

No external research or independent critique was run.

## 7. Recommendation

Build a native iOS falling-block game whose first priority is sound architecture and thorough tests, delivered as a GitHub repo with a demo video.

First version: seven pieces, move, rotate, drop, line clears, score, levels that speed up, game over, next-piece preview, ghost piece, hold, pause and a saved high score.

Intended result: a reviewer opening the repo can quickly find the architecture and tests, and can see the game working in the video.

Major tradeoff: less release work, at the cost of reviewers not being able to play it easily.

Alternatives not chosen (owner decisions): TestFlight or App Store delivery; core-only or full modern rules; leading with visual polish, framework breadth or process documentation.

The owner accepted this direction on 2026-12-19.

Outcome: ready-for-specify

Next action: establish the project foundation with `/sdd:survey`, since the repo is empty, then specify the game.

## 8. Open questions

- Public name of the game and repo | using "Tetris" may raise trademark issues | nonblocking | check trademark guidance and choose a name before publishing the repo | owner
- What hiring managers look at first in a portfolio repo | could shift effort between code, README and video | nonblocking | ask an iOS hiring manager or recruiter | owner
