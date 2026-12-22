"""A head that can act. The skin is one mesh laid in loops around the eyes and the mouth on a
smooth form (figures.form), so every expression is a movement along the face and not a new face.

What the game finds by name: Head (turns; shape keys Blink, Wide, Smile, Open, Round, Sad),
EyeL/EyeR (look at things), BrowL/BrowR (move). Hair, caps and glasses hang on the head."""

import math

import numpy as np
from mathutils import Vector
from mathutils.geometry import delaunay_2d_cdt

import kit
from figures.clay import attach, ball, clay
from figures.form import Form, angles, ease, ways

SPOKES = 44
EYE_RINGS = 7
MOUTH_RINGS = 9
LIP_RINGS = 4
LID = 0.0021
# Degrees between two entries of the table hair is laid on.
NET = 3
SHAPES = ("Blink", "Wide", "Smile", "Open", "Round", "Sad")
RED = (0.95, 0.52, 0.44)
SHADOW = (0.72, 0.5, 0.46)
LINE = (0.72, 0.47, 0.4)


class Look:
    """The measures of a face, for a head 0.25 m high. The defaults are a friendly nobody."""

    def __init__(self, **named):
        self.wide, self.high, self.deep = 0.09, 0.1, 0.1
        self.jaw, self.jaw_low = 0.06, -0.04
        self.chin, self.chin_at = 0.017, (-0.066, -0.083)
        self.cheek, self.cheek_at = 0.03, (0.041, -0.056, -0.025)
        self.nose, self.nose_wide, self.nose_out, self.nose_tip, self.bridge = 0.0105, 0.007, 0.016, -0.023, 0.006
        self.brow_bone = 0.002
        self.eye, self.eye_at = 0.0265, (0.0375, 0.0)
        self.open_up, self.open_low, self.eye_wide, self.eye_tilt = 0.0165, 0.0125, 0.0222, 0.0015
        self.mouth, self.mouth_at = 0.0235, -0.0545
        self.lip_up, self.lip_low, self.lip_out = 0.0048, 0.0062, 0.0036
        self.ear, self.ear_out = 1.0, 0.0
        self.lash, self.age, self.rest_smile = 0.0011, 0.0, 0.0
        for name, value in named.items():
            if not hasattr(self, name):
                raise AttributeError(name)
            setattr(self, name, value)


class Head:
    """Local measures: x to the left of the wearer, -y forward, z up, 0 at the ears."""

    def __init__(self, body, at, size, skin, neck_at, look, lips="lip_rose", iris="iris_brown", neck=0.045):
        self.at, self.size, self.skin, self.look = Vector(at), size, skin, look
        self.pivot = Vector(neck_at) + Vector((0, 0, 0.02))
        self.lips, self.iris = lips, iris
        self.far = None
        self.form = self._bones(look)
        self.item = self._skin(body, neck)
        self._eyes()
        self.blushes = self._colours()

    # --- form ---

    def _bones(self, k):
        form = Form()
        form.ball((0, 0.016, 0.036), (k.wide, k.deep, k.high))
        form.ball((0, -0.018, k.jaw_low), (k.jaw, 0.072, 0.056), 0.06)
        form.ball((0, k.chin_at[0], k.chin_at[1]), (k.chin * 1.15, k.chin, k.chin * 0.9), 0.032)
        form.pair(form.ball, k.cheek_at, (k.cheek, k.cheek * 0.9, k.cheek * 0.86), soft=0.03)
        if k.brow_bone > 0:
            form.limb((-0.036, -0.074, 0.034), (0.036, -0.074, 0.034), 0.012 + k.brow_bone, 0.012 + k.brow_bone, 0.03)
        self.eye_y = float(form.front([k.eye_at[0]], [k.eye_at[1]])[0]) + k.eye * 0.6
        self.socket = Form()
        self.socket.steps = form.steps
        form.pair(form.ball, (k.eye_at[0] * 0.98, self.eye_y - k.eye * 1.2, k.eye_at[1] + 0.002), (k.eye * 1.2, k.eye * 0.62, k.eye * 1.0), soft=0.016, dent=True)
        root = float(form.front([0], [0.02])[0])
        tip = root - k.nose_out
        form.limb((0, root + 0.004, 0.026), (0, tip + k.nose * 0.7, k.nose_tip + 0.004), k.bridge, k.nose * 0.86, 0.018)
        form.ball((0, tip + k.nose * 0.5, k.nose_tip), (k.nose * 1.08, k.nose, k.nose * 0.92), 0.008)
        form.pair(form.ball, (k.nose_wide + k.nose * 0.3, tip + k.nose * 1.35, k.nose_tip - 0.002), (k.nose * 0.56, k.nose * 0.72, k.nose * 0.54), soft=0.007)
        form.pair(form.ball, (k.nose * 0.5, tip + k.nose * 1.0, k.nose_tip - k.nose * 0.98), (k.nose * 0.25, k.nose * 0.38, k.nose * 0.3), soft=0.003, dent=True)
        if k.age > 0.3:
            for side in (-1, 1):
                form.limb((side * (k.nose_wide + 0.013), tip + 0.012, k.nose_tip - 0.002), (side * (k.mouth + 0.011), root + 0.004, k.mouth_at + 0.004), 0.0022 * k.age, 0.0012, 0.007, dent=True)
        self.lidded = Form()
        self.lidded.steps = list(form.steps)
        self.lidded.pair(self.lidded.ball, (k.eye_at[0], self.eye_y, k.eye_at[1]), k.eye + LID, soft=0.007)
        return self.lidded

    # --- layout ---

    def _eye_loop(self, side, blink=0.0, wide=0.0, squeeze=0.0, sad=0.0):
        """Rings from the edge of the lids to the rim of the eye socket, seen from the front."""
        k = self.look
        turn = np.linspace(0, 2 * np.pi, SPOKES, endpoint=False)
        across, up = np.cos(turn), np.sin(turn)
        # across runs from the nose (-1) to the temple (1)
        edge = np.maximum(1 - across**2, 0)
        top = k.open_up * (1 + wide * 0.22) * edge**0.62 + sad * 0.0022 * -across * edge**0.3
        low = k.open_low * (1 + wide * 0.12) * edge**0.75 * (1 - 0.42 * squeeze) - 0.0016 * squeeze * edge
        close = -low + 0.0012 * edge
        top = top * (1 - blink) + close * blink
        tilt = k.eye_tilt * across
        height = np.where(up >= 0, top, -low) + tilt
        inner = np.stack([across * k.eye_wide, height], 1)
        outer = np.stack([across * (k.eye_wide + 0.0105), up * (k.eye + 0.0055) + 0.0015 + tilt], 1)
        rows = []
        for ring in range(EYE_RINGS):
            t = ring / (EYE_RINGS - 1)
            still = np.stack([across * k.eye_wide, np.where(up >= 0, k.open_up * edge**0.62, -k.open_low * edge**0.75) + tilt], 1)
            rest = still * (1 - t) + outer * t
            rows.append(rest + (inner - still) * (1 - t) ** 1.4)
        rows = np.array(rows)
        rows[..., 0] = side * (rows[..., 0] + k.eye_at[0])
        rows[..., 1] += k.eye_at[1]
        return rows if side > 0 else rows[:, ::-1]

    def _mouth_loop(self, smile=0.0, gap_up=0.00015, gap_low=0.00015, narrow=1.0, sad=0.0, full=1.0):
        k = self.look
        turn = np.linspace(0, 2 * np.pi, SPOKES, endpoint=False)
        t, up = np.cos(turn), np.sin(turn)
        t = np.sign(t) * np.abs(t) ** 0.86
        edge = np.maximum(1 - t * t, 0)
        line = (smile * 0.0125 - sad * 0.0085) * (np.abs(t) ** 2.2 - 0.3) + 0.0008 * np.exp(-((t / 0.2) ** 2))
        inner = np.stack([t * k.mouth * narrow, line + np.where(up >= 0, gap_up, -gap_low) * edge**0.6], 1)
        bow = 1 - 0.24 * np.exp(-((t / 0.17) ** 2)) + 0.1 * np.exp(-(((np.abs(t) - 0.3) / 0.2) ** 2))
        lips = np.where(up >= 0, k.lip_up * bow * edge**0.7, -k.lip_low * edge**0.6) * full
        rim = np.stack([inner[:, 0] * 1.05, inner[:, 1] + lips], 1)
        outer = np.stack([np.cos(turn) * (k.mouth + 0.016), np.sin(turn) * 0.0215 - 0.001], 1)
        rows = []
        for ring in range(MOUTH_RINGS):
            if ring < LIP_RINGS:
                rows.append(inner + (rim - inner) * ring / (LIP_RINGS - 1))
            else:
                share = (ring - LIP_RINGS + 1) / (MOUTH_RINGS - LIP_RINGS)
                rows.append(rim + (outer - rim) * share)
        rows = np.array(rows)
        rows[..., 1] += k.mouth_at
        return rows

    def _plump(self, full=1.0):
        """How far the lips stand out in front of the face, by ring."""
        turn = np.linspace(0, 2 * np.pi, SPOKES, endpoint=False)
        edge = np.maximum(1 - np.cos(turn) ** 2, 0) ** 0.45
        shape = [0.35, 0.95, 0.92, 0.3] + [0.0] * (MOUTH_RINGS - LIP_RINGS)
        return np.array(shape)[:, None] * edge[None] * self.look.lip_out * full

    def _on_face(self, rows, lift=None):
        """Lays rows seen from the front on the skin."""
        flat = rows.reshape(-1, 2)
        y = self.form.front(flat[:, 0], flat[:, 1])
        if lift is not None:
            y = y - lift.reshape(-1)
        return np.stack([flat[:, 0], y, flat[:, 1]], 1)

    def _poses(self):
        """What the loops do in every expression."""
        k = self.look
        rest = k.rest_smile
        closed = {"smile": rest}
        return {
            "Basis": ({}, closed, 1.0, 0.0, 0.0),
            "Blink": ({"blink": 1.0}, closed, 1.0, 0.0, 0.0),
            "Wide": ({"wide": 1.0}, closed, 1.0, 0.0, 0.0),
            "Smile": ({"squeeze": 0.75}, {"smile": rest + 0.85, "narrow": 1.2, "gap_up": 0.0008, "gap_low": 0.0012, "full": 0.86}, 0.8, 0.0, 1.0),
            "Open": ({}, {"smile": rest * 0.5, "narrow": 0.94, "gap_up": 0.003, "gap_low": 0.0085}, 0.95, 1.0, 0.0),
            "Round": ({}, {"smile": 0.0, "narrow": 0.62, "gap_up": 0.0035, "gap_low": 0.0045, "full": 1.12}, 1.7, 0.45, 0.0),
            "Sad": ({"sad": 1.0}, {"smile": 0.0, "sad": 1.0, "narrow": 0.94}, 1.05, 0.0, 0.0),
        }

    def _moved(self, points, jaw, cheeks):
        """What bone and muscle do to everything that is not a loop."""
        points = points.copy()
        if cheeks:
            for side in (-1, 1):
                near = np.exp(-(((points - np.array([side * 0.047, -0.068, -0.022])) / np.array([0.02, 0.03, 0.018])) ** 2).sum(1))
                points += near[:, None] * np.array([side * 0.0028, -0.0036, 0.0036]) * cheeks
        if jaw:
            k = self.look
            low = ease((k.mouth_at + 0.006 - points[:, 2]) / 0.03) * ease((0.0 - points[:, 1]) / 0.05) * ease((0.07 - np.abs(points[:, 0])) / 0.05)
            angle = -math.radians(7.5) * jaw * low
            y, z = points[:, 1] - 0.012, points[:, 2] + 0.018
            points[:, 1] = 0.012 + y * np.cos(angle) - z * np.sin(angle)
            points[:, 2] = -0.018 + y * np.sin(angle) + z * np.cos(angle)
        return points

    # --- mesh ---

    def _skin(self, body, neck):
        loops = [self._on_face(self._eye_loop(1)), self._on_face(self._eye_loop(-1)), self._on_face(self._mouth_loop(self.look.rest_smile, 0.003, 0.003))]
        rings = [EYE_RINGS, EYE_RINGS, MOUTH_RINGS]
        field = self._field(loops)
        points = np.concatenate(loops + [field])
        faces = self._weave(points, rings)
        starts = [0, EYE_RINGS * SPOKES, 2 * EYE_RINGS * SPOKES]
        shapes = {}
        for name, (eye, mouth, plump, jaw, cheeks) in self._poses().items():
            lids = [self._on_face(self._eye_loop(side, **eye)) for side in (1, -1)]
            lips = self._on_face(self._mouth_loop(**mouth), self._plump(plump))
            skin = self._moved(np.concatenate(lids + [lips, field]), jaw, cheeks)
            shapes[name] = np.concatenate([skin] + self._inside(skin, starts, jaw))
        inner_faces, surfaces = self._inside_faces(len(points), starts)
        data = self._mesh_of(shapes, faces, starts[2], inner_faces, surfaces, neck)
        item = attach("Head", data, self.pivot, body)
        item.shape_key_add(name="Basis")
        base = [v.co.copy() for v in data.vertices]
        for name in SHAPES:
            key = item.shape_key_add(name=name)
            for index, spot in enumerate(shapes[name]):
                key.data[index].co = self.spot(spot) - self.pivot
            for index in range(len(shapes[name]), len(base)):
                key.data[index].co = base[index]
        return item

    def _field(self, loops):
        """The rest of the head: an even net that is finer in the face."""
        spots = []
        for row, up in enumerate(np.concatenate([np.arange(-86, -56, 5), np.arange(-56, 36, 1.9), np.arange(36, 88, 5)])):
            dense = 1.9 if -56 <= up < 36 else 5.0
            step = dense / max(math.cos(math.radians(up)), 0.12)
            turn = -180.0
            row_turns = []
            while turn < 180.0 - step * 0.4:
                row_turns.append(turn + (step / 2 if row % 2 else 0) * (abs(turn) < 170))
                turn += step if abs(turn) < 66 else min(step * 2.4, 14)
            spots += [(t, up) for t in row_turns]
        spots = np.array(spots)
        outside = np.ones(len(spots), bool)
        for loop in loops:
            turn, up = angles(loop[-SPOKES:])
            outside &= ~_inside_of(spots, np.stack([turn, up], 1), 1.07)
        spots = spots[outside]
        way = ways(spots[:, 0], spots[:, 1])
        return way * self.form.out(way)[:, None]

    def _weave(self, points, rings):
        """Faces between the rings, then the net around them."""
        faces, start, edges, holes = [], 0, [], []
        flat = np.stack(angles(points), 1)
        for count in rings:
            for ring in range(count - 1):
                for s in range(SPOKES):
                    n = (s + 1) % SPOKES
                    a, b = start + ring * SPOKES, start + (ring + 1) * SPOKES
                    faces.append((a + s, b + s, b + n, a + n))
            last = start + (count - 1) * SPOKES
            edges += [(last + s, last + (s + 1) % SPOKES) for s in range(SPOKES)]
            holes.append(flat[last:last + SPOKES])
            start += count * SPOKES
        used = [e[0] for e in edges] + list(range(start, len(points)))
        flat[flat[:, 0] > 179.9, 0] = -180.0
        # The net is cut open at the back of the head and sewn together there.
        back = [index for index in used if flat[index, 0] < -179.9]
        names = used + back
        place = {index: i for i, index in enumerate(used)}
        spots = [Vector(flat[i]) for i in used] + [Vector((180.0, flat[i, 1])) for i in back]
        made = delaunay_2d_cdt(spots, [(place[a], place[b]) for a, b in edges], [], 0, 1e-7)
        for face in made[2]:
            corners = tuple(names[made[3][i][0]] for i in face)
            middle = np.mean([list(made[0][i]) for i in face], axis=0)
            if len(set(corners)) == 3 and not any(_inside_of(middle[None], hole, 1.0)[0] for hole in holes):
                faces.append(corners)
        for end in (-1, 1):
            level = max(flat[used, 1] * end)
            rim = sorted((i for i in used if flat[i, 1] * end > level - 0.01), key=lambda i: flat[i, 0])
            faces.append(tuple(rim[::end]))
        return faces

    def _upper(self, start):
        """The spokes of the upper lid from the nose to the temple or back."""
        half = SPOKES // 2
        return [start + s for s in (range(half + 1) if start == 0 else range(half - 1, SPOKES))]

    def _inside(self, skin, starts, jaw):
        """Edges of the lids, lashes and the hollow of the mouth. They follow the skin."""
        k, extra = self.look, []
        for index, side in ((0, 1), (1, -1)):
            middle = np.array([side * k.eye_at[0], self.eye_y, k.eye_at[1]])
            edge = skin[starts[index]:starts[index] + SPOKES]
            out = (edge - middle) / np.linalg.norm(edge - middle, axis=1)[:, None]
            extra.append(middle + out * k.eye * 0.99)
            upper = self._upper(starts[index])
            root = skin[upper]
            out = (root - middle) / np.linalg.norm(root - middle, axis=1)[:, None]
            along = np.linspace(0, 1, len(upper))
            temple = along[::-1] if side > 0 else along
            thick = (k.lash * (0.5 + 1.1 * temple) * np.sin(np.pi * np.clip(along * 0.94 + 0.03, 0, 1)) ** 0.45)[:, None]
            wing = np.array([side * 0.5, 0, 0.12]) * (temple[:, None] ** 3) * thick * 2.2
            extra += [root - out * 0.0004, root + out * thick * 1.7 + wing, root + out * 0.0002 + np.array([0, 0, 1.0]) * thick * 1.25 + wing * 0.6]
        edge = skin[starts[2]:starts[2] + SPOKES]
        middle = edge.mean(0)
        spread = np.sign(edge[:, 2] - middle[2])[:, None] * np.array([[0, 0, 0.0035]])
        extra.append(edge * np.array([0.98, 1, 1]) + np.array([0, 0.0042, 0]))
        extra.append(edge * np.array([0.94, 1, 1]) + np.array([0, 0.017, 0]) + spread)
        extra.append((middle + np.array([0, 0.03, 0]))[None])
        extra.append(self._moved(self._tongue(), jaw, 0.0))
        return extra

    def _tongue(self):
        k = self.look
        front = float(self.form.front([0], [k.mouth_at])[0])
        rows = []
        for r in range(9):
            for s in range(12):
                a, b = math.pi * r / 8, 2 * math.pi * s / 12
                rows.append((math.sin(a) * math.cos(b) * k.mouth * 0.62, front + 0.021 - math.cos(a) * 0.012, k.mouth_at - 0.0105 + math.sin(a) * math.sin(b) * 0.0045))
        return np.array(rows)

    def _inside_faces(self, first, starts):
        faces, surfaces = [], []

        def add(face, surface):
            faces.append(face)
            surfaces.append(surface)

        for index in (0, 1):
            for s in range(SPOKES):
                n = (s + 1) % SPOKES
                add((starts[index] + s, starts[index] + n, first + n, first + s), "lid")
            first += SPOKES
            count = SPOKES // 2 + 1
            for s in range(count - 1):
                for a, b in ((0, 1), (1, 2), (2, 0)):
                    add((first + a * count + s, first + a * count + s + 1, first + b * count + s + 1, first + b * count + s), "lash")
            first += count * 3
        for s in range(SPOKES):
            n = (s + 1) % SPOKES
            add((starts[2] + s, starts[2] + n, first + n, first + s), "lip")
            add((first + s, first + n, first + SPOKES + n, first + SPOKES + s), "mouth_dark")
            add((first + SPOKES + s, first + SPOKES + n, first + 2 * SPOKES), "mouth_dark")
        first += 2 * SPOKES + 1
        for r in range(8):
            for s in range(12):
                n = (s + 1) % 12
                add((first + r * 12 + s, first + r * 12 + n, first + r * 12 + 12 + n, first + r * 12 + 12 + s), "tongue")
        return faces, surfaces

    def _mesh_of(self, shapes, faces, lips, inner_faces, inner_surfaces, neck):
        """Everything of the head in one mesh: the moving skin, then teeth, ears and neck."""
        points = [tuple(p) for p in shapes["Basis"]]
        named = {"lid": self.skin, "lip": self.lips}
        surfaces = [self.lips if self._is_lip(face, lips) else self.skin for face in faces]
        surfaces += [named.get(name, name) for name in inner_surfaces]
        faces = faces + inner_faces
        for more_points, more_faces, name in (self._teeth(), self._ear(1), self._ear(-1), self._neck(neck)):
            first = len(points)
            points += [tuple(p) for p in more_points]
            faces += [tuple(first + i for i in face) for face in more_faces]
            surfaces += [name] * len(more_faces)
        data = kit.bpy.data.meshes.new("Head")
        data.from_pydata([self.spot(p) - self.pivot for p in points], [], faces)
        slots = list(dict.fromkeys(surfaces))
        for name in slots:
            data.materials.append(kit.material(name))
        data.polygons.foreach_set("material_index", [slots.index(name) for name in surfaces])
        data.polygons.foreach_set("use_smooth", [True] * len(faces))
        # Skin is unrolled round the head. Every vertex has one place, or the export splits it;
        # the seam lies at the back under the hair.
        skin = data.uv_layers.new(name="UVMap")
        for loop in data.loops:
            x, y, z = points[loop.vertex_index]
            skin.data[loop.index].uv = (math.atan2(x, -y) * 0.095, z)
        data.update()
        return data

    def _is_lip(self, face, start):
        return all(start <= i < start + LIP_RINGS * SPOKES for i in face)

    def _teeth(self):
        k = self.look
        front = float(self.form.front([0], [k.mouth_at])[0])
        points, faces = [], []
        for r in range(5):
            for c in range(17):
                t = c / 16 * 2 - 1
                x = t * k.mouth * 0.82
                points.append((x, front + 0.0062 + 0.0012 * (r - 2) ** 2 / 4 + 9.0 * x * x, k.mouth_at + 0.0065 - 0.0021 * r - 0.0005 * (r == 4) * abs(math.sin(t * 9))))
        for r in range(4):
            for c in range(16):
                faces.append((r * 17 + c, r * 17 + 17 + c, r * 17 + 18 + c, r * 17 + 1 + c))
        return points, faces, "teeth"

    def _ear(self, side):
        k = self.look
        form = Form().ball((0, 0, 0.003), (0.0075, 0.0185, 0.026)).ball((-0.001, -0.006, -0.021), (0.006, 0.0085, 0.0095), 0.012)
        form.ball((0.0082, -0.003, 0.004), (0.0058, 0.011, 0.0165), 0.004, dent=True)
        form.ball((0.006, 0.001, -0.004), (0.003, 0.004, 0.006), 0.004)
        rings, sides = 16, 26
        way = np.array([(math.cos(math.pi * r / rings), math.sin(math.pi * r / rings) * math.cos(2 * math.pi * s / sides), math.sin(math.pi * r / rings) * math.sin(2 * math.pi * s / sides)) for r in range(rings + 1) for s in range(sides)])
        points = way * form.out(way, 0.05)[:, None] * k.ear
        lean, slope = math.radians(24 + k.ear_out), math.radians(-12)
        x, y, z = points.T
        x, y = x * math.cos(lean) - y * -math.sin(lean), y * math.cos(lean) + x * -math.sin(lean)
        y, z = y * math.cos(slope) - z * math.sin(slope), z * math.cos(slope) + y * math.sin(slope)
        surface = float(self.form.out(ways(92, -2))[0])
        points = np.stack([side * (x + surface - 0.001), y + 0.014, z - 0.004], 1)
        faces = []
        for r in range(rings):
            for s in range(sides):
                n = (s + 1) % sides
                face = (r * sides + s, r * sides + n, r * sides + sides + n, r * sides + sides + s)
                faces.append(face[::-1] if side > 0 else face)
        return points, faces, self.skin

    def _neck(self, around):
        low = (self.pivot - self.at) / self.size
        rings, sides = 9, 28
        points, faces = [], []
        for r in range(rings):
            t = r / (rings - 1)
            z = low.z - 0.07 + (-0.045 - low.z + 0.07) * t
            y = low.y * (1 - t) + 0.014 * t
            wide = around * (1.16 - 0.24 * math.sin(math.pi * min(t * 1.1, 1.0) * 0.72)) / self.size * 1.05
            points += [(math.cos(a) * wide, y + math.sin(a) * wide * 0.98, z) for a in (2 * math.pi * s / sides for s in range(sides))]
        for r in range(rings - 1):
            for s in range(sides):
                n = (s + 1) % sides
                faces.append((r * sides + s, r * sides + n, r * sides + sides + n, r * sides + sides + s))
        return points, faces, self.skin

    # --- what sits on the skin ---

    def _eyes(self):
        k = self.look
        for side, tag in ((-1, "R"), (1, "L")):
            eye = kit.Part("Eye" + tag)
            r = k.eye * self.size
            eye.lathe([(math.sin(math.pi * s / 20) * r, -math.cos(math.pi * s / 20) * r) for s in range(21)], (0, 0, 0), self.iris, 28)
            attach("Eye" + tag, eye.mesh_data(), self.spot((side * k.eye_at[0], self.eye_y, k.eye_at[1])), self.item)

    def on_skin(self, turn, up, over=0.0):
        """A place on the head by direction, `over` metres above the skin. Read from a table:
        hair asks for thousands of places."""
        if self.far is None:
            turns, ups = np.meshgrid(np.arange(-180, 181, NET), np.arange(-90, 91, NET))
            self.far = self.form.out(ways(turns.ravel(), ups.ravel())).reshape(turns.shape)
        column, row = ((turn + 180) % 360) / NET, (min(max(up, -90), 90) + 90) / NET
        c, r = int(column), min(int(row), self.far.shape[0] - 2)
        x, y = column - c, row - r
        near = self.far[r:r + 2, c:c + 2]
        far = (near[0, 0] * (1 - x) + near[0, 1] * x) * (1 - y) + (near[1, 0] * (1 - x) + near[1, 1] * x) * y
        return Vector((ways(turn, up) * (far + over)).tolist())

    def before(self, x, z, over=0.0):
        """A place on the face by what is seen from the front."""
        return Vector((x, float(self.form.front([x], [z])[0]) - over, z))

    def spot(self, place):
        return self.at + Vector([float(v) for v in place]) * self.size

    def clay(self, name, lumps, material):
        """Something soft that lies on the head, in head measures: a kerchief."""
        placed = [(lump[0], self.spot(lump[1]), self.spot(lump[2]), lump[3] * self.size, lump[4] * self.size, *lump[5:]) if lump[0] == "limb" else ball(self.spot(lump[1]), tuple(v * self.size for v in lump[2]), lump[3]) for lump in lumps]
        return clay(name, placed, material, 0.0052 * self.size, 3, self.pivot, self.item, 0.4)

    def part(self, part):
        """A finished kit.Part in head measures."""
        data = part.mesh_data()
        for vertex in data.vertices:
            vertex.co = self.spot(vertex.co) - self.pivot
        return attach(part.name, data, self.pivot, self.item)

    def _colours(self):
        k, s = self.look, self.size
        marks = [(self.spot(self.before(side * k.cheek_at[0] * 1.02, k.cheek_at[2] + 0.004)), 0.036 * s, RED, 0.6) for side in (-1, 1)]
        marks += [(self.spot((side * k.wide, 0.014, 0)), 0.04 * s, RED, 0.5) for side in (-1, 1)]
        marks.append((self.spot(self.before(0, k.nose_tip)), 0.024 * s, RED, 0.55))
        marks += [(self.spot(self.before(side * k.eye_at[0], k.eye_at[1] + k.open_up + 0.004)), 0.017 * s, SHADOW, 0.5) for side in (-1, 1)]
        if k.age:
            for side in (-1, 1):
                for step in range(4):
                    z = k.eye_at[1] - 0.003 + (step - 1.5) * 0.0045
                    for far in range(4):
                        marks.append((self.spot(self.before(side * (k.eye_at[0] + k.eye_wide + 0.004 + far * 0.0028), z + (step - 1.5) * far * 0.0009)), 0.0034 * s, LINE, k.age))
        return marks


def _inside_of(spots, outline, grow):
    """Which spots lie inside a closed outline."""
    middle = outline.mean(0)
    outline = middle + (outline - middle) * grow
    inside = np.zeros(len(spots), bool)
    x, y = spots[:, 0], spots[:, 1]
    for a, b in zip(outline, np.roll(outline, -1, 0)):
        crosses = (a[1] > y) != (b[1] > y)
        with np.errstate(divide="ignore", invalid="ignore"):
            inside ^= crosses & (x < (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]) + a[0])
    return inside
