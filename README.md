# Skybloom

You run a small fireworks workshop in a bay town. Whatever you pack into a shell by hand is
exactly what blooms in the sky.

A single player craft game for Steam (Windows, Linux, Steam Deck), made with Godot 4.7.2 and
typed GDScript. Four seasons: twelve weeks with 78 commissions, fifteen people, twelve show
nights from six places, the harbour store, the notebook, a workshop that fills up, and an ending.
Then the open bay: free building, shows of your own, weekly themes, replays with a free camera,
photographs, and share codes. What is still open up to 1.0 is in [docs/plan.md](docs/plan.md).

## How it works

- Every star laid in the bowl keeps its place, kind and colour. `BloomBuilder` turns the
  packed shell into star flights; the shader and the judge use the same closed formula, so
  what is judged is what is seen.
- `BloomAnalyser` measures the finished bloom (shape, colour share, size, softness, loudness,
  symmetry ...). `WishJudge` compares it with what the customer asked for, in feelings.
- The sky is a pure function of time. A show can be scrubbed, rehearsed from any second and
  replayed; the CPU does nothing for a star once it is uploaded.
- Models, textures, sounds and music are built by scripts in `art/`. There is no hand-edited
  binary without a source.

## Run it

Godot 4.7.2 (standard build). Open the project and press F5, or `godot --path .`.
Steam is optional: without its library, or without a running client, the game uses a local
stand-in. `tools\fetch_godotsteam.cmd` downloads the library once per clone; without it Godot
prints three "library not found" lines at start and carries on.

## Commands

```
tools\lint.cmd                    format check, lint, type check
tools\run_tests.cmd --headless    all tests (exit code 0 = green)
tools\coverage_report.cmd         every class outside the view folders has a test
tools\autoplay.cmd 1280x800 week  plays the whole first week with real input, screenshots
tools\autoplay.cmd 1920x1080 story  the whole story, two hours and more
tools\screenshots.cmd             the same at every checked size
tools\bench.cmd                   frame times of a sixty shell finale
tools\flash_check.cmd calm        counts flashes in photosensitivity mode (WCAG 2.3.1)
tools\export.cmd [demo]           Windows and Linux builds in build\
```

The scripts look for Godot in `%LOCALAPPDATA%\Programs\Godot`; set `GODOT_BIN` to use another
place. Lint needs `pip install "gdtoolkit==4.5.0"`.

## Documents

- [docs/gdd.md](docs/gdd.md): the game
- [docs/story.md](docs/story.md): the whole story, with the end
- [docs/plan.md](docs/plan.md): what is done and what is open
- [docs/architecture.md](docs/architecture.md): layers and how the pieces connect
- [docs/architecture-decisions.md](docs/architecture-decisions.md): decisions and why
- [docs/testing.md](docs/testing.md): tests, autoplay, bench, CI
- [docs/release.md](docs/release.md): what the owner does on Steam, step by step
- [docs/store-page.md](docs/store-page.md): texts and answers for the Steam page
- [docs/steam-integration.md](docs/steam-integration.md): the Steam adapter

## License

All rights reserved. The source is public to read, not to reuse. See [LICENSE](LICENSE).
