# Store pictures and films

Everything that stands on the Steam page, made by scripts from the running game and from the model
scripts of the game. What it is for and by which rule: [docs/store-page.md](../docs/store-page.md).

```
tools\film.cmd heart ada craft people store board bay show ice demo     1. the takes, about 30 minutes
python store/make.py --plates     2. plates and hands, then all pictures and screenshots, 4 minutes
python store/make.py                 only draw again from the plates that are there, 1 minute
python store/trailer.py           3. trailer, short cut, demo and loops, 10 minutes
```

On a fresh clone the first step has to come first: the screenshots are stills of the takes. Set
`FILM_OUT` to the folder `film` in `STORE_WORK` for it.

| Variable | Meaning |
|---|---|
| `STORE_WORK` | folder for plates, takes and films, several GB, by default `out/store` |
| `FILM_OUT` | folder where `film.cmd` puts the takes; `trailer.py` looks into `STORE_WORK\film` |
| `BLENDER_BIN`, `GODOT_BIN`, `FFMPEG_BIN` | the programs: Blender 5.2, Godot 4.7.2, ffmpeg 7 |

Python needs numpy and Pillow. The films are not in git; the pictures are, in `pictures/` and
`screenshots/`.

| File | What it does |
|---|---|
| `logotype.py` | draws the word with strokes of its own, no typeface |
| `paint.py` | light, tint, glow, shadow |
| `scenes/` | the hands with the shell in Blender, with the surfaces of the game |
| `concepts.py` | the five ideas for the capsule |
| `capsule.py` | the chosen one in every shape |
| `make.py` | writes all pictures, the app icon and the word in the menu |
| `cuts.py`, `trailer.py` | what is shown when, and the cutting |

## Why this capsule

A capsule has one second, mostly at 231x87 between other games. It has to say: you make fireworks by
hand, and they are beautiful. Five ideas were drawn and laid beside the best sellers at 231x87,
184x69 and 120x45 (`pictures/concepts.png`; the capsules of other games are not in this repository).

| Idea | What it says in a second | Verdict |
|---|---|---|
| A heart in the shell, the same heart in the sky | what I lay is what opens | **chosen** |
| One circle, half shell, half burst | the same thought, but it has to be read; small it is a pie or a coin | second |
| A golden burst behind the word | fireworks, nothing about hands; looks like any celebration | no |
| The plate on the bench, near | craft without fireworks; pale beside the others | no |
| A golden burst over the harbour | beautiful, and a picture of a hundred other games | no |

The heart is the only shape that is still the same shape twice at 120x45. For the final picture both
hearts grew and moved to the word, the harbour with its lamps came in behind the word because the left
half was black, and the hands took hold from below with thumbs in front, so that they are hands and
not two orange spots.

Known weak points: at 120x45 the stars in the shell melt into a line and the hands are only colour;
the shell is a plain disc from this angle.

## What was checked in the films

One frame in every second and both sides of every cut were looked at. Loudness by measurement
(EBU R128): trailer -15.6 LUFS with a peak of -1.4 dBTP, short cut -16.3 LUFS. Flashes counted after
WCAG 2.3.1 in 48x27 places: at most 3 in a second in the trailer and the short cut (a cut counts as
one, too), 2 in the loops; the limit is three.

**Nobody has listened to them.** The mix was made by numbers. The heart in the hook is filmed with a
camera nearer than the one of the game; everything else is what a player sees.
