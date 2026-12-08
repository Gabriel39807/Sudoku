"""Renders Gomi's moods as PNG frames.

blender -b --python animate.py -- <out_dir> [mood:frame ...]
Then: python pack.py <out_dir>
"""
import math
import os
import sys

import bpy
from mathutils import Vector

args = sys.argv[sys.argv.index('--') + 1:]
OUT, ONLY = args[0], args[1:]
FRAMES = 24

# The model, lights and camera live in model.py.
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'model.py'), encoding='utf-8').read())

parts = lambda *names: [o for o in scene.collection.all_objects if o.name.split('.')[0] in names]


def empty(name, loc, children, parent=None):
    e = bpy.data.objects.new(name, None)
    scene.collection.objects.link(e)
    e.location = loc
    bpy.context.view_layer.update()
    for c in children:
        c.parent = e
        c.matrix_parent_inverse = e.matrix_world.inverted()
    if parent:
        e.parent = parent
        e.matrix_parent_inverse = parent.matrix_world.inverted()
    bpy.context.view_layer.update()
    return e


def face_tube(name, xz, radius, material, lift=0.02):
    return tube(name, [(x, face_y(x, z, lift), z) for x, z in xz], radius, material)


# Expressions: each mood shows its own set.
happy_eyes, closed_eyes, brows, tears = [], [], [], []
for side in (-1, 1):
    x = side * 0.47
    happy_eyes.append(face_tube('hap', [(x - 0.17, 2.03), (x, 2.19), (x + 0.17, 2.03)], 0.042, INK, 0.035))
    closed_eyes.append(face_tube('clo', [(x - 0.17, 2.09), (x, 1.99), (x + 0.17, 2.09)], 0.036, INK, 0.03))
    brows.append(face_tube('brow', [(x - side * 0.16, 2.48), (x, 2.43), (x + side * 0.16, 2.37)], 0.03, INK))
    tears.append(ball('tear', (x + side * 0.08, face_y(x, 1.75, 0.07), 1.75), (0.07, 0.05, 0.1),
                      mat('tear', 0x8FD8FF, 0.05, coat=1.0, emit=0.25)))

smile = [face_tube('smile', [(-0.17, 1.7), (0, 1.58), (0.17, 1.7)], 0.026, INK)]
frown = [face_tube('frown', [(-0.14, 1.58), (0, 1.67), (0.14, 1.58)], 0.026, INK)]
open_mouth = [ball('om', (0, face_y(0, 1.62, -0.005), 1.62), (0.17, 0.07, 0.14), INK),
              ball('tongue', (0, face_y(0, 1.57, 0.035), 1.57), (0.1, 0.05, 0.065), RED)]
arms = [ball('arm', (s * 1.18, -0.45, 1.4), (0.27, 0.25, 0.34), PINK, rot=(0, math.radians(32 * s), 0)) for s in (-1, 1)]

GOLD = mat('gold', 0xFFD23F, 0.15, coat=1.0, emit=0.9)


def star(loc, r):
    pts = []
    for i in range(8):
        a, k = i * math.pi / 4, r if i % 2 == 0 else r * 0.28
        pts.append((math.sin(a) * k, 0, math.cos(a) * k))
    me = bpy.data.meshes.new('star')
    me.from_pydata(pts, [], [list(range(8))])
    me.materials.append(GOLD)
    o = bpy.data.objects.new('star', me)
    scene.collection.objects.link(o)
    o.location = loc
    return o


stars = [star((-1.55, -0.3, 2.9), 0.22), star((1.6, -0.3, 2.55), 0.16), star((-1.5, -0.4, 1.0), 0.15)]


def zed(size):
    t = bpy.data.curves.new('z', 'FONT')
    t.body = 'Z'
    t.size = size
    t.extrude = 0.06
    t.bevel_depth = 0.02
    t.align_x = t.align_y = 'CENTER'
    t.materials.append(CREAM)
    o = bpy.data.objects.new('z', t)
    scene.collection.objects.link(o)
    o.rotation_euler = (math.radians(90), 0, 0)
    return o


zeds = [zed(0.4), zed(0.55)]
# pack.py paints the shadow: a catcher plane would tint the whole square.
for o in [o for o in scene.collection.all_objects if o.name.startswith('Plane')]:
    bpy.data.objects.remove(o)
bpy.context.view_layer.update()

head_parts = parts('head', 'ear', 'earin', 'eye', 'glint', 'glint2', 'cheek', 'whisker', 'nose', 'mouth',
                   'hap', 'clo', 'brow', 'tear', 'smile', 'frown', 'om', 'tongue')
ears = parts('ear', 'earin')
ear_base = {o.name: o.rotation_euler.copy() for o in ears}
body_parts = parts('body', 'belly', 'arm')
feet = parts('paw', 'haunch', 'toe')

root = empty('root', (0, 0, 0), feet)
torso = empty('torso', (0, 0.08, 0.15), body_parts, parent=root)
neck = empty('neck', (0, 0, 1.3), head_parts, parent=root)
tailctl = empty('tailctl', (0.5, 0.45, 0.35), parts('tail', 'tailtip'), parent=root)


def show(objs, on):
    for o in objs:
        o.hide_render = not on


def pose(mood, f):
    t = f / FRAMES
    w = math.sin(2 * math.pi * t)
    breath = (1 - math.cos(2 * math.pi * t)) / 2
    lift = tilt = nod = droop = squash = 0.0
    sway = 0.12 * w
    eyes = 'open'
    if mood == 'idle':
        eyes = 'closed' if f in (17, 18) else 'open'
        tilt = 0.04 * w
    elif mood == 'happy':
        hop = abs(math.sin(2 * math.pi * t))
        lift = 0.18 * hop
        squash = 0.07 * (1 - hop) ** 3
        tilt = 0.12 * w
        sway = 0.25 * math.sin(4 * math.pi * t)
        eyes = 'happy'
    elif mood == 'sad':
        nod, droop, tilt = 0.16 + 0.02 * w, 0.26, -0.08
        sway = 0.04 * w
    elif mood == 'cheer':
        hop = abs(math.sin(2 * math.pi * t))
        lift = 0.38 * hop
        squash = 0.1 * (1 - hop) ** 3
        nod = -0.06 * hop
        sway = 0.3 * math.sin(4 * math.pi * t)
        eyes = 'happy'
    elif mood == 'sleepy':
        nod, tilt, droop = 0.07 + 0.05 * breath, 0.16, 0.1
        sway = 0.03 * w
        eyes = 'closed'

    inhale = 0.025 * breath * (2 if mood == 'sleepy' else 1)
    root.location = (0, 0, lift)
    root.scale = (1 + squash * 0.6, 1 + squash * 0.6, 1 - squash)
    torso.scale = (1 + inhale, 1 + inhale, 1 + inhale * 0.6)
    neck.location = (0, 0, 1.3 + inhale * 1.2)
    neck.rotation_euler = (nod, tilt, 0)
    tailctl.rotation_euler = (0, sway, 0)
    for o in ears:
        base = ear_base[o.name]
        side = 1 if base.y > 0 else -1
        o.rotation_euler = (base.x, base.y + side * droop, base.z)

    show(parts('eye', 'glint', 'glint2'), eyes == 'open')
    show(happy_eyes, eyes == 'happy')
    show(closed_eyes, eyes == 'closed')
    show(brows, mood == 'sad')
    show(tears, mood == 'sad')
    show(parts('mouth'), mood in ('idle', 'sleepy'))
    show(smile, mood == 'happy')
    show(frown, mood == 'sad')
    show(open_mouth, mood == 'cheer')
    show(arms, mood == 'cheer')
    for i, a in enumerate(arms):
        side = -1 if i == 0 else 1
        a.rotation_euler = (0, side * (0.55 + 0.3 * math.sin(4 * math.pi * t)), 0)
    show(stars, mood in ('happy', 'cheer'))
    for i, s in enumerate(stars):
        k = 0.25 + 0.75 * abs(math.sin(2 * math.pi * (t + i / 3)))
        s.scale = (k, k, k)
        s.rotation_euler = (0, math.pi * t / 2, 0)
    show(zeds, mood == 'sleepy')
    for i, z in enumerate(zeds):
        p = (t + i / 2) % 1
        z.location = (1.05 + 0.55 * p, -0.6, 2.9 + 0.65 * p)
        k = math.sin(math.pi * p) ** 0.5
        z.scale = (k, k, k)


# A wider view than the still, so jumps and effects stay inside.
cam.data.lens = 72
scene.render.resolution_x = scene.render.resolution_y = 420
scene.cycles.samples = 48

prefs = bpy.context.preferences.addons['cycles'].preferences
for kind in ('OPTIX', 'CUDA', 'HIP', 'ONEAPI'):
    try:
        prefs.compute_device_type = kind
    except TypeError:
        continue
    prefs.get_devices()
    gpus = [d for d in prefs.devices if d.type == kind]
    if gpus:
        for d in prefs.devices:
            d.use = d.type == kind
        scene.cycles.device = 'GPU'
        print('GPU', kind)
        break
scene.render.use_persistent_data = True

jobs = ([(m, int(f)) for m, f in (j.split(':') for j in ONLY)] if ONLY else
        [(m, f) for m in ('idle', 'happy', 'sad', 'cheer', 'sleepy') for f in range(FRAMES)])
for mood, f in jobs:
    path = os.path.join(OUT, f'{mood}_{f:02d}.png')
    if not ONLY and os.path.exists(path):
        continue
    pose(mood, f)
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    print('FRAME', mood, f, flush=True)
