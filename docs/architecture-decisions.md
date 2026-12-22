# Architecture decisions

Base rules (layers, sim rule, saves, platform) come from `architecture.md`. These are the
decisions specific to this game.

## 1. Fireworks are a pure function of time
A star's flight with linear drag has a closed form:
`p(t) = p0 + v0 * (1 - e^(-k t)) / k + (g / k) * (t - (1 - e^(-k t)) / k) + wind term`.
The vertex shader evaluates it for each star instance and each tail segment (`t - i * dt`).
Star data is uploaded once when a shell bursts; after that the CPU does nothing.
Consequences: any moment can be shown at once (scrubbing the show timeline, replay, photo mode),
no particle state, no popping, exact match between what is judged and what is seen.
The same formula lives once in `src/sim/ballistics.gd` for the analyser. A test compares both on
sample points (the shader source is generated from the same constants file).

One laid star is drawn as several points of light (`points` in `StarFamilies.TABLE`), because a
real star breaks up as it burns and because 60 dots do not look like a firework. `BloomBuffer`
adds them around the judged path and keeps them within half the way to the neighbours, so the
figure in the sky is still the one on the bench. A test holds that limit.

## 2. The analyser judges the bloom
`BloomAnalyser` takes a `ShellDesign`, samples the closed form at fixed moments and returns
`BloomTraits`. `WishJudge` compares traits with a `Wish`. No code path looks at which buttons
the player used.

## 3. Content is data
People, wishes, star families, casings, places and shows are typed Resources or const tables in
`src/data/`, validated by a test (every key translated, every wish solvable with the parts that
are unlocked at that moment; a solver bot proves it).

## 4. 3D assets are built by scripts
`art/blender/*.py` build the models in Blender in background mode and export GLB to
`assets/models/`. Scripts and GLB are both committed. No hand-edited binary without a source.
People are built from `art/blender/figures/`: clothes are surfaces with folds, collars and
pockets laid on them. A head is one clean surface with loops around the eyes and the mouth
(`form.py`, `face.py`); brows, lids, smile, sadness and the shapes of speech are shape keys, the
eyes are balls that turn to what they look at, and hair is laid in locks (`hair.py`). Heads of
melted clay were tried first and thrown away: close up they were lumpy, and nothing on them could
move. The game finds the parts it moves by the name of the person and the part.

## 5. Desktop only
Mobile code of the shared template (Android, iOS, Play Billing, safe areas, haptics) is removed,
not disabled.
