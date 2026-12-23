# Architecture

Godot 4.7.2 (standard build), GDScript only, statically typed everywhere. The reasons behind
the main choices are in [architecture-decisions.md](architecture-decisions.md).

## Layers

```
src/sim/        Pure rules. RefCounted only. No Node, no singletons, no engine time.
src/data/       Tables (star families, casings, wishes, calendar, shows, keepsakes), save store, settings data, ids.
src/core/       Engine helpers without game rules: motion presets, pointer, input glyphs, dev tools.
src/platform/   PlatformBackend, NullBackend (local), SteamBackend (GodotSteam adapter), Clipboard.
src/store/      Entitlements: full game, demo, DLC.
src/autoload/   Thin singletons that connect the layers to the engine.
src/fireworks/  Draws blooms: star, smoke and halo shaders, light on the surroundings, sound delay.
src/world/      Lantern Bay: town, water, workshop, store, people, the one camera.
src/bench/      The craft bench: one class per step, the hand, what lies about to
                be taken (`BenchShelf`: star case, tools, phone, notebook), the slate that draws the
                bloom (`PictureSlate`), one hint at a time (`BenchHint`, chosen by `BenchCoach`).
src/story/      Page, visit, reaction, looking around in the store, notebook, end of the week.
src/show/       Planning, running and judging the show night on screen.
src/bay/        The open bay: box of shells, kept shows, theme of the week.
src/replay/     A show again from anywhere: time line, free camera, photographs.
src/ui/         Theme, menu, settings, dialogs, widgets.
src/game/       Game: shows one Stage per phase of the campaign and saves.
```

Direction of dependencies: `sim` uses only `sim` and the tables in `data`. `fireworks` and
`world` read `sim` and never change it. `bench`, `story`, `show` and `bay` are stages: they turn input
into calls of `Campaign` and draw the answer. Nothing outside `src/platform/steam_backend.gd`
calls Steam (`tools/steam_check.gd` checks that adapter).

## From the hand to the sky

```
BenchState  --design-->  ShellDesign  --BloomBuilder-->  Bloom  --BloomBuffer-->  star.gdshader
 (steps, undo,            (what is in                  (every star:      \
  stock limit)             the shell)                   velocity, birth,  `-BloomAnalyser--> BloomTraits
                                                        burn, light)                              |
                                                                              Wish --WishJudge----+--> Verdict
```

- `BloomBuffer` turns each laid star into several points of light around its judged path.
- `Ballistics` holds the flight formula once, as text and as functions. `ShaderSource` writes
  the text into `ballistics.gdshaderinc`. A test evaluates the text, compares it with the
  functions, and fails when the saved include is out of date.
- `BenchState` holds the shell and its step, `UndoHistory` the way back. A shell can go to any step
  it has already seen; steps without a decision (one size of casing) are left out.
- `BenchTwist` is what a commission changes at the bench, `BenchHelper` what a customer does with
  their own hands, `BenchSetup` lays both and the bought machines out for a shell. `Laying` is one
  touch of a tool. `TwistNote` picks the one sentence about it for the hint.
- `BloomBuilder` is deterministic: the scatter is seeded by the design's fingerprint, and
  stars lie on a grid of 0.0001 so a shell read from a save file blooms like the original.
- Coordinates in the bowl: x to the right, z toward the player, y up out of the bowl. The
  packed half is y <= 0. `BloomBuilder.to_sky` turns it so the player sees it from below.
- `BloomAnalyser` samples the bloom (positions, light, sounds). It never sees which tool or
  button made it. `SolverBot` in `tools/` proves each wish solvable on its evening.

## From the bloom to the answer

- `BloomAnalyser` gives `BloomShape` two views of the stars: where they are, for bodies, and the lines
  they draw, for figures. Both are measured in shares of the shell, so a casing or a charge cannot
  turn one shape into another. `BloomSpiral` and `BloomPetals` read what needs its own eye.
- `TraitReading` is one number, its limits and whether it is met. `WishTrait` takes the grade from it,
  `ReadingWords` the words. Card, slip and verdict therefore cannot disagree.
- `BloomForecast` is the picture on the slate. `names_shape()` is false until three charges agree.

## The sky

`FireworkSky.set_time(t)` is the only input. `StarStock` keeps one MultiMesh for every bloom on the
card. `BloomBuffer.pack` works its numbers out once, on another thread and while the shell is still
climbing; a volley of five shells shares them. A launched shell is a `StarCloud`: one node at its
mortar with two numbers of its own, the time of the launch and the share of added points. It appears
when the first star can be seen and goes with the last one, so nothing on the card belongs to a shell
that has burned out. Smoke still shares one `ShellPool` buffer. The vertex shader evaluates every star
and tail segment for the current time. Every laid star is always drawn; the points added around it
give way when more than `MOST_LIGHTS` would burn at once, and
`crowding()` (how many shells burn right now, 0 to 1) tells the shader how much detail can go.
Jumping to any moment costs the same as playing. `BurstLights` lights the town, water and people
with the brightest bursts. `FireworkSound` queues every bang by distance / 343 m/s.
Photosensitivity mode sets the global `flash_limit` to 0 (no strobe, soft break,
dimmer stars that swell after the burst, soft heads, no sparks in the tails) and
`FireworkSky.calm` (what the sky lights swells, it never flashes);
`tools/flash_check.gd` counts flashes by WCAG 2.3.1 and fails when any
place has more than three in a second. The water moves with the same clock as the sky.

`OpenAir` is the bay with camera, sound and clock, which is all the menu needs; `World` adds the
workshop, the store and the people. `Depot` reads the large files on other threads: first what the
bay is made of, while the menu already stands before a still picture of it (`assets/menu`), then
everything else while somebody looks at the menu. Large models and textures go through it, never
through `preload`. Scripts are read on the main thread, a few milliseconds in every frame: the engine
loses what other threads load for a script and still holds it at the end of the program. `WarmUp` shows
the graphics card every surface of the game on small balls behind the hills, because the first one of
a kind costs up to two seconds, and `NoisePicture` draws clouds, waves and smoke once on another
thread. So "Continue" only has to build the room. `tools\start_bench.cmd` measures it.

Everything of the town that never moves is drawn with one material (`OneSurface`): the textures
lie in arrays, `tools/import/town_import.gd` joins the surfaces of every mesh when the model is
imported and writes layer, tint and glow into the vertices. `MeshCrowd` then turns repeated meshes
(1500 trees, houses) into a few MultiMeshes. That happens at load and not at import, because an
import without a graphics card loses the places of a MultiMesh.

The crowd of a show is an `Audience` of `Spectator`s. A `Person` at the hatch is about forty meshes
and a script; a spectator is one mesh with one material and no script at all.
`tools/import/people_import.gd` joins the parts of everybody who comes to a show when `people.glb` is
imported, keeps the shape keys of the faces and leaves in every vertex which surface, which face and
which limb it belongs to. `spectator.gdshader` draws all surfaces out of texture arrays
(`TextureStack`), breathes, blinks and lifts head and arm, with joy and gesture as two numbers. The
second Marta on the pier is the same mesh in other clothes (`Spectator.other_clothes`). `Audience`
only works while a feeling changes. A new model of the people needs a new import, nothing else.

## The story

`Campaign` is the whole state of a playthrough and its only rule book for progress. It has a
`Phase` (page, visit, bench, reaction, shop, show plan, show run, show result, week end, and after
the last week ending and credits).
`Game` builds the `Stage` of the current phase; a stage calls a campaign method and emits
`moved`; `Game` saves and shows the next one. The world stays loaded between stages, so moving
from the hatch to the bench is a camera move, not a loading screen.

Saving happens after every move, 1.2 s after a change on the bench and on exit. A running show
is saved as its plan: closing the game mid-show brings back the planning board.

`Calendar` says what happens on which evening, `Wishes` finds a commission in the table of its
season (`WishesAutumn` to `WishesSummer`), `Shows` holds the nights with place, length, limits and
rules of their own (no loud shells, no quiet ones, every design once, a part without noise).
`Goods` are bought once; `Till` knows prices, trust and what may still be given back. `Keepsakes` are never
stored: whoever has been answered has left theirs, and `Campaign.helped_by` sums their use.

The store and the workshop are places, not lists. `Store` stands far below the bay, knows where
goods stand and nothing about prices; `StoreView` lays an invisible button over every jar, so
mouse, keys and stick use the same focus, and `StoreGood` calls the campaign. `StorePlan` says
which jar stands where: every family starts a new column, its name is painted on the beam above,
and the price is on the paper of the jar. `Furnishing` puts
up in the workshop what the campaign says is there: jars, casings, moulds, keepsakes and
the `Goods` that were bought. The same models stand on the low board of the store. The three
launch places are parts of the town model that are hidden until `World.travel` calls for them.

`Season` turns the story into weather, three numbers from 0 to 1: snow, ice and green. `Bay.set_season`
hands them to the material of the town (snow lies on what looks up, people keep the middle of the pier
clear), to the water (plates of ice in the shader) and to `Snowfall`, flakes in a box around the camera
that run on the clock of the sky like everything else. It also says how many chairs the town has
carried onto the pier (`Bay.set_chairs`).

`Beacon` is the lamp of the lighthouse as a function of time and of the shells that flew. Which rule a
night has stands in the table of `Shows`: always lit; no light at all while the lens is cleaned; out
from the first shell to the first bang. `ShowProgramme` and `ShowTape` carry it, so the running show,
the replay, the bench and the open bay ask the same thing and `Bay.set_beacon` only draws the answer.

`CameraRig` glides from one named place to the next (sine, no overshoot) and then stands still;
nothing else may move the camera. The picture lives through water, smoke, people and lamps.

`Person` acts: breath, eyes, mouth, mood. How somebody is moved is their own `Gesture`: a place for
the wrist near the face, a lean of the elbow, a nod. The arm finds the bend by itself, so one table
row is enough for a new person of any build.

Long text lies on a `Letter`: it grows with its text up to the height of the screen, then its
`ReadingScroll` takes wheel, keys and stick, and the buttons stay where they can be reached. The
notebook reads through the same scroll. `screens_fit_test.gd` holds every long text of the story,
in both languages, and the buttons of every phase at 150 percent against the edges of the screen.

The programme hangs on a `CorkBoard`: `PlanBoard` takes the input, `PlanSheet` draws the paper,
the strings and the curve, `PlanCards` shows every shell of the night at once.
`ShowProgramme.why_not()` is the only judge of what fits; it returns a `Refusal`, and `PlanBoard` has
words for every one of them, so nothing is refused in silence. The same answer crosses out the cursor
and fades the photographs before a click. A `ShowPassage` is a piece of a programme that is laid again
elsewhere, whole or not at all. `ShellFilter` asks, a `ShellSieve` decides which photographs stay.
Shells are measured on all cores by `ShellMeasure`; a screen that shows many of them starts it early.

`FinaleAnswer.of(run)` is what the harbour sends up after a finale fired well. It is worked out from
the `ShowRun` and nothing else; `ShowStage` launches it and `ShowTape.of_run` puts it at the end of
the tape, so the night, the replay and the kept show agree. `ShowRun` rounds a press to what is saved.

`InputHints` begins with the pad when there is one and with the mouse otherwise. `HintBar.mouse` names
mouse buttons that hold on one screen only, and what has no button on a mouse at all (`advance`) is a
button in the row itself.

## The open bay

`OpenBay` is a `Campaign` that answers the same questions differently: everything is on the shelf,
the wish is the theme of the week, a finished shell goes into the box and not to a customer. Bench,
board, show and result work in it without knowing more than `is_open_bay()`. Its hub is the phase
`BAY` (`BayStage`). It is saved under its own key next to the story. An `OpenNight` is a show with
its place, length, season and the shells it needs, so it can be sent away whole; `NightBook` keeps
them.

A `StoryShow` is a show of the story as it was played: an `OpenNight` that belongs to that evening
(`OpenNight.story` gives it the board of `Shows`, so 48 or 100 seconds are no trouble), the score, and
how late every entry left the hand. `ShowRun.lateness` writes that down and `ShowRun.recall` makes the
same run of it again. The save names shells by their place in the story and never copies them: a show
takes about 2 to 4 kB. `OpenBay.opened_by` takes them along; `OpenNight.as_own` turns one into a show of
the player's own on the shortest board that holds all of it.

A `ShowTape` is what flew in a show: bloom, mortar, second. `ReplaySky` keeps only the shells near
the moment on the graphics card, launching and removing them when time is turned either way.
`LongExposure` adds pictures of the screen up on the card, brightest light wins.

### Share codes

`SKY1S-` (shell) or `SKY2P-` (show) and base64url of: FNV-1a check sum, unpacked size, deflated body.
`ShareWriter` stores places on the grain of 0.0001 as whole numbers and heights as the difference to
the bowl they lie on, worked out in whole numbers so that every computer agrees. `ShareReader`
trusts nothing: the size is bounded before anything is unpacked, no count is believed before there
are bytes for it, every number has a range, cues are laid with the rules of the board, and one
broken value refuses the whole code. Shows are written in version 2, which knows the nights of the
story and rails that load faster; version 1 is still read. `share_code_test.gd` feeds it 4000 damaged bodies with a
correct check sum. A new format gets a new number after `SKY`; old ones stay readable.

## Autoloads

Order in `project.godot` matters (later ones use earlier ones).

| Name | Job |
| --- | --- |
| `Events` | Signal bus only. No state. |
| `Settings` | Loads `user://settings.cfg` into `SettingsData`, applies it at boot and on change. |
| `Platform` | Owns `backend` and `entitlements`. Pumps Steam callbacks. |
| `Save` | Holds the loaded save dictionary; files are handled by `SaveStore`. |
| `Audio` | Plays `assets/audio/<name>.ogg` by name: effects, loops, music, button sounds. |
| `InputHints` | Tracks the last used device for the key hints. |
| `SceneRouter` | Scene changes with a fade, toasts, dev tools. |

None of them contains game rules.

## Platform

`PlatformFactory.create()` returns `SteamBackend` only when the extension is loaded, Steam was
not switched off (`--no-steam`, `NO_STEAM=1`) and the client answers; otherwise `NullBackend`,
which keeps achievements and stats in a local file. Skybloom is a premium game: buying it is the
unlock. The demo is a separate export with the feature tag `demo`; DLC is asked from the
platform. Cloud saves are Steam Auto-Cloud, no code. Details: [steam-integration.md](steam-integration.md).

`Feats` (sim) says what is an achievement. `earned()` reads it from the story or the open bay as they
stand, `Game` hands the list to `Platform.note()` after every step, and what is new goes to the
backend. An older save therefore gets its due the first time it is opened. What cannot be read from
a save (a test flight, a code that came or went) is noted where it happens.

`Platform.clipboard` is the only way to the clipboard. A player gets `SystemClipboard`. Whatever a
script drives (tests, autoplay, labs, films) gets `Clipboard`, which only remembers the text, so a
run never takes away what somebody had copied. `clipboard_test.gd` reads every script and fails when
another one asks `DisplayServer` for it.

## Save file

`SaveStore` (JSON):

- every file has an integer `version`; `SaveMigrations.migrate()` upgrades step by step;
- atomic write: `save.json.tmp`, parse it back, old file to `save.json.bak`, rename;
- recovery: a broken file is moved to `save.json.corrupt` and the backup is used; a file from a
  newer build is kept as `save.json.newer`;
- `Campaign.from_dict` accepts anything: damaged parts fall back, stars are clamped to the
  casing, and a phase that no longer fits goes back to the evening's page.

To change the format: bump `CURRENT_VERSION`, add one migration step, a fixture
`test/fixtures/saves/vN.json` and a test. Old steps are never edited.

## Interface

- Base size 1920x1080, `canvas_items`, aspect `expand`. Layout by containers (`Ui.place`).
- Smallest font 24 px, which is 16 px on a 1280x800 screen. A test enforces it.
- `ThemeBuilder` builds the theme from `Palette`; `tools\build_theme.cmd` saves it.
- Fraunces for titles, Alegreya Sans for text, Caveat for handwriting, Atkinson Hyperlegible
  Next for the easy-to-read option.
- Every screen works with keyboard, gamepad and mouse. On the bench a stick moves the hand
  (`Pointer`). Holding can be switched to pressing once. Nothing needs timing.
- Texts: English and Slovak in `locale/strings.csv` and `locale/story.csv`, every other language in a
  file of its own (`locale/de.csv`) with a lexicon in `docs/languages/`. `GameConfig.LOCALE_NAMES`
  lists them. `languages_test.gd` checks that each says everything, keeps the places for numbers and
  can be written with our fonts. Chinese and Japanese faces hold only the signs that are used
  (`tools/build_fonts.py`).
- What may grow taller than the screen (the card after a test, what the customer says part by part)
  lies in a `ReadingScroll`: it takes the room that is left above or below its neighbour and
  scrolls when that is not enough. `ScreenFit` (tests) looks at every screen at five sizes, on two
  windows and in every language: nothing leaves the screen, covers something else or is cut.
- `UiOverlay` locks the screen below a modal and gives the focus back on close.
- Motion goes through `Juice` and respects reduced motion.

## Dev tools

`DevTools` reads arguments after `--` and attaches a node from `tools/`: `--autoplay`,
`--bench`, `--flashes`, `--lab`, `--film`. `WeekPlayer` plays with real input: `BenchPlayer` packs what
`SolverBot` found, `ShowPlayer` puts the programme of `ShowComposer` on the board, `PlayerEyes`
knows where things are on the screen. `tools/film.gd` plays scenes for
the trailer and the store pictures with the movie writer; `store/` cuts and draws them (see
`store/README.md`). The folders `tools/`, `test/`, `docs/`, `art/`, `store/`, `ci/` and
gdUnit4 are not in exports.
