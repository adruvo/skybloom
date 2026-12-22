# Decision: why Skybloom

Date: 2026-12-22. Market data and method: [research.md](research.md).

## Decision

Build Skybloom, a fireworks workshop craft sim with customers and composed shows. Steam only
(Windows, Linux, Steam Deck), single player, 11.99 USD, free demo before launch.

## Reasons, from the data

1. **The format sells for small teams.** Crafting, shop and cozy sims with a tactile core reach
   thousands of reviews at 95 %+: Dressmaker 24,542 (99 %), Probably Stolen 41,016 (95 %),
   ReStory 8,853 (96 %), Strange Horticulture 15,231 (94 %), Potion Craft 38,639 (92 %).
2. **The theme is proven and free.** Fireworks Mania still sells five years after launch
   (7,625 reviews, 97 %, 500k-1M owners) and is a sandbox without customers, story or shell
   building. The announced fireworks titles have no audience yet.
3. **The hook reads in five seconds.** A hand lays a ring of stars in a half shell, cut, the
   same ring opens over the water. This is the trailer's first shot and the capsule image.
4. **A premium look is reachable for a tiny team.** The sky is lit by simulation (tens of
   thousands of GPU-driven stars, real glow and reflection), not by hand-made assets in volume.
   The town and workshop are a small fixed set that can be polished to the last prop.
5. **Controller and Steam Deck fit.** Every craft step is a short gesture that maps to a stick
   and triggers; a session is a commission or a show night, good for handheld play.

## Scope chosen to be finished at 100 %

Four seasons of story in a single bay town, about 8 to 10 hours, then Open Bay (free mode). No
second town, no multiplayer, no editor sharing beyond share codes. What is not finished is not
in the build; the open list is [plan.md](plan.md).

## Revenue scenarios

Net to the developer = copies x 11.99 x 0.40 (method in research.md).

| Scenario | Reviews | Copies (x30) | Net |
|---|---|---|---|
| Weak launch | 300 | 9,000 | about 43,000 USD |
| Comparable median (Fireworks Mania level) | 3,000 | 90,000 | about 430,000 USD |
| Breakout (ReStory level) | 9,000 | 270,000 | about 1.3M USD |

Break-even is the Steam Direct fee (100 USD) plus the owner's time; even the weak case pays it.

## Risks and what we do about them

| Risk | Answer |
|---|---|
| An announced fireworks game ships first (Hanabi Craft has the same star-placing idea). | Our difference is people, commissions with feelings and composed shows. The craft must also simply feel better: tested by watching the burst match the shell exactly. |
| Cozy games need a warm, cohesive look; a cheap look kills the capsule. | Art bible ([art-bible.md](art-bible.md)), screenshot review against Dressmaker, Tiny Glade and Unpacking at every milestone. |
| Flashing light and photosensitivity. | Flash limit measured in the bench, reduced-flash option, warning on first start. |
| Short length for 11.99. | 8 to 10 hours plus free mode is above the comparables' median length at this price. |

## Kill and pivot criteria

- Store page live for 3 months with under 2,000 wishlists: rework the capsule, trailer and hook
  before building more content.
- Demo median playtime under 15 minutes or below 30 % of players finishing the first commission
  (Steam demo stats): fix onboarding before Next Fest.
- Under 7,000 wishlists one month before the planned launch: move the launch date, not the scope.
