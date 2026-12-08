"""Side-view sceneries behind the screens: transparent above, land below.

blender -b --python-exit-code 1 --python scenes.py -- <name> out.png [samples] [scale]

Built flat in front of the straight-down camera of the world kit: x is across,
y is up the screen and z is towards the viewer.
"""
import math
import os
import random
import sys

sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "worlds"))
import bpy  # noqa: E402
import kit  # noqa: E402
from kit import ball, cone, cylinder, mat, mesh, tube  # noqa: E402
from mathutils import Matrix, Vector  # noqa: E402

args = sys.argv[sys.argv.index("--") + 1:]
NAME, OUT = args[0], args[1]
SAMPLES = int(args[2]) if len(args) > 2 else 16
SCALE = float(args[3]) if len(args) > 3 else 1.0
kit.reset(sum(map(ord, NAME)))

# The picture is 20 x 10 units, bottom edge at y = -5.
XS = [-10.5 + i * 0.15 for i in range(141)]
SPRINKLES = ["FF6FA5", "7ED957", "FFD23F", "B98CFF", "5CCBFF", "FF8A5B"]


def mix(a, b, t):
    return "%02X%02X%02X" % tuple(
        round(int(a[i:i + 2], 16) * (1 - t) + int(b[i:i + 2], 16) * t) for i in (0, 2, 4))


def ridge(base, amp, freq, phase, sharp=False):
    def height(x):
        if sharp:  # mountain peaks
            t = (x * freq / math.tau + phase) % 1
            peak = 1 - abs(t * 2 - 1)
            return base + amp * (peak ** 1.4) * (0.75 + 0.25 * math.sin(x * 0.9 + phase))
        return base + amp * (math.sin(x * freq + phase) + 0.35 * math.sin(x * freq * 2.3 + phase * 3))

    return height


def land(height, z, colour, lip=None):
    """A rounded cut-out of ground with a lit edge."""
    soft = kit.mottled("land" + colour, kit._scaled(colour, 0.95), kit._scaled(colour, 1.04), 0.5)
    with kit.group():
        top = [(x, height(x), z) for x in XS]
        low = [(x, -5.6, z) for x in XS]
        n = len(XS)
        mesh("land", low + top, [(i, i + 1, n + i + 1, n + i) for i in range(n - 1)], soft, False)
    if lip:
        with kit.group():
            tube([(x, height(x) - 0.04, z + 0.05) for x in XS], 0.09, mat(lip))


def upright(fn):
    """Turns a piece modelled with z up so it stands on the screen."""

    def run(x, y, z, *a, **k):
        before = set(bpy.context.scene.collection.all_objects)
        with kit.group():
            fn(*a, **k)
        bpy.context.view_layer.update()
        place = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(-82), 4, "X")
        for o in set(bpy.context.scene.collection.all_objects) - before:
            o.matrix_world = place @ o.matrix_world

    return run


def along(height, z, step, fn, jitter=0.5, sink=0.1):
    x = -10 + random.random()
    while x < 10.3:
        fn(x, height(x) - sink, z)
        x += step + random.uniform(-jitter, jitter) * step


@upright
def tree(size, colour):
    cylinder((0, 0, 0.35 * size), 0.13 * size, 0.8 * size, mat("8A5230"))
    for dx, dz, r in ((0, 1.25, 0.62), (-0.42, 0.9, 0.42), (0.44, 0.95, 0.45)):
        with kit.group():
            ball((dx * size, 0, dz * size), r * size, mat(colour, 0.4))


@upright
def pine(size, colour, snow=False):
    cylinder((0, 0, 0.2 * size), 0.11 * size, 0.5 * size, mat("7A4A2C"))
    for i in range(3):
        with kit.group():
            cone((0, 0, (0.75 + i * 0.45) * size), (0.72 - i * 0.17) * size, 0.0, 0.85 * size,
                 mat(mix(colour, "FFFFFF", i * 0.12)), 20)
        if snow:
            ball((0, 0, (1.1 + i * 0.45) * size), (0.2 - i * 0.03) * size, mat("F6FCFF"), (1, 1, 0.7))


@upright
def lollipop(size, first, second):
    cylinder((0, 0, 0.6 * size), 0.07 * size, 1.2 * size, mat("FFFFFF", 0.3))
    ball((0, 0, 1.45 * size), 0.5 * size, mat(first, 0.15, coat=0.9), (1, 0.4, 1), 4)
    tube([(math.cos(t * 17) * 0.44 * size * t, -0.22 * size, 1.45 * size + math.sin(t * 17) * 0.44 * size * t)
          for t in (i / 110 for i in range(111))], 0.045 * size, mat(second, 0.15, coat=0.9))


@upright
def palm(size, lean):
    trunk = [(lean * t * t, 0, 2.2 * size * t) for t in (i / 8 for i in range(9))]
    for i in range(8):
        tube(trunk[i:i + 2], (0.17 - i * 0.008) * size, mat("B9773C" if i % 2 else "9C602D"))
    top = trunk[-1]
    for i, a in enumerate((-0.25, 0.35, 1.0, 2.1, 2.8, 3.4)):
        pts = [(top[0] + math.cos(a) * 1.35 * size * t, 0.02 * i,
                top[2] + (math.sin(a) * 0.9 * t - 0.85 * t * t) * size) for t in (k / 10 for k in range(11))]
        with kit.group():
            for k in range(10):
                tube(pts[k:k + 2], 0.2 * size * math.sin(math.pi * (k + 0.8) / 11), mat("2FB457" if i % 2 else "4FD066"))
    for dx in (-0.14, 0.14):
        ball((top[0] + dx * size, -0.1, top[2] - 0.12 * size), 0.15 * size, mat("8A4B25", 0.3))


@upright
def rock(size, colour):
    ball((0, 0, size * 0.4), size, mat(colour, 0.6), (1.2, 0.8, 0.75), 2)


@upright
def crystal(size, colour):
    for dx, s, lean in ((0, 1.0, 0.05), (-0.4, 0.62, -0.45), (0.42, 0.55, 0.5)):
        h, r = 1.4 * s * size, 0.24 * s * size
        body = cylinder((dx * size, 0, h * 0.45), r, h, mat(colour, 0.2, 0.3, 0.8), 6)
        tip = cone((dx * size + math.sin(lean) * h * 0.55, 0, h * 0.45 + h * 0.5 + r * 0.7), r, 0.0, r * 1.4,
                   mat(colour, 0.2, 0.5, 0.8), 6)
        body.rotation_euler = tip.rotation_euler = (0, lean, 0)


def puff(x, y, z, size, colour):
    soft = kit.mottled("puff" + colour, kit._scaled(colour, 0.97), colour, 0.5)
    with kit.group():
        for dx, dy, r in ((0, 0, 0.8), (-0.85, -0.18, 0.55), (0.9, -0.15, 0.58), (-0.35, 0.4, 0.55), (0.45, 0.32, 0.5)):
            ball((x + dx * size, y + dy * size, z), r * size, soft, (1, 1, 0.3), 5)


def beads(height, z, colours):
    along(height, z, 0.5, lambda x, y, z: ball((x, y, z + 0.1), 0.11, mat(random.choice(colours), 0.2, coat=0.8)),
          0.2, 0.28)


def candy():
    land(ridge(-1.4, 0.7, 0.55, 1.2), 0, "C9A6F5", "E6D4FF")
    along(ridge(-1.4, 0.7, 0.55, 1.2), 0.5, 2.6, lambda x, y, z: lollipop(x, y, z, 0.8, "FF9CC8", "FFFFFF"))
    mid = ridge(-2.8, 0.55, 0.72, 4.0)
    land(mid, 1, "FF8FB8", "FFC2D9")
    along(mid, 1.5, 2.4, lambda x, y, z: lollipop(x, y, z, random.uniform(0.9, 1.15),
                                                  random.choice(["7ED957", "FFB02E", "5CCBFF"]), "FFFFFF"))
    near = ridge(-3.9, 0.4, 0.5, 0.3)
    land(near, 2, "8FE0B0", "CFF7DD")
    beads(near, 2.2, SPRINKLES)
    along(near, 2.5, 2.9, lambda x, y, z: tree(x, y, z, random.uniform(0.55, 0.8), random.choice(["FF6FA5", "B98CFF"])))


def forest():
    land(ridge(-1.0, 0.9, 0.5, 2.0), 0, "7FC9B4", "AEE5D0")
    along(ridge(-1.0, 0.9, 0.5, 2.0), 0.5, 1.2, lambda x, y, z: pine(x, y, z, 0.6, "3F9C8C"))
    mid = ridge(-2.7, 0.6, 0.65, 0.4)
    land(mid, 1, "4FBA6A", "8EE08C")
    along(mid, 1.5, 1.5, lambda x, y, z: tree(x, y, z, random.uniform(0.75, 1.0),
                                              random.choice(["2E9E57", "4CC25E", "1F8A63"])))
    near = ridge(-4.0, 0.4, 0.55, 3.1)
    land(near, 2, "2F8F52", "6ACB5E")
    beads(near, 2.2, ["FFE066", "FF8AB0", "FFFFFF"])
    along(near, 2.6, 3.0, lambda x, y, z: pine(x, y, z, random.uniform(0.9, 1.15), "1F7A55"))


def caps(height, z):
    """Snow resting on every summit, with a ragged lower edge."""
    for i in range(1, len(XS) - 1):
        x = XS[i]
        if height(x) > height(XS[i - 1]) and height(x) >= height(XS[i + 1]):
            span = [x - 1.3 + k * 0.13 for k in range(21)]
            line = height(x) - 1.05
            top = [(u, height(u), z) for u in span]
            low = [(u, min(height(u), line + 0.22 * math.sin(u * 9)), z) for u in span]
            with kit.group():
                mesh("cap", low + top, [(k, k + 1, 22 + k, 21 + k) for k in range(20)], mat("F4FAFF"), False)


def snow():
    summit = ridge(-2.0, 3.0, 1.0, 0.15, True)
    land(summit, 0, "7FA6DE", "FFFFFF")
    caps(summit, 0.07)
    mid = ridge(-2.8, 0.55, 0.7, 2.2)
    land(mid, 1, "C4E1F8", "FFFFFF")
    along(mid, 1.5, 1.6, lambda x, y, z: pine(x, y, z, random.uniform(0.6, 0.85), "2F8C8A", True))
    near = ridge(-4.0, 0.4, 0.5, 5.0)
    land(near, 2, "EAF6FF", "FFFFFF")
    along(near, 2.5, 3.1, lambda x, y, z: pine(x, y, z, random.uniform(0.95, 1.2), "1F6F7A", True))
    along(near, 2.7, 4.3, lambda x, y, z: crystal(x, y, z, 0.7, "7FDBFF"), sink=0.4)


def beach():
    land(lambda x: -2.0 + 0.04 * math.sin(x * 4), 0, "35B8D6", "BFF6F2")
    for y in (-2.5, -2.9, -3.25):
        for _ in range(9):
            x = random.uniform(-10, 10)
            with kit.group():
                tube([(x, y, 0.2), (x + 0.4, y + 0.06, 0.2), (x + 0.8, y, 0.2)], 0.045, mat("E8FFFD"))
    land(ridge(-3.6, 0.3, 0.45, 1.0), 1, "F6C766", "FFE3A0")
    near = ridge(-4.3, 0.28, 0.6, 3.6)
    land(near, 2, "FFD887", "FFEDBE")
    along(near, 2.5, 4.2, lambda x, y, z: palm(x, y, z, random.uniform(0.85, 1.1), random.choice([-0.7, 0.7])))
    along(near, 2.7, 3.4, lambda x, y, z: rock(x, y, z, 0.22, random.choice(["FF8FB8", "C9A6F5", "FF9A5B"])))


def volcano():
    peak = ridge(-2.4, 3.4, 0.62, 0.55, True)
    land(peak, 0, "6A3140", "FF8A3D")
    for i in range(-2, 3):
        x = (i + 0.5 - 0.55) * math.tau / 0.62
        if abs(x) < 10:
            with kit.group():
                tube([(x + 0.18 * math.sin(k), peak(x) - k * 0.32, 0.3) for k in range(7)], 0.12,
                     mat("FF9A1F", 0.2, 0.7))
            puff(x + 0.5, peak(x) + 0.8, 0.2, 0.5, "B98A96")
    mid = ridge(-3.0, 0.5, 0.8, 1.1)
    land(mid, 1, "4A2018", "C8541E")
    along(mid, 1.5, 2.2, lambda x, y, z: rock(x, y, z, random.uniform(0.3, 0.55), "3A1810"))
    near = ridge(-4.1, 0.35, 0.55, 4.4)
    land(near, 2, "2C120C", "FF7A18")
    along(near, 2.5, 3.2, lambda x, y, z: crystal(x, y, z, 0.7, random.choice(["FF7A18", "FFC23D"])))


def ocean():
    for i, (base, colour) in enumerate((("-1.8", "5FD0DA"), ("-2.7", "2FA6C8"), ("-3.7", "1B78AE"))):
        wave = ridge(float(base), 0.22, 1.5 - i * 0.2, i * 2.0)
        land(wave, i, colour, "D8FBFF")
        along(wave, i + 0.4, 1.9, lambda x, y, z: ball((x, y + 0.1, z), random.uniform(0.07, 0.15),
                                                       mat("F0FFFF", 0.3)), sink=0.0)
    near = ridge(-4.5, 0.3, 0.8, 1.4)
    land(near, 4, "125A86", "3FB8C8")
    along(near, 4.5, 2.0, lambda x, y, z: crystal(x, y, z, random.uniform(0.5, 0.75),
                                                  random.choice(["FF6F91", "FF9A5B", "B98CFF"])), sink=0.3)


def night():
    land(ridge(-2.0, 2.6, 0.8, 0.8, True), 0, "40407E", "8E8ED6")
    mid = ridge(-2.9, 0.55, 0.68, 3.3)
    land(mid, 1, "2E2D66", "6C6CBE")
    along(mid, 1.5, 1.4, lambda x, y, z: pine(x, y, z, random.uniform(0.55, 0.8), "252760"))
    near = ridge(-4.0, 0.4, 0.52, 1.9)
    land(near, 2, "1C1B48", "4E4FA0")
    along(near, 2.5, 3.3, lambda x, y, z: crystal(x, y, z, random.uniform(0.65, 0.95),
                                                  random.choice(["6FF0E8", "C65CFF", "FFE45C"])))


def clouds():
    for z, y, size, colour, step in ((0, -1.9, 0.9, "D9C8FF", 2.2), (1, -3.0, 1.15, "FFD6EC", 2.6),
                                     (2, -4.3, 1.4, "FFFFFF", 3.0)):
        along(lambda x: y + 0.35 * math.sin(x * 0.7 + z * 2), z, step,
              lambda x, y, z: puff(x, y, z, size * random.uniform(0.85, 1.15), colour), 0.2, 0.0)
        land(lambda x: y - 0.5, z - 0.1, colour)


{"candy": candy, "forest": forest, "snow": snow, "beach": beach,
 "volcano": volcano, "ocean": ocean, "night": night, "clouds": clouds}[NAME]()

# Render with a transparent sky, then an id pass for the outlines.
s = bpy.context.scene
cam_data = bpy.data.cameras.new("cam")
cam_data.type = "ORTHO"
cam_data.ortho_scale = 20
cam = bpy.data.objects.new("cam", cam_data)
s.collection.objects.link(cam)
cam.location = Vector((0, 0, 40))
s.camera = cam
s.render.engine = "CYCLES"
s.cycles.samples = SAMPLES
s.cycles.use_denoising = False
s.render.film_transparent = True
s.render.resolution_x, s.render.resolution_y = int(1600 * SCALE), int(800 * SCALE)
s.view_settings.view_transform = "Standard"
s.render.image_settings.file_format = "PNG"
s.render.image_settings.color_mode = "RGBA"
s.render.filepath = OUT
bpy.ops.render.render(write_still=True)

ids = {}
number = kit._groups[0]
for obj in list(s.collection.all_objects):
    if obj.type not in ("MESH", "CURVE"):
        continue
    group = obj.get("grp")
    if group is None:
        number += 1
        group = number
    if group not in ids:
        m = bpy.data.materials.new("id%d" % group)
        m.use_nodes = True
        tree_ = m.node_tree
        tree_.nodes.clear()
        e = tree_.nodes.new("ShaderNodeEmission")
        e.inputs["Color"].default_value = ((group % 256) / 255, (group // 256) / 255, 0, 1)
        o = tree_.nodes.new("ShaderNodeOutputMaterial")
        tree_.links.new(e.outputs["Emission"], o.inputs["Surface"])
        ids[group] = m
    obj.data.materials.clear()
    obj.data.materials.append(ids[group])
s.cycles.samples = 1
s.cycles.filter_width = 0.01
s.view_settings.view_transform = "Raw"
s.render.dither_intensity = 0
s.render.filepath = OUT.replace(".png", "_id.png")
bpy.ops.render.render(write_still=True)
