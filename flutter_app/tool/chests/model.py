"""Treasure chest render.

blender -b --python model.py -- <out.png> <hex colour> <open 0..1> <face 0|1>
"""
import math
import random
import sys

import bmesh
import bpy
from mathutils import Vector

OUT, COLOR, OPEN, FACE = sys.argv[sys.argv.index('--') + 1:][:4]
COLOR, OPEN, FACE = int(COLOR, 16), float(OPEN), FACE == '1'

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
rng = random.Random(7)

W, D, H = 2.7, 1.8, 1.25  # body
LID = 0.82  # lid height


def lin(hex_, k=1.0):
    def c(v):
        v = v / 255 * k
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    return (c(hex_ >> 16 & 255), c(hex_ >> 8 & 255), c(hex_ & 255), 1)


def mat(name, color, rough=0.2, metal=0.0, coat=0.0, emit=0.0, k=1.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = lin(color, k)
    b.inputs['Roughness'].default_value = rough
    b.inputs['Metallic'].default_value = metal
    b.inputs['Coat Weight'].default_value = coat
    b.inputs['Coat Roughness'].default_value = 0.04
    if emit:
        b.inputs['Emission Color'].default_value = lin(color)
        b.inputs['Emission Strength'].default_value = emit
    return m


ENAMEL = mat('enamel', COLOR, 0.26, coat=0.6, k=0.82)
VELVET = mat('velvet', COLOR, 0.85, k=0.38)
DARK = mat('groove', COLOR, 0.4, coat=0.5, k=0.45)
GOLD = mat('gold', 0xFFC93C, 0.2, metal=1.0, coat=0.4)
GOLD2 = mat('gold2', 0xE8A020, 0.3, metal=1.0)
GEM = mat('gem', 0xFF3D9A, 0.03, metal=0.55, coat=1.0, emit=0.18)
GEM2 = mat('gem2', 0x38E0C0, 0.03, metal=0.55, coat=1.0, emit=0.2)
INK = mat('ink', 0x2A0F45, 0.05, coat=1.0)
WHITE = mat('white', 0xFFFFFF, 0.2, emit=0.9)
CHEEK = mat('cheek', 0xFF5C9D, 0.45)


def link(name, mesh):
    o = bpy.data.objects.new(name, mesh)
    scene.collection.objects.link(o)
    return o


def finish(o, material, bevel=0.0, smooth=True):
    o.data.materials.append(material)
    if bevel:
        m = o.modifiers.new('bevel', 'BEVEL')
        m.width = bevel
        m.segments = 5
        m.limit_method = 'ANGLE'
    for p in o.data.polygons:
        p.use_smooth = smooth
    if smooth:
        m = o.modifiers.new('wn', 'WEIGHTED_NORMAL')
        m.keep_sharp = True
    return o


def box(name, size, loc, material, bevel=0.06):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts:
        v.co = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = link(name, me)
    o.location = loc
    return finish(o, material, bevel)


def dome(name, width, depth, height, x, material, bevel=0.06, z=H):
    """Half an elliptic cylinder lying along X: the lid and its straps."""
    n = 48
    pts = [(-depth / 2 * math.cos(math.pi * i / n), height * math.sin(math.pi * i / n)) for i in range(n + 1)]
    bm = bmesh.new()
    a = [bm.verts.new((-width / 2, y, h)) for y, h in pts]
    b = [bm.verts.new((width / 2, y, h)) for y, h in pts]
    for i in range(n):
        bm.faces.new((a[i], b[i], b[i + 1], a[i + 1]))
    bm.faces.new((a[0], a[n], b[n], b[0]))
    bm.faces.new(a)
    bm.faces.new(list(reversed(b)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = link(name, me)
    o.location = (x, 0, z)
    return finish(o, material, bevel)


def sphere(name, loc, scale, material, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=48, ring_count=24, location=loc, rotation=rot)
    o = bpy.context.object
    o.name = name
    o.scale = scale
    o.data.materials.append(material)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def gem(loc, r, material, squash=0.6, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=r, location=loc, rotation=rot)
    o = bpy.context.object
    o.scale = (1, squash, 1.12)
    o.data.materials.append(material)
    return o


def tube(points, radius, material):
    cu = bpy.data.curves.new('t', 'CURVE')
    cu.dimensions = '3D'
    cu.bevel_depth = radius
    cu.use_fill_caps = True
    s = cu.splines.new('BEZIER')
    s.bezier_points.add(len(points) - 1)
    for bp, p in zip(s.bezier_points, points):
        bp.co = p
        bp.handle_left_type = bp.handle_right_type = 'AUTO'
    cu.materials.append(material)
    return link('t', cu)


# ── Body ──────────────────────────────────────────────────────────────
if OPEN < 0.05:
    box('body', (W, D, H), (0, 0, H / 2), ENAMEL, 0.1)
else:  # Hollow: four walls and a floor.
    t = 0.16
    box('front', (W, t, H), (0, -D / 2 + t / 2, H / 2), ENAMEL, 0.05)
    box('back', (W, t, H), (0, D / 2 - t / 2, H / 2), ENAMEL, 0.05)
    for s in (-1, 1):
        box('side', (t, D - t, H), (s * (W / 2 - t / 2), 0, H / 2), ENAMEL, 0.05)
    box('floor', (W - t, D - t, t), (0, 0, t / 2), DARK)

for x in (-0.46, 0.46):  # panel grooves
    box('groove', (0.025, 0.02, H - 0.3), (x, -D / 2 - 0.002, H / 2), DARK, 0.008)

# Rails around the base and the mouth.
for z, hh in ((0.1, 0.2), (H - 0.08, 0.17)):
    box('railf', (W + 0.12, 0.14, hh), (0, -D / 2, z), GOLD, 0.045)
    box('railb', (W + 0.12, 0.14, hh), (0, D / 2, z), GOLD, 0.045)
    for s in (-1, 1):
        box('rails', (0.14, D, hh), (s * W / 2, 0, z), GOLD, 0.045)

for x in (-W / 2 + 0.06, -0.86, 0.86, W / 2 - 0.06):
    box('strap', (0.24, 0.1, H), (x, -D / 2 - 0.03, H / 2), GOLD, 0.04)
    for z in (0.1, 0.62, H - 0.08):
        sphere('rivet', (x, -D / 2 - 0.09, z), (0.055, 0.04, 0.055), GOLD2)
for sx in (-1, 1):
    for sy in (-1, 1):
        sphere('foot', (sx * (W / 2 - 0.1), sy * (D / 2 - 0.1), -0.02), (0.22, 0.22, 0.15), GOLD)

# ── Lid (everything here swings around the back edge) ─────────────────
before = set(scene.collection.objects)
dome('lid', W, D, LID, 0, ENAMEL, 0.07)
for x in (-W / 2 + 0.06, -0.86, 0.86, W / 2 - 0.06):
    dome('lstrap', 0.24, D + 0.13, LID + 0.07, x, GOLD, 0.035)
    for a in (0.12, 0.28, 0.44):
        ang = math.pi * a
        sphere('lrivet', (x, -(D + 0.15) / 2 * math.cos(ang), H + (LID + 0.08) * math.sin(ang)), (0.055,) * 3, GOLD2)
for sy in (-1, 1):
    box('lrail', (W + 0.12, 0.15, 0.15), (0, sy * D / 2, H + 0.05), GOLD, 0.045)
for s in (-1, 1):
    box('lrails', (0.14, D, 0.15), (s * W / 2, 0, H + 0.05), GOLD, 0.045)
# Velvet lining and a gold frame on the underside, seen once it opens.
box('lining', (W - 0.34, D - 0.34, 0.02), (0, 0, H - 0.012), VELVET, 0.004)
for i in range(-2, 3):
    gem((i * 0.45, rng.uniform(-0.35, 0.35), H - 0.03), 0.045, GOLD, 0.5)
# A crest on the crown of the lid.
sphere('crest', (0, -0.56, H + LID * 0.8), (0.27, 0.2, 0.09), GOLD, rot=(math.radians(42), 0, 0))
gem((0, -0.6, H + LID * 0.86), 0.14, GEM2, 0.7, (math.radians(-48), 0, 0))
hinge = bpy.data.objects.new('hinge', None)
scene.collection.objects.link(hinge)
hinge.location = (0, D / 2, H + 0.04)
bpy.context.view_layer.update()
for o in set(scene.collection.objects) - before - {hinge}:
    o.parent = hinge
    o.matrix_parent_inverse = hinge.matrix_world.inverted()
hinge.rotation_euler.x = -math.radians(108) * OPEN

# ── Lock ──────────────────────────────────────────────────────────────
lz = H - 0.2
sphere('plate', (0, -D / 2 - 0.06, lz), (0.42, 0.11, 0.46), GOLD)
sphere('plate2', (0, -D / 2 - 0.12, lz), (0.31, 0.09, 0.34), GOLD2)
# A pink stone would vanish on the pink chest.
gem((0, -D / 2 - 0.2, lz), 0.23, GEM2 if COLOR == 0xFF4FA3 else GEM)
for i in range(8):
    a = i * math.pi / 4
    sphere('stud', (0.35 * math.cos(a), -D / 2 - 0.15, lz + 0.38 * math.sin(a)), (0.04,) * 3, GOLD)

if FACE:
    fy = -D / 2 - 0.02
    for s in (-1, 1):
        x = s * 0.5
        sphere('eye', (x, fy, 0.56), (0.13, 0.06, 0.16), INK)
        sphere('glint', (x - 0.04, fy - 0.06, 0.62), (0.045, 0.02, 0.05), WHITE)
        sphere('cheek', (s * 0.67, fy, 0.36), (0.1, 0.025, 0.06), CHEEK)
        tube([(0, fy - 0.03, 0.43), (s * 0.07, fy - 0.03, 0.35), (s * 0.15, fy - 0.03, 0.42)], 0.025, INK)

# ── Treasure ──────────────────────────────────────────────────────────
if OPEN >= 0.05:
    def coin(loc, rot):
        bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=0.17, depth=0.05, location=loc, rotation=rot)
        finish(bpy.context.object, GOLD, 0.015)

    box('heap', (W - 0.4, D - 0.4, 0.5), (0, 0, H - 0.45), GOLD2, 0.2)
    for _ in range(150):
        x, y = rng.uniform(-1.1, 1.1), rng.uniform(-0.62, 0.62)
        top = H - 0.16 + 0.36 * max(0, 1 - (x / 1.2) ** 2 - (y / 0.8) ** 2)
        coin((x, y, top + rng.uniform(-0.05, 0.05)), (rng.uniform(-0.5, 0.5), rng.uniform(-0.5, 0.5), rng.random()))
    for x, y, m in ((-0.55, -0.2, GEM), (0.5, -0.25, GEM2), (0.05, 0.15, GEM2), (0.8, 0.2, GEM), (-0.9, 0.15, GEM2)):
        gem((x, y, H + 0.25), 0.2, m, 1.0, (rng.random(), rng.random(), rng.random()))
    glow = bpy.data.lights.new('glow', 'POINT')
    glow.energy = 90
    glow.color = (1.0, 0.75, 0.3)
    glow.shadow_soft_size = 0.6
    g = link('glow', glow)
    g.location = (0, 0, H + 0.7)
    g.visible_glossy = False


def area(loc, energy, size, color):
    light = bpy.data.lights.new('a', 'AREA')
    light.energy, light.size, light.color = energy, size, color
    o = link('a', light)
    o.location = loc
    o.rotation_euler = (Vector((0, 0, 1.0)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()


area((-4, -4.5, 5), 380, 2.5, (1.0, 0.95, 0.9))
area((5, -3, 2), 140, 3, (0.8, 0.87, 1.0))
area((3, 3.5, 4), 500, 2, (0.75, 0.6, 1.0))
area((-4, 2.5, 1.5), 220, 2, (1.0, 0.65, 0.8))
area((0, -3, 6), 120, 5, (1.0, 0.98, 0.95))

world = bpy.data.worlds.new('w')
scene.world = world
world.use_nodes = True
bg = world.node_tree.nodes['Background']
bg.inputs['Color'].default_value = (0.55, 0.5, 0.72, 1)
bg.inputs['Strength'].default_value = 0.55

cam_data = bpy.data.cameras.new('c')
cam_data.lens = 80
cam = link('c', cam_data)
cam.location = (-3.6, -9.6, 4.9)
cam.rotation_euler = (Vector((0, 0, 1.35)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
scene.camera = cam

scene.render.engine = 'CYCLES'
scene.cycles.samples = 128
scene.cycles.use_denoising = True
scene.render.film_transparent = True
scene.render.resolution_x = scene.render.resolution_y = 700
scene.view_settings.view_transform = 'Standard'
scene.render.image_settings.color_mode = 'RGBA'
scene.render.filepath = OUT
bpy.ops.render.render(write_still=True)
