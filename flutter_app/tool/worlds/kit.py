"""Shared pieces for the world map backgrounds (Blender, headless).

The map is 12.8 x 19.2 units seen almost straight from above. The app repeats the
picture downwards flipping every other copy, so the camera tilt stays small.
"""
import math
import random

import bpy
from mathutils import Matrix, Vector

WIDTH, HEIGHT = 12.8, 19.2
TILT = math.radians(14)
# Length of ground one picture covers; everything repeats with this period.
PERIOD = HEIGHT / math.cos(TILT)


def snap(freq):
    """Nearest wave frequency that closes exactly over one period."""
    return max(1, round(freq * PERIOD / math.tau)) * math.tau / PERIOD


def reset(seed):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    random.seed(seed)


def linear(hexcode):
    def channel(v):
        v /= 255
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4

    return tuple(channel(int(hexcode[i:i + 2], 16)) for i in (0, 2, 4)) + (1.0,)


_materials = {}
LIGHT = Vector((-0.55, 0.5, 0.67)).normalized()


def _painted(name, base_socket_builder, gloss=0.0, glow=0.0, ao=0.55):
    """Hand-painted look: tinted shadow, warm light, soft occlusion, a crisp shine."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    tree = m.node_tree
    tree.nodes.clear()
    new, link = tree.nodes.new, tree.links.new

    def vmath(op, a, b=None):
        n = new("ShaderNodeVectorMath")
        n.operation = op
        for i, v in enumerate((a, b)):
            if v is None:
                continue
            if hasattr(v, "node"):
                link(v, n.inputs[i])
            else:
                n.inputs[i].default_value = v
        return n.outputs["Value"] if op == "DOT_PRODUCT" else n.outputs["Vector"]

    def ramp(fac, stops):
        n = new("ShaderNodeValToRGB")
        r = n.color_ramp
        while len(r.elements) < len(stops):
            r.elements.new(0.5)
        for e, (pos, col) in zip(r.elements, stops):
            e.position, e.color = pos, (*col, 1)
        link(fac, n.inputs["Fac"])
        return n.outputs["Color"]

    geo = new("ShaderNodeNewGeometry")
    base = base_socket_builder(tree, geo)
    facing = vmath("DOT_PRODUCT", geo.outputs["Normal"], LIGHT)
    tone = ramp(facing, [(0.0, (0.22, 0.2, 0.42)), (0.38, (0.66, 0.64, 0.74)),
                         (0.66, (1.0, 0.98, 0.95)), (0.97, (1.22, 1.17, 1.02))])
    colour = vmath("MULTIPLY", base, tone)

    occlusion = new("ShaderNodeAmbientOcclusion")
    occlusion.inputs["Distance"].default_value = 0.45
    occlusion.samples = 8
    shade = ramp(occlusion.outputs["AO"], [(0.0, (1 - ao, 1 - ao, 1 - ao * 0.6)), (0.85, (1, 1, 1))])
    colour = vmath("MULTIPLY", colour, shade)

    if gloss:
        half = (LIGHT + Vector((0, -0.24, 0.97))).normalized()
        spec = ramp(vmath("DOT_PRODUCT", geo.outputs["Normal"], half),
                    [(0.955, (0, 0, 0)), (0.985, (gloss, gloss, gloss))])
        colour = vmath("ADD", colour, spec)
    if glow:
        colour = vmath("ADD", colour, vmath("MULTIPLY", base, (glow, glow, glow)))

    emission = new("ShaderNodeEmission")
    link(colour, emission.inputs["Color"])
    output = new("ShaderNodeOutputMaterial")
    link(emission.outputs["Emission"], output.inputs["Surface"])
    return m


def _two_tone(dark, light, scale):
    def build(tree, geo):
        noise = tree.nodes.new("ShaderNodeTexNoise")
        noise.inputs["Scale"].default_value = scale
        noise.inputs["Detail"].default_value = 3
        ramp = tree.nodes.new("ShaderNodeValToRGB")
        ramp.color_ramp.elements[0].position = 0.4
        ramp.color_ramp.elements[0].color = linear(dark)
        ramp.color_ramp.elements[1].position = 0.6
        ramp.color_ramp.elements[1].color = linear(light)
        # Noise is read around a cylinder so the ground also repeats.
        split = tree.nodes.new("ShaderNodeSeparateXYZ")
        join = tree.nodes.new("ShaderNodeCombineXYZ")
        radius = PERIOD / math.tau

        def calc(op, a, b):
            n = tree.nodes.new("ShaderNodeMath")
            n.operation = op
            for i, v in enumerate((a, b)):
                if hasattr(v, "node"):
                    tree.links.new(v, n.inputs[i])
                else:
                    n.inputs[i].default_value = v
            return n.outputs["Value"]

        tree.links.new(geo.outputs["Position"], split.inputs["Vector"])
        turn = calc("MULTIPLY", split.outputs["Y"], 1 / radius)
        tree.links.new(split.outputs["X"], join.inputs["X"])
        tree.links.new(calc("MULTIPLY", calc("COSINE", turn, 0), radius), join.inputs["Y"])
        tree.links.new(calc("MULTIPLY", calc("SINE", turn, 0), radius), join.inputs["Z"])
        tree.links.new(join.outputs["Vector"], noise.inputs["Vector"])
        tree.links.new(noise.outputs["Fac"], ramp.inputs["Fac"])
        return ramp.outputs["Color"]

    return build


def _scaled(hexcode, k):
    v = [max(0, min(255, int(int(hexcode[i:i + 2], 16) * k))) for i in (0, 2, 4)]
    return "%02X%02X%02X" % tuple(v)


def mat(hexcode, rough=0.45, emit=0.0, coat=0.0):
    key = (hexcode, rough, emit, coat)
    if key not in _materials:
        gloss = 0.5 if coat > 0.4 else (0.22 if rough < 0.45 else 0.0)
        _materials[key] = _painted(hexcode, _two_tone(_scaled(hexcode, 0.86), _scaled(hexcode, 1.08), 3.5),
                                   gloss, emit)
    return _materials[key]


def mottled(name, dark, light, scale=0.6, rough=0.85, bump=0.15):
    return _painted(name, _two_tone(dark, light, scale), ao=0.35)


def mesh(name, verts, faces, material, smooth=True):
    data = bpy.data.meshes.new(name)
    data.from_pydata(verts, [], faces)
    data.update()
    for p in data.polygons:
        p.use_smooth = smooth
    obj = bpy.data.objects.new(name, data)
    obj.data.materials.append(material)
    bpy.context.collection.objects.link(obj)
    return obj


def bevel(obj, width, segments=3):
    b = obj.modifiers.new("bevel", "BEVEL")
    b.width = width
    b.segments = segments
    return obj


def ball(loc, radius, material, scale=(1, 1, 1), subdiv=3):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=subdiv, radius=radius, location=loc)
    o = bpy.context.object
    o.scale = scale
    o.data.materials.append(material)
    bpy.ops.object.shade_smooth()
    return o


def cylinder(loc, radius, depth, material, verts=32, soft=0.0):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=radius, depth=depth, location=loc)
    o = bpy.context.object
    o.data.materials.append(material)
    if soft:
        bevel(o, soft)
    return o


def cone(loc, bottom, top, depth, material, verts=32, soft=0.0):
    bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=bottom, radius2=top, depth=depth, location=loc)
    o = bpy.context.object
    o.data.materials.append(material)
    if soft:
        bevel(o, soft)
    return o


def box(loc, size, material, soft=0.05, spin=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=(0, 0, spin))
    o = bpy.context.object
    o.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(material)
    return bevel(o, soft)


def tube(points, radius, material):
    curve = bpy.data.curves.new("tube", "CURVE")
    curve.dimensions = "3D"
    curve.bevel_depth = radius
    curve.bevel_resolution = 5
    curve.use_fill_caps = True
    spline = curve.splines.new("POLY")
    spline.points.add(len(points) - 1)
    for p, co in zip(spline.points, points):
        p.co = (*co, 1)
    obj = bpy.data.objects.new("tube", curve)
    obj.data.materials.append(material)
    bpy.context.collection.objects.link(obj)
    return obj


def ribbon(left, right, z, material):
    """Flat band between two point lists of the same length."""
    n = len(left)
    verts = [(x, y, z) for x, y in left] + [(x, y, z) for x, y in right]
    faces = [(i, n + i, n + i + 1, i + 1) for i in range(n - 1)]
    return mesh("ribbon", verts, faces, material)


_groups = [0]


class group:
    """Everything created inside shares one outline."""

    def __enter__(self):
        self.before = set(bpy.context.scene.collection.all_objects)

    def __exit__(self, *exc):
        _groups[0] += 1
        for obj in set(bpy.context.scene.collection.all_objects) - self.before:
            obj["grp"] = _groups[0]


def flat(obj):
    """Ground: no outline and it receives the painted drop shadows."""
    obj["grp"] = 0
    return obj


def _repeat():
    """Keeps one period of props and copies it above and below, so edges join."""
    bpy.context.view_layer.update()
    number = _groups[0]
    props = []
    for obj in list(bpy.context.scene.collection.all_objects):
        if obj.type not in ("MESH", "CURVE"):
            continue
        if obj.get("grp") is None:
            number += 1
            obj["grp"] = number
        ys = [(obj.matrix_world @ Vector(c)).y for c in obj.bound_box]
        if max(ys) - min(ys) > 8:
            continue  # strips already run past both edges
        centre = (max(ys) + min(ys)) / 2
        if -PERIOD / 2 <= centre < PERIOD / 2:
            props.append(obj)
        else:
            bpy.data.objects.remove(obj)
    _groups[0] = number
    for obj in props:
        for shift in (-PERIOD, PERIOD):
            copy = obj.copy()
            copy.matrix_world = Matrix.Translation((0, shift, 0)) @ obj.matrix_world
            bpy.context.scene.collection.objects.link(copy)


def scene(out, samples, scale):
    """Writes the painted colour to `out` and an object-id pass next to it."""
    _repeat()
    s = bpy.context.scene
    cam_data = bpy.data.cameras.new("cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = HEIGHT
    cam = bpy.data.objects.new("cam", cam_data)
    s.collection.objects.link(cam)
    cam.rotation_euler = (TILT, 0, 0)
    cam.location = Vector((0, -math.sin(TILT), math.cos(TILT))) * 40
    s.camera = cam

    s.render.engine = "CYCLES"
    s.cycles.samples = samples
    s.cycles.use_denoising = False
    s.render.resolution_x = int(1280 * scale)
    s.render.resolution_y = int(1920 * scale)
    s.view_settings.view_transform = "Standard"
    s.render.image_settings.file_format = "PNG"
    s.render.filepath = out
    bpy.ops.render.render(write_still=True)

    ids = {}
    nxt = _groups[0]
    for obj in list(s.collection.all_objects):
        if obj.type not in ("MESH", "CURVE"):
            continue
        number = obj.get("grp")
        if number is None:
            nxt += 1
            number = nxt
        if number not in ids:
            m = bpy.data.materials.new("id%d" % number)
            m.use_nodes = True
            tree = m.node_tree
            tree.nodes.clear()
            e = tree.nodes.new("ShaderNodeEmission")
            e.inputs["Color"].default_value = ((number % 256) / 255, (number // 256) / 255, 0, 1)
            o = tree.nodes.new("ShaderNodeOutputMaterial")
            tree.links.new(e.outputs["Emission"], o.inputs["Surface"])
            ids[number] = m
        obj.data.materials.clear()
        obj.data.materials.append(ids[number])
        if obj.type == "MESH":
            for p in obj.data.polygons:
                p.material_index = 0

    s.cycles.samples = 1
    s.cycles.filter_width = 0.01
    s.view_settings.view_transform = "Raw"
    s.render.dither_intensity = 0
    s.render.filepath = out.replace(".png", "_id.png")
    bpy.ops.render.render(write_still=True)
