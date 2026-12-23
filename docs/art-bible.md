# Skybloom - art bible

What the game looks and sounds like today, read from the code, the generator scripts and the
screenshots the tools write. It describes the current state, not a new direction. Where the
intent in [gdd.md](gdd.md) ("Look and sound") and the build disagree, the difference is listed
under [Gaps found](#gaps-found). Values are copied from the files named; when a file changes,
change this page in the same commit.

Sources read: `src/world/night.gd`, `src/world/bay.gd`, `src/world/workshop.gd`,
`src/world/materials.gd`, `src/world/water_mirror.gd`, `src/world/camera_rig.gd`,
`src/world/shaders/*`, `src/fireworks/*`, `src/bench/shaders/*`, `src/ui/theme/*`,
`src/core/juice.gd`, `src/core/input_glyphs.gd`, `src/data/star_colours.gd`,
`src/autoload/audio.gd`, `project.godot`, `art/blender/**`, `art/textures/build_textures.py`,
`art/audio/build_audio.py`, `assets/fonts/*`, screenshots in `out/final`, `out/autoplay` and
`out/lab` (written by `tools/autoplay.cmd`, `tools/screenshots.cmd` and `--lab`).

## Purpose and mood

1. A small warm room of wood, paper and lamplight that opens through a hatch onto a cold night bay.
2. The craft is quiet and tactile; the sky is the only loud thing, and it answers what the hands did.
3. Kind, homely, a little old fashioned: a harbour town that has not seen fireworks for twelve years.

## Palette

Colours are as authored in the files (sRGB hex unless marked linear). Shader uniforms with
`source_color` are authored in sRGB.

### Night, sky and water

| Use | Value | Where |
| --- | --- | --- |
| Sky zenith | `#03060C` | `src/world/shaders/night_sky.gdshader` `zenith` |
| Sky middle band | `#06121B` | same, `middle` |
| Sky horizon | `#132A30` (dark teal) | same, `horizon` |
| Afterglow low on one side | `#C75C38` at strength 0.30 | same, `afterglow`, `glow_strength` |
| Moon, two days before full, with dark plains | linear (0.95, 0.93, 0.84) | same, `sky()` |
| Sky stars | tint between linear (0.75, 0.86, 1.0) and (1.0, 0.88, 0.7) | same, `stars()` |
| Clear colour | linear (0.016, 0.043, 0.067) | `project.godot` `default_clear_color` |
| Fog | `#1A3038` energy 0.55, density 0.0005 | `src/world/night.gd` |
| Water deep | `#051B25` | `src/world/shaders/water.gdshader` `deep` |
| Water shallow | `#0D3941` | same, `shallow` |
| Bare ice | linear (0.24, 0.34, 0.41) | same, `BARE_ICE` |
| Snow on ice / ground | linear (0.50, 0.57, 0.66) / (0.52, 0.59, 0.68) | `water.gdshader`, `one_surface.gdshader` |
| Smoke in the dark | `#05090D` | `src/fireworks/shaders/smoke.gdshader` `night` |
| Moonlight (bay) | Color(0.66, 0.78, 0.9), energy 0.16 | `src/world/bay.gd` |

### Lamplight and the workshop

| Use | Value | Where |
| --- | --- | --- |
| Pier lamps, beach fires | Color(1.0, 0.66, 0.34) ~ `#FFA857` | `bay.gd` `LAMP_COLOUR` |
| Workshop lamp | Color(1.0, 0.76, 0.5) ~ `#FFC280` | `workshop.gd` `LAMP_COLOUR` |
| Moon rim through the hatch | Color(0.5, 0.72, 0.95) | `workshop.gd` `MOON_COLOUR` |
| Lit windows | (1.0, 0.66, 0.3), emission 1.9 | `materials.gd` `window_lit` |
| Paper lanterns | (1.0, 0.5, 0.2), emission 1.5, a third of it at the edge | `materials.gd` `paper_lamp` |
| Lamp glass | (1.0, 0.68, 0.32), emission 7.0 | `materials.gd` `lamp` |
| Lighthouse beacon | (1.0, 0.9, 0.7), emission 12.0 | `materials.gd` `beacon` |
| Bench wood | `bench` texture, tint (0.62, 0.62, 0.66) | `materials.gd` |
| Oak / dark oak | `oak` tint (0.8, 0.8, 0.84) / `dark_oak` untinted | `materials.gd` |
| House boards | white (0.95, 0.94, 0.9), red (0.62, 0.2, 0.15), ochre (0.85, 0.58, 0.22), blue (0.3, 0.46, 0.58), green (0.36, 0.5, 0.38) | `materials.gd` `boards_*` |
| Brass | tint (0.62, 0.6, 0.58), metallic 0.95 | `materials.gd` |

Cloth, hair and skin swatches are in `materials.gd` (`cloth_*`, `hair_*`, `skin_*`, `lip_*`,
`iris_*`). Skin tones: rosy `#E3A083`, fair `#EFB797`, tan `#C98A63`, deep `#8A5539`, pale
`#E8BFA4`, olive `#C98D66`.

### UI (`src/ui/theme/palette.gd`)

| Name | Hex | Used for |
| --- | --- | --- |
| NIGHT_DEEP | `#040B11` | HUD panel fill at 72 % |
| NIGHT | `#08171F` | backgrounds |
| SURFACE | `#0C212B` | panels at 96 %, disabled buttons |
| SURFACE_RAISED | `#143440` | buttons, rows, keycaps, toasts |
| SURFACE_HOVER | `#1C4553` | button hover |
| OUTLINE | `#2B5A68` | borders, separators, slider track |
| OUTLINE_BRIGHT | `#5D94A1` | hover border, keycap border, scroll grabber |
| TEXT | `#F4ECD9` | text on night panels |
| TEXT_DIM | `#A9BCBD` | secondary text |
| ACCENT | `#F5A94A` | primary button, focus ring, section labels |
| ACCENT_BRIGHT | `#FFC87D` | primary hover, plain button hover |
| ACCENT_TEXT | `#241304` | text on the accent |
| PAPER | `#EFE2C6` | notebook, speech, slips, verdict, plan sheet |
| PAPER_SHADE | `#D8C49C` | paper bottom edge, paper button fill |
| INK | `#2A2019` | text on paper |
| INK_DIM | `#665240` | secondary text on paper |
| INK_RED | `#93371F` | names, headings and focus on paper |
| TEAL_INK | `#1F6B66` | marks on paper |
| GOOD / CLOSE / MISS | `#6FD0C8` / `#F0CF7E` / `#E8804F` | verdict lines, always with a word or sign |

The word Skybloom is drawn (`store/logotype.py`): one soft broad nib in cream `#FFF3DA`, the first o an
open shell with twelve stars in copper `#DE8642`, the second the same ring as a burst in amber
`#FFBE68`. It stands in the menu (`assets/menu/word.png`), on the first screen and in every store
picture. The app icon is the burst alone on night violet; `store/make.py` writes both.

### Star colours (`src/data/star_colours.gd`)

Nineteen colours. `LIGHT` is the linear HDR flame colour used by the sky, analyser and lights;
`PAINT` is the unlit pellet on the bench; each colour has its own mark so hue is never the only
cue. Display hex below is `LIGHT` converted to sRGB for reference.

| Colour | Light (sRGB approx.) | Paint | Mark |
| --- | --- | --- | --- |
| Red | `#FF4D35` | `#A8352C` | dot |
| Orange | `#FF8630` | `#C8642A` | bar |
| Amber | `#FFAC4D` | `#C98A35` | cross |
| Gold | `#FFC57C` | `#B79A52` | ring |
| Lemon | `#FFEA69` | `#CDBB4E` | star |
| Green | `#55FF7C` | `#4F8A52` | triangle |
| Teal | `#3CEDD4` | `#3B8581` | wave |
| Blue | `#4B7EFF` | `#3C5FA8` | square |
| Violet | `#AD5DFF` | `#6D4F9C` | diamond |
| Pink | `#FF6FAD` | `#BF6486` | heart |
| Silver | `#DDECFF` | `#9FA8B0` | half |
| White | `#FFF9EF` | `#DDD6C6` | plain |
| Rose | `#FFADBF` | `#DBA3AE` | two dots |
| Peach | `#FFC495` | `#E0B08C` | two bars |
| Mint | `#AAFFCB` | `#A3CFAE` | slanted cross |
| Sky | `#9BCEFF` | `#97BCD6` | three dots |
| Lilac | `#DAB1FF` | `#B3A0CF` | moon |
| Crimson | `#EA2155` | `#6E1A2C` | full square |
| Indigo | `#6C3FF6` | `#2F2C72` | full dot |

Every star also sheds grains in fixed colours: hot `HOT_GRAIN` linear (1.0, 0.66, 0.30) and
cooling `COLD_GRAIN` (0.85, 0.20, 0.045) (`src/fireworks/shaders/star.gdshader`).

## Shape language

- Soft and rounded everywhere a hand touches: pellets are slightly lumpy balls
  (`bench_star.gdshader` jitters vertices by 5 %), the shell is two half spheres, people are
  melted clay lumps (`art/blender/figures/clay.py`), hair is tapered grooved locks
  (`figures/hair.py`).
- The town is a silhouette of gentle hills with small gabled houses, about 1500 trees as
  MultiMeshes, a pier with rails and lamp posts, festoons of round paper lanterns, a
  lighthouse, a barge with seven mortars (`art/blender/town.py`, `src/world/mesh_crowd.gd`).
- UI: rounded rectangles (radius 10, panels 14), paper sheets nearly square (radius 4) with a
  thicker bottom edge, round keycaps with a 5 px bottom lip. No sharp chevrons; arrows are
  `<` and `>` in small boxes.
- Characters are read as silhouettes first: round Marta, broad Edvin, bent Anselm
  (`art/blender/people.py` docstring).

## Lighting and post-processing

Renderer: Forward+, Vulkan on Windows and Linux (`project.godot`). Directional shadow atlas
4096, soft shadow filter quality 3 for both kinds, debanding on, anisotropic level 3.

Environment (`src/world/night.gd`, one for the bay and the workshop, they share one world):

| Setting | Value |
| --- | --- |
| Background | sky shader `night_sky.gdshader`, radiance 128, process mode quality |
| Clouds | 1024 seamless simplex noise, frequency 0.006, 6 octaves |
| Ambient | from sky, energy 0.9 |
| Tone mapper | AgX, exposure 1.15, white 14.0, contrast 1.35 |
| Exposure adaptation | `exposure = 1.15 / (1 + 0.3 * max(light - 0.6, 0))`, light 1 = one full 6 inch shell (`bay.gd`) |
| Glow | on, additive, not normalized, intensity 0.55, strength 1.0, bloom 0.0, HDR threshold 0.9, HDR scale 2.0, luminance cap 14.0, levels [0, 0.9, 0.7, 0.5, 0.35, 0.25, 0] |
| SSAO | on above Low quality, radius 1.2, intensity 2.2 |
| SSIL, SDFGI, volumetric fog | off (not set) |
| Fog | exponential, colour (0.10, 0.19, 0.22), energy 0.55, density 0.0005, sky affect 0, sun scatter 0 |
| Water mirror environment | same sky and fog, linear tone mapper at exposure 1.0, no glow, no SSAO |

Lights:

- Moon: `DirectionalLight3D`, (0.66, 0.78, 0.9), energy 0.16, orthogonal shadow to 60 m, only
  for the pier and people (`bay.gd`).
- Pier lamps: two `OmniLight3D` that really light the crowd, energy 2.2, range 11 m; the other
  lamps only glow by emission. Beach fires: four omni lights, energy 9, range 42 m, visible only
  on beach nights.
- Workshop (`workshop.gd`): one warm `SpotLight3D` over the bench (energy 1.25, angle 64, range
  3.4, size 0.05, shadow blur 1.6, shadows off at Low), one cool spot of moonlight that falls
  through the hatch across slate and wood (energy 3.6) so the bench has two colours of light, a
  small glow of the stove behind the player, plus six omni fills: room glow 0.7, lantern
  for customers 1.5, moon rim 2.6 in moon blue, pier rim 1.6, two side glows 0.45.
- Fireworks (`src/fireworks/burst_lights.gd`): one directional key with 2 split shadows to
  160 m that follows the weighted middle of the brightest bursts (energy 1.9, angular size 3),
  and three omni lamps at the three brightest bursts (energy 11, range 520 m). Colour pushed 12 %
  more saturated (`RICHNESS 1.12`) so the town answers the sky. Energy eases off with total
  light so ten bursts do not light the town ten times as bright.

Anti-aliasing: SMAA, FXAA at Low; MSAA 2x in 3D only at High (`bay.gd` `set_quality`).

## Materials

- One table of surfaces (`src/world/materials.gd` `TABLE`): texture, tint, metres per tile,
  metal, glow. Textured surfaces are rough 1.0 with colour, normal and roughness maps;
  untextured ones are smooth (roughness 0.18). Glowing surfaces get 30 % albedo and emission
  at the glow factor.
- Textures are 1024 px tiling maps painted by `art/textures/build_textures.py` from value noise
  (wood boards with knots, plaster, shingles, stone in running bond, metal, paper, felted cloth,
  hair, ground), all with their smaller copies (mipmaps): without them cloth a metre off shows
  waves that are not there, and a test keeps it so. Set: bench, boards, brass, cloth, dark oak, deck, ground, hair, iron, kraft,
  oak, paper, plaster, shingles, slate, stone, whitewash.
- The town is one material (`src/world/shaders/one_surface.gdshader`, `OneSurface`): textures
  in arrays, layer, tint and glow written into vertices at import. Snow lies on what faces up
  (`snow` uniform), with drifts of three sizes made by a formula, because a texture shows its tiles on
  a hill of a kilometre, and a trodden lane in the middle of the pier. Hills are brown grass in autumn
  and green in summer (`green` uniform). Grass has nearly no sheen (0.03): with more, a cold break
  over the bay turned the hills of June white.
- People: skin has a painted texture (pores, freckles, a flush, fine normal map) and subsurface
  scattering 0.35 (skin mode); knit, linen, twill and creases are textures of their own, drawn by
  `cloth.gdshader` with a little fuzz at the edge so cloth never looks like rubber;
  hair textured with anisotropy 0.65; contact shadows and blush baked into vertex colours
  (`figures/clay.py`, `SKIN_SHADE`, `CLOTH_SHADE`). Eyes use `src/world/shaders/eye.gdshader`.
- Water (`water.gdshader`): three scrolling normal layers from one 512 px noise, Fresnel 0.03 to
  0.92, a mirrored camera at 25 / 33 / 45 % resolution by quality, smeared vertically in six
  taps like real water stretching lights. Ice plates (Voronoi, 7.5 m) close in from both sides
  of a 36 m channel in winter. The mirror shows the smoke except at Low.
- Bench pellets (`bench_star.gdshader`, `Pellets`): charcoal pressed with metal salt, dark, rough
  0.96 and only tinted with the colour they burn in, single bright grains, metal glints by family.
  Nine forms for fourteen families. The clean colour is on the seal of the label in the star case.
  Marks on the pellets themselves are a setting (off at first), on the seals they are always there.
  Ghosts are dithered emissive pellets. Stars in jars use the same powder, a little lighter.
- One-off pictures (`art/textures/build_pictures.py`): a worn grey-brown bench top with burns, cup
  rings and chalk sums, a blue-grey slate as the work surface, a sheet of papers (letter, map,
  poster, tables, blooms). The slate is the cool field that everything warm is read against.

## VFX style of the bursts

The sky is a pure function of time (`FireworkSky.set_time`), drawn by
`src/fireworks/shaders/star.gdshader` with the flight formula generated into
`ballistics.gdshaderinc` (gravity 9.8, wind (1.6, 0, 0.35)).

- Every laid star is one instance with a head and a trail ribbon of 7 / 8 / 10 segments by
  quality (4 / 5 / 5 in a crowded sky). Points added around each laid star give way above
  20 000 / 40 000 / 60 000 lights. Additive, unshaded, no depth write, no fog.
- Head: white hot core when it lights, its own colour for most of its life, ember red at the end;
  core, corona and halo as three Gaussians; flicker from two slow and one quick sine, sputter
  near death. Minimum size 1.25 px for trails, 3 px for heads.
- Trail: a burning streak bright behind the head that tapers to a thread and cools towards the
  grain colours, plus glowing grains that hang in the air where they were shed (two layers,
  the second dropped in a full sky). Glitter grains spark once, strobe stars blink.
- Families in the shader: peony, chrysanthemum, willow, glitter, crackle, strobe, comet,
  changing (up to three colours), ghost, leaves, crossette, whistle, rain, ember, flash,
  crackle bit, split, rising.
- Halo (`halo.gdshader`): one soft disc of lit damp air for each of up to 8 brightest bursts.
- Smoke (`smoke.gdshader`): noise-shaped puffs, 5 / 9 / 14 per shell by quality, dense enough to see, lit by the 8
  brightest bursts, so old smoke glows in the colour of the next shell; dark `#05090D` otherwise.
- Crowding: `crowd` 0 to 1 (7 shells start to fill the sky, 16 fill it) shortens faint tails,
  narrows tails to 80 %, cuts the break flash to 15 % and the outer head reach to 60 %;
  from 5 to 20 burning shells heads dim to 34 %, tails to 60 % (`FireworkSky._head_light`).
- Flash limit: global `flash_limit` 1 normal, 0 in photosensitivity mode. Calm mode: no strobe,
  break flash at 1.2 %, heads at 40 %, stars swell over up to 1.6 s to 36 % light (31 % when 80 shells
  burn), glitter without the spark, smoke lit half as much so that it does not lie over the stars as
  haze, scene lights swell instead of flashing; snow and ice throw back 55 %.
  `tools/flash_check.gd` counts flashes by WCAG 2.3.1 and fails above three per second.
- Sound follows light at 343 m/s (`firework_sound.gd`, 20 voices, pitch 1.22 to 0.82 by size).

What it looks like (`out/final/19_marta_oven_flight.png`, `out/final/109_show_58.png`,
`out/lab/finale_04.png`): fine-grained spherical blooms with dense sparkling tails, gold and
amber dominant in week one, a full sky of mixed teal, violet, red and white in the finale,
reflections stretched in the water below.

## Characters

Fifteen people from `art/blender/people.py`: Marta (baker), the twins Pim and Tove, Edvin,
Ada, Anselm, Ines, Signe, Holm, Rasmus, Birgit, Casimir, and from spring on Torvald, Lene and Oda.

- Proportions as built: adult shoulders (`tall`) at 1.17 to 1.43 m, a head about 0.27 to
  0.28 m high (`Head` size 1.05 to 1.12 on a 0.25 m base), so adults are about 5.5 to 6.5 heads
  tall; the twins (shoulders 0.96 / 0.99 m) about 4.8 heads. Big heads, large eyes, short
  necks: a soft vinyl-toy look, closer to a stylised animated film than to real proportions.
- Faces (`figures/face.py`): one mesh laid in loops around eyes and mouth; shape keys Blink,
  Wide, Smile, Open, Round, Sad; brows move; eyes look at things. Per person a `Look` (jaw,
  cheek, nose, eye opening, lip, age, resting smile).
- Hair (`figures/hair.py`, `figures/styles.py`): combed locks laid on the head (bun, spikes,
  braids and others), anisotropic hair material.
- Clothes (`figures/cloth.py`): garments as rings with collars, pockets, buttons, folds; each
  person holds their thing (Marta a loaf, Ines binoculars, Edvin a lantern).
- Acting (`src/world/person.gd`, `gesture.gd`): breath, blinks, mouth, mood; one gesture row per
  person drives wrist, elbow and nod.
- Framing (`src/world/camera_rig.gd`): three views of the hatch take turns and one comes closer. On
  the pier we first see the face that looks up, lit in the colour of the shell ("awe"), then who
  turns round: at 28 degrees alone, at 36 when two came, before the bay, the town or the lighthouse.

## Environment set

- Lantern Bay (`art/blender/town.py`, `src/world/bay.gd`): hills with snow-ready ground,
  houses on the slopes with lit windows, a pier with railings, lamp posts and festoons of paper
  lanterns, folding chairs for a show and a hundred odd ones for the last (`chairs.py`), boats, a
  lighthouse whose lamp can go out, the barge 330 m out. Launch places: barge off the pier, beach
  with four fires, ferry, breakwater, castle ruin, bald hill (`art/blender/places.py`); only the one of
  tonight has mortars and people. What the workshop gives the town (`gifts.py`: lamps on the water,
  fleet, bandstand, carousel, lamps up to the castle with light on its walls) is there from the evening it was paid for.
- Workshop (`art/blender/workshop.py`, `src/world/workshop.gd`): plaster walls and dark beams,
  a hatch onto the pier, the bench with bowl, plate, ball, gauge, wheel, tool roll, star case, picture slate, phone, papers,
  moulds and cutters that appear only for the step that needs them; jars, casings, keepsakes
  and bought comforts placed by `Furnishing`.
- Store (`art/blender/store.py`, `src/world/store.gd`, `src/story/store_view.gd`): a wooden
  shop with dark green plank walls, red enamel pendant lamps, glass jars of pellets with orange
  lids and paper labels, sacks, lanterns and tins; the shopkeeper's boy stands left. Browsed by
  focusable buttons over each jar, an amber frame marks the chosen one, a paper card names
  family, colour, stock and price. Also reached from the bench ("Call the store").
- Season (`src/data/season.gd`): snow, ice and green from 0 to 1 drive the town material,
  water ice and `Snowfall` flakes in a box around the camera.

## Typography

| Role | File | Weight / size | Licence |
| --- | --- | --- | --- |
| Titles, headers, names, counts | `assets/fonts/Fraunces-Variable.ttf` | wght 560; title 168, header 58, ink header 50, ink name 38, count 36, plain button 46 | SIL OFL 1.1, `Fraunces-OFL.txt` |
| Body | `assets/fonts/AlegreyaSans-Regular.ttf` | 32 default, 28 small, 34 ink | SIL OFL 1.1, `AlegreyaSans-OFL.txt` |
| Buttons, section labels, keycaps | `AlegreyaSans-Medium.ttf` | 32, small 28, paper 30, keycap 24 | same |
| Primary buttons | `AlegreyaSans-Bold.ttf` | 32 | same |
| Handwriting (notebook, wish slips) | `assets/fonts/Caveat-Variable.ttf` | wght 560, 42 | SIL OFL 1.1, `Caveat-OFL.txt` |
| Chinese, Japanese: text | `Sans-zh_CN.ttf`, `Sans-ja.ttf` | 400, 500 medium, 700 bold | SIL OFL 1.1, `NotoSans-OFL.txt` |
| Chinese, Japanese: titles | `Serif-zh_CN.ttf`, `Serif-ja.ttf` | 600 | SIL OFL 1.1, `NotoSerif-OFL.txt` |
| Chinese, Japanese: handwriting | `Hand-zh_CN.ttf` (LXGW WenKai), `Hand-ja.ttf` (Klee One) | one weight | SIL OFL 1.1, `LXGWWenKai-OFL.txt`, `KleeOne-OFL.txt` |
| Easy-to-read option | `assets/fonts/AtkinsonNext-Variable.ttf` | 450 body, 650 for titles, bold and hand | SIL OFL 1.1, `AtkinsonNext-OFL.txt` |

Smallest size 24 px at 1920x1080, which is 16 px at 1280x800; a test enforces it. UI scale
0.8 to 1.5 (`settings_data.gd`). Labels on the 3D scene (hand, count, dim) carry a 55 % black
shadow 2 px down.

## UI style

- Two materials. Night panels: deep teal fill, thin teal outline, rounded, soft 36 px shadow,
  cream text, amber primary action (settings, HUD, store title, light notice). The store
  price card is paper. Paper: cream
  sheets with a darker bottom edge and a dropped shadow, brown ink, red-brown names and focus
  (notebook, speech box, wish slip, verdict, ready card, programme sheet on a cork board in an
  oak frame, `src/show/cork_board.gd`).
- The open bay (`src/bay/`): the cork board of the programme sheet stands at the left half of the
  pier, every shell on it a small photograph with a pin; the picked one goes up in the free half of
  the sky. The theme of the week is a slip bottom right, what just happened a second slip above it.
- The replay (`src/replay/`) has one low night panel: a line of time with a mark for every shell in its
  colour, then the buttons with their keys. One press takes it away and leaves only the picture.
  A long exposure is the brightest light of every point over 2.6 seconds at an aperture of 0.36, so
  lamps do not burn out and stars draw lines.
- Buttons (`theme_builder.gd`): normal raised teal, hover lighter with bright outline, pressed
  amber. Primary: amber fill with dark text, white focus ring. Plain menu buttons: no box, a
  5 px amber bar on the left and a 14 % amber wash when hovered or focused. Paper buttons:
  translucent shade fill, ink outline, red-brown on hover.
- Focus states: a 4 px ring 7 px outside the control, pale blue everywhere, so it is never taken
  for the amber of the main button; rounded switches with their own ring. Every screen sets a first focus;
  modals go through `UiOverlay`.
- Motion (`src/core/juice.gd`): pop 0.22 s from 80 % with back easing for things that appear,
  punch 12 % for feedback, fades 0.2 s, slide 0.28 s cubic out (menu 60 px from the left in
  0.4 s, settings 40 px from below in 0.3 s); dialogs pop from 92 to 94 %. Camera moves 1.1 s
  between shots. Speech types at 46 characters a second. Reduced motion jumps to the end and
  keeps only fades; speech then appears at once.
- Controller prompts (`src/core/input_glyphs.gd`, `src/ui/widgets/glyph_icon.gd`): drawn pictures
  of the button of the device in use: Xbox letters in their colours, PlayStation shapes, plain
  positions for unknown pads, the rear buttons of a Steam Deck, a mouse with the right button lit,
  and keycaps for keys.
- HUD: a slim dark bar top right (evening, crowns in amber, good name), a step breadcrumb at the
  top centre with the current step in amber, one hint pill at the bottom, buttons only for what
  can be done now. No lists on the bench.

## Audio direction

Everything is synthesised by `art/audio/build_audio.py` (numpy, scipy), no recordings.

- Workshop and bench: `star_pick`, `star_lay_0` to `_4` (tuned steps), `ring_done`, `stars_back`, `wood_tap`, `pour` (grain), `shell_close`,
  `paper_strip`, `snip`, `match`, `page`, `coins`, `door_bell`, `telephone`.
- Fireworks: three variants each of `lift`, `break`, `crackle`, `whistle`, `split`;
  `applause`; `boat_horn` and `boat_horns` (one boat, four boats) when the harbour answers a finale;
  `bay` ambience. Bangs arrive by distance at 343 m/s, pitch falls with size.
- UI: short tones, hover 720 Hz, click 480 Hz, confirm 590 Hz, back 330 Hz, error 170 Hz.
- Music: synthetic piano and string pad with a generated room tail. `music_menu` 66 bpm
  sparse drops over a pad; `music_workshop` D major, six in a bar, 92 bpm; the show has one
  piece at 72 bpm in four layers (`show_air`, `show_steps`, `show_drums`, `show_full`) that open and
  close with the curve of the crowd (`src/show/show_music.gd`), and `show_end`, a close of its own
  whose great chord falls on the last break. Buses
  Music, SFX and UI (`src/autoload/audio.gd`), music crossfades on stage change.

## Quality levels

`SettingsData.quality` 0 to 2. The first start chooses: Medium on a Steam Deck, High elsewhere
(`src/core/machine.gd`). Applied in `bay.gd`, `world.gd`,
`firework_sky.gd`, `water_mirror.gd`.

| | Low | Medium | High |
| --- | --- | --- | --- |
| 3D resolution | 70 % | 100 % | 100 % |
| MSAA 3D | off | off | 2x |
| Edge smoothing | FXAA | SMAA | SMAA |
| SSAO | off | on | on |
| Glow | three narrow bands | on | on |
| Water picture | every second frame, no smoke | every frame | every frame |
| Workshop and burst light shadows | off | on | on |
| Water mirror size | 25 % | 33 % | 45 % |
| Trail segments (crowded) | 7 (4) | 8 (5) | 10 (5) |
| Most lights at once | 20 000 | 40 000 | 60 000 |
| Smoke puffs per shell | 5 | 9 | 14 |

Budget from the GDD: 1080p60 on Steam Deck class hardware at Medium, 1440p144 on a mid-range PC,
a 60 shell finale under 6 ms GPU on an RTX 3070 Ti (`tools/bench.cmd`).

## References and comparables for screenshot review

Compare the quality bar and the reading of the picture, never copy layouts, characters or art.

- Dressmaker: how a craft-shop sim stages a customer and the finished piece. Compare: is the
  commission readable in one glance, does the reaction feel earned, are the craft close-ups as
  tactile as theirs.
- Tiny Glade: soft, warm light on small hand-made forms, no harsh edges, UI that stays out of
  the way. Compare: material softness, ambient occlusion, how much interface sits on the picture.
- Unpacking: satisfaction of placing objects by hand. Compare: does each star laid, each strip
  wrapped feel like it lands, are the objects on the bench clear at a glance.
- Fireworks Mania and real show footage (Japanese hanabi, festival shows over water): compare
  burst roundness, tail length, glitter, smoke and reflection. Skybloom should read as more
  crafted and more beautiful, not as more realistic physics only.

## Screenshot review checklist

Run per milestone on fresh pictures: `tools\autoplay.cmd 1920x1080 week`,
`tools\autoplay.cmd 1280x800 week` and `tools\screenshots.cmd`; for bursts and seasons the lab
shots in `out/lab`. Do not review from an older folder (check the file times against the last
commit that touched `src/`).

1. Menu: the title, a burst and the lit pier read in one look; no element touches the edges at
   1280x800; focus is visible on the first button.
2. Night: sky keeps a visible gradient from teal horizon to near black; water is not pure
   black next to reflections; hills read blue-green, not brown, when no burst lights them.
3. Workshop: the bench reads as wood and brass, not as one orange field; the pellets show their
   colour and mark (amber, white, gold and peach told apart under the lamp).
4. Bench UI: breadcrumb, wish slip, hint and buttons do not overlap the bowl;
   every hint matches the last used device.
5. Faces: eyes have catchlights, lids and brows move between frames, no clipping of hair, hat
   or glasses; skin is not plastic-shiny; speech is fully typed in the shot.
6. Test flight: the burst fills a deliberate part of the frame, the town and water pick up its
   colour, the reflection is present and stretched.
7. Reaction and verdict: the paper card does not cover the face; the score line and the three
   reasons read without zoom.
8. Show: at least one shot with smoke visibly lit by a later burst; the finale is dense but
   not a white wash; crowd silhouettes in the foreground.
9. Calm mode: run `tools\flash_check.cmd calm` green, and look at `out/lab/calm_*`: bursts
   must still read as bursts, not as haze.
10. Seasons: `out/lab/season_*`: snow lies on roofs and rails, the pier middle is trodden, ice
    leaves the channel open.
11. Paper vs night panels: every paper card uses ink colours, every night panel uses cream text;
    focus rings are the right colour for their material.
12. Text: no clipping at UI scale 150 % (`screens_fit_test.gd`), the easy font swaps everywhere.
13. Compare one shot each of bench, face and show against the references above and write one
    line on what is behind.

## Gaps found

1. In the first two weeks most of the store is still empty of stars, and the wares of other people
    that fill it (five models: tins, sack, boxes, lantern, line) repeat along the wall. They stand
    further back and carry no price, so they do not look like something to buy, but they repeat.

