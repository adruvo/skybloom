# Testing

Four layers, from fast to slow. CI runs all of them; the visual one as a short smoke.

| Layer | Command | What it proves |
| --- | --- | --- |
| Lint and type check | `tools\lint.cmd` | Format, style, every script compiles with unsafe code as errors |
| Unit and integration tests | `tools\run_tests.cmd --headless` | Rules, save, settings, platform, content, UI navigation, stages |
| Coverage report | `tools\coverage_report.cmd` | Every non-view class is named in a test |
| Visual playtest | `tools\autoplay.cmd` | The real game is played through the first week with real input; screenshots |

## Lint and type check

```
pip install "gdtoolkit==4.5.0"
tools\lint.cmd            check
tools\lint.cmd --fix      run gdformat in place first
```

Three steps: `gdformat --check src test tools`, `gdlint src test tools` (rules in
`.gdlintrc`, line length 100), then `tools/check_scripts.gd` loads every script in `src/`,
`test/` and `tools/` and fails if one does not compile.

The type check is strict because `project.godot` turns these GDScript warnings into errors
(addons are excluded through `directory_rules`): `untyped_declaration`,
`unsafe_property_access`, `unsafe_method_access`, `unsafe_cast`, `unsafe_call_argument`.
In practice: declare every type, and narrow a `Variant` before using it:

```gdscript
var raw: Variant = data.get("score", 0)
if raw is int:
	var score: int = raw
```

gdtoolkit 4.5.0 parses all syntax used in the project on Godot 4.7.2, including typed
dictionaries. If a newer syntax ever breaks `gdformat`, do not use that syntax.

## Tests (gdUnit4 6.2.3)

```
tools\run_tests.cmd --headless                              all tests, no window (CI mode)
tools\run_tests.cmd                                         all tests in a real window
tools\run_tests.cmd --headless res://test/unit              one folder
tools\run_tests.cmd --headless res://test/unit/sim_rng_test.gd
```

Exit code 0 means all passed, 100 means failures. HTML and XML reports go to `reports/`.

What the script runs, verified on Windows with Godot 4.7.2:

```
godot --headless --path . --import
godot --headless --path . -s -d --remote-debug tcp://127.0.0.1:0 ^
    res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://test -c --ignoreHeadlessMode
```

Facts found while setting this up:

- The stock `addons\gdUnit4\runtest.cmd -a res://test -c` (with `GODOT_BIN` set) works and
  opens a window. It cannot run headless because it passes its arguments to the test tool,
  not to the engine.
- Headless without `--ignoreHeadlessMode` aborts with exit code 103 ("Headless mode is not
  supported"). With the flag, all tests here pass headless, including the scene runner
  tests: they send key and gamepad events through `Input.parse_input_event`, which works
  without a display. Tests that need real mouse positions or rendering would not; put such
  checks in the autoplay run instead.
- `--remote-debug tcp://127.0.0.1:0` only stops Godot from opening its interactive
  debugger on a script error. The two "remote port" error lines it prints are expected.
- The import step must run first so new `class_name` scripts and the translations exist.
- A failing test that leaves the tree paused can keep a windowed run from exiting. The
  suites unpause in `after_test`; keep that when adding pause related tests.

### Layout

```
test/unit/           one suite per class or small group of classes
test/integration/    scene runner suites: menu navigation, every stage, the bench by keys
test/fixtures/       saves/v1.json ... one file per save version, broken files, FakeSteam, Shells
```

### Rules for tests

- Tests are statically typed like the rest of the code.
- The suites run in the order of the file system: by name on Windows, any order on the CI machine. A
  test must not depend on what another left behind, and state of a game never lives in a `static var`.
- Never touch the real user files: suites that use `Settings` or `Save` call
  `Settings.use_path(...)` / `Save.use_path(...)` with a path from `create_temp_dir`.
- Scene runner suites set `Settings.set_reduced_motion(true)` so tweens do not add timing.
- A scene under test must not change scenes (`SceneRouter.go_to` would replace the test
  runner). Scene changes are covered by the autoplay run.
- Game scenes pause when the window loses focus. Suites that load them set
  `DevTools.force_automated = true`.
- Save format: every version has a fixture and a test that loads it
  (`test_every_version_has_a_fixture` fails when one is missing).
- The clipboard of the computer is never touched: test runs get the one that lives inside the game
  (`Platform.clipboard`). `clipboard_test.gd` fails when a script goes around it.
- `story_screens_fit_test.gd` and `show_screens_fit_test.gd` open every screen and look at it with
  `ScreenFit` at five interface sizes, on 1920x1080 and 1280x800, in every language of the game.
  Whoever adds a screen adds it there. They take the longest of all suites.
- Platform code is tested against `NullBackend` and, for the Steam adapter, against
  `test/fixtures/fake_steam.gd`, which mirrors the GodotSteam method and signal names.
  Test runs set `NO_STEAM=1` and never use a real Steam account. The real client is
  checked by hand with `tools\steam_check.cmd` (see `docs/steam-integration.md`).

## Coverage report

GDScript has no working line coverage tool, so the project uses a simple rule:

```
tools\coverage_report.cmd
```

lists every script in `src/` and whether any test file names its class (or autoload). The
command fails when a class outside the view folders (listed at the top of
`tools/coverage_report.gd`: bench, fireworks, game, show, story, world and the screens in ui)
is not named. It must stay at 100 percent. It is
a floor, not a proof: it shows that a test exists, not that the test is good.

## Content

`content_test.gd` checks the tables: every wish has a person, texts for each grade it can get,
and parts that are for sale on its evening. `KnownPlans` holds one shell for every wish. The test
packs each of them on the real bench state and asks the judge, within the money the player has at
least by then (`PoorestStory`). When a wish or the physics change, `tools\find_plans.gd` lets
`SolverBot` search again for those that no longer work; that takes minutes, the test one. It proves
that a wish can be won, also by a hand that lets go of the charge 0.04 too early or too late. It
does not prove that it is fun.

## The judge

`judge_table_test.gd` takes the known shell of every commission through `JudgeTable`: every casing
with three charges, five careless hands and ten honest mistakes, about 2,000 shells. What each may and
may not do to the answer is written there without asking the judge. The test compares the verdict, the
card and the lines the customer says. `shape_table_test.gd` does the same for every mould in every
casing. `tools\judge_report.gd` writes the whole table with all spoken lines to `out\judge_table.txt`
for reading.

## Visual playtest

```
tools\autoplay.cmd                     1920x1080, the whole week
tools\autoplay.cmd 1280x800 week       Steam Deck size
tools\autoplay.cmd 1280x800 smoke      menu, settings, first pages, bench (what CI runs)
tools\autoplay.cmd 1920x1080 story      the whole story, two hours and more
tools\autoplay.cmd 1920x1080 resume     goes on where a story run stopped
tools\screenshots.cmd                  every checked size into out\screens\<size>
```

`tools/autoplay.gd` starts with the game (`-- --autoplay=week`). `WeekPlayer` packs the shells
the solver found with real mouse, key and gamepad events, buys what it needs, reads the
reactions, buys something for the workshop when enough is left, composes the show, fires it by hand and saves a picture of every screen. It has its
own settings and save files and a watchdog. Exit code 0 and `AUTOPLAY OK` mean every step saw
the screen it expected and every customer was moved.

The pictures are for looking at: nothing clipped or overlapping at 1280x800, focus visible,
hints match the device. `python tools/contact_sheet.py out/sheet.png 5 510 out/autoplay/*.png`
puts them on one sheet (needs Pillow).

`-- --lab=families`, `finale`, `calm`, `show`, `single`, `workshop`, `bench`, `rooms`, `faces`, `splash` (writes the pictures of the first seconds to assets/icon and assets/menu),
`boards`, `freebay`, `replay`, `demo`, `seasons`, `gifts`, `scales`, `people`, `audience` (the crowd as the show frames
it and from close by), `coats` (everybody from four sides, at rest and with the arm up, to find holes in
what they wear), `hills` (every season under a cold break, and the lighthouse without its lamp) and
`sequence:FAMILY` photograph one part of the look, the last one as a row of moments. `rooms:sk`, `boards:sk` and `scales:sk` do it in Slovak.

`nights` (the kept shows in the bay and in the notebook) and `programme` (the board while it refuses,
with a passage and sifted, at 100 and 150 percent), `answer` (the end of a night without a miss and its
result) and `credits` belong to `ShowLab`; all of them take `:sk` too.

`show_screens_fit_test.gd` opens every screen around a show at 100, 110, 125, 130 and 150 percent, at
1920x1080 and 1280x800, in both languages, with the longest name and the largest night, and fails when a
word or a button leaves the screen, is cut, or lies on another one.

## Performance bench

`tools\bench.cmd` plays the finale of the design document: sixty big shells within five
seconds over the whole bay with mirror, lights and glow. It prints GPU and CPU time per frame,
then holds 21 moments of it still, in five rounds. The fastest tenth of the frames of a moment says
what the picture costs when another program uses the card too ("card to itself").
`midsummer` plays the last show of the story with crowd and camera as the player sees it, so that what
a launch costs is in the numbers, too; until December 2026 it kept all 280 shells on the card and
missed the hitch of every launch.
The first word chooses scene and quality, the second the size: `tools\bench.cmd midsummer-low 1280x800`.
Script time is everything between the first and the last node of a frame, people included; the line
below it is the sky alone, and "together" adds the render setup of the same frame.

`tools\start_bench.cmd` says when the menu answers, when the bay stands behind it and how long
"Continue" takes to a workshop that answers; `hasty` presses in the very moment the bay appears.
Results are kept in [plan.md](plan.md).

## Nothing is left behind

At the end of every program (the game from any moment on, tests, labs, bench, film, bot, flash check
and build tools) no object, resource or RID may be left. Start it with `--verbose` and look for
`Leaked instance`, `still in use` and `RID allocations` at the end of the output. What caused it so far:
files asked for on another thread and never taken over, scripts read on another thread, and scripts
read in an order in which they need each other in a circle.

## Films

`tools\film.cmd ada craft` plays scenes of the game for the trailer and the screenshots (takes: `heart`,
`ada`, `craft`, `people`, `store`, `board`, `show`, `ice`, `bay`, `plates`). It uses the movie writer
of the engine, so every frame is there however slow the computer is, and nothing of the desktop is in
the picture. The window has no frame, because a framed window cannot be 1920x1080 on a screen of that
size. The film goes to `FILM_OUT`; `out\film` gets stills as PNG and a json with the frames at which
something happens, which is where `store/cuts.py` cuts. `FILM_WIDTH` and `FILM_HEIGHT` change the size.

## Flashes

`tools\flash_check.cmd calm` (or `normal`) plays the same finale frame by frame, `calm:show` the
end of the first show as the crowd sees it, `calm:midsummer` the end of the last and largest one, `calm:answer:show` what the harbour sends up
after a finale fired well, and counts flashes in a grid of 48 x 27 cells with the
definition of WCAG 2.3.1. `calm` fails when any place flashes more than three times within a
second, `normal` when more than 2.8 percent of the picture does. What counts is the mean light of a
cell in linear light. Until December 2026 the check picked single pixels from each cell, so a place full of
steady sparks seemed to flash and calm mode was darker than it had to be
(`flash_check_test.gd` has a strobe, a swell and steady sparks). The camera stands still, so two
runs see the same pictures and give the same numbers. `normal:winter` and `normal:winter:show` do
it over snow, which throws more light back; `tools\bench.cmd finale-winter` measures its cost.

## CI

`.github/workflows/ci.yml` on every push to `main` and every pull request:

1. format, lint, import, type check, all tests headless, coverage report;
2. export Windows and Linux (full and demo), take icon, name and version out of both Windows builds
   and compare them with ours (`tools/check_exe.py`), start the Linux build, once more with the
   Steam library and no Steam client;
3. upload of reports and builds.

The second job plays the smoke scenario at 1280x800 under `xvfb` with Forward+ on Mesa's
software Vulkan driver and uploads the pictures. Without a graphics card a frame at high quality
takes seconds, so the bot switches to low quality there by itself and `smoke` visits only the
screens that show whether a build works: light notice, menu, settings, page, visit, bench, pause.
The whole week can be started by hand on GitHub (Actions, CI, Run workflow, `week`); the usual
place for it is a machine with a graphics card, at high quality.
