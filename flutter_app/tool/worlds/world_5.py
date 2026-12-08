"""World 5: candy beach.

blender -b --python-exit-code 1 --python world_5.py -- out.png [samples] [scale]
"""
import math
import os
import random
import sys

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import bpy  # noqa: E402
import kit  # noqa: E402
from kit import ball, box, cone, cylinder, mat, mesh, ribbon, tube  # noqa: E402

args = sys.argv[sys.argv.index("--") + 1:]
OUT = args[0]
SAMPLES = int(args[1]) if len(args) > 1 else 96
SCALE = float(args[2]) if len(args) > 2 else 1.0

kit.reset(5)
YS = [-11 + i * 0.2 for i in range(111)]


def shore(y):
    return -4.25 + 0.55 * math.sin(y * kit.snap(0.62)) + 0.22 * math.sin(y * kit.snap(1.7) + 1)


def grouped(fn):
    def run(*a, **k):
        with kit.group():
            fn(*a, **k)

    return run


def flat_all(fn):
    def run():
        before = set(bpy.context.scene.collection.all_objects)
        fn()
        for o in set(bpy.context.scene.collection.all_objects) - before:
            kit.flat(o)

    return run


@flat_all
def ground():
    sand = kit.mottled("sand", "EFB452", "F8CC70", 0.5)
    mesh("ground", [(-9, -12, 0), (9, -12, 0), (9, 12, 0), (-9, 12, 0)], [(0, 1, 2, 3)], sand)

    path = kit.mottled("path", "FAD58A", "FFE3A6", 0.9, bump=0.1)
    edge = lambda x, k: [(x + 0.18 * math.sin(y * kit.snap(0.9) + k), y) for y in YS]
    ribbon(edge(-2.35, 0), edge(2.35, 2), 0.012, path)

    wet = mat("D9A45C", 0.35)
    ribbon([(-9, y) for y in YS], [(shore(y) + 0.45, y) for y in YS], 0.02, wet)
    bands = [("7FE8E0", 0.0), ("35CBD6", 0.55), ("17A5C9", 1.25), ("0F84BC", 2.2)]
    for i, (colour, inset) in enumerate(bands):
        ribbon([(-9, y) for y in YS], [(shore(y) - inset, y) for y in YS], 0.03 + i * 0.004,
               mat(colour, 0.18, coat=0.6))
    foam = mat("FFFFFF", 0.5, emit=0.15)
    tube([(shore(y), y, 0.04) for y in YS], 0.09, foam)
    tube([(shore(y) - 0.55 + 0.1 * math.sin(y * kit.snap(3)), y, 0.045) for y in YS], 0.035, foam)
    for _ in range(170):
        y = random.uniform(-10, 10)
        ball((shore(y) + random.uniform(-0.3, 0.16), y, 0.05), random.uniform(0.025, 0.075), foam, subdiv=2)


def pebbles():
    """Candy sprinkles marking both sides of the path."""
    colours = ["FF6FA5", "7ED957", "FFD23F", "B98CFF", "5CCBFF", "FF8A5B"]
    for side, k in ((-2.35, 0), (2.35, 2)):
        y = -10.0
        while y < 10:
            x = side + 0.18 * math.sin(y * kit.snap(0.9) + k) + random.uniform(-0.06, 0.06)
            r = random.uniform(0.07, 0.13)
            ball((x, y, r * 0.5), r, mat(random.choice(colours), 0.2, coat=0.8), (1, 1, 0.65))
            y += random.uniform(0.34, 0.6)
    for _ in range(260):
        x, y = random.uniform(-3.4, 6.4), random.uniform(-10, 10)
        r = random.uniform(0.018, 0.04)
        centre = abs(x) < 2.1
        kit.flat(ball((x, y, r * 0.3), r * (0.7 if centre else 1), mat("F0C470" if centre else "E3AA55"), subdiv=1))


def leaf(base, angle, length, width, material):
    ax, ay = math.cos(angle), math.sin(angle)
    steps, verts = 16, []
    for i in range(steps + 1):
        t = i / steps
        r = t * length
        z = base[2] + 0.55 * math.sin(t * math.pi * 0.85) - 0.35 * t * t
        w = width * math.sin(math.pi * min(0.97, t * 0.9 + 0.06)) * (1.0 if i % 2 else 0.62)
        cx, cy = base[0] + ax * r, base[1] + ay * r
        verts += [(cx - ay * w, cy + ax * w, z - 0.12), (cx, cy, z), (cx + ay * w, cy - ax * w, z - 0.12)]
    faces = []
    for i in range(steps):
        a, b = i * 3, (i + 1) * 3
        faces += [(a, b, b + 1, a + 1), (a + 1, b + 1, b + 2, a + 2)]
    mesh("leaf", verts, faces, material, smooth=False)
    tube([(verts[i * 3 + 1][0], verts[i * 3 + 1][1], verts[i * 3 + 1][2] + 0.01) for i in range(steps)],
         0.022, mat("A8E063"))


def palm(x, y, lean, size=1.0):
    trunk = [(x + lean * t * t, y + 0.2 * t, 1.9 * size * t) for t in (i / 9 for i in range(10))]
    for i in range(9):
        tube(trunk[i:i + 2], (0.2 - i * 0.01) * size, mat("B9773C" if i % 2 else "A5652F", 0.7))
    top = (trunk[-1][0], trunk[-1][1], trunk[-1][2])
    turn = random.uniform(0, 6)
    for i in range(8):
        leaf(top, turn + i * math.tau / 8 + random.uniform(-0.15, 0.15), 1.75 * size, 0.38 * size,
             mat("2FB457" if i % 2 else "4FD066", 0.4))
    for dx, dy in ((0.17, 0.05), (-0.12, 0.14), (-0.04, -0.17)):
        ball((top[0] + dx, top[1] + dy, top[2] + 0.12), 0.16 * size, mat("8A4B25", 0.35, coat=0.4))


@grouped
def umbrella(x, y, first, second, radius=1.15):
    cylinder((x, y, 0.6), 0.05, 1.2, mat("FFFFFF", 0.3))
    sectors, rings = 12, 6
    for s in range(sectors):
        verts, faces = [], []
        for r in range(rings + 1):
            t = r / rings
            for e in range(5):
                a = (s + e / 4) * math.tau / sectors
                scallop = 1 + 0.07 * math.sin(math.pi * e / 4) * t ** 4
                rad = radius * t * scallop
                verts.append((x + math.cos(a) * rad, y + math.sin(a) * rad, 1.55 - 0.55 * t * t))
        for r in range(rings):
            for e in range(4):
                a = r * 5 + e
                faces.append((a, a + 5, a + 6, a + 1))
        mesh("canopy", verts, faces, mat(first if s % 2 else second, 0.28, coat=0.5))
    ball((x, y, 1.62), 0.13, mat("FFD23F", 0.2, coat=0.8))


@grouped
def candy_cane(x, y, angle, size=1.0):
    """Lying on the sand so the hook reads from above."""
    pts = [(0, -0.8), (0, 0.2)]
    pts += [(0.35 - 0.35 * math.cos(a), 0.2 + 0.35 * math.sin(a)) for a in (i * math.pi / 14 for i in range(1, 15))]
    dense = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(1, int(math.hypot(x1 - x0, y1 - y0) / 0.07))
        dense += [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n) for i in range(n)]
    c, s = math.cos(angle), math.sin(angle)
    world = [(x + (px * c - py * s) * size, y + (px * s + py * c) * size, 0.16 * size) for px, py in dense]
    for i in range(0, len(world) - 1, 3):
        tube(world[i:i + 4], 0.14 * size, mat("F23B57" if (i // 3) % 2 else "FFF6F6", 0.15, coat=0.9))
    for end in (world[0], world[-1]):
        ball(end, 0.14 * size, mat("F23B57", 0.15, coat=0.9))


@grouped
def lollipop(x, y, first, second, radius=0.5):
    cylinder((x, y - 0.1, 0.45), 0.06, 0.9, mat("FFFFFF", 0.3))
    z = 0.95
    cylinder((x, y, z), radius, 0.18, mat(first, 0.15, coat=0.9), 48, soft=0.07)
    swirl = []
    for i in range(130):
        t = i / 129
        a, r = t * math.tau * 3, radius * 0.86 * t
        swirl.append((x + math.cos(a) * r, y + math.sin(a) * r, z + 0.09))
    tube(swirl, 0.05, mat(second, 0.15, coat=0.9))


@grouped
def starfish(x, y, colour, size=0.45):
    spin = random.uniform(0, 6)
    verts = [(x, y, 0.24 * size)]
    for i in range(10):
        a, r = spin + i * math.pi / 5, size if i % 2 == 0 else size * 0.42
        verts.append((x + math.cos(a) * r, y + math.sin(a) * r, 0.05))
    o = mesh("star", verts, [(0, 1 + i, 1 + (i + 1) % 10) for i in range(10)], mat(colour, 0.35, coat=0.5))
    kit.bevel(o, 0.05)
    for i in range(0, 10, 2):
        vx, vy, _ = verts[1 + i]
        for t in (0.25, 0.5, 0.72):
            ball((x + (vx - x) * t, y + (vy - y) * t, 0.24 * size * (1 - t) + 0.07), 0.03, mat("FFF0D0"), subdiv=1)


@grouped
def shell(x, y, colour, size=0.36):
    spin = random.uniform(-0.8, 0.8) + math.pi / 2
    for i in range(7):
        a = spin + (i - 3) * 0.32
        tube([(x, y, 0.07), (x + math.cos(a) * size, y + math.sin(a) * size, 0.07)], 0.065, mat(colour, 0.25, coat=0.7))
        ball((x + math.cos(a) * size, y + math.sin(a) * size, 0.07), 0.072, mat(colour, 0.25, coat=0.7), subdiv=2)
    ball((x, y, 0.08), 0.1, mat("FFF3E8", 0.25))


def sandcastle(x, y):
    sand = kit.mottled("castle", "E8B055", "F5C770", 2.0, bump=0.5)
    box((x, y, 0.22), (1.5, 1.2, 0.45), sand)
    box((x, y, 0.62), (0.75, 0.6, 0.42), sand)
    box((x, y - 0.61, 0.17), (0.28, 0.04, 0.34), mat("9A6428", 0.9), 0.015)
    for dx, dy in ((-0.75, -0.6), (0.75, -0.6), (-0.75, 0.6), (0.75, 0.6)):
        cylinder((x + dx, y + dy, 0.4), 0.27, 0.8, sand, soft=0.04)
        cone((x + dx, y + dy, 1.02), 0.34, 0.0, 0.48, mat("FF6FA5", 0.2, coat=0.7))
    cylinder((x, y, 1.15), 0.025, 0.7, mat("FFFFFF"))
    mesh("flag", [(x, y, 1.5), (x + 0.55, y, 1.38), (x, y, 1.22)], [(0, 1, 2)], mat("5CCBFF", 0.3), False)


@grouped
def beach_ball(x, y, radius=0.45):
    colours = ["F23B57", "FFFFFF", "FFD23F", "FFFFFF", "2F9BFF", "FFFFFF"]
    o = ball((x, y, radius), radius, mat(colours[0], 0.15, coat=0.9), subdiv=5)
    for c in colours[1:]:
        o.data.materials.append(mat(c, 0.15, coat=0.9))
    for p in o.data.polygons:
        a = math.atan2(p.center.y, p.center.x)
        p.material_index = int((a + math.pi) / math.tau * 6) % 6
    o.rotation_euler = (0.5, 0.3, 0.4)


@grouped
def ring(x, y):
    """Swim ring floating on the sea."""
    for i in range(8):
        a0, a1 = i * math.tau / 8, (i + 1) * math.tau / 8
        pts = [(x + math.cos(a0 + (a1 - a0) * k / 6) * 0.55, y + math.sin(a0 + (a1 - a0) * k / 6) * 0.55, 0.2)
               for k in range(7)]
        tube(pts, 0.19, mat("FF6FA5" if i % 2 else "FFFFFF", 0.15, coat=0.9))


@grouped
def towel(x, y, first, second, spin):
    c, s = math.cos(spin), math.sin(spin)
    for i in range(7):
        d = (i - 3) * 0.2
        box((x - s * d, y + c * d, 0.04), (1.1, 0.2, 0.05), mat(first if i % 2 else second, 0.8), 0.012, spin)


@grouped
def tuft(x, y, size=1.0):
    for _ in range(14):
        a, r = random.uniform(0, 6), random.uniform(0.2, 0.55) * size
        tube([(x, y, 0), (x + math.cos(a) * r * 0.5, y + math.sin(a) * r * 0.5, 0.35 * size),
              (x + math.cos(a) * r, y + math.sin(a) * r, 0.28 * size)], 0.03,
             mat(random.choice(["3DBE5C", "66D36E", "2C9E52"])))


@grouped
def hibiscus(x, y, colour):
    for i in range(5):
        a = i * math.tau / 5
        ball((x + math.cos(a) * 0.17, y + math.sin(a) * 0.17, 0.24), 0.16, mat(colour, 0.35), (1, 1, 0.4))
    ball((x, y, 0.32), 0.08, mat("FFD23F", 0.3, emit=0.1))


def bush(x, y, size=1.0):
    for _ in range(9):
        r = random.uniform(0.25, 0.46) * size
        ball((x + random.uniform(-0.55, 0.55) * size, y + random.uniform(-0.45, 0.45) * size, r * 0.7), r,
             mat(random.choice(["2FAE63", "43C46B", "1F9159"]), 0.4, coat=0.3))
    for _ in range(4):
        hibiscus(x + random.uniform(-0.6, 0.6) * size, y + random.uniform(-0.5, 0.5) * size + 0.1,
                 random.choice(["FF4F8B", "FF7A45", "C96BFF"]))


@grouped
def frond(x, y, angle, length, colour):
    leaf((x, y, 0.1), angle, length, length * 0.24, mat(colour, 0.5))


def rosette(x, y, size, colours=("1F8F5A", "35B866", "6AD464")):
    """Layered tropical leaves, the filler between props."""
    turn = random.uniform(0, 6)
    for layer, colour in enumerate(colours):
        count = 7 - layer
        for i in range(count):
            frond(x, y, turn + layer * 0.45 + i * math.tau / count, size * (1.0 - layer * 0.24), colour)


@grouped
def rock(x, y, size, colour="8F6BB5"):
    ball((x, y, size * 0.45), size, mat(colour, 0.6), (1.15, 0.95, 0.7), 2)
    for _ in range(6):
        ball((x + random.uniform(-0.6, 0.6) * size, y + random.uniform(-0.5, 0.5) * size, size * 1.05),
             size * 0.09, mat("C9AEE6", 0.5), subdiv=1)


@flat_all
def details():
    """Swirls, ripples and little clovers painted on the open sand."""
    for _ in range(34):
        x, y = random.uniform(-1.9, 1.9), random.uniform(-9.6, 9.6)
        r, turn = random.uniform(0.14, 0.3), random.uniform(0, 6)
        pts = [(x + math.cos(turn + t * 9) * r * t, y + math.sin(turn + t * 9) * r * t, 0.02)
               for t in (i / 40 for i in range(41))]
        tube(pts, 0.012, mat("F2C46E"))
    for _ in range(70):
        x, y = random.uniform(-3.2, 6.4), random.uniform(-9.6, 9.6)
        if abs(x) < 1.6 and random.random() < 0.6:
            continue
        tube([(x - 0.22, y, 0.02), (x, y + 0.07, 0.02), (x + 0.22, y, 0.02)], 0.016, mat("E0A248"))


ground()
details()
pebbles()

# Thick tropical border on the dune side.
y = -9.8
while y < 10:
    rosette(6.15 + random.uniform(-0.25, 0.2), y, random.uniform(1.0, 1.5))
    if random.random() < 0.6:
        rosette(5.0 + random.uniform(-0.4, 0.4), y + 0.9, random.uniform(0.6, 0.9),
                ("17806B", "27A884", "55CDA0"))
    y += random.uniform(1.4, 2.0)
for rx, ry, rs in ((3.15, 5.2, 0.3), (3.45, 4.95, 0.2), (3.1, 0.0, 0.26), (3.2, -6.9, 0.34),
                   (3.55, -7.2, 0.2), (3.1, 9.5, 0.24), (-3.0, 4.6, 0.27), (-3.35, 4.35, 0.18),
                   (-3.05, -3.5, 0.3), (-3.1, -9.4, 0.25)):
    rock(rx, ry, rs)
for rx, ry in ((-3.25, 8.0), (-3.3, 2.7), (-3.4, -1.9), (-3.3, -7.4)):
    rosette(rx, ry, random.uniform(0.7, 0.9))

# Right-hand side: the dune.
palm(5.2, 7.4, -0.7, 1.1)
bush(5.8, 6.0)
umbrella(4.0, 4.5, "F23B57", "FFF6F6")
towel(3.9, 3.0, "5CCBFF", "FFFFFF", 0.25)
beach_ball(5.4, 2.8)
lollipop(5.6, 0.9, "FF6FA5", "FFFFFF", 0.58)
lollipop(4.7, 0.2, "7ED957", "FFF6C8", 0.42)
tuft(4.1, 1.2)
sandcastle(4.3, -2.2)
shell(3.3, -1.2, "FF9CC0")
palm(5.9, -5.2, -0.7)
bush(5.6, -6.4, 0.9)
candy_cane(3.7, -5.9, -0.5, 1.15)
umbrella(4.4, -8.2, "B98CFF", "FFE45C", 1.05)
starfish(3.2, 8.5, "FF7A45")
starfish(3.4, -3.9, "FF5C8A", 0.38)
candy_cane(3.4, 7.2, 0.7)
tuft(6.0, 9.0, 1.2)
tuft(3.2, -9.0)
tuft(6.0, -0.9)

# Left-hand side: shore and sea.
palm(-3.35, 6.3, -0.8, 0.95)
tuft(-3.1, 5.6)
starfish(-3.0, 3.6, "FFB02E")
shell(-3.4, 1.9, "FFC7DD", 0.4)
umbrella(-3.45, -0.5, "2F9BFF", "FFFFFF", 0.95)
candy_cane(-2.95, -2.6, -2.4, 0.9)
palm(-3.5, -6.6, -0.75, 0.9)
starfish(-3.0, -8.4, "FF5C8A")
shell(-3.2, -4.4, "C9A6FF")
shell(-3.0, 9.0, "FFD9A0")
ring(-5.6, 3.4)
ring(-5.5, -3.3)
beach_ball(-5.4, 8.3, 0.38)
for cx, cy in ((-5.9, 5.8), (-5.7, -0.9), (-6.0, -8.0)):
    for i in range(5):
        ball((cx + random.uniform(-0.4, 0.4), cy + random.uniform(-0.4, 0.4), 0.05),
             random.uniform(0.16, 0.34), mat("D9855F", 0.5), (1, 1, 0.6))

# Filling the gaps so both edges feel as lush as the other worlds.
bush(6.1, 4.2, 1.1)
bush(3.5, 5.9, 0.75)
bush(6.0, -1.9, 1.0)
bush(3.6, -7.1, 0.65)
bush(5.9, -9.2, 1.0)
bush(-3.2, 7.6, 0.55)
bush(-3.2, -5.4, 0.6)
for hx, hy, hc in ((3.3, 2.0, "FF4F8B"), (5.9, 5.1, "FF7A45"), (3.2, -2.9, "C96BFF"),
                   (6.1, -7.4, "FF4F8B"), (-3.1, 0.9, "FF7A45"), (-3.1, -7.5, "C96BFF")):
    hibiscus(hx, hy, hc)
    hibiscus(hx + 0.38, hy - 0.22, hc)
    tuft(hx - 0.1, hy - 0.3, 0.8)
lollipop(3.4, 3.9, "FFB02E", "FFFFFF", 0.36)
lollipop(5.7, -3.6, "5CCBFF", "FFFFFF", 0.5)
starfish(5.3, -0.7, "FF7A45", 0.42)
shell(5.0, 8.9, "FF9CC0", 0.42)
beach_ball(3.5, -4.9, 0.34)

kit.scene(OUT, SAMPLES, SCALE)
