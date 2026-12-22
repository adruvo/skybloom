# Plan

What is open up to 1.0. Something that is not finished is not in the build.
All four seasons with their ending are in the build: 78 commissions, 12 shows, every casing up to
12 inch, shells in shells, seven mortars and shows of 120 seconds.

## Open for 1.0

### The show
- Free camera replay, photo mode, share codes.

### After the story
- Open Bay: free mode, all parts, weekly theme. The demo gets free mode with three families.

### Speed
Measured on an RTX 3070 Ti at 1920x1080, quality high, with `tools\bench.cmd`: 60 shells, 64,202
points of light at once, whole bay with its mirror.

| | Budget | Milestone 1 | Now |
|---|---|---|---|
| CPU, render setup | 1 ms together with script | 1.2 to 1.5 ms | 0.55 ms |
| CPU, script | | 0.3 ms | 0.40 ms |
| Draw calls | | 1323 | 228 |
| GPU, average | 6 ms | 6.2 to 6.4 ms | 5.0 to 5.2 ms |
| GPU, fullest moment held still | 6 ms | 7.6 ms | 5.6 to 5.9 ms |

- Over snow and ice (`finale-winter`) the average is 5.2 ms and the fullest moment 5.8 ms: least
  of four runs per moment.
- Two of three runs. Another program used the card and the processor in between; in the third run
  it did so all the time, and that one says 5.6 and 6.5 ms and 1.4 ms on the CPU. On a card that
  has to share, the fullest second of the biggest finale can be over the budget.
- What it took: the town is one material (`OneSurface`), the moon has one shadow map for the near
  60 m, and the fuller the sky is (`FireworkSky.crowding`), the less is drawn that nobody can
  tell apart: one layer of sparks, short tails for faint stars, no outer glow.
- Medium quality on Steam Deck class hardware is not measured.

### Flashes
`tools\flash_check.cmd`, limits: 2.8 percent of the picture with more than 3 flashes a second, and
in photosensitivity mode no place at all with more than 3.

| | Finale of the bench | End of the first show | Finale over snow | Show over snow |
|---|---|---|---|---|
| Photosensitivity mode | nowhere more than 2 | nowhere more than 3 | nowhere more than 3 | nowhere more than 3 |
| Normal light | 1.7 percent, up to 6 | 2.2 percent, up to 7 | 1.7 percent, up to 6 | 2.2 percent, up to 7 |

In a crowded sky strobes glimmer instead of blinking, breaks rise in a third of a second and heads
give way (`FireworkSky`): brighter shells of the bench had brought the show to 3.9 percent. Snow
throws every burst back; in photosensitivity mode it does so about half as much. The check is our
own measurement, not a certified test (for example Harding), which is open for 1.0.

### Release (needs the owner)
- Steamworks partner account, app ids, depots, store page, capsule art.
- A person who plays it: bots prove that wishes can be won and how long the week takes, not
  that it is fun.
- A run on a real Steam Deck, a real controller test, and ears on real speakers.
- A native speaker reads the Slovak and the English texts.
