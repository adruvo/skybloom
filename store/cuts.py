"""What is shown when: the trailer, the short cut and the loops, see trailer.py.

One bar of the show music lasts 3.333 s. Cuts lie on bars or half bars, and the great chord of
show_end.ogg, two bars after its start, falls on the largest volley.
"""

from dataclasses import dataclass, field
from typing import Dict, List, Optional, Tuple

BAR = 10.0 / 3.0


@dataclass
class Cut:
    """A piece of a take: from a mark the game set, some seconds before or after it."""

    take: Optional[str]
    mark: str
    after: float
    seconds: float
    loud: float = 1.0
    # A part of the picture, as a share of it, and where that part lies (0 to 1).
    closer: float = 1.0
    at: Tuple[float, float] = (0.5, 0.5)
    ring_out: float = 0.05
    sound_early: float = 0.0


@dataclass
class Music:
    """Layers of the show music with points (second, level) and when its close begins."""

    layers: Dict[str, List[Tuple[float, float]]]
    close_at: float
    level: float = 0.8


@dataclass
class Film:
    name: str
    cuts: List[Cut]
    captions: List[Tuple[float, float, str, bool]]
    music: Music
    card: Tuple[float, float]
    dark: float = 0.6

    @property
    def seconds(self):
        return sum(cut.seconds for cut in self.cuts)

    def placed(self):
        at = 0.0
        for cut in self.cuts:
            yield at, cut
            at += cut.seconds

    def words(self, caption, card):
        """Every layer of words: when, how long, its picture."""
        layers = [(at, seconds, caption(text, high)) for at, seconds, text, high in self.captions]
        return layers + [(self.card[0], self.card[1], card())]


HALF = BAR / 2
BEAT = BAR / 4

HOOK = [
    Cut("heart", "laid", -2.35, 3 * BEAT, loud=1.2),
    # Cut while the heart still glows: afterwards there would be only a dark sky.
    Cut("heart", "heart_burst", 0.05, 2 * BEAT),
]

TRAILER = Film(
    name="skybloom_trailer",
    cuts=[
        *HOOK,
        Cut("craft", "craft_ghosts", 0.8, HALF),
        Cut("craft", "craft_charge", -1.6, HALF),
        Cut("craft", "craft_close", -0.5, HALF),
        Cut("craft", "craft_fuse", -0.65, BEAT),
        Cut("craft", "craft_test", -1.3, BAR),
        Cut("people", "anselm_says_ASK", 2.8, 3 * BEAT),
        Cut("people", "casimir_says_ASK", 3.4, HALF),
        Cut("ada", "ada_thanks_says_MOVED", 0.2, 3 * BEAT),
        Cut("store", "store", 0.1, HALF),
        Cut("board", "board_full", -2.2, 3 * BEAT),
        Cut("ice", "at_84", 0.0, 3 * BEAT),
        # The chord two bars into the close and the widest volley are the same frame.
        Cut("show", "at_114", 0.55 - 2 * BAR, 5 * BAR),
    ],
    captions=[
        (0.15, 2.2, "What you lay in the shell", False),
        (2.6, 1.55, "is what opens in the sky.", False),
        (4.35, 2.4, "Stars, charge, paper, fuse. All by hand.", False),
        (10.9, 2.3, "Every shell is for somebody.", False),
        (21.85, 2.2, "Plan the whole night", True),
        (26.85, 3.2, "and light up the bay.", True),
    ],
    music=Music(
        layers={
            "show_air": [(0, 0.0), (0.6, 1.0), (26.4, 1.0), (26.8, 0.0)],
            "show_steps": [(3.8, 0.0), (4.2, 1.0), (13.2, 1.0), (13.9, 0.55), (19.6, 0.55), (20.0, 1.0), (26.4, 1.0), (26.8, 0.0)],
            "show_drums": [(19.6, 0.0), (20.0, 0.9), (26.4, 1.0), (26.8, 0.0)],
            "show_full": [(23.8, 0.0), (24.2, 0.9), (26.4, 1.0), (26.8, 0.0)],
        },
        close_at=8 * BAR,
    ),
    card=(38.6, 13 * BAR - 38.6),
    dark=1.2,
)

SHORT = Film(
    name="skybloom_short",
    cuts=[
        Cut("heart", "laid", -2.35, 3 * BEAT, loud=1.2),
        Cut("heart", "heart_burst", 0.05, 3 * BEAT),
        Cut("craft", "craft_ghosts", 0.8, BEAT),
        Cut("craft", "craft_charge", -1.4, BEAT),
        Cut("craft", "craft_close", -0.3, BEAT),
        Cut("board", "board_full", -2.0, BEAT),
        Cut("show", "at_114", 0.55 - BAR, 2 * BAR),
    ],
    captions=[
        (0.15, 2.2, "What you lay in the shell", False),
        (2.65, 2.2, "is what opens in the sky.", False),
    ],
    music=Music(layers={"show_air": [(0, 0.0), (0.4, 1.0), (4.8, 1.0), (5.2, 0.0)]}, close_at=5.0),
    card=(12.2, 2.8),
    dark=0.5,
)

# Only what is in the demo.
DEMO = Film(
    name="skybloom_demo",
    cuts=[
        Cut("demo", "demo_ghosts", 0.8, HALF, loud=1.2),
        Cut("demo", "demo_charge", -1.6, HALF),
        Cut("demo", "demo_close", -0.5, HALF),
        Cut("ada", "ada_heart", -2.6, BAR),
        Cut("people", "anselm_says_ASK", 2.8, 3 * BEAT),
        Cut("demo", "demo_board", -2.0, 3 * BEAT),
        Cut("demo", "at_54", 0.0, 2 * BAR),
    ],
    captions=[
        (0.15, 2.4, "Lay it by hand,", False),
        (5.4, 2.6, "see it over the bay,", False),
        (11.0, 2.3, "and fire the first night.", True),
    ],
    music=Music(layers={"show_air": [(0, 0.0), (0.4, 1.0), (13.0, 1.0), (13.4, 0.0)]}, close_at=4 * BAR),
    card=(17.2, 2.8),
    dark=0.8,
)

LOOPS = {
    "loop_heart": [Cut("heart", "laid", -2.6, 3.4), Cut("heart", "heart_burst", -0.3, 4.2)],
    "loop_show": [Cut("show", "at_112", 0.0, 8.0)],
}
