# Store page

Texts, tags, requirements and survey answers for the Steam page of Skybloom, ready to be copied. Only
the owner can enter and publish them ([release.md](release.md)). The pictures and films are made by
scripts, see `store/README.md`.

Rules were read in the Steamworks documentation on **2026-12-23**. Its pages carry no date of their
own, so every rule below names its page. Pages behind the login were not read.

Everything promised here is in version 0.9.0. When something leaves the build, it leaves this page in
the same change.

## Short description

Limit: "a few hundred characters", plain text, no links
([description](https://partner.steamgames.com/doc/store/page/description)). Kept under 300.

**English** (250 characters)

> People come to your fireworks workshop and tell you what happened to them. You lay the stars into
> a shell by hand, one by one if you like, and exactly what you laid opens over the bay. Twelve
> weeks, twelve shows, and a town that once asked for quiet.

**Slovak** (253 characters)

> Do tvojej dielne na ohňostroje chodia ľudia a rozprávajú, čo sa im stalo. Hviezdy ukladáš do gule
> rukou, hoci aj po jednej, a presne to, čo do nej uložíš, sa otvorí nad zátokou. Dvanásť týždňov,
> dvanásť predstavení a mesto, ktoré si raz vyžiadalo ticho.

## Long description

No prices, no other games, no links out, no buttons that look like Steam's (same page). `[img]` lines
name the loops of `store/trailer.py` and one screenshot; upload them in the "About this game" editor
with an alt text. For the loops: "Stars are laid as a heart, then the same heart opens in the night"
and "Many bursts over a harbour at night".

### English

```
[b]Contains flashing and pulsing light.[/b] Skybloom is a game about fireworks. On the first start it
asks you about photosensitivity mode, which makes the light swell and fade instead of flash. You can
change it at any time in the settings. The mode was measured by us, not certified. If flashing light
is dangerous for you, please ask a doctor before you play.

[h2]What you lay is what opens[/h2]
[img]loop_heart.mp4[/img]
Half a paper shell stands on the bench. You put stars into it with tweezers, along a ring, by the
cup, or with a brush that draws a letter. Then you pour the charge, press the halves together, paste
paper strips round it and cut the fuse.

There is no list of finished effects. The game works out the path of every single star from the place
where you put it. Lay a heart and there is a heart over the water. Lay it a little crooked and it is
a little crooked.

[h2]Every shell is for somebody[/h2]
[img]04_anselm_asks_for_a_willow.jpg[/img]
A baker lights her oven for the first time since it burned. A clockmaker misses the golden willow his
wife always waited for. A fisherman wants something red that his brother can see from behind the
headland, and he is not worried, he says, it is only about the fuel. Nobody tells you a recipe. They tell you what it is for, and you find the
shell.

You cannot lose. A shell that missed the point gets an honest answer and less money, and whoever
asked for it may come back.

[h2]Then you light up the whole bay[/h2]
[img]loop_show.mp4[/img]
At the end of every week there is a show. You pin your shells to a board, second by second, from the
pier, the beach, the ferry, the lighthouse mole, the castle ruin or the hill. Then you sit down with the crowd and watch,
or you fire every shell by hand.

[h2]What is in the game[/h2]
[list]
[*]A story of twelve weeks in four seasons with an ending: 78 commissions, 12 shows, 15 people
[*]14 kinds of stars in 19 colours, casings from 3 to 12 inches, shells inside shells
[*]Shows of up to two minutes with up to seven mortars
[*]A store, a workshop that fills up, keepsakes, and gifts that change the town
[*]The open bay after the story: every shell you made, your own shows, a new wish every week
[*]A replay with a free camera, and photographs with a long exposure
[*]Share codes: a shell or a show as a line of text that you can send to a friend
[/list]

[h2]So that you can play it your way[/h2]
[list]
[*]No timed input anywhere. Firing by hand is a choice
[*]Mouse, keyboard or controller, all of it can be set anew
[*]Photosensitivity mode, less motion, patterns on the stars for colour blind players
[*]A plain typeface and an interface from 80 to 150 percent
[*]Holding a button can be replaced by pressing it
[/list]

The texts are in English, Slovak and eight more languages. Those eight were translated by a machine.
Nobody speaks aloud. The story talks about growing old, about
going deaf and about people who have died. There is no violence in it.
```

### Slovak

```
[b]Obsahuje blikajúce a pulzujúce svetlo.[/b] Skybloom je hra o ohňostrojoch. Pri prvom spustení sa
opýta na režim pre citlivých na svetlo, v ktorom svetlo pribúda a ubúda namiesto toho, aby blikalo.
V nastaveniach sa dá kedykoľvek zmeniť. Režim sme merali sami, nemá certifikát. Ak je pre teba
blikanie nebezpečné, poraď sa pred hraním s lekárom.

[h2]Čo uložíš, to sa otvorí[/h2]
[img]loop_heart.mp4[/img]
Na stole stojí polovica papierovej gule. Hviezdy do nej ukladáš pinzetou, po kruhu, naberačkou alebo
štetcom, ktorým sa dá napísať aj písmeno. Potom nasypeš nálož, stlačíš polovice k sebe, oblepíš ich
papierom a skrátiš zápalnú šnúru.

Zoznam hotových efektov tu nie je. Hra počíta dráhu každej jednej hviezdy z miesta, kam ju dáš. Ulož
srdce a nad vodou bude srdce. Ulož ho trochu nakrivo a bude trochu nakrivo.

[h2]Každá guľa je pre niekoho[/h2]
[img]04_anselm_asks_for_a_willow.jpg[/img]
Pekárka prvý raz zapaľuje pec, odkedy jej vyhorela. Hodinárovi chýba zlatá vŕba, na ktorú jeho žena
vždy čakala. Rybár chce niečo červené, čo jeho brat uvidí aj spoza mysu, a vraj sa nebojí, ide mu len
o naftu. Recept
ti nepovie nikto. Povedia ti, načo to má byť, a guľu nájdeš ty.

Prehrať sa nedá. Guľa, ktorá sa netrafila, dostane úprimnú odpoveď a menej peňazí, a kto o ňu prosil,
sa môže vrátiť.

[h2]A potom rozsvietiš celú zátoku[/h2]
[img]loop_show.mp4[/img]
Na konci každého týždňa je predstavenie. Gule pripínaš na nástenku sekundu po sekunde a odpaľuješ ich
z móla, z pláže, z trajektu, spod majáka, zo zrúcaniny hradu alebo z kopca. Potom si sadneš medzi ľudí a pozeráš sa,
alebo každú guľu odpáliš vlastnou rukou.

[h2]Čo je v hre[/h2]
[list]
[*]Príbeh na dvanásť týždňov v štyroch ročných obdobiach s koncom: 78 želaní, 12 predstavení, 15 ľudí
[*]14 druhov hviezd v 19 farbách, obaly od 3 do 12 palcov, gule v guliach
[*]Predstavenia dlhé až dve minúty a až sedem mažiarov
[*]Obchod, dielňa, ktorá sa zapĺňa, pamiatky a dary, ktoré menia mesto
[*]Otvorená zátoka po príbehu: všetky tvoje gule, vlastné predstavenia a každý týždeň nové želanie
[*]Záznam s voľnou kamerou a fotografie s dlhou expozíciou
[*]Kódy na zdieľanie: guľa alebo predstavenie ako riadok textu, ktorý pošleš kamarátovi
[/list]

[h2]Aby sa hralo po tvojom[/h2]
[list]
[*]Nič nie je na čas. Ručné odpaľovanie je na výber
[*]Myš, klávesnica alebo ovládač, všetko sa dá prestaviť
[*]Režim pre citlivých na svetlo, menej pohybu, vzory na hviezdach pre farboslepých
[*]Jednoduché písmo a rozhranie od 80 do 150 percent
[*]Namiesto držania tlačidla stačí stlačiť
[/list]

Texty sú v angličtine, slovenčine a ďalších ôsmich jazykoch. Tých osem preložil stroj. Nikto nehovorí
nahlas. Príbeh je aj o starnutí, o strate sluchu a
o ľuďoch, ktorí zomreli. Násilie v ňom nie je.
```

Before it goes public a native speaker has to read both languages. Nobody has done that yet.

## Tags

At least 5, up to 20 count; the first five weigh most and some lists use only the first 15
([tags](https://partner.steamgames.com/doc/store/tags)). Enter them in the Tag Wizard in this order.

| # | Tag | Why |
|---|---|---|
| 1 | Crafting | the hand on the bench is most of the playing time |
| 2 | Cozy | no losing, no clock, kind people; the players we look for search by it |
| 3 | Simulation | the burst is computed from the stars, not picked |
| 4 | Story Rich | every shell belongs to a told commission, and there is an ending |
| 5 | Relaxing | nothing has to be done in time |
| 6 | Singleplayer | fact |
| 7 | Management | money, stock, a store, a workshop that grows; light, so not among the first five |
| 8 | Atmospheric | a bay at night, seasons, water |
| 9 | Wholesome | tone of the story |
| 10 | Creative | own patterns, own shows, share codes |
| 11 | Sandbox | the open bay after the story |
| 12 | Casual | easy to begin, sessions of 15 minutes |
| 13 | Physics | flight, drag and burst of every star |
| 14 | 3D | fact |
| 15 | Colorful | what the pictures show |
| 16 | First-Person | bench and bay are seen through the maker's eyes |
| 17 | Emotional | grief, deafness, reconciliation |
| 18 | Controller | complete play with it |
| 19 | Indie | fact |

Left out on purpose: *Building*, *City Builder* (nothing is built in the town), *Management* in front
(players of tycoon games would be disappointed), *Multiplayer* and *Rhythm* (not in the game). The
exact names have to be checked in the wizard, which needs the login.

## Features to tick

- Single-player. Full controller support. Steam Achievements (32). Steam Cloud. Family Sharing is on
  by default.
- Not: Steam Leaderboards, Workshop, Trading Cards, Remote Play Together, captions, commentary. The
  build has none of them.
- Languages, interface only: English, Slovak, German, French, Spanish (Spain), Portuguese (Brazil),
  Polish, Czech, Simplified Chinese, Japanese. Subtitles and full audio stay empty: there is no
  speech.
- **The eight languages after Slovak were translated by a machine, and no native speaker has read
  them.** The page says so. Ask one for each before tagging it here; `docs/languages/` has the lexicon
  and the tone of each. A language that nobody has read can also stay untagged: the game has it anyway.
- Accessibility ([list](https://partner.steamgames.com/doc/store/accessibility_features)):

| Feature | Answer | What it stands on |
|---|---|---|
| Save Anytime | yes | saved after every move and on exit; a running show starts again |
| Custom Volume Controls | yes | all, music, sounds |
| Adjustable Text Size | yes | 80 to 150 percent |
| Color Alternatives | yes | patterns and names on every star |
| Camera Comfort | yes | the picture stands still, moves can be cuts (reduced motion) |
| Playable without Quick Time Events | yes | nothing needs timing, firing by hand is optional |
| Keyboard Only, Mouse Only | keyboard yes, mouse **not claimed** | the week was never played with the mouse alone |
| Playable at Your Own Pace | yes | no clock |
| Stereo Sound | yes | |
| Adjustable Difficulty, Narrated Menus, Surround, Contrast, Touch Only, Playable without Vision | no | not in the build |

## System requirements

What was measured: Windows 11, Ryzen 7 3700X, RTX 3070 Ti (8 GB), with other programs on the same
card all the time. What is a **guess** says so. No weaker card, no laptop and no Steam Deck has ever
run the game.

| Windows | Minimum | Recommended |
|---|---|---|
| OS | Windows 10, 64 bit (guess: only 11 was tried) | Windows 11, 64 bit |
| Processor | 4 cores with AVX2, Intel Core i5-6500 or Ryzen 3 1200 (guess) | 6 cores, Ryzen 5 3600 or Core i5-10400 (guess from 3 to 5 ms per frame on the 3700X) |
| Memory | 8 GB (measured: the game takes up to 1.6 GB in the largest show, 1.1 GB in the menu) | 16 GB |
| Graphics | 2 GB, Vulkan 1.2, GeForce GTX 1050 Ti or Radeon RX 560, quality Low at 1280x800 (guess) | GeForce RTX 2060 or Radeon RX 6600, quality High at 1920x1080 (guess from 5 to 7 ms per frame on the RTX 3070 Ti) |
| Storage | 500 MB (measured: 266 MB on Windows, 232 MB on Linux) | 500 MB |
| Sound | any stereo device | same |
| Notes | an SSD is not needed, the first start is slower without one (guess) | |

Linux: Ubuntu 22.04 or SteamOS 3, 64 bit, a Vulkan 1.2 driver, the rest as above. The Linux build is
made by CI on Ubuntu, but the exported program was never started anywhere.

Behind it, measured on 2026-12-23 with the end of the largest show (up to 59,784 lights at once), other
programs using 91 to 97 percent of the card:

| Quality | Size | Graphics card per frame | Video memory of the game |
|---|---|---|---|
| High | 1920x1080 | 4.6 and 6.9 ms | 881 MB |
| Medium | 1280x800 | 2.4 and 3.5 ms | 657 MB |
| Low | 1280x800 | 1.0 ms | 565 MB |

Before the page goes public somebody has to start the game on a card near the minimum. Until then
"minimum" is an opinion.

## Content survey

[Content survey](https://partner.steamgames.com/doc/gettingstarted/contentsurvey). It also makes the
age ratings.

| Question | Answer |
|---|---|
| Violence, gore | none |
| Sexual content, nudity | none |
| Strong language | none |
| Drugs, alcohol, tobacco | none shown in use; coffee and tea |
| Gambling, purchases in the game | none |
| Interaction between players, user content | none in the game. Share codes are text in the clipboard and go through whatever the player uses |
| Personal data | none collected, no account, no network beyond the Steam client |
| Description of mature content | "The story speaks about death, grief and losing one's hearing. Nothing of it is shown." |

**Photosensitivity.** The survey and the list of accessibility features have no field for it
(read on 2026-12-23). That is why the warning is the first paragraph of the description and not a
line at its end. The game asks before the first burst. Normal light stays at two flashes in a second
at most, photosensitivity mode at one, by our own count after WCAG 2.3.1
([plan.md](plan.md#flashes)). That is not a certificate, and the page says so.

### Content made with AI

Steam asks about AI "in creating content that ships with your game, and is consumed by players. This
includes content such as artwork, sound, narrative, localization, etc." and says that gains in
efficiency through such tools are "not the focus of this section" (content survey page, read on
2026-12-23, no date on the page). *Pre-generated* is "any kind of content that ships with your game
and is consumed by players that is created with the help of AI tools during development",
*live-generated* is content made "while the game is running".

- Pre-generated: **yes**.
- Live-generated: **no**. The game has no model in it and asks none.

Text for the field that customers read:

> **English.** Skybloom was made by one person together with an AI language model. The model wrote the
> program, and it wrote the scripts from which the 3D models, the textures, the sounds and the music
> are computed. No image, sound or voice generator was used, and no recordings or pictures by others.
> The texts of the story were written with the same model and translated by it. The pictures and films on
> this page come from the game and from the same scripts. Nothing is generated while you play.

> **Slovak.** Skybloom vytvoril jeden človek spolu s jazykovým modelom AI. Model písal program aj
> skripty, z ktorých sa počítajú 3D modely, textúry, zvuky a hudba. Generátor obrázkov, zvuku ani
> hlasu sa nepoužil, ani cudzie nahrávky či obrázky. Texty príbehu vznikli s tým
> istým modelom a on ich aj preložil. Obrázky a filmy na tejto stránke pochádzajú z hry a z tých istých skriptov. Počas
> hrania sa nič negeneruje.

The owner has to say whether "one person" is true and what part a person had in the texts before this
is sent. The typefaces are by others under the Open Font License, the engine and GodotSteam under MIT;
their licences are in the build.

| Content | How it is made |
| --- | --- |
| Models (town, workshop, people) | Blender scripts in `art/blender/` |
| Textures | numpy scripts `art/textures/` |
| Sounds and music | numpy script `art/audio/build_audio.py`, no samples |
| Texts, English and Slovak | written with an AI model, `locale/strings.csv`, `locale/story.csv` |
| Eight more languages | translated by an AI model, one file each in `locale/` |
| Code and shaders | written with an AI model |
| Capsules, logo, trailer | scripts in `store/` from the game and the same models |

## Pictures and films

Files without a folder of their own are in `store/pictures/`.

| What | Rule | File |
|---|---|---|
| Small capsule | 462x174, name almost fills it, readable at 120x45 | `store/small_capsule_462x174.png` |
| Header capsule | 920x430 | `store/header_capsule_920x430.png` |
| Main capsule | 1232x706 | `store/main_capsule_1232x706.png` |
| Vertical capsule | 748x896 | `store/vertical_capsule_748x896.png` |
| Demo capsules | the same sizes; "clearly indicate that the app is a demo" ([demos](https://partner.steamgames.com/doc/store/application/demos)) | `demo/` |
| Page background | 1438x810, quiet, optional | `store/page_background_1438x810.png` |
| Library capsule | 600x900 | `library/library_capsule_600x900.png` |
| Library header | 920x430 | `library/library_header_920x430.png` |
| Library hero | 3840x1240, no words, what matters within the middle 860x380 | `library/library_hero_3840x1240.png` |
| Library logo | transparent PNG, 1280 wide or 720 high | `library/library_logo_1280.png` |
| Client icon | 256x256 or 512x512, ICO or PNG | `icons/shortcut_icon.ico`, `icons/shortcut_icon_512.png` |
| Community icon | 184x184 JPG | `icons/community_icon_184.jpg` |
| Achievement icons | 256x256 advised, one done and one locked | `achievements/` |
| Event cover, event header | 800x450, 1920x622, only when an event is announced | `events/` |
| Screenshots | at least 5, 1920x1080 or larger, 16:9, no words added | `store/screenshots/` |
| Trailer | up to 1920x1080, 30 or 60 frames, over 5 Mbit/s, H.264 and AAC, sound at 44 or 48 kHz | `skybloom_trailer.mp4` (43 s), `skybloom_short.mp4` (15 s), `skybloom_demo.mp4` (20 s), not in git |
| Loops in the text | under 5 MB each, 15 MB together, at most 12 s, 1170 wide | `loop_heart.mp4`, `loop_show.mp4`, not in git |

Sizes from [standard assets](https://partner.steamgames.com/doc/store/assets/standard),
[library assets](https://partner.steamgames.com/doc/store/assets/libraryassets),
[community](https://partner.steamgames.com/doc/store/assets/community) and
[trailer](https://partner.steamgames.com/doc/store/trailer). "Old dimensions are no longer
accepted." Capsules hold artwork and the name, nothing else; the library hero holds no word at all
([rules](https://partner.steamgames.com/doc/store/assets/rules)).

The demo has a page of its own for its reviews. It needs "a trailer and at least five screenshots that
are specific to your demo content": `store/screenshots/demo/` and
`skybloom_demo.mp4` (20 s) show nothing but the first week.

### Screenshots, in this order

At least five, at least five of them for all ages, at least five marked as gameplay
([standard assets](https://partner.steamgames.com/doc/store/assets/standard),
[review](https://partner.steamgames.com/doc/store/review_process), blog of 2026-11-03). All of ours are
taken from the running game with its interface; all are fit for all ages.

| # | File | Shows | Alt text |
|---|---|---|---|
| 1 | `01_stars_in_the_shell` | the bench | Violet stars are swept into half a paper shell on a workbench |
| 2 | `02_the_heart_over_the_bay` | a commission in the sky | A pink heart of sparks over a dark bay, mirrored in the water |
| 3 | `03_midsummer_finale` | the end of a show, fired by hand | Violet, gold and green bursts fill the sky over the harbour |
| 4 | `04_anselm_asks_for_a_willow` | a customer | An old clockmaker at the hatch describes a golden willow |
| 5 | `05_the_programme_of_a_night` | planning | A pin board with shells along a timeline |
| 6 | `06_the_longest_night_on_the_ice` | winter | Red and white bursts light the frozen bay and the snow |
| 7 | `07_a_finished_shell` | wrapped shell and what to do with it | A paper shell on its stand, its customer waits behind it |
| 8 | `08_test_flight_over_snow` | a test | One round violet burst over snowy hills |
| 9 | `09_the_store` | buying | Shelves with jars of coloured stars, the chandlery boy behind the counter |
| 10 | `10_the_open_bay` | play after the story | A box with all shells made so far, one of them flies |
| 11 | `11_replay_from_the_water` | replay | The finale from a free camera low over the water |
| 12 | `12_he_never_takes_off_his_cap` | an answer | The teacher wipes a tear; someone on the pier has taken off his cap |
