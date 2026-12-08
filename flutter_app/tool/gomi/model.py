"""Gomi: model, materials, lights and camera. Run through animate.py."""
import bpy, math, sys
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def lin(hex_):
    def c(v):
        v /= 255
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    return (c(hex_ >> 16 & 255), c(hex_ >> 8 & 255), c(hex_ & 255), 1)


def mat(name, color, rough=0.25, sss=0.0, coat=0.0, emit=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = lin(color)
    b.inputs['Roughness'].default_value = rough
    if sss:
        b.inputs['Subsurface Weight'].default_value = sss
        b.inputs['Subsurface Scale'].default_value = 0.15
    b.inputs['Coat Weight'].default_value = coat
    b.inputs['Coat Roughness'].default_value = 0.05
    if emit:
        b.inputs['Emission Color'].default_value = lin(color)
        b.inputs['Emission Strength'].default_value = emit
    return m


PINK = mat('gummy', 0xFF4FA3, 0.22, sss=0.6, coat=0.8)
BELLY = mat('belly', 0xFFC4E1, 0.28, sss=0.5, coat=0.6)
INNER = mat('inner', 0xFF9BCB, 0.3, sss=0.5, coat=0.5)
INK = mat('ink', 0x2A0F45, 0.05, coat=1.0)
WHITE = mat('white', 0xFFFFFF, 0.2, emit=0.8)
CREAM = mat('cream', 0xFFF4F8, 0.2, coat=0.8, sss=0.3)
RED = mat('red', 0xFF2D55, 0.18, coat=1.0, sss=0.3)
CHEEK = mat('cheek', 0xFF2F7E, 0.45, sss=0.5)


def smooth(o):
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def ball(name, loc, scale, material, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=96, ring_count=48, location=loc, rotation=rot)
    o = bpy.context.object
    o.name = name
    o.scale = scale
    o.data.materials.append(material)
    return smooth(o)


def tube(name, points, radius, material, taper=None):
    cu = bpy.data.curves.new(name, 'CURVE')
    cu.dimensions = '3D'
    cu.bevel_depth = radius
    cu.bevel_resolution = 12
    cu.use_fill_caps = True
    s = cu.splines.new('BEZIER')
    s.bezier_points.add(len(points) - 1)
    for i, p in enumerate(points):
        bp = s.bezier_points[i]
        bp.co = p
        bp.handle_left_type = bp.handle_right_type = 'AUTO'
        if taper:
            bp.radius = taper[i]
    o = bpy.data.objects.new(name, cu)
    scene.collection.objects.link(o)
    cu.materials.append(material)
    return o


# Camera looks along +Y: the face is on the -Y side.
head_c = Vector((0, 0, 2.05))
HX, HY, HZ = 1.25, 1.02, 1.03

# Head and body are fused into one soft gummy.
ball('head', head_c, (HX, HY, HZ), PINK)
ball('body', (0, 0.08, 0.78), (0.86, 0.74, 0.82), PINK)
ball('belly', (0, -0.42, 0.72), (0.55, 0.36, 0.58), BELLY)


def face_y(x, z, lift=0.0):
    k = 1 - (x / HX) ** 2 - ((z - head_c.z) / HZ) ** 2
    return -HY * math.sqrt(max(k, 0)) - lift


def ear(side):
    def cone(name, base, r, h, material, flat):
        bpy.ops.mesh.primitive_cone_add(vertices=64, radius1=r, radius2=r * 0.12, depth=h, location=base)
        o = bpy.context.object
        o.name = name
        o.rotation_euler = (math.radians(-6), math.radians(30 * side), 0)
        o.scale = (1, flat, 1)
        bev = o.modifiers.new('bev', 'BEVEL')
        bev.width = r * 0.28
        bev.segments = 12
        sub = o.modifiers.new('sub', 'SUBSURF')
        sub.render_levels = 2
        o.data.materials.append(material)
        return smooth(o)
    cone('ear', (side * 0.82, 0.02, 2.93), 0.47, 0.78, PINK, 0.55)
    cone('earin', (side * 0.82, -0.21, 2.91), 0.27, 0.5, INNER, 0.3)


for side in (-1, 1):
    ear(side)
    ex, ez = side * 0.47, 2.08
    ball('eye', (ex, face_y(ex, ez, -0.035), ez), (0.215, 0.12, 0.265), INK, rot=(0, 0, math.radians(18 * side)))
    ball('glint', (ex - 0.065, face_y(ex, ez, 0.092), ez + 0.1), (0.072, 0.035, 0.08), WHITE)
    ball('glint2', (ex + 0.07, face_y(ex, ez, 0.088), ez - 0.09), (0.032, 0.02, 0.032), WHITE)
    cx, cz = side * 0.8, 1.74
    ball('cheek', (cx, face_y(cx, cz, -0.012), cz), (0.17, 0.04, 0.1), CHEEK, rot=(0, 0, math.radians(38 * side)))
    for dz, tilt in ((0.05, 0.1), (-0.11, -0.04)):
        pts = [(side * 0.92, face_y(0.92, 1.8 + dz, 0.02), 1.78 + dz),
               (side * 1.28, -0.66, 1.8 + dz + tilt * 0.5),
               (side * 1.6, -0.52, 1.79 + dz + tilt)]
        tube('whisker', pts, 0.015, CREAM, taper=(1.0, 0.8, 0.25))
    # Front paws and haunches.
    ball('paw', (side * 0.38, -0.68, 0.2), (0.28, 0.34, 0.2), PINK)
    ball('haunch', (side * 0.66, -0.05, 0.42), (0.36, 0.52, 0.42), PINK)
    for t in (-0.09, 0.09):
        tube('toe', [(side * 0.38 + t, -1.005, 0.25), (side * 0.38 + t, -1.03, 0.15)], 0.012, INNER)

nz = 1.82
ball('nose', (0, face_y(0, nz, 0.0), nz), (0.085, 0.05, 0.055), RED)
mz = 1.68
for side in (-1, 1):
    pts = [(0, face_y(0, mz + 0.05, 0.015), mz + 0.05),
           (side * 0.075, face_y(0.075, mz - 0.04, 0.015), mz - 0.04),
           (side * 0.17, face_y(0.17, mz + 0.015, 0.015), mz + 0.015)]
    tube('mouth', pts, 0.022, INK)

# Candy cane tail, striped along its length.
tail = tube('tail', [(0.45, 0.45, 0.35), (1.25, 0.35, 0.3), (1.65, 0.15, 0.85), (1.5, 0.1, 1.45), (1.15, 0.1, 1.42)], 0.17, CREAM)
bpy.context.view_layer.objects.active = tail
tail.select_set(True)
tail.data.resolution_u = 48
bpy.ops.object.convert(target='MESH')
tail = bpy.context.object
tail.data.materials.append(RED)
ring = 4 + 2 * 12
for p in tail.data.polygons:
    seg = p.index // ring
    p.material_index = 1 if ((seg + (p.index % ring) // 4) // 9) % 2 else 0
smooth(tail)
ball('tailtip', (1.15, 0.1, 1.42), (0.17, 0.17, 0.17), RED)

# Soft contact shadow.
bpy.ops.mesh.primitive_plane_add(size=20, location=(0, 0, 0))
bpy.context.object.is_shadow_catcher = True


def area(loc, energy, size, color):
    l = bpy.data.lights.new('a', 'AREA')
    l.energy = energy
    l.size = size
    l.color = color
    o = bpy.data.objects.new('a', l)
    scene.collection.objects.link(o)
    o.location = loc
    o.rotation_euler = (Vector((0, 0, 1.5)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()


area((-3.5, -4, 5), 330, 2.5, (1.0, 0.95, 0.92))
area((4.5, -3, 2), 90, 4, (0.82, 0.88, 1.0))
area((2.5, 3.5, 4), 420, 2, (0.75, 0.6, 1.0))
area((-3.5, 2.5, 1.5), 180, 2, (1.0, 0.7, 0.85))

world = bpy.data.worlds.new('w')
scene.world = world
world.use_nodes = True
bg = world.node_tree.nodes['Background']
bg.inputs['Color'].default_value = (0.5, 0.55, 0.75, 1)
bg.inputs['Strength'].default_value = 0.45

cam_data = bpy.data.cameras.new('c')
cam_data.lens = 85
cam = bpy.data.objects.new('c', cam_data)
scene.collection.objects.link(cam)
cam.location = (-1.7, -10.4, 3.0)
cam.rotation_euler = (Vector((0.12, 0, 1.65)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
scene.camera = cam

scene.render.engine = 'CYCLES'
scene.cycles.samples = 128
scene.cycles.use_denoising = True
scene.render.film_transparent = True
scene.render.resolution_x = scene.render.resolution_y = 900
scene.view_settings.view_transform = 'Standard'
scene.render.image_settings.file_format = 'PNG'
scene.render.image_settings.color_mode = 'RGBA'
