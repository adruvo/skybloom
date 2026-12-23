# Conventions for agents working in this repository

Godot 4.7.2 standard build (not .NET). GDScript only. Read `docs/architecture.md` first.

## Hard rules

- Static typing everywhere. `untyped_declaration`, `unsafe_property_access`,
  `unsafe_method_access`, `unsafe_cast` and `unsafe_call_argument` are errors in
  `project.godot`. Do not lower them; fix the code (typed locals, `is` checks before use).
- Game rules live only in `src/sim/` as `RefCounted` classes: no `Node`, no autoloads, no
  `Input`, no `Time`, no global `randi()` / `randf()`. Randomness through `SimRng`, time
  through `step()`.
- Autoloads never contain game rules. Put logic in a plain class and test it.
- No Steam calls outside `src/platform/`. Game code asks `Platform.entitlements` and
  `Platform.backend`.
- The judge never looks at the recipe or the buttons pressed, only at the bloom.
- The star formula lives in `src/sim/ballistics.gd` only. After a change run
  `tools\build_shaders.cmd`; a test compares text, functions and the saved shader.
- Models, textures and sounds are made by `art/`. Change the script, never the file it makes,
  and commit both.
- UI text is a translation key from `locale/strings.csv` (interface) or `locale/story.csv`
  (what people say) with both `en` and `sk` filled.
- Every screen must work with keyboard, gamepad and mouse: set a first focus, keep
  focus states visible, open modals with `UiOverlay.open` and close with `UiOverlay.close`.
- The picture stands still in ordinary play, for everyone and not only with reduced motion. No
  camera shake, no sway, no freeze frames: bursts, hits and clicks never move the camera or stop
  the game. Life comes from water, smoke, people and lamps. Only deliberate glides from one view
  to another move it, soft and without overshoot. `test/integration/camera_test.gd` guards it.
- Never use the em dash or en dash characters anywhere. Plain hyphen only.
- Commits: short imperative subject, no AI attribution, no Co-Authored-By lines.
- Never chain tests and `git push` in one command. Run, read the result, then push.
- Documents go in `docs/`. Update them in the same change as the code.
- No secrets, keys, personal e-mail addresses or local user paths in the repository.
  Only assets whose license allows redistribution, with the license file next to them.

## Commands (Windows, from the repository root)

```
tools\lint.cmd                       gdformat --check, gdlint, compile all scripts
tools\lint.cmd --fix                 reformat first
tools\run_tests.cmd --headless       all tests, exit 0 = green (this is what CI runs)
tools\run_tests.cmd --headless res://test/unit/save_store_test.gd
tools\coverage_report.cmd            every non-view class must be named in a test
tools\autoplay.cmd [WxH] [week|smoke|story] plays the first week or the whole story, screenshots in
                                     out\autoplay, money and time of every evening in the log
tools\screenshots.cmd                the same at every checked size
tools\bench.cmd                      frame times of the finale
tools\flash_check.cmd [calm|normal]  flashes per second in the finale
tools\build_shaders.cmd              regenerate the star formula for the shaders
tools\build_models.cmd [name]        Blender models, needs BLENDER_BIN
tools\build_theme.cmd                regenerate src\ui\theme\main_theme.tres
tools\export.cmd [demo]              release builds in build\
tools\film.cmd [take]                scenes of the game as films and stills, 1080p60, for the store
python store\make.py [--plates]     capsules, library, app icon and menu word; python store\trailer.py the films
tools\fetch_godotsteam.cmd           download the GodotSteam binaries (once per clone)
tools\steam_check.cmd                check the Steam adapter against the running Steam client
```

`GODOT_BIN` overrides the Godot executable. Lint needs `pip install "gdtoolkit==4.5.0"`.

## Workflow

1. Make the change with tests. New class outside the view folders: add a unit test that
   names it, or `tools\coverage_report.cmd` fails.
2. `tools\lint.cmd`, then `tools\run_tests.cmd --headless`.
3. Anything visible changed: run `tools\autoplay.cmd` and look at the PNG files yourself.
   The UI must look deliberate at 1920x1080 and at 1280x800.
   New commissions, prices or shows: `tools\autoplay.cmd 1920x1080 story` (about two hours).
4. After adding a script with `class_name`, the class cache must be refreshed
   (`godot --headless --path . --import`); the tool scripts do it for you.

## Gotchas

- Godot's default `ui_accept` / `ui_cancel` have no gamepad button. They are overridden in
  `project.godot`; keep the override.
- `Control.set_anchors_preset` on a node that is not laid out yet gives a zero sized
  control. Use `set_anchors_and_offsets_preset`.
- Do not tween the position of a container child: the container sets it. Slide a node
  that is placed by anchors (see `Juice.slide_in`).
- A `SceneTree` script run with `-s` cannot use autoload names in `_init`. Tools that need
  autoloads work in `_process`.
- After a change of a town surface in `Materials.TABLE` the town must be imported again: delete
  `.godot/imported/town.glb*` and run the import. `one_surface_test.gd` fails until then.
- Folders `out/`, `build/` and `reports/` hold a `.gdignore` so Godot does not import
  screenshots and builds. Keep those files.
- gdUnit4 `scene_runner` scenes must not call `SceneRouter.go_to`: it would replace the
  test runner's scene. Scene changes are covered by the autoplay smoke run.
- Mouse events reach `_unhandled_input` in canvas coordinates, like `Camera3D.unproject_position`.
  `Input.parse_input_event` wants window pixels: multiply by `get_screen_transform()`.
- Blender numbers repeated names, so parts of `people.glb` are found by name prefix.
- `Expression` knows no `vec3()` and has its own `seed()` (see `ballistics_test.gd`).
- Place screen parts with `Ui.place`, not with anchors on wrapping labels.
- gdtoolkit 4.5.0 parses everything used here, including typed dictionaries. If a newer
  syntax breaks `gdformat`, avoid the syntax.

## Steam

- Read `docs/steam-integration.md` before touching `src/platform/steam_*.gd`.
- The binaries in `addons/godotsteam/win64` and `linux64` are fetched, never committed.
- Tools run with `NO_STEAM=1`. Only `tools\steam_check.cmd` uses the real Steam client; run
  it after every change to `SteamBackend` and keep `FakeSteam` equal to the
  real signatures. It must not print or store the Steam id or the player's name.
- Steam answers arrive in `tick()`. `FakeSteam` does the same; tests pump with `tick()`.

## Changing shared pieces

- Save format: bump `SaveMigrations.CURRENT_VERSION`, add one step, one fixture, one test.
  Never edit an old step.
- Theme: edit `Palette` / `ThemeBuilder`, run `tools\build_theme.cmd`, commit the `.tres`.
- New setting: field in `SettingsData` (default, read, write, reset), setter and apply in
  `Settings`, a row in `settings_screen.gd`, keys in the CSV, tests for all three.
- New platform feature: add it to `PlatformBackend` with a local `NullBackend` version and
  tests first, then to `SteamBackend` and `FakeSteam`, then document it in `docs/release.md`.
