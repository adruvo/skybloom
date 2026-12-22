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
Measured on an RTX 3070 Ti at 1920x1080, quality high, with `tools\bench.cmd`: 60 shells, 64,202
points of light at once, whole bay with its mirror. The card was idle before the runs.

| | Budget | Measured | Before the shared buffers |
|---|---|---|---|
| GPU, average | 6 ms | 6.2 to 6.4 ms | 5.9 ms |
| GPU, fullest moment held still | 6 ms | 7.6 ms | 7.2 ms |
| CPU, render setup | 1 ms together with script | 1.2 to 1.5 ms | 2.6 to 3.1 ms |
| CPU, script | | 0.3 ms | 0.5 ms |

- All shells share three buffers and the 1500 trees are a few MultiMeshes. The CPU cost is half of
  what it was and still about 1.5 to 1.8 ms instead of 1 ms.
- What is left is the bay, not the fireworks: without a single shell the render setup already takes
  about 1.1 ms. Candidates: houses with 8 or 9 materials each on one shared material, the mirror
  every second frame.
- The GPU budget is missed by a little: every star in the buffer now passes the vertex shader, also
  before its launch and after its end. Candidate: shorter tails in the mirror.
- Medium quality on Steam Deck class hardware is not measured.

### Flashes
`tools\flash_check.cmd`, limits: 2.8 percent of the picture with more than 3 flashes a second, and
in photosensitivity mode no place at all with more than 3.

| | Finale of the bench | End of the first show |
|---|---|---|
| Photosensitivity mode | nowhere more than 2 | nowhere more than 3 |
| Normal light | 3.3 percent, up to 7 | 2.5 percent, up to 6 |

Normal light is over the limit in the finale of sixty big shells. No show of the first week can be
that dense, but later ones can. The first start asks about light before anything flashes. The
check is our own measurement, not a certified test (for example Harding), which is open for 1.0.

### Sharper finds
- The programme board lists nine shells and shows five and a half at once.
- One warning at exit: four resources still in use.

### Release (needs the owner)
- Steamworks partner account, app ids, depots, store page, capsule art.
- A person who plays it: bots prove that wishes can be won and how long the week takes, not
  that it is fun.
- A run on a real Steam Deck, a real controller test, and ears on real speakers.
- A native speaker reads the Slovak and the English texts.
