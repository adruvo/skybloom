# Plan

What is open up to 1.0. Something that is not finished is not in the build.
All four seasons with their ending are in the build: 78 commissions, 12 shows, every casing up to
12 inch, shells in shells, seven mortars and shows of 120 seconds. So are the open bay with its
weekly themes, replay, photographs and share codes, and the demo with its small bay.
The version is 0.9.0: complete, and not yet played by a person. 1.0.0 is what the store gets.

## Open for 1.0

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
- The largest show there is, the 120 s midsummer (`tools\bench.cmd midsummer`, up to 50,211 lights at
  once, 164 draw calls), measured while other programs kept the card and the processor busy:

  | Quality, size | GPU, average | Script |
  |---|---|---|
  | High, 1920x1080 | 6.5 ms (95 %: 7.3) | 1.1 ms |
  | Medium, 1280x800 | 5.8 ms (95 %: 7.8) | 2.2 ms |
  | Low, 1280x800 | 1.3 ms (95 %: 1.5) | 1.7 ms |

  High is the better of two runs, the other one says 8.7 ms; in that hour the finale of the table
  above needed 10.1 ms instead of 5.0 to 5.2. As they stand both numbers of High are a little over
  the budget; a measurement on a quiet machine is missing.
- Nothing was ever measured on a Steam Deck. Medium and Low at 1280x800 are its size, not its chip.

### Flashes
`tools\flash_check.cmd` at 1920x1080. Most flashes in one second in any of 48 x 27 places. More than
three over a quarter of the central field of view can cause seizures (WCAG 2.3.1).

| | Finale of the bench | End of the first show | End of the last show, 280 shells | Finale over snow | Show over snow |
|---|---|---|---|---|---|
| Photosensitivity mode | 1 | 1 | 1 | 1 | 1 |
| Normal light | 2 | 2 | 2 | 2 | 2 |

The numbers in earlier versions of this page (up to 7) came from a check that looked at single pixels
instead of the light of a whole place. The check is our own measurement, not a certified test (for
example Harding), which is open for 1.0.

### Release (needs the owner)
- Steamworks partner account, app ids, depots, store page, capsule art.
- A person who plays it: bots prove that wishes can be won and how long the week takes, not
  that it is fun.
- A run on a real Steam Deck, a real controller test, and ears on real speakers.
- A native speaker reads the Slovak and the English texts.
