# Release

Everything the owner has to do so that Skybloom can be bought on Steam, in order. Texts, tags and
answers to copy are in [store-page.md](store-page.md), pictures in `store/pictures`, films come from
`python store/trailer.py`. Dates of campaigns are in [marketing.md](marketing.md).

Rules and dates were read in the Steamworks documentation on **2026-12-23**. Pages behind the login
were not read, so a button may have another name than here. Nothing below has been done yet: there is
no account, no app id, and no build has been uploaded.

## What is sold

One premium game, 11.99 USD, for Windows and Linux (Steam Deck runs the Linux build). A free demo as
an app of its own: the first week. No purchases in the game. No DLC. No leaderboards.

## Shortest possible calendar

| Step | Takes at least |
|---|---|
| Account, tax and bank papers checked | 15 to 30 days ([onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding)) |
| From paying the fee for the app to its release | 21 days (same page) |
| Page under review | 3 to 5 working days, hand it in 7 before you need it ([review](https://partner.steamgames.com/doc/store/review_process)) |
| Page public as "coming soon" before release | 2 weeks |
| Build under review | up to 12 working days (Steamworks blog, 2026-11-03) |
| Price under review | 1 to 2 working days |

These run partly side by side; two months are a realistic least. The plan is longer on purpose,
because the page needs time to collect wishlists.

## 1. Account

1. Register at https://partner.steamgames.com with the Steam account that shall own everything. Use
   the legal name of the person or company that gets the money.
2. Sign the agreements, enter bank account and tax data, prove your identity.
3. Pay the fee of 100 USD for one app. It comes back after 1,000 USD of adjusted gross revenue
   ([fee](https://partner.steamgames.com/doc/gettingstarted/appfee)). The 21 days start here.
4. Turn on Steam Guard with the mobile app. After a change to it some actions are locked for 3 days.
5. Under Users & Permissions make a second account only for uploads, with "Edit App Metadata" and
   "Publish App Changes To Steam" for this app and nothing else.

## 2. The app

1. Create the app "Skybloom", type Game. Write down its **app id**.
2. Before anything is public, search the name on Steam and in the trademark registers of the EU and
   the US. Only a web search was done for it, no legal check.
3. App Admin > Installation > General: launch options
   - `Skybloom.exe`, Windows, 64 bit
   - `Skybloom.x86_64`, Linux + SteamOS, 64 bit
4. SteamPipe > Depots: one for Windows, one for Linux, each limited to its system, language "all".
5. Associated Packages: put **both** depots into the store package, the developer comp package and
   the beta package. A forgotten depot is the usual reason for an empty install.
6. Supported systems: Windows and Linux. Leave macOS off.
7. Upload `store/pictures/icons/shortcut_icon.ico` (client icon) and
   `store/pictures/icons/community_icon_184.jpg` (community icon).
8. **Publish.** Every change in App Admin is only a draft until the Publish tab has been used.

## 3. Ids into the repository

| File | What goes in |
|---|---|
| `src/data/game_config.gd` | `STEAM_APP_ID` = app id of the **full game**, for the demo too. The demo's button to the full game appears by itself then |
| `ci/steam/app_build.vdf`, `depot_windows.vdf`, `depot_linux.vdf` | 1000000, 1000001, 1000002 |
| `ci/steam/app_build_demo.vdf`, `depot_demo_windows.vdf`, `depot_demo_linux.vdf` | 1000010, 1000011, 1000012 |

Ids are not secret. Passwords and `config.vdf` are and never go into git.

## 4. Achievements, statistics, cloud

**Achievements** (Stats & Achievements). The api names have to match letter by letter:

| Api name | Name EN / SK | Description EN / SK | Pictures |
|---|---|---|---|
| `ACH_FIRST_BLOOM` | First Bloom / Prvý kvet | Deliver a shell and see it open. / Odovzdaj guľu a pozri sa, ako sa otvorí. | `store/pictures/achievements/ACH_FIRST_BLOOM.png`, `..._locked.png` |
| `ACH_FIRST_SHOW` | The Whole Bay / Celá zátoka | Finish your first show. / Dokonči prvé predstavenie. | `store/pictures/achievements/ACH_FIRST_SHOW.png`, `..._locked.png` |

Two are few for a game of this length. More would need code first. Do not create
`stat_shells_launched`: the constant exists, but the game never writes it.

**Cloud** (Application > Steam Cloud), files without code:

| Field | Value |
|---|---|
| Quota | 10 MB and 10 files for each player |
| Root path | `WinAppDataRoaming` |
| Subdirectory | `Skybloom` |
| Pattern | `save.json`, not recursive |
| OS | all |
| Root override | Linux: `LinuxXdgDataHome`, no other change |

Only `save.json`. Settings belong to the machine, `.bak` and `.corrupt` are spare copies. Tick
"developers only" while you test and take it off before release. Test it once from Windows to Linux
and back; this has never been tried.

**Controller** (Steam Input): choose "gamepad" as the default template and state full support.

Publish again.

## 5. The first build

On the machine that has the repository:

1. `tools\fetch_godotsteam.cmd`, then start the game with Steam running and logged in. The log has to
   say `Platform: steam`. Then `tools\steam_check.cmd`; the names at the top of `tools\steam_check.gd`
   are those of Valve's test app, change them to ours first.
2. `tools\lint.cmd`, `tools\run_tests.cmd --headless`, `tools\coverage_report.cmd`: all green.
3. `tools\export.cmd` and `tools\export.cmd demo`. Next to each program must lie the GodotSteam
   library and `steam_api64.dll` or `libsteam_api.so`.
4. `python tools/check_exe.py build/windows/Skybloom.exe` compares icon, name and version.
5. Download steamcmd from Valve
   (https://partner.steamgames.com/doc/sdk/uploading) into a folder of its own and log in once by
   hand; it asks for the Steam Guard code:

```
steamcmd +login <upload account>
steamcmd +login <upload account> +run_app_build <repository>\ci\steam\app_build.vdf +quit
```

6. SteamPipe > Builds: set the new build live on a branch "beta" with a password. `SetLive` in the
   files stays empty: the default branch is only ever changed by hand.
7. Install from the Steam client on Windows and on Linux or a Deck. Play at least five minutes, check
   the overlay, an achievement, the cloud, and leave with the menu's own Quit. Valve's checklist
   wants this within the last seven days before a release.
8. Then set the same build live on **default**. The review looks at that one.

A released app asks for a confirmation on the phone when default changes. Uploads from CI are not
set up; they would need the upload account's `config.vdf` as a secret.

## 6. The store page

1. Basic info: name, developer, publisher, genres Simulation and Casual (Indie as well),
   single-player, release date shown as "Q4 2027" or "to be announced".
2. Texts in English and Slovak from [store-page.md](store-page.md). A native speaker reads both first.
3. System requirements, languages, accessibility: tables in the same file.
4. Tags with the Tag Wizard. They are published apart from the page.
5. Content survey, with the AI section. Read our answer, correct what is not true, then send it.
6. Support: an e-mail address or page that you read. Players and Valve both see it.
7. Pictures: `store/pictures/store` into Store Assets, `store/pictures/library` into Library Assets,
   `store/screenshots` in the order of the file. Mark all as suitable for all ages and as gameplay.
8. Trailer `skybloom_trailer.mp4`, category gameplay, all ages; `skybloom_short.mp4` second. The
   conversion takes hours, and the game cannot be released while it runs.
9. Loops and pictures into "About this game", each with its alt text.
10. **Watch the trailer with sound before you upload it.** Nobody has listened to it yet.
11. Preview the page, tick the checklist, "Mark as ready for review". After the approval press
    publish yourself: from then on wishlists count.

Never on a capsule: scores, awards, prices, "wishlist now", another product
([rules](https://partner.steamgames.com/doc/store/assets/rules)).

## 7. Price

1. Packages > the store package > pricing: 11.99 USD, then "suggested prices" for all other
   currencies. Look at EUR, GBP, PLN, CZK and TRY once with your own eyes.
2. Hand it in. It has to be approved before the build can be released.
3. Launch discount: 10 % for 7 days. Set it **before** release, it cannot be added later. After the
   release and after every discount 30 days have to pass before the next one; the big seasonal sales
   are free only from the pause between discounts. From 20 % on Steam writes to everybody with the
   game on their wishlist.
4. The price cannot change in the first 30 days.

## 8. Demo

1. Associated Packages & DLC > Add Demo. It gets its own **app id**, depots, launch options
   (`SkybloomDemo.exe`, `SkybloomDemo.x86_64`), packages, build and review
   ([demos](https://partner.steamgames.com/doc/store/application/demos)).
2. Ids into the `*_demo*.vdf` files, export again, upload with `app_build_demo.vdf`, test as above.
3. **No achievements** in the demo app; Valve advises against them. The game then simply gets a "no".
4. **Cloud**: a cloud shared with the full game works only when the full game is out. Until then leave
   it off. On the same computer the save carries over by itself, both use the same folder.
5. The demo page may stay hidden behind the full game's page. If it gets its own, it needs five
   screenshots and capsules that say it is a demo. Those are not made.
6. After the demo is out, publish the page of the full game once more so that the button appears.
7. Within 14 days you can send one message to everybody who has the game on the wishlist. Send it
   only when the demo has run a few days without a fault.

## 9. Next Fest

One festival per game, ever. The page and a demo have to be public, the game not yet released.

| Festival | State on 2026-12-23 |
|---|---|
| February 2027 | cancelled by Valve |
| June 2027 | 14 June 10:00 to 21 June, Pacific time |
| October 2027 | planned, no dates; expected early in 2027 |

Dates for June ([page](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027)):
register by **25 April**, 23:59 Pacific; 3 May trailers are taken from the page; 10 May demo ready to
be in the press preview; 24 May last day to hand the demo in for review; 3 June press preview.

The plan says October. Take June only if people outside have played the demo before the end of April.

## 10. Steam Deck

After a build has passed its review: app landing page > Technical Tools > Steam Hardware
Compatibility Review. It takes about a week. Demos are not reviewed.

| Valve asks for | State |
|---|---|
| everything reachable with the default controller layout | played through by a script, never by a hand |
| controller signs that fit | in the build |
| text entry with the controller | nothing to type in the game |
| 1280x800, 30 frames a second | layout checked at that size; speed **never measured on a Deck** |
| smallest letters 9 pixels, better 12, at 1280x800 | compare `tools\autoplay.cmd 1280x800` |
| no warnings, no launcher | none |

Borrow a Deck before you hand it in: play the first week, a show of the last week, sleep and wake.

## 11. Release

Two weeks before, the date can no longer be moved without writing to Valve.

1. Version in `project.godot` and in both Windows presets of `export_presets.cfg` (`file_version`,
   `product_version`; a test compares them). 1.0.0 is what the store gets.
2. A save from the last public version loads. Add it as a fixture for the tests.
3. A person has played the story from beginning to end. Nobody has yet; the length "8 to 11 hours" is
   an estimate and stands nowhere on the page.
4. Export, upload, beta branch, test on Windows and Linux, default, "ready for review". Hand it in
   three weeks before the date.
5. Both checklists on the landing page are green, price and discount approved, trailer converted.
6. Avoid the seasonal sales (2027: 18 to 25 March, 24 June to 8 July, autumn not announced).
7. On the day press **Release** yourself, at about 10:00 Pacific time. It does not happen on its own.
8. Buy a copy with another account, install it, play five minutes.
9. First week: read every discussion and review once a day. Fixes go to beta, then default.
   Write an update note for each.

Capsules may carry other text for an update only through an artwork override with an end date.

## Before every later version

`tools\lint.cmd`, `tools\run_tests.cmd --headless` and `tools\coverage_report.cmd` are green,
`tools\screenshots.cmd` was looked at in all sizes, the version is raised, the exported program was
started by hand on every system.

## Technical notes

- The demo is the same project with the feature `demo`. The game asks `is_full_game()`.
- GodotSteam 4.24 is not in git, because it holds Valve's libraries; the pinned release is fetched by
  `tools\fetch_godotsteam.cmd`. Reasons, licences and checked calls: [steam-integration.md](steam-integration.md).
- No `steam_appid.txt`: the adapter passes the id, and keeps Steam's own when Steam starts the game.
- Without Steam, with `--no-steam` or `NO_STEAM=1` the game runs with `NullBackend`.
- `Platform.backend.open_store_page()` opens the page in the overlay or the browser. Rich presence is
  in the adapter, but the game sets none; leave that page in Steamworks empty.
- Export templates for 4.7.2 have to be installed. CI installs them itself.
