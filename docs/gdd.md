# Skybloom - game design

One line: you run a small fireworks workshop in a bay town, and whatever you pack into a shell
by hand is exactly what blooms in the sky.

Steam only (Windows, Linux, Steam Deck). Single player. Target price 11.99 USD, demo first.

## Why this game

- The craft-shop sim with customers is the strongest small-team format of 2026 on Steam
  (review counts read from the store on 2026-12-21): Dressmaker 24,492 reviews at 99%,
  ReStory 8,838 at 96%, Probably Stolen 10,431 at 97%.
- Fireworks have an audience and no craft-shop hit yet: Fireworks Mania has 2,964 reviews at 97%.
- Known competitors, none released with an audience: Hanabi Craft (announced, a sandbox with the
  same idea of placing stars in a shell), Firework Store Simulator (announced, retail focus),
  Fireworks Designer (announced, editor). Our difference: people. Commissions with feelings
  behind them, a town whose festival returns, and shows that you compose. The risk that one of
  them ships first is real, so the craft must simply be better.
- The three second clip: a hand lays a ring of stars in a half shell, cut, the ring opens over
  the water.

## Pillars

1. What you pack is what blooms. The burst is computed from the real position and type of every
   star. No canned effects, no "quality roll".
2. Hands first. Every step is touched, short and satisfying. Nothing is a menu that could be a
   gesture.
3. Every shell is for someone. A commission is a small story, and the answer is in the sky.
4. No fail state. A poor match gives a kind, honest reaction and less pay, never a game over.

## Loop

- Minute: read a wish, pack a shell (60 to 180 s), test it over the bay, adjust or deliver.
- Evening (10 to 15 min): two or three customers, buy supplies, one new thing unlocked.
- Week (45 to 60 min): the evenings end in a show night. Compose the programme from the shells
  you made, then watch or fire it yourself in front of the town.
- Season (4 of them, about 2 to 2.5 h each): new star families, bigger casings, a story chapter,
  and a festival. The last one is the Midsummer Festival that stopped twelve years ago.

After the last morning the bay is open, see [Open Bay](#open-bay). What the seasons take is in
[Length and money](#length-and-money).

## The shell

A shell is two half spheres. The bench shows the open half from above at an angle.

| Step | What the hand does | What it changes |
| --- | --- | --- |
| Casing | pick a size (3, 4, 6, 8, 12 inch) | star capacity, height, burst radius |
| Stars | lay stars by hand, brush along a ring, fill a layer, use n-fold symmetry | direction, speed, colour, effect of every point of light |
| Charge | hold to pour rice-hull charge up to a line | burst speed: tight and gentle or wide and hard |
| Close | press the halves together | mirrors the half, or joins two different halves |
| Wrap | turn the shell, lay paper strips | roundness: few wraps give a ragged bloom, many a perfect one |
| Fuse | cut the fuse to length | burst before, at, or after the top of the climb |

How the bench is built (decided while building milestone 1):

- Stars lie in three round layers (outside, middle, heart of the shell) or on a flat paper plate.
  Tools: tweezers (one star), ring template, cup (fills a layer), moulds for a heart, a star,
  a spiral and two letters as the weeks go on. Every tool can repeat a stroke 1 to 12 times around the bowl.
- Any step can be undone and redone, and a finished shell can be opened again until it is handed
  over.
- A test over the bay costs nothing and uses no stock. Reason: the game teaches through looking;
  a price on looking would teach people to stop. Stock is used when the shell is handed over.
- Amber and white peony stars and 3 inch casings are topped up every evening, so nobody can
  run out of money and be stuck (pillar 4).
- Stars lie in a wooden case, tools on a leather roll, layers on a brass gauge that shows the shell
  cut open, repeats on a wheel with beads. The hand takes them from the bench with mouse, stick or
  keys; there is no list. Every family has its own form (cube, ball, barrel, rod, chip, cross), so
  the hand tells stars apart before the eye reads the colour. Reason: columns of buttons and
  spinner lists made the craft feel like a form.
- One hint at a time. `BenchCoach` names the next thing worth knowing and is silent once it was done
  often enough; it remembers that in the save. A tip that nobody takes is dropped after a few shells
  and makes way for the next. Reason: a row of key hints is read by nobody.
- A star drops, bounces once and nudges its neighbours, with a note that climbs along a ring; a
  full ring rings. After a short rest a slate behind the bowl draws the bloom in chalk. Before the
  charge is in, it only says colour and shape: size and height are not decided yet.
- The telephone on the bench calls the store, the red book is the notebook, the tin takes back what
  is in the bowl. Reason: wishes name colours the shelf does not have
  yet, and walking back an evening would be a punishment.

- A line under the chalk bloom shows the shares of the colours in the shell and says in words how
  well they get on. Reason: contrast is a tool the player should learn, and a result after the launch is too
  late to learn it from.
- A figure on the plate can be turned over before closing, so it reads from the ferry.
- Some customers bring an old shell with a gap: its stars stay, the gap is the work. Some bring a
  tin: only what is in it may be used. Nothing is charged for either.

Star position p in the unit ball gives velocity v = normalize(p) * |p| * speed(charge, size),
plus scatter that wraps reduce. Rings stay rings, a heart stays a heart, an inner layer becomes
the pistil. Small shells from the notebook can lie in a big one from season three on and open
after it.

Star families (each with brightness, burn time, drag, tail, end effect): peony, chrysanthemum
(tail), willow (long gold), glitter, crackle, strobe, comet, colour change (two or three
stages), ghost (late ignition), falling leaves, crossette (splits), whistle, silver rain,
ember. Colours: red, orange, amber, gold, lemon, green, teal, blue, violet, pink, silver, white,
five pastels and two deep ones. Good blue is expensive and late, as in reality.

## Wishes

Customers never name a recipe. They say what they want to feel. Each wish holds 2 to 5 traits
the analyser can measure from the finished shell:

palette share, warm / cool, shape (ball, ring, double petal, heart, star, spiral, letter-like
flat figure, free), size, duration, softness (speed, tail, end effect), loudness, density,
symmetry, surprise (change over time), contrast.

Some wishes ask for something else than traits of one bloom: an exact number of lights, a height, a
figure that reads from behind, likeness to a shell on a photograph, two shells that meet in the
sky. They are measured from the bloom in the same way.

A ball inside a ball counts as one from about one star in twenty-four inside the outer one, whoever
was laid first. It is still round, so it also answers a wish for a ball.

The edge of a wish is hard. What the card shows as the limit is the limit: "nine lights" are nine, and
80 m are not 79. Who is outside by very little hears a sentence of its own for it ("nearly a door"),
and is not paid for a hit. Somebody is moved only when every part was met, and no line of praise names
a part that failed.

A shape is read in every casing and at every charge alike. A ball needs stars on all sides, a spiral
has to go round and a flower needs all its petals; who drew half of one has drawn something else. The
slate over the bench says a word only when it is sure of it: the same shape at a light, a middling and
a strong charge. Before that it only shows the picture.

The card of the test flight lists what this wish asks, nothing else: the measured value, the limit
beside it and a mark. The customer's slip after the launch repeats the same numbers.

How long a shell stays is read from the light of all its stars together, with their average burn:
two shells that look alike get the same words, also when one has a grain more charge.

The analyser works on the simulated bloom, not on the recipe, so any road to the result counts.
After the launch the customer reacts trait by trait in plain words. The notebook records what
each word meant once it was discovered ("quiet" = no crackle, no whistle, low charge).

Reward: money, reputation, the next page of that person's story, sometimes a keepsake for the
workshop that also has a use (thirteen of them, see `src/data/keepsakes.gd`).

### What is different at the bench

Twenty commissions of the middle would be a colour and a size without something of their own, so
each has one small thing at the bench that no other has (`BenchTwist`, `BenchHelper`). It is said once
by the customer and once by the hint, at the step where it matters.

| Commission | What is different | What it asks of the hand |
|---|---|---|
| The Wall Is Thirty | only a little of Holm's powder | width from the casing |
| Half a Loaf | a mouse has eaten round holes | patch without a trace |
| The Plan for Snow | Pim throws a star in after every stroke | his count, too |
| Icebreaker | the locker of the ferry, one box of it warm | leave something out |
| Forty-Seven Lists | nothing but the hand | a number that divides by nothing |
| R | the brass mould ends before the leg does | finish it by hand |
| Salt and Pepper | Ines adds a spoonful of powder | plan for it or take it out |
| The Drawer with the Invoices | a kitten takes a star | count again |
| The Midsummer That Did Not Come | one half is whole and Ilse's | pack the other |
| On a Long Lead | six dogs hear the powder | read their ears |
| Willow, Winter Coat | your own first willow flies beside it | same casing, same fuse |
| Not for Me | Torvald's hands on the slate | a size between two hands |
| Any Other Business | drawn from the other side of the table | turn it round |
| One Letter | the lamp is out, Anselm holds his | find the line in a circle of light |
| Ninety-Nine Chairs | the first thirty-five are laid | sixty-four more, inside |
| What Is Left | Marta lays every other star | one sweep mixes four kinds |
| For People Who Go to Bed Early | the fuse is cut, and short | casing and charge decide the depth |
| In Place of the Chain | five stones that have to go in | corners before lines |
| Four Points | the wheel has lost its four | two and two across |
| The First Minute | wrapped in ten of Klara's lists | turn and read |

## Show night

A timeline of 60 to 120 seconds with 3 to 7 mortar positions. Drag shells on it. Rules the town
actually feels, shown live as one curve of excitement:

- contrast between neighbours beats repetition,
- silence before a big break counts,
- a colour theme held for a passage, then broken, counts,
- the finale must top the peak so far,
- overlapping too much washes out (brightness budget); in the finale the budget is more than
  three times as large, because a full sky is what the town came for,
- a full sky counts: at least 36 shells bursting in the last ten seconds.

The board never refuses in silence. What does not fit where the hand is, is faded and crossed out
before the click, and a click says why at the place: "Too loud for the first minute.", "This mortar
is still loading." The quiet part of a night lies in another light. A passage can be repeated: drag
over the curve, or press the key at its beginning and at its end, then lay it as often as there is
room; it goes up whole or not at all. The photographs can be sifted by colour, sound, length, size
and figure, all at once.

Two ways to run it: sit with the crowd and watch, or stand at the board and fire by hand on the
beat for a bonus. When three of four shells of the last ten seconds were on time, the harbour answers:
after the last spark the crew sends up one soft gold willow and a boat sounds its horn; when all of
them were, three willows and every boat. It makes no noise that a quiet night forbids, it is worth
neither points nor money, and the result says nothing to those who did not get it. A replay shows it
too, because it follows from the presses alone. An optional show can be left out; the week goes on. After it
the night can be seen again from anywhere, see [Replay](#replay).

The first show is 60 seconds long with 3 mortar batteries. An entry on the line of time is one
shell or a volley of 3 or 5 of the same design side by side. Up to 44 entries and 120 shells fit
in one night. Besides the shells of the week the town lends three small plain ones (red, silver,
gold) and two in colours nobody else has (teal, violet). A battery needs 1.5 s to reload. Reason for volleys and town stock: with 24 single shells
at most three burned at once and the first show was no high point. Everything is still placed by
the player; one press fires a whole volley. Firing by hand has a wide window and missing costs
nothing: the fuse lights by itself.

### Replay

Every show can be seen again right after it, and every kept one at any time: stop, turn time back
and forth, four speeds down to a tenth, and a camera that flies over the bay (keys, mouse, pad),
from the water up to 170 metres. Two kinds of photographs, saved as PNG in the pictures folder:
what is on the screen, and a long exposure of 2.6 seconds in which every spark draws its whole way.
Fired by hand, the replay keeps what the hand did early or late.

## Open Bay

The menu offers it once the story has ended, and a new story takes nothing away from it. Nobody
waits, nothing runs out, nobody pays.

- **The box** holds every shell of the story and up to 120 own ones. Picking a photograph sends the
  shell up beside the board. A shell can go back on the bench, get another of 60 names, be thrown
  away, or become a code.
- **Shows**: six launch places, 30 to 120 seconds, 3 to 7 mortars, four seasons. Up to 40 are kept.
- **The shows of the story** hang on the same page exactly as they were played: programme, place,
  length, mortars, weather, score, and what the hand did early or late. They can be watched, sent as a
  code and hung on the board, and take no room from the 40. Playing an evening again replaces its
  show; one that was left out is not there. The notebook lists them during the story. Shows played in
  a version before this one are gone except for the last, and the page says so.
- **Theme of the week**: 26 of them, spoken by the people of the town, one for each week of the
  real calendar and the same for everybody. Meeting it is said in a line. Nothing is lost by
  leaving it alone.
- **Codes**: one line of text for a shell (under 4000 letters even when it is full) or a whole show
  with its shells. The friend sees the same bloom, spark by spark. Codes go through the clipboard,
  no account and no server. A code is checked as if an enemy had written it
  ([architecture](architecture.md#share-codes)).

## People and story

Lantern Bay: harbour town, wooden houses, a pier, a lighthouse, hills behind. You take over the
workshop of your grandmother Ilse, who stopped making shells after the festival twelve years
ago. 15 recurring people (fisher, schoolteacher, twins, baker, widower, ferry captain, the rival
from the city, the mayor...), 5 to 7 visits each with their own small arc, about 80 commissions,
4 shows for the story plus 8 optional ones. Tone: warm, funny, sometimes sad, never cruel.
Ilse's burnt notebook is rebuilt page by page; its pages are star recipes and the reason she
stopped.

## Progress

Money buys casings, stars and twenty-two things that stay (`src/data/goods.gd`), of three kinds:

- *comforts* make the workshop a place to sit in (geranium, kettle, ship's lamp, rug, radio, a model
  of the ferry) and help with nothing;
- *machines* change how the hands work, one every few weeks until the last ones, and the handwork
  gets shorter with them: a scale that stops the charge at a mark, a press that closes at one touch, a
  winder that wraps in one turn, a rack that sends every test flight up beside the one before it, a
  glass that slows the test flight, a motor that brings the bowl round under the cup, a belt that
  wraps while the shell closes, a cup that lays two kinds turn about, a clock that cuts the fuse to
  the top. With belt and clock a shell goes from the charge to the test flight in one touch, and both
  steps can still be opened by hand. The sixth and the seventh mortar are for the shows;
- *gifts* change what the town looks like, every evening and in every show: lamps on the water, lit
  boats, a bandstand, a carousel, and for the last weeks a lamp-lit way up to the castle ruin.

None of them is a percentage. Machines and gifts are only sold to somebody with a good name, so
the good name opens something. All of them cost 11735 crowns, more than the best season
brings in: everybody chooses between their own hands and the town.
Moulds, tools, people and places to launch from (beach, pier, boat, hill, lighthouse, castle ruin)
come with the story, and better mortars from people who build them. Reason: a mould that had to be
bought first would only stand between the player and a wish that asks for it. Everything has a place
in the workshop: every kind of star that was bought gets a jar on the wall, casings lie on the low
boards, moulds hang on the left wall, and what people leave stands on the side table or hangs by the
hatch. There is no abstract upgrade list.

A shell pays between 70 and 105 percent of what was promised, a show between 50 and 85 percent of
its fee, plus up to half of that for firing by hand and for keepsakes. Reason: with 45 to 135
percent a good player was on the way to 7000 crowns at the end of season two, with nothing to spend
them on, while a poor one could hardly buy the next bag. Now the worst answers still pay for all
parts (`content_test.gd` proves it), and the best ones pay for the parts and everything
that stays, one after the other, up to the last week.

The store is a wall of shelves. You walk along it, look at a jar, take it, and it lands in the crate
that Rasmus carries along. Reason: a list with buttons sold the same goods and told nothing.

The telephone on the bench rings when a wish needs a colour or a noise nobody has a bag of, and the
store opens at that jar (`Errand`). Whoever comes through the door with the thumb still on the
button buys nothing for the first second. Reason: in the review a player had a wish that could not
be met with what lay on the bench and was not told, and another one had bought a bag by accident.

### Length and money

From the log of `tools\autoplay.cmd 1280x800 story`, one run without a stop: a bot that gives the best answers, buys all
seventeen things that stay and fires every show by hand. Crowns at the end of each evening, the fourth one is
the show night. A second run at 1920x1080 ends within 50 crowns of it.

| Week | Evening 1 | Evening 2 | Evening 3 | Show night | Show, of 100 | Bot plays for |
| --- | --- | --- | --- | --- | --- | --- |
| 1, First Light | 127 | 144 | 185 | 363 | 83 | 8.4 min |
| 2, The Wall Is Thirty | 357 | 244 | 313 | 498 | 82 | 9.7 min |
| 3, The Boats Come In | 365 | 256 | 361 | 626 | 84 | 9.4 min |
| 4, Winter Fair | 503 | 252 | 380 | 664 | 86 | 9.7 min |
| 5, Quieter Than a Door | 493 | 385 | 224 | 533 | 87 | 9.7 min |
| 6, Longest Night | 244 | 351 | 392 | 830 | 87 | 9.4 min |
| 7, The Night Without a Light | 200 | 406 | 630 | 1028 | 87 | 9.2 min |
| 8, Twelve Strokes | 619 | 276 | 452 | 875 | 79 | 7.9 min |
| 9, The Hill | 858 | 1036 | 341 | 1111 | 89 | 10.0 min |
| 10, Each Boat Once | 1296 | 294 | 262 | 742 | 89 | 12.4 min |
| 11, The Old Programme | 946 | 1076 | 1307 | 1854 | 96 | 10.5 min |
| 12, Midsummer | 567 | 805 | 591 | 1785 | 85 | 12.8 min |

- There is something to save for up to the last week. The bot has the carousel in week ten, and the
  lamps up to the castle after the first evening of week twelve; 591 crowns are left before midsummer.
  A player who misses some wishes has to choose between them.
- The bot needs two hours, knows every answer and reads nothing. What a person needs is an
  estimate, nobody has measured it: 36,500 words of story, hints included, at 180 a minute are up to
  200 minutes; 78 shells at 2.5 to 4 minutes with one or two tests, 195 to 310; twelve programmes at
  5 to 10 minutes, 60 to 120; the shows themselves and the store, 60. Together about 8 to 11 hours.

## Look and sound

- Dusk and night. Deep blue-green bay, warm lamplight in the workshop. Hand-made, slightly
  stylised 3D: soft bevels, painted textures, no low-poly look, no grey boxes. Things have real
  proportions; people have large heads and eyes. Reason: a face has to be read from three metres
  and every person known by the outline.
- The weather follows the story. It begins to snow when the twins have seen their shell; snow lies
  from the winter fair on; from the week in which the ferry stops there is ice on both sides of the
  channel, broken towards the middle, where the water still shows the fireworks.
- The camera stands still. It moves only to go from one view to another; a burst never shakes it.
  Reason: people who play for a quiet evening get motion sick from a moving picture.
- Whoever has had a shell turns round before one of three views: the bay, the town, the lighthouse.
- Fireworks are the hero: HDR stars, tails, smoke lit by the burst, light falling on houses,
  water and faces, reflection in the water, sound arriving after the light by real distance.
- Workshop sounds: paper, grain, wood, twine. Music: sparse piano and strings that answers the
  show. Models, textures, sounds and music are made by our own tools and listed for the Steam AI
  disclosure; the four typefaces are free ones, their licenses lie next to them.

## Accessibility

Photosensitivity mode (softer light that swells instead of flashing, no strobe, nowhere more than
3 flashes a second), asked about before the first firework of the first start, reduced motion, colour
names and patterns on all stars on the bench and in the interface for colour-blind play, UI scale,
full rebinding, hold or toggle, no timed input required anywhere, full controller play on the bench,
an easy to read typeface (Atkinson Hyperlegible, made for low vision; we do not claim that it helps
with dyslexia).

## Achievements

Thirty-two, listed with their words in `store/achievements.csv` and judged by `Feats`. They follow
what the game is about: the seasons, a figure drawn by hand, a shell for the ferry, a night of one's
own, a code sent by post. No counters, no leaderboards, nothing for hours of the same, and nothing
that a wrong answer closes for good: every one about a shell or a show can also be had in the open
bay, which stays when a new story begins.

## Performance budget

1080p60 on Steam Deck class hardware at medium, 1440p144 on a mid-range PC. A finale of 60
overlapping shells with 60,000 visible stars, each with a tail, under 6 ms GPU on an RTX 3070 Ti
and under 1 ms CPU.

## Demo

Week one: evening 1 Marta (baker) and the twins, evening 2 Edvin (fisher) and Ada (teacher),
evening 3 Anselm (widower) and Ines (ferry captain), evening 4 the show.

First week complete (6 commissions, first show), about 60 minutes. Then a letter says that the
demo ends here and how it goes on, while the shells of the week go up once more. The open bay is
there with three star families (peony, chrysanthemum, willow) and the tools of the first week, five
themes, and codes from friends work, whatever is in them. The story is saved at the next evening,
so the full game goes on exactly there; its own open bay waits for the end of its story, and what
was made in the demo is then in the box.
