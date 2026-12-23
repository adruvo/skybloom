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
- The largest show there is, the 120 s midsummer (`tools\bench.cmd midsummer`, up to 59,784 lights at
  once), measured on 2026-12-23. Other programs kept the card **91 to 97 percent busy** the whole
  time; 25 minutes of waiting for a quiet moment brought none. Average of the fastest tenth of the
  frames of 21 moments, two runs:

  | Quality, size | GPU before | GPU now | 95 % | Video memory |
  |---|---|---|---|---|
  | High, 1920x1080 | 6.5 and 8.7 ms | 4.6 and 6.9 ms | 5.7 and 8.4 ms | 881 MB |
  | Medium, 1280x800 | 5.8 ms | 2.4 and 3.5 ms | 2.9 and 4.1 ms | 657 MB |
  | Low, 1280x800 | 1.3 ms | 1.0 ms, both | 1.2 ms | 565 MB |

  One of two runs of High is within the budget of 6 ms, the other is not. Old and new in turns at the
  same four moments say 18 percent less for High; that comparison is the one to trust. The finale of
  the table above needed 5.1 ms in the same hour.
- What it took: a volley shares the numbers of its shell and they are worked out on another thread
  (before, one big shell held the game for up to 53 ms), a burned out shell leaves the card, faint
  points stay small, the thinnest smoke is not drawn. Four pictures of the finale before and after
  were laid side by side: no difference seen by the one who made the change, mean light within 1
  percent. Nobody else has looked.
- The processor in that show, 2026-12-23. Everybody in the crowd is one mesh that the card moves, and
  the bench now counts the scripts of the whole frame. Old and new in turns, two runs each, while other
  programs used the card and the processor; averages, "card to itself" is the fastest tenth:

  | Quality, size | Draw calls | Script and render setup | 95 % | GPU, card to itself | Video memory |
  |---|---|---|---|---|---|
  | High, 1920x1080, before | 1,089 | 5.9 and 6.4 ms | 8.3 and 8.5 ms | 4.9 and 5.2 ms | 881 MB |
  | High, 1920x1080, now | 232 | 1.8 and 1.9 ms | 3.2 ms, both | 5.6 and 7.1 ms | 790 MB |
  | Medium, 1280x800, before | 1,065 | 5.6 and 4.3 ms | 8.3 and 5.9 ms | 2.4 and 2.5 ms | 657 MB |
  | Medium, 1280x800, now | 225 | 1.5 and 2.2 ms | 2.6 and 4.4 ms | 2.8 and 3.0 ms | 566 MB |
  | Low, 1280x800, before | 570 | 3.3 and 2.7 ms | 5.2 and 3.9 ms | 1.0 ms, both | 565 MB |
  | Low, 1280x800, now | 170 to 198 | 0.9 and 1.5 ms | 2.0 and 2.5 ms | 1.0 and 2.1 ms | 475 MB |

- **Open: the last millisecond.** The budget of 1 ms together is met on Low in one of two runs, not on
  High or Medium. What is left is the sky itself, 0.4 to 0.5 ms of script, and 0.8 to 1.0 ms of setup.
- **Open: the card on High.** The new picture costs it 0.1 to 0.6 ms more in the quieter runs (4.5 against
  4.2 to 4.4 ms, 5.6 against 4.9 ms); the 7.1 ms come from a run in which another program took the card.
  Under 6 ms is therefore likely on a card of its own and not proven.
- Start, from the project on the busy machine (`tools\start_bench.cmd`): "Continue" takes 1.3 to 1.4 s
  to a workshop that answers, before 4.8 to 5.1 s. Pressed in the moment the bay appears it takes 1.9 to
  2.4 s, before 6.3 s. The living bay follows 3.6 to 3.9 s after the words of the menu, about 2 s later
  than before, because the card meets every surface there. The exported game was not timed.
- Nothing was ever measured on a Steam Deck. Medium and Low at 1280x800 are its size, not its chip.

### Flashes
`tools\flash_check.cmd` at 1920x1080. Most flashes in one second in any of 48 x 27 places. More than
three over a quarter of the central field of view can cause seizures (WCAG 2.3.1).

| | Finale of the bench | End of the first show | End of the last show, 280 shells | Finale over snow | Show over snow |
|---|---|---|---|---|---|
| Photosensitivity mode | 1 | 1 | 1 | 1 | 1 |
| Normal light | 2 | 2 | 2 | 2 | 2 |

The three willows with which the harbour answers a finale (`calm:answer:show`) flash nowhere, 0 in both.

The numbers in earlier versions of this page (up to 7) came from a check that looked at single pixels
instead of the light of a whole place. The check is our own measurement, not a certified test (for
example Harding), which is open for 1.0.

### Release (needs the owner)
- Everything in [release.md](release.md), step by step; the page is written in [store-page.md](store-page.md).
- Somebody listens to the trailer. Its loudness is measured, its sound was never heard. The same goes
  for the horns of the boats after a well fired finale (`boat_horn`, `boat_horns`).
- A person who plays it: bots prove that wishes can be won and how long the week takes, not
  that it is fun.
- The exported Linux build was never started, only made.
- A run on a real Steam Deck, a real controller test, and ears on real speakers.
- A native speaker reads the Slovak and the English texts.
