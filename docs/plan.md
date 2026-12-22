# Plan

What is open up to 1.0. Something that is not finished is not in the build.
Milestones 1 (the first week) and 2, first half (seasons one and two), are in the build.

## Open for 1.0

### The craft
- The 12 inch casing and shells in shells (secondary breaks). The table holds the numbers of the
  casing; nobody sells it.
- Symmetry disc and more mortars than the fifth one as things to buy.
- Something to save for from the fifth week on: a good player has bought every comfort by then and
  ends season two with 1800 crowns ([curve](gdd.md#length-and-money)).

### The story
- Seasons three and four: about 40 more commissions, 3 more people, one more story show, five
  more optional ones, the rest of Ilse's pages. What happens in them is written in
  [story.md](story.md).
- Places to launch from: hill, lighthouse, castle ruin.

### The show
- Shows of up to 120 seconds with up to 7 mortars, free camera replay, photo mode, share codes.

### Look and sound
The [art bible](art-bible.md#gaps-found) says where to look for each of these.
- The music does not answer the show yet: one piece of 64 seconds loops, whatever is in the sky.
- Smoke lit by the next shell can hardly be seen in a show, and not at all in the water.
- Skin is one flat colour; close up it looks like plastic.
- Water away from reflections is nearly black instead of blue-green, and gold bursts turn the
  hills brown.
- Amber, peach, white and gold stars lie close together under the workshop lamp; amber ones look
  like bread rolls.
- The shelves of the store repeat the same few goods past the star jars; the workshop is bare in
  the first week.
- A finale in photosensitivity mode keeps the limit but looks like haze.
- Focus and the main button share one amber.
- Controller hints are words with the names of an Xbox pad, no pictures.
- The game starts in high quality on every machine and does not know a Steam Deck; glow costs the
  same at every quality.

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
| Normal light | 1.9 percent, up to 7 | 2.2 percent, up to 6 | 1.9 percent, up to 6 | 2.4 percent, up to 6 |

In a crowded sky strobes glimmer instead of blinking and breaks rise in a third of a second. Snow
throws every burst back; in photosensitivity mode it does so about half as much. The check is our
own measurement, not a certified test (for example Harding), which is open for 1.0.

### Release (needs the owner)
- Steamworks partner account, app ids, depots, store page, capsule art.
- A person who plays it: bots prove that wishes can be won and how long the week takes, not
  that it is fun.
- A run on a real Steam Deck, a real controller test, and ears on real speakers.
- A native speaker reads the Slovak and the English texts.
