"""Shared parts for all model scripts: solids with bevels, metric texture coordinates,
named materials and the GLB export.

Scripts model in metres, x right, y away from the viewer, z up. The game gives each surface
its real material by name (see src/world/materials.gd), so materials here carry a name only.
"""

import math
import os
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector

SMOOTH_ANGLE = math.radians(38)
# Sheets of the "papers" picture, see art/textures/build_pictures.py: two columns, three rows.
SHEETS = ("shell", "blooms", "letter", "map", "poster", "table")


def begin():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def out_path(name):
    """assets/models/<name>.glb below the folder given after --."""
    folder = sys.argv[sys.argv.index("--") + 1]
    return os.path.join(os.path.abspath(folder), name + ".glb")


def material(name):
    found = bpy.data.materials.get(name)
    return found or bpy.data.materials.new(name)


def _mean_run(rows):
    """How far it is to each column on the way along a row, as a mean of all rows."""
    run = [0.0]
    for c in range(1, max(len(row) for row in rows)):
        steps = [(row[c].co - row[c - 1].co).length for row in rows if c < len(row)]
        run.append(run[-1] + sum(steps) / len(steps))
    return run


class Part:
    """One mesh under construction. Every add_* call names the material of what it adds."""

    def __init__(self, name):
        self.name = name
        self.mesh = bmesh.new()
        self.uv = self.mesh.loops.layers.uv.new("UVMap")
        self.materials = []

    def _slot(self, name):
        if name not in self.materials:
            self.materials.append(name)
        return self.materials.index(name)

    def _take(self, piece, name, place, unwrap=True):
        """Moves the faces of a finished piece into this part."""
        if unwrap:
            _unwrap(piece)
        piece.transform(place)
        slot = self._slot(name)
        source_uv = piece.loops.layers.uv.verify()
        copies = {v: self.mesh.verts.new(v.co) for v in piece.verts}
        for face in piece.faces:
            try:
                made = self.mesh.faces.new([copies[v] for v in face.verts])
            except ValueError:
                continue
            made.material_index = slot
            made.smooth = True
            for to_loop, from_loop in zip(made.loops, face.loops):
                to_loop[self.uv].uv = from_loop[source_uv].uv
        piece.free()

    def solid(self, piece, name):
        """Takes over a bmesh that a script has shaped itself."""
        piece.normal_update()
        self._take(piece, name, Matrix.Identity(4))

    def box(self, size, at, name, bevel=0.01, turn=(0, 0, 0), segments=2):
        """A box centred at `at`."""
        piece = bmesh.new()
        bmesh.ops.create_cube(piece, size=1.0)
        bmesh.ops.scale(piece, vec=size, verts=piece.verts)
        limit = min(size) * 0.45
        if bevel > 0:
            bmesh.ops.bevel(
                piece, geom=piece.edges[:], offset=min(bevel, limit), segments=segments,
                profile=0.6, affect="EDGES",
            )
        self._take(piece, name, placed(at, turn))

    def lathe(self, profile, at, name, sides=24, turn=(0, 0, 0), squash=(1, 1)):
        """Turns a list of (radius, height) points around z. Radius 0 closes the end."""
        piece = bmesh.new()
        uv = piece.loops.layers.uv.verify()
        rings, run = [], [0.0]
        for index, (radius, height) in enumerate(profile):
            if index:
                before = profile[index - 1]
                run.append(run[-1] + math.hypot(radius - before[0], height - before[1]))
            if radius < 1e-6:
                rings.append([piece.verts.new((0, 0, height))])
                continue
            rings.append([
                piece.verts.new((
                    math.cos(2 * math.pi * s / sides) * radius * squash[0],
                    math.sin(2 * math.pi * s / sides) * radius * squash[1], height))
                for s in range(sides)
            ])
        widest = max(p[0] for p in profile) * 2 * math.pi
        for index in range(len(rings) - 1):
            low, high = rings[index], rings[index + 1]
            for s in range(sides):
                after = (s + 1) % sides
                corners = [
                    (low[s % len(low)], s, index), (low[after % len(low)], s + 1, index),
                    (high[after % len(high)], s + 1, index + 1), (high[s % len(high)], s, index + 1),
                ]
                unique = []
                for corner in corners:
                    if corner[0] not in [u[0] for u in unique]:
                        unique.append(corner)
                if len(unique) < 3:
                    continue
                face = piece.faces.new([u[0] for u in unique])
                for loop, corner in zip(face.loops, unique):
                    loop[uv].uv = (corner[1] / sides * widest, run[corner[2]])
        self._take(piece, name, placed(at, turn), unwrap=False)

    def tube(self, points, radius, name, sides=8, taper=1.0):
        """A round bar or rope through the points."""
        piece = bmesh.new()
        uv = piece.loops.layers.uv.verify()
        points = [Vector(p) for p in points]
        rings, run = [], 0.0
        runs = []
        side = None
        for index, point in enumerate(points):
            ahead = points[min(index + 1, len(points) - 1)] - points[max(index - 1, 0)]
            ahead.normalize()
            if side is None:
                side = ahead.orthogonal().normalized()
            side = (side - ahead * side.dot(ahead)).normalized()
            other = ahead.cross(side)
            if index:
                run += (point - points[index - 1]).length
            runs.append(run)
            size = radius * (1 + (taper - 1) * index / max(len(points) - 1, 1))
            rings.append([
                piece.verts.new(point + (side * math.cos(a) + other * math.sin(a)) * size)
                for a in (2 * math.pi * s / sides for s in range(sides))
            ])
        around = 2 * math.pi * radius
        for index in range(len(rings) - 1):
            for s in range(sides):
                after = (s + 1) % sides
                face = piece.faces.new(
                    [rings[index][s], rings[index][after], rings[index + 1][after], rings[index + 1][s]])
                marks = [(runs[index], s), (runs[index], s + 1), (runs[index + 1], s + 1), (runs[index + 1], s)]
                for loop, mark in zip(face.loops, marks):
                    loop[uv].uv = (mark[0], mark[1] / sides * around)
        piece.faces.new(rings[0][::-1])
        piece.faces.new(rings[-1])
        self._take(piece, name, Matrix.Identity(4), unwrap=False)

    def prism(self, outline, depth, at, name, bevel=0.0, turn=(0, 0, 0)):
        """A flat outline of (x, z) points pushed `depth` along y, centred."""
        piece = bmesh.new()
        front = [piece.verts.new((x, -depth / 2, z)) for x, z in outline]
        face = piece.faces.new(front)
        made = bmesh.ops.extrude_face_region(piece, geom=[face])
        moved = [v for v in made["geom"] if isinstance(v, bmesh.types.BMVert)]
        bmesh.ops.translate(piece, vec=(0, depth, 0), verts=moved)
        bmesh.ops.recalc_face_normals(piece, faces=piece.faces)
        if bevel > 0:
            bmesh.ops.bevel(piece, geom=piece.edges[:], offset=bevel, segments=2,
                            profile=0.6, affect="EDGES", clamp_overlap=True)
        self._take(piece, name, placed(at, turn))

    def sheet(self, rows, name, scale=1.0):
        """A surface through a grid of points: rows of equal length. The texture follows the
        surface, as cloth does: along the rows in u, from row to row in v."""
        piece = bmesh.new()
        uv = piece.loops.layers.uv.verify()
        grid = [[piece.verts.new(p) for p in row] for row in rows]
        across, down = _mean_run(grid), _mean_run(list(zip(*grid)))
        for r in range(len(grid) - 1):
            for c in range(len(grid[r]) - 1):
                corners = [grid[r][c], grid[r][c + 1], grid[r + 1][c + 1], grid[r + 1][c]]
                face = piece.faces.new(corners)
                for loop, (u, v) in zip(face.loops, ((c, r), (c + 1, r), (c + 1, r + 1), (c, r + 1))):
                    loop[uv].uv = (across[u] * scale, down[v] * scale)
        self._take(piece, name, Matrix.Identity(4), unwrap=False)

    def picture(self, size, name, at=(0, 0, 0), turn=(0, 0, 0), part=(0, 0, 1, 1), curl=0.0):
        """A flat sheet that shows a part (left, top, right, bottom) of a picture once. curl
        lifts the corners, as paper does that lay rolled up."""
        piece = bmesh.new()
        uv = piece.loops.layers.uv.verify()
        steps = 8 if curl else 1
        grid = []
        for r in range(steps + 1):
            row = []
            for c in range(steps + 1):
                x, y = c / steps - 0.5, 0.5 - r / steps
                lift = curl * ((2 * x) ** 4 * 0.7 + (2 * x * 2 * y) ** 2 * 0.6)
                row.append(piece.verts.new((x * size[0], y * size[1], lift)))
            grid.append(row)
        for r in range(steps):
            for c in range(steps):
                face = piece.faces.new([grid[r + 1][c], grid[r + 1][c + 1], grid[r][c + 1], grid[r][c]])
                for loop, (u, v) in zip(face.loops, ((c, r + 1), (c + 1, r + 1), (c + 1, r), (c, r))):
                    loop[uv].uv = (part[0] + (part[2] - part[0]) * u / steps, 1 - part[1] - (part[3] - part[1]) * v / steps)
        self._take(piece, name, placed(at, turn), unwrap=False)

    def paper(self, sheet, wide, at, turn=(0, 0, 0), curl=0.004):
        """One of Ilse's sheets, lying face up."""
        column, row = SHEETS.index(sheet) % 2, SHEETS.index(sheet) // 2
        part = (column / 2, row / 3, (column + 1) / 2, (row + 1) / 3)
        self.picture((wide, wide * 0.666), "papers", at, turn, part, curl)

    def mesh_data(self):
        for edge in self.mesh.edges:
            if len(edge.link_faces) == 2:
                edge.smooth = edge.calc_face_angle(0.0) < SMOOTH_ANGLE
        data = bpy.data.meshes.new(self.name)
        self.mesh.to_mesh(data)
        self.mesh.free()
        for name in self.materials:
            data.materials.append(material(name))
        return data

    def done(self, at=(0, 0, 0), turn=(0, 0, 0), parent=None):
        """Finishes the part as one object of the scene."""
        return instance(self.name, self.mesh_data(), at, turn, 1.0, parent)


def instance(name, data, at=(0, 0, 0), turn=(0, 0, 0), size=1.0, parent=None):
    """Another object with the same mesh."""
    item = bpy.data.objects.new(name, data)
    item.location = at
    item.rotation_euler = [math.radians(a) for a in turn]
    item.scale = (size, size, size)
    item.parent = parent
    bpy.context.scene.collection.objects.link(item)
    return item


def placed(at, turn=(0, 0, 0)):
    x, y, z = (math.radians(a) for a in turn)
    spin = Matrix.Rotation(z, 4, "Z") @ Matrix.Rotation(y, 4, "Y") @ Matrix.Rotation(x, 4, "X")
    return Matrix.Translation(at) @ spin


def _unwrap(piece):
    """Box projection in metres. Texture grain runs along the longest side of the piece."""
    uv = piece.loops.layers.uv.verify()
    low = [min(v.co[i] for v in piece.verts) for i in range(3)]
    size = [max(v.co[i] for v in piece.verts) - low[i] for i in range(3)]
    piece.normal_update()
    for face in piece.faces:
        normal = [abs(c) for c in face.normal]
        flat = normal.index(max(normal))
        axes = [i for i in range(3) if i != flat]
        if size[axes[1]] > size[axes[0]]:
            axes.reverse()
        for loop in face.loops:
            loop[uv].uv = (loop.vert.co[axes[0]], loop.vert.co[axes[1]])


def export(name):
    bpy.ops.export_scene.gltf(
        filepath=out_path(name), export_format="GLB", export_apply=True, export_yup=True,
        export_animations=False, export_morph=True, export_cameras=False, export_lights=False,
        export_tangents=False, export_materials="EXPORT",
        export_vertex_color="ACTIVE",
    )
    count = sum(len(o.data.polygons) for o in bpy.data.objects if o.type == "MESH")
    print(f"BUILT {name}: {len(bpy.data.objects)} objects, {count} faces")
