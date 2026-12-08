"""Worlds 6 to 10.

blender -b --python-exit-code 1 --python themes.py -- <6..10> out.png [samples] [scale]
"""
import math
import os
import random
import sys

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import bpy  # noqa: E402
from mathutils import Matrix  # noqa: E402
import kit  # noqa: E402
from kit import ball, box, cone, cylinder, mat, mesh, ribbon, tube  # noqa: E402

args = sys.argv[sys.argv.index("--") + 1:]
WORLD = int(args[0])
OUT = args[1]
SAMPLES = int(args[2]) if len(args) > 2 else 24
SCALE = float(args[3]) if len(args) > 3 else 1.0
kit.reset(WORLD)
YS = [-11 + i * 0.2 for i in range(111)]
SPRINKLES = ["FF6FA5", "7ED957", "FFD23F", "B98CFF", "5CCBFF", "FF8A5B"]


def grouped(fn):
    def run(*a, **k):
        with kit.group():
            fn(*a, **k)

    return run


def flat_all(fn):
    def run(*a, **k):
        before = set(bpy.context.scene.collection.all_objects)
        fn(*a, **k)
        for o in set(bpy.context.scene.collection.all_objects) - before:
            kit.flat(o)

    return run


def stand(degrees=52, lift=0.35):
    """Leans a tall piece back so the near top-down camera sees its front."""

    def wrap(fn):
        def run(x, y, *a, **k):
            before = set(bpy.context.scene.collection.all_objects)
            fn(x, y, *a, **k)
            bpy.context.view_layer.update()
            turn = (Matrix.Translation((x, y, lift)) @ Matrix.Rotation(math.radians(-degrees), 4, "X")
                    @ Matrix.Translation((-x, -y, 0)))
            for o in set(bpy.context.scene.collection.all_objects) - before:
                o.matrix_world = turn @ o.matrix_world

        return run

    return wrap


def edge(x, k, wave=0.18):
    return [(x + wave * math.sin(y * kit.snap(0.9) + k), y) for y in YS]


@flat_all
def floor(base, path, swirl, speck):
    """Ground, the open path down the middle and its painted details."""
    mesh("ground", [(-9, -12, 0), (9, -12, 0), (9, 12, 0), (-9, 12, 0)], [(0, 1, 2, 3)],
         kit.mottled("base", *base, 0.55))
    ribbon(edge(-2.5, 0), edge(2.5, 2), 0.01, mat(swirl))
    ribbon(edge(-2.36, 0), edge(2.36, 2), 0.014, kit.mottled("path", *path, 0.9))
    for _ in range(34):
        x, y = random.uniform(-1.9, 1.9), random.uniform(-9.6, 9.6)
        r, turn = random.uniform(0.14, 0.3), random.uniform(0, 6)
        tube([(x + math.cos(turn + t * 9) * r * t, y + math.sin(turn + t * 9) * r * t, 0.02)
              for t in (i / 40 for i in range(41))], 0.012, mat(swirl))
    for _ in range(280):
        x, y = random.uniform(-6.4, 6.4), random.uniform(-9.8, 9.8)
        ball((x, y, 0.015), random.uniform(0.015, 0.04), mat(speck), subdiv=1)


def beads(colours=SPRINKLES):
    for side, k in ((-2.45, 0), (2.45, 2)):
        y = -10.0
        while y < 10:
            r = random.uniform(0.08, 0.13)
            ball((side + 0.18 * math.sin(y * kit.snap(0.9) + k), y, r * 0.5), r,
                 mat(random.choice(colours), 0.2, coat=0.8), (1, 1, 0.65))
            y += random.uniform(0.38, 0.62)


def lining(fn, step=(1.0, 1.5), inner=3.4, outer=5.9):
    """Walks both borders calling fn(x, y): a dense outer row and a looser inner one."""
    for side in (-1, 1):
        y = -9.8 + random.random()
        while y < 10.2:
            fn(side * (outer + random.uniform(-0.2, 0.4)), y, 1.15)
            if random.random() < 0.75:
                fn(side * (inner + random.uniform(-0.2, 0.7)), y + 0.7, 0.7)
            y += random.uniform(*step)


def scatter(fn, spots):
    for x, y in spots:
        fn(x, y)


SPOTS_A = [(-4.5, 7.6), (4.4, 3.9), (-4.4, -1.4), (4.6, -6.6)]
SPOTS_B = [(4.5, 8.0), (-4.6, 2.9), (4.3, -2.1), (-4.5, -6.3)]
SPOTS_C = [(-3.2, 9.1), (3.2, 6.0), (-3.2, 4.9), (3.2, 1.0), (-3.1, -3.6), (3.2, -4.4), (-3.2, -8.8), (3.1, -9.1)]


@grouped
def rock(x, y, size, colour, dot):
    ball((x, y, size * 0.45), size, mat(colour, 0.6), (1.15, 0.95, 0.7), 2)
    for _ in range(5):
        ball((x + random.uniform(-0.6, 0.6) * size, y + random.uniform(-0.5, 0.5) * size, size * 1.05),
             size * 0.09, mat(dot, 0.5), subdiv=1)


@grouped
def lollipop(x, y, first, second, radius=0.5):
    cylinder((x, y - 0.1, 0.45), 0.06, 0.9, mat("FFFFFF", 0.3))
    cylinder((x, y, 0.95), radius, 0.18, mat(first, 0.15, coat=0.9), 48, soft=0.07)
    tube([(x + math.cos(t * math.tau * 3) * radius * 0.86 * t, y + math.sin(t * math.tau * 3) * radius * 0.86 * t,
           1.04) for t in (i / 129 for i in range(130))], 0.05, mat(second, 0.15, coat=0.9))


# ----------------------------------------------------------------- 6: snow
@stand(54, 0.5)
def pine(x, y, size):
    green = random.choice([("1E7F6E", "2FA08A"), ("246FA0", "3C95C4"), ("1F8A5C", "34B374")])
    for i in range(4):
        r = (1.0 - i * 0.2) * size
        z = (0.25 + i * 0.42) * size
        points = 9
        turn = random.uniform(0, 6)
        verts = [(x, y, z + 0.55 * size)]
        for k in range(points * 2):
            a, rr = turn + k * math.pi / points, r if k % 2 == 0 else r * 0.74
            verts.append((x + math.cos(a) * rr, y + math.sin(a) * rr, z))
        with kit.group():
            mesh("tier", verts, [(0, 1 + k, 1 + (k + 1) % (points * 2)) for k in range(points * 2)],
                 mat(green[i % 2]), False)
        ball((x, y, z + 0.42 * size), r * 0.3, mat("F4FBFF", 0.5), (1, 1, 0.6))


@stand(60, 0.4)
@grouped
def snowman(x, y):
    ball((x, y, 0.45), 0.55, mat("F6FBFF", 0.4))
    ball((x, y - 0.05, 1.15), 0.36, mat("FFFFFF", 0.4))
    cone((x, y - 0.45, 1.2), 0.09, 0.0, 0.35, mat("FF8A2B")).rotation_euler = (math.pi / 2, 0, 0)
    for dx in (-0.13, 0.13):
        ball((x + dx, y - 0.2, 1.45), 0.055, mat("27314F", 0.2, coat=0.8))
    tube([(x + math.cos(a) * 0.36, y - 0.05 + math.sin(a) * 0.36, 0.98) for a in
          (i * math.tau / 24 for i in range(25))], 0.09, mat("F23B57"))


@stand(46, 0.3)
@grouped
def crystal(x, y, colour, size=1.0, glow=0.25):
    for dx, dy, s, lean in ((0, 0, 1.0, 0.1), (-0.42, 0.1, 0.65, -0.55), (0.4, -0.1, 0.55, 0.6), (0.1, 0.4, 0.5, 0.3)):
        h, r = 1.35 * s * size, 0.26 * s * size
        with kit.group():
            body = cylinder((x + dx * size, y + dy * size, h * 0.35), r, h, mat(colour, 0.2, glow, 0.8), 6)
            tip = cone((x + dx * size, y + dy * size, h * 0.35 + h * 0.5 + r * 0.7), r, 0.0, r * 1.4,
                       mat(colour, 0.2, glow + 0.2, 0.8), 6)
            bpy.context.view_layer.update()
            for o in (body, tip):
                o.rotation_euler = (0, lean * 0.7, 0)
            tip.location.x += math.sin(lean * 0.7) * (h * 0.5 + r * 0.7)


def snow_world():
    floor(("BEE0F7", "DAF0FF"), ("D8EEFC", "EDF8FF"), "A9D3F0", "FFFFFF")
    beads(["8FD8FF", "FFFFFF", "B7A6FF", "FF9CC0"])
    lining(lambda x, y, s: pine(x, y, s * random.uniform(0.85, 1.1)), (1.5, 2.0))
    scatter(snowman, [(-4.2, 4.8), (4.2, -7.6)])
    scatter(lambda x, y: crystal(x, y, "7FDBFF", 0.9), SPOTS_B)
    scatter(lambda x, y: lollipop(x, y, "5CCBFF", "FFFFFF", 0.42), [(3.6, 2.4), (-3.6, -5.0), (3.5, 9.3)])
    scatter(lambda x, y: rock(x, y, random.uniform(0.2, 0.34), "8FA9D6", "FFFFFF"), SPOTS_C)


# ------------------------------------------------------- 7: cookie desert
@grouped
def cookie(x, y, size):
    cylinder((x, y, 0.16), size, 0.3, kit.mottled("cookie", "C9822F", "E0A04A", 3.0), 40, soft=0.12)
    for _ in range(9):
        a, r = random.uniform(0, 6), random.uniform(0, 0.72) * size
        with kit.group():
            ball((x + math.cos(a) * r, y + math.sin(a) * r, 0.33), size * random.uniform(0.09, 0.14),
                 mat("5A2E1A", 0.25), (1, 1, 0.55), 2)


@grouped
def donut(x, y, icing, size=0.62):
    ring = [(math.cos(a), math.sin(a)) for a in (i * math.tau / 40 for i in range(41))]
    tube([(x + c * size, y + s * size, 0.24) for c, s in ring], size * 0.38, mat("E7A857", 0.5))
    with kit.group():
        tube([(x + c * size, y + s * size, 0.34) for c, s in ring], size * 0.34, mat(icing, 0.15, coat=0.9))
    for _ in range(22):
        a = random.uniform(0, 6)
        r = size + random.uniform(-0.18, 0.18) * size
        t = random.uniform(0, 6)
        px, py, z = x + math.cos(a) * r, y + math.sin(a) * r, 0.34 + size * 0.34
        tube([(px, py, z), (px + math.cos(t) * 0.13, py + math.sin(t) * 0.13, z)], 0.028,
             mat(random.choice(SPRINKLES)))


@stand(66, 0.25)
@grouped
def cactus(x, y, size):
    green = mat("35B36A", 0.4)
    tube([(x, y, 0), (x, y + 0.1, 1.5 * size)], 0.27 * size, green)
    ball((x, y + 0.1, 1.5 * size), 0.27 * size, green)
    for d, z in ((-1, 0.55), (1, 0.85)):
        pts = [(x, y, z * size), (x + d * 0.55 * size, y, z * size), (x + d * 0.6 * size, y + 0.1, (z + 0.55) * size)]
        tube(pts, 0.17 * size, green)
        ball(pts[-1], 0.17 * size, green)
    for i in range(5):
        a = i * math.tau / 5
        ball((x + math.cos(a) * 0.14, y + 0.1 + math.sin(a) * 0.14, 1.8 * size), 0.12 * size, mat("FF5C9A"), (1, 1, 0.5))
    ball((x, y + 0.1, 1.84 * size), 0.07 * size, mat("FFE45C", emit=0.2))


@stand(50, 0.25)
@grouped
def wafer(x, y, size):
    for i in range(5):
        with kit.group():
            cylinder((x, y, 0.14 + i * 0.24), (0.72 - i * 0.08) * size, 0.2,
                     mat("8A4B25" if i % 2 else "EDB562", 0.45), 28, soft=0.06)
    ball((x, y, 1.36), 0.17 * size, mat("F23B57", 0.15, coat=0.9))


def cookie_world():
    floor(("E59A45", "F2B25C"), ("FFD58C", "FFE5AC"), "D98C3A", "F8CE84")
    beads()
    lining(lambda x, y, s: wafer(x, y, s) if s > 1 else rock(x, y, 0.34, "C9702F", "FFD58C"), (1.7, 2.3))
    scatter(lambda x, y: cactus(x, y, random.uniform(1.1, 1.35)), SPOTS_A + [(5.6, 6.0), (-5.6, -3.8), (5.5, 0.4)])
    scatter(lambda x, y: cookie(x, y, random.uniform(0.75, 0.95)), SPOTS_B + [(-5.4, 5.6), (5.5, -8.9)])
    scatter(lambda x, y: donut(x, y, random.choice(["FF6FA5", "8A4B2D", "7FD6FF", "B98CFF"])),
            [(-4.0, 0.9), (4.1, 6.0), (-4.1, -8.4), (4.0, -4.4)])
    scatter(lambda x, y: lollipop(x, y, "FF6FA5", "FFF6C8", 0.36), [(-3.4, 5.9), (3.4, -0.4), (-3.4, -2.8)])


# ------------------------------------------------------- 8: crystal cave
@stand(46, 0.3)
@grouped
def mushroom(x, y, colour, size=1.0):
    for dx, dy, s in ((0, 0, 1.0), (-0.55, -0.25, 0.6), (0.52, -0.3, 0.5)):
        cx, cy, r = x + dx * size, y + dy * size, 0.55 * s * size
        cylinder((cx, cy, r * 0.6), r * 0.34, r * 1.2, mat("E8D9FF", 0.5))
        with kit.group():
            ball((cx, cy, r * 1.35), r, mat(colour, 0.2, 0.35, 0.8), (1, 1, 0.62))
        for i in range(5):
            a = i * 1.3
            ball((cx + math.cos(a) * r * 0.55, cy + math.sin(a) * r * 0.55, r * 1.85), r * 0.12,
                 mat("FFFFFF", emit=0.4), subdiv=2)


@flat_all
def pool(x, y, rx, ry, colour, light):
    for i, (c, k) in enumerate(((colour, 1.0), (light, 0.6))):
        outline = [(x + math.cos(a) * rx * k * (1 + 0.12 * math.sin(3 * a)),
                    y + math.sin(a) * ry * k * (1 + 0.1 * math.cos(2 * a)), 0.02 + i * 0.006)
                   for a in (j * math.tau / 40 for j in range(40))]
        mesh("pool", outline, [tuple(range(40))], mat(c, emit=0.25), False)


def cave_world():
    floor(("2E2160", "43307F"), ("6A55AE", "8670C8"), "9B86E0", "A892E8")
    for p in ((-5.2, 5.0), (5.4, -0.8), (-5.4, -7.6)):
        pool(*p, 1.5, 2.0, "1DA8C9", "6FF0E8")
    beads(["6FF0E8", "FF8BD0", "FFE45C", "B7A6FF"])
    lining(lambda x, y, s: rock(x, y, 0.62 * s, random.choice(["3A2A72", "2A1E58", "4A3590"]), "8C74D0"), (0.9, 1.4))
    scatter(lambda x, y: crystal(x, y, random.choice(["C65CFF", "35E0E8", "FF5CB8"]), 1.25),
            SPOTS_A + [(5.7, 6.4), (-5.8, 0.6), (5.7, -9.2)])
    scatter(lambda x, y: mushroom(x, y, random.choice(["36C9FF", "FF7AC8", "FFB02E"])), SPOTS_B)
    scatter(lambda x, y: crystal(x, y, random.choice(["35E0E8", "FF5CB8", "FFD23F"]), 0.55), SPOTS_C)


# --------------------------------------------------- 9: chocolate volcano
@stand(50, 0.8)
@grouped
def volcano(x, y, size):
    cone((x, y, 0.7 * size), 1.5 * size, 0.5 * size, 1.4 * size, kit.mottled("choc", "5A2C18", "74391F", 2.0), 14)
    with kit.group():
        ball((x, y, 1.4 * size), 0.5 * size, mat("FF9A1F", emit=0.7), (1, 1, 0.25))
    for i in range(6):
        a = i * math.tau / 6 + random.uniform(-0.3, 0.3)
        reach = random.uniform(0.7, 1.0)
        pts = [(x + math.cos(a) * r * size, y + math.sin(a) * r * size, (1.45 - (r - 0.45) * 1.4) * size)
               for r in (0.35, 0.6, reach)]
        tube(pts, 0.12 * size, mat("FF7A18", 0.2, 0.6, 0.8))
        ball(pts[-1], 0.16 * size, mat("FFC23D", 0.2, 0.6, 0.8))


@flat_all
def river(side):
    centre = lambda y: side * (4.75 + 0.5 * math.sin(y * kit.snap(0.7) + side))
    for i, (colour, half) in enumerate((("3A1A10", 0.85), ("C8431A", 0.66), ("FF8A1F", 0.45), ("FFD23F", 0.16))):
        ribbon([(centre(y) - half, y) for y in YS], [(centre(y) + half, y) for y in YS], 0.02 + i * 0.006,
               mat(colour, emit=0.0 if i == 0 else 0.35))


@grouped
def choc_bar(x, y, spin):
    c, s = math.cos(spin), math.sin(spin)
    for i in range(3):
        for j in range(2):
            u, v = (i - 1) * 0.44, (j - 0.5) * 0.44
            with kit.group():
                box((x + u * c - v * s, y + u * s + v * c, 0.15), (0.42, 0.42, 0.28), mat("7A3E22", 0.3), 0.1, spin)


def volcano_world():
    floor(("4A2418", "63301E"), ("B9724A", "D08C5C"), "E0A06C", "E6B080")
    river(-1)
    river(1)
    beads(["FFD23F", "FF7A45", "FFF0D0", "F23B57"])
    lining(lambda x, y, s: rock(x * 1.06, y, 0.5 * s, random.choice(["32170F", "44200F", "5A2A18"]), "FF9A3C"),
           (1.0, 1.5), inner=3.3, outer=6.0)
    scatter(lambda x, y: volcano(x, y, 0.95), [(-5.2, 6.8), (5.3, 1.9), (-5.3, -4.6), (5.2, -8.2)])
    scatter(lambda x, y: choc_bar(x, y, random.uniform(-0.7, 0.7)), [(3.5, 7.6), (-3.5, 2.2), (3.5, -3.8), (-3.5, -8.2)])
    scatter(lambda x, y: lollipop(x, y, "8A4B2D", "FFE9C8", 0.46), [(-3.5, 8.9), (3.4, 4.8), (-3.4, -1.7), (3.5, -6.3)])


# ------------------------------------------------------ 10: cloud kingdom
@grouped
def cloud(x, y, size, colour="FFFFFF"):
    material = mat(colour, 0.6, 0.22)
    for dx, dy, r in ((0, 0, 0.75), (-0.72, -0.12, 0.52), (0.75, -0.08, 0.55), (-0.3, 0.45, 0.5), (0.36, 0.42, 0.46)):
        ball((x + dx * size, y + dy * size, r * size * 0.45), r * size, material, (1, 1, 0.72))


@stand(62, 0.7)
@grouped
def tower(x, y, roof, size=1.0):
    cylinder((x, y, 0.8 * size), 0.46 * size, 1.6 * size, mat("FFEFF6", 0.5), 24, soft=0.05)
    with kit.group():
        cone((x, y, 2.0 * size), 0.68 * size, 0.0, 0.95 * size, mat(roof, 0.2, coat=0.8), 24)
    ball((x, y, 2.52 * size), 0.1 * size, mat("FFD23F", 0.2, coat=0.9))
    with kit.group():
        box((x, y - 0.47 * size, 0.75 * size), (0.22 * size, 0.06, 0.4 * size), mat("6C5CC8", 0.3), 0.08)


@flat_all
def rainbow(x, y, radius):
    for i, c in enumerate(["FF5C7A", "FF9A3C", "FFE45C", "6FDB6A", "5CCBFF", "A98CFF"]):
        r = radius - i * 0.17
        tube([(x + math.cos(a) * r, y + math.sin(a) * r, 0.05) for a in (k * math.pi / 40 for k in range(41))],
             0.085, mat(c))


def cloud_world():
    floor(("6FB7F5", "93CEFF"), ("F8E4F4", "FFF1FA"), "F5C2E6", "D6EEFF")
    rainbow(-4.7, 4.2, 1.6)
    rainbow(4.7, -4.6, 1.6)
    beads(["FFD23F", "FF9CC0", "B7A6FF", "8FE3C0"])
    lining(lambda x, y, s: cloud(x, y, s * 0.85, random.choice(["FFFFFF", "FFE3F2", "E8E2FF"])), (1.2, 1.7))
    for x, y in ((-4.9, 7.6), (4.9, 3.4), (-4.9, -2.4), (4.9, -7.4)):
        cloud(x, y - 0.2, 1.25)
        tower(x - 0.55, y, "FF6FA5", 0.85)
        tower(x + 0.55, y, "7C8CFF", 0.85)
        tower(x, y - 0.45, "B98CFF", 1.1)
    scatter(lambda x, y: lollipop(x, y, random.choice(["FF6FA5", "8FE3C0", "FFB02E"]), "FFFFFF", 0.42),
            [(3.5, 7.2), (-3.5, 1.2), (3.5, -1.3), (-3.5, -6.0), (3.4, 9.4)])


{6: snow_world, 7: cookie_world, 8: cave_world, 9: volcano_world, 10: cloud_world}[WORLD]()
kit.scene(OUT, SAMPLES, SCALE)
