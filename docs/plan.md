# Plan

What is open up to 1.0. Something that is not finished is not in the build.
Milestone 1 (the first week) is what this repository is about right now.

## Open for 1.0

### The craft
- Casings of 8 and 12 inches, shells in shells (secondary breaks), three stage colour change.
  The tables hold the numbers; the week does not sell them.
- Star families that are drawn and judged but not sold in the first week: ghost, falling
  leaves, whistle, ember.
- Letters and spirals as moulds.
- Better mortars and workshop comfort with a use.

### The story
- Weeks 2 and later: about 74 more commissions, 8 more people, four seasons, three more story
  shows and eight optional ones, Ilse's remaining pages, keepsakes.
- Places to launch from: beach, boat, hill, lighthouse, castle ruin.

### The show
- Shows of up to 120 seconds with up to 7 mortars, free camera replay, photo mode, share codes.

### After the story
- Open Bay: free mode, all parts, weekly theme. The demo gets free mode with three families.

### Speed
Measured on an RTX 3070 Ti at 1920x1080, quality high, with `tools\bench.cmd`: 60 shells, up to
65,050 points of light at once, whole bay with its mirror. The card was idle apart from the bench
(under 20 percent use before the run).

| | Budget | Measured |
|---|---|---|
| GPU, average | 6 ms | 5.9 ms |
| GPU, 95th percentile | 6 ms | 7.2 to 7.5 ms |
| GPU, fullest moment held still | 6 ms | 7.2 ms |
| CPU, render setup | 1 ms together with script | 2.6 to 3.1 ms |
| CPU, script | | 0.5 ms |

- The average is within the budget, the fullest moment and the CPU are not. The stars cost about
  3 ms of the GPU time, the mirror about 1 ms, antialiasing about 0.5 ms.
- The render setup draws every shell as its own nodes in two views. Candidate: one shared
  buffer for all shells.
- Medium quality on Steam Deck class hardware is not measured.

### Flashes
`tools\flash_check.cmd` over the finale, limit 2.8 percent of the picture:

- Photosensitivity mode: 1.16 percent, up to 6 flashes a second in single places. Passes, but it
  is not free of flashes and the setting does not say so.
- Normal mode: 3.09 percent, over the limit. Open: a warning with the switch before the first
  start.

### Release (needs the owner)
- Steamworks partner account, app ids, depots, store page, capsule art.
- A person who plays it: bots prove that wishes can be won and how long the week takes, not
  that it is fun.
- A run on a real Steam Deck, a real controller test, and ears on real speakers.
- A native speaker reads the Slovak and the English texts.
