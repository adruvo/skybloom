# Plan

What is open up to 1.0. Something that is not finished is not in the build.
Milestones 1 (the first week) and 2, first half (seasons one and two), are in the build.

## Open for 1.0

### The craft
- The 12 inch casing and shells in shells (secondary breaks). The table holds the numbers of the
  casing; nobody sells it.
- Symmetry disc and more mortars than the fifth one as things to buy.
- Something to save for from the fifth week on: a good player has bought every comfort by then and
  ends season two with 1700 crowns ([curve](gdd.md#length-and-money)).

### The story
- Seasons three and four: about 40 more commissions, 3 more people, one more story show, five
  more optional ones, the rest of Ilse's pages. What happens in them is written in
  [story.md](story.md).
- Places to launch from: hill, lighthouse, castle ruin.

### The show
- Shows of up to 120 seconds with up to 7 mortars, free camera replay, photo mode, share codes.

### After the story
- Open Bay: free mode, all parts, weekly theme. The demo gets free mode with three families.

### Speed
Measured on an RTX 3070 Ti at 1920x1080, quality high, with `tools\bench.cmd`: 60 shells, 64,202
points of light at once, whole bay with its mirror.

| | Budget | Milestone 1 | Now |
|---|---|---|---|
| CPU, render setup | 1 ms together with script | 1.2 to 1.5 ms | 0.5 to 0.6 ms |
| CPU, script | | 0.3 ms | 0.35 ms |
| Draw calls | | 1323 | 172 |
| GPU, average | 6 ms | 6.2 to 6.4 ms | open |
| GPU, fullest moment held still | 6 ms | 7.6 ms | open |

- The town is one material now (`OneSurface`), the moon has one shadow map for the near 60 m.
- The GPU got less to do (one layer of sparks in a crowded sky, no tails of faint stars in the
  mirror, fewer draws), but the numbers of milestone 1 come from an idle card and the new ones do
  not exist on one yet: another program used the card during every run. In runs taken turn by turn
  with milestone 1 the finale was faster, never proven under 6 ms.
- Medium quality on Steam Deck class hardware is not measured.

### Flashes
`tools\flash_check.cmd`, limits: 2.8 percent of the picture with more than 3 flashes a second, and
in photosensitivity mode no place at all with more than 3.

| | Finale of the bench | End of the first show |
|---|---|---|
| Photosensitivity mode | nowhere more than 2 | nowhere more than 3 |
| Normal light | 2.3 percent, up to 7 | 2.2 percent, up to 6 |

In a crowded sky strobes glimmer instead of blinking and breaks rise in a third of a second. The
check is our own measurement, not a certified test (for example Harding), which is open for 1.0.

### Release (needs the owner)
- Steamworks partner account, app ids, depots, store page, capsule art.
- A person who plays it: bots prove that wishes can be won and how long the week takes, not
  that it is fun.
- A run on a real Steam Deck, a real controller test, and ears on real speakers.
- A native speaker reads the Slovak and the English texts.
