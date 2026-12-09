"""
Build Authentic Vector-Style Crocodile (BOTH Base & Super Variants!)
Faithful to the user's Vector the Crocodile reference sheet:
  - Continuous curved sweeping crocodile Torso -> tapered Tail silhouette (1 seamless lofted mesh!)
  - Flush pale yellow-green segmented belly plate running smoothly from chin down chest, belly & tail underside
    (crisp dark horizontal scute grooves — ZERO bulky lumps!)
  - Fierce angular downward-sloping V-brow ridge over large almond Sonic eyes w/ amber (Base) or ruby (Super) irises
  - Long sleek flattened crocodile snout w/ raised nostrils, pale-lime lower cheek ridge, zigzag smirk & sharp white fangs
    plus articulated lower Jaw (live Jaw bone!)
  - Sleek matte-black DJ headband + chunky rectangular black & brushed-silver earcups hugging the head
  - Heavy interlocking rectangular 3D solid-gold chain links draped around the collar
  - Bold flat sharp-edged triangular orange dorsal spine plates down the neck, back & tail
  - Glossy black spherical shoulder pads + lighter lime-green slender arms + MASSIVE chunky black cylindrical
    wrist gauntlets w/ bright gold stripe & 3D gold side buckle + big sculpted white gloved hands
  - Short muscular green legs + tall black high-top boots w/ crisp white trim piping, gold ankle strap & dark-grey soles
  - Full 18-bone Roblox Skinned R15 + Jaw + Tail Armature, Dual-UV Cycles GPU baked to ONE 1024x1024 PBR!
"""

import math
import os
import sys
import numpy as np
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import core
import om_retarget


OM_KNUCKLES_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Knuckles.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"


PALETTES = {
    "Base": {
        "name": "CHOSEN_v5_Base_Crocodile",
        "sheet": "check_v5_Base_Crocodile.png",
        "skin_main":   (0.11, 0.56, 0.16),
        "skin_ao":     (0.03, 0.24, 0.06),
        "arm_lime":    (0.42, 0.72, 0.18),
        "arm_ao":      (0.18, 0.38, 0.06),
        "belly_base":  (0.76, 0.86, 0.36),
        "belly_ao":    (0.46, 0.58, 0.18),
        "belly_line":  (0.10, 0.28, 0.08),
        "spine_base":  (0.92, 0.34, 0.06),
        "spine_ao":    (0.56, 0.14, 0.02),
        "gold_base":   (1.00, 0.80, 0.12),
        "gold_ao":     (0.62, 0.42, 0.03),
        "iris":        (0.86, 0.60, 0.06),
        "silver_base": (0.86, 0.88, 0.92),
        "silver_ao":   (0.54, 0.56, 0.62),
        "black_base":  (0.045, 0.048, 0.058),
        "black_ao":    (0.012, 0.014, 0.018),
        "sole_base":   (0.32, 0.34, 0.38),
        "sole_ao":     (0.14, 0.15, 0.18),
    },
    "Super": {
        "name": "CHOSEN_v5_Crocodile_Super",
        "sheet": "check_v5_Crocodile_Super.png",
        "skin_main":   (0.88, 0.86, 0.16),
        "skin_ao":     (0.54, 0.48, 0.04),
        "arm_lime":    (0.96, 0.92, 0.30),
        "arm_ao":      (0.62, 0.54, 0.08),
        "belly_base":  (1.00, 0.95, 0.58),
        "belly_ao":    (0.76, 0.64, 0.18),
        "belly_line":  (0.58, 0.38, 0.04),
        "spine_base":  (1.00, 0.42, 0.06),
        "spine_ao":    (0.68, 0.14, 0.02),
        "gold_base":   (1.00, 0.86, 0.20),
        "gold_ao":     (0.72, 0.48, 0.04),
        "iris":        (0.96, 0.08, 0.10),
        "silver_base": (1.00, 0.90, 0.46),
        "silver_ao":   (0.72, 0.56, 0.16),
        "black_base":  (0.055, 0.052, 0.068),
        "black_ao":    (0.015, 0.014, 0.022),
        "sole_base":   (0.42, 0.40, 0.44),
        "sole_ao":     (0.18, 0.17, 0.22),
    },
}


def make_sphere(name: str, radius=1.0, segs=16, rings=12, loc=(0, 0, 0), scale=(1, 1, 1), rot_deg=(0, 0, 0)):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=radius)
    m_r = Euler([math.radians(a) for a in rot_deg], 'XYZ').to_matrix().to_4x4()
    m = Matrix.Translation(Vector(loc)) @ m_r @ Matrix.Diagonal((scale[0], scale[1], scale[2], 1.0))
    bmesh.ops.transform(bm, matrix=m, verts=bm.verts)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name); bm.to_mesh(mesh); bm.free()
    obj = bpy.data.objects.new(name, mesh)
    core.link_obj(obj); core.set_smooth(obj)
    return obj


def make_tube(name: str, p0: Vector, p1: Vector, r0: float, r1: float, segs=14):
    d = p1 - p0
    length = max(1e-4, d.length)
    mid = (p0 + p1) * 0.5
    q = Vector((0, 0, 1)).rotation_difference(d.normalized())
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=r0, radius2=r1, depth=length)
    bmesh.ops.transform(bm, matrix=Matrix.Translation(mid) @ q.to_matrix().to_4x4(), verts=bm.verts)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name); bm.to_mesh(mesh); bm.free()
    obj = bpy.data.objects.new(name, mesh)
    core.link_obj(obj); core.set_smooth(obj)
    return obj


def make_ao_mat(name: str, base_rgb, ao_rgb, rough=0.42, met=0.0, spec=0.40, emit=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree; nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    bsdf.inputs['Roughness'].default_value = rough
    bsdf.inputs['Metallic'].default_value = met
    if 'Specular IOR Level' in bsdf.inputs:
        bsdf.inputs['Specular IOR Level'].default_value = spec
    ao = nt.nodes.new('ShaderNodeAmbientOcclusion')
    ao.samples = 16; ao.inputs['Distance'].default_value = 0.32
    mix = nt.nodes.new('ShaderNodeMix'); mix.data_type = 'RGBA'
    mix.inputs['A'].default_value = (*ao_rgb, 1.0)
    mix.inputs['B'].default_value = (*base_rgb, 1.0)
    nt.links.new(ao.outputs['AO'], mix.inputs['Factor'])
    nt.links.new(mix.outputs['Result'], bsdf.inputs['Base Color'])
    if emit > 0.0 and 'Emission Color' in bsdf.inputs:
        bsdf.inputs['Emission Color'].default_value = (*base_rgb, 1.0)
        bsdf.inputs['Emission Strength'].default_value = emit
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])
    return mat


def make_belly_scute_mat(name: str, base_rgb, ao_rgb, line_rgb):
    """Smooth pale yellow-green Vector belly plate with crisp dark horizontal scute lines!"""
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree; nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    bsdf.inputs['Roughness'].default_value = 0.44

    # Use Generated/UV Y-like longitudinal stripe via Wave texture along Z+Y diagonal (follows curved spine->tail!)
    geom = nt.nodes.new('ShaderNodeNewGeometry')
    sep = nt.nodes.new('ShaderNodeSeparateXYZ')
    nt.links.new(geom.outputs['Position'], sep.inputs['Vector'])

    # s = Z - 0.55 * Y (runs smoothly along chest vertically AND down curved tail horizontally!)
    mul_y = nt.nodes.new('ShaderNodeMath'); mul_y.operation = 'MULTIPLY'; mul_y.inputs[1].default_value = -0.62
    nt.links.new(sep.outputs['Y'], mul_y.inputs[0])
    coord = nt.nodes.new('ShaderNodeMath'); coord.operation = 'ADD'
    nt.links.new(sep.outputs['Z'], coord.inputs[0])
    nt.links.new(mul_y.outputs['Value'], coord.inputs[1])

    # Crisp thin dark segment grooves every ~0.34 studs!
    freq = nt.nodes.new('ShaderNodeMath'); freq.operation = 'MULTIPLY'; freq.inputs[1].default_value = 18.2
    nt.links.new(coord.outputs['Value'], freq.inputs[0])
    sin_n = nt.nodes.new('ShaderNodeMath'); sin_n.operation = 'SINE'
    nt.links.new(freq.outputs['Value'], sin_n.inputs[0])

    groove = nt.nodes.new('ShaderNodeMapRange'); groove.clamp = True
    groove.inputs['From Min'].default_value = 0.88
    groove.inputs['From Max'].default_value = 0.97
    groove.inputs['To Min'].default_value = 0.0
    groove.inputs['To Max'].default_value = 1.0
    nt.links.new(sin_n.outputs['Value'], groove.inputs['Value'])

    ao = nt.nodes.new('ShaderNodeAmbientOcclusion')
    ao.samples = 16; ao.inputs['Distance'].default_value = 0.28
    mix_ao = nt.nodes.new('ShaderNodeMix'); mix_ao.data_type = 'RGBA'
    mix_ao.inputs['A'].default_value = (*ao_rgb, 1.0)
    mix_ao.inputs['B'].default_value = (*base_rgb, 1.0)
    nt.links.new(ao.outputs['AO'], mix_ao.inputs['Factor'])

    mix_l = nt.nodes.new('ShaderNodeMix'); mix_l.data_type = 'RGBA'
    nt.links.new(groove.outputs['Result'], mix_l.inputs['Factor'])
    nt.links.new(mix_ao.outputs['Result'], mix_l.inputs['A'])
    mix_l.inputs['B'].default_value = (*line_rgb, 1.0)
    nt.links.new(mix_l.outputs['Result'], bsdf.inputs['Base Color'])
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])
    return mat


def make_vector_torso_and_tail(mat_skin, mat_belly):
    """
    Build Vector's iconic ONE-PIECE curved torso-to-tail crocodile body!
    Broad athletic shoulders tapering gracefully down & back into a sleek sweeping croc tail,
    with flush flat yellow-green belly plate on the front/underside (zero sausage lumps!).
    """
    # Spine samples: (y_center, z_center, rx_width, ry_front, ry_back, flat_front)
    # Facing -Y forward, +Z up
    profile = [
        (-0.08, 3.68, 0.58, 0.48, 0.46, 0.72),  # neck base
        (-0.06, 3.45, 0.80, 0.56, 0.54, 0.78),  # upper chest / shoulder line
        (-0.02, 3.05, 0.78, 0.58, 0.56, 0.80),  # mid chest
        ( 0.04, 2.55, 0.74, 0.58, 0.58, 0.82),  # mid torso
        ( 0.14, 2.05, 0.70, 0.56, 0.58, 0.82),  # lower belly
        ( 0.28, 1.58, 0.66, 0.52, 0.56, 0.80),  # pelvis / hips curve
        ( 0.52, 1.15, 0.56, 0.44, 0.48, 0.78),  # upper tail curve
        ( 0.90, 0.82, 0.44, 0.35, 0.38, 0.78),  # mid-upper tail
        ( 1.38, 0.58, 0.34, 0.27, 0.30, 0.80),  # mid tail
        ( 1.92, 0.44, 0.24, 0.19, 0.21, 0.82),  # lower tail
        ( 2.46, 0.36, 0.13, 0.11, 0.12, 0.84),  # near tip
        ( 2.92, 0.34, 0.02, 0.02, 0.02, 0.90),  # sharp tail tip
    ]

    # Compute smooth Frenet-like tangent/normal along the 2D (Y, Z) centerline
    centers = [Vector((0.0, p[0], p[1])) for p in profile]
    tangents = []
    for i in range(len(centers)):
        if i == 0:
            t = (centers[1] - centers[0]).normalized()
        elif i == len(centers) - 1:
            t = (centers[-1] - centers[-2]).normalized()
        else:
            t = (centers[i + 1] - centers[i - 1]).normalized()
        tangents.append(t)

    n_seg = 32
    bm = bmesh.new()
    rings = []
    for idx, (yc, zc, rx, ry_f, ry_b, flat_f) in enumerate(profile):
        c = centers[idx]
        t = tangents[idx]
        # Normal pointing toward front/belly (-Y at torso, -Z under tail!)
        # t goes down (-Z) then back (+Y), so t x (+X) = (0, t.z, -t.y):
        # At torso t=(0,0,-1) -> front_dir = (0, -1, 0) (-Y forward)!
        # At tail  t=(0,+1,0) -> front_dir = (0, 0, -1) (-Z underside)!
        front_dir = Vector((0.0, t.z, -t.y)).normalized()
        ring = []
        for s in range(n_seg):
            ang = (2.0 * math.pi * s) / n_seg
            ca = math.cos(ang)  # +1 = front/belly, -1 = back/spine
            sa = math.sin(ang)  # ±1 = left/right
            # Slightly flatten front belly plate for crisp classic Vector silhouette!
            if ca > 0.0:
                ry = ry_f * (1.0 - (1.0 - flat_f) * (ca ** 2) * 0.55)
            else:
                ry = ry_b * (1.0 + 0.06 * ((-ca) ** 2))
            p = c + Vector((sa * rx, 0.0, 0.0)) + front_dir * (ca * ry)
            ring.append(bm.verts.new(p))
        rings.append(ring)

    # Connect rings with clean quads & assign belly material (slot 1) to front sector!
    for r in range(len(rings) - 1):
        for s in range(n_seg):
            s_next = (s + 1) % n_seg
            f = bm.faces.new((rings[r][s], rings[r][s_next], rings[r + 1][s_next], rings[r + 1][s]))
            # Mid-angle of face
            ang_mid = (2.0 * math.pi * (s + 0.5)) / n_seg
            # Front/belly plate spans ~126° across front/underside (cos > 0.44)!
            f.material_index = 1 if math.cos(ang_mid) > 0.44 else 0

    # Cap top of neck & tail tip cleanly
    bm.faces.new(list(reversed(rings[0]))).material_index = 0
    bm.faces.new(rings[-1]).material_index = 0
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)

    mesh = bpy.data.meshes.new("Vec_TorsoTail_Mesh")
    bm.to_mesh(mesh); bm.free()
    obj = bpy.data.objects.new("Vec_TorsoTail", mesh)
    core.link_obj(obj)
    obj.data.materials.append(mat_skin)
    obj.data.materials.append(mat_belly)
    # Smooth subdivision for crisp organic curves!
    sub = obj.modifiers.new("Subsurf", 'SUBSURF')
    sub.levels = 1; sub.render_levels = 1
    bpy.context.view_layer.objects.active = obj; obj.select_set(True)
    bpy.ops.object.modifier_apply(modifier="Subsurf")
    obj.select_set(False)
    core.set_smooth(obj)
    return obj


def load_knuckles_eyes_for_croc():
    """
    Append the real front Eyes geometry + UV + 1024x1024 Eyes texture directly from Knuckles.blend,
    strip all inner skull backing panels (keep strictly front sclera + 3D irises/pupils/catchlights),
    tint irises to blazing Super Vector ruby-crimson, and fit snugly into Crocodile's eye sockets!
    """
    with bpy.data.libraries.load(OM_KNUCKLES_BLEND, link=False) as (data_from, data_to):
        data_to.objects = ["knuckles.smd"]

    kn_obj = bpy.data.objects.get("knuckles.smd")
    if kn_obj is None:
        raise RuntimeError("Could not load knuckles.smd from Knuckles.blend")
    core.link_obj(kn_obj)
    kn_obj.parent = None
    kn_obj.modifiers.clear()
    kn_obj.vertex_groups.clear()

    eye_mi = next((i for i, m in enumerate(kn_obj.data.materials) if m and m.name == "Eyes"), -1)
    if eye_mi < 0:
        raise RuntimeError("Eyes material not found on knuckles.smd")

    # Apply world matrix to mesh data cleanly, then filter ONLY front eye faces (y < -0.125)
    bm = bmesh.new()
    bm.from_mesh(kn_obj.data)
    bmesh.ops.transform(bm, matrix=kn_obj.matrix_world.copy(), verts=bm.verts)
    kn_obj.matrix_world = Matrix.Identity(4)

    del_faces = [f for f in bm.faces if f.material_index != eye_mi or f.calc_center_median().y >= -0.125]
    bmesh.ops.delete(bm, geom=del_faces, context='FACES')
    # Delete any loose stray vertices
    loose_v = [v for v in bm.verts if not v.link_faces]
    if loose_v:
        bmesh.ops.delete(bm, geom=loose_v, context='VERTS')

    # Fit Knuckles front eyes snugly into Vector Crocodile's front eye sockets under his V-brow!
    xs = [v.co.x for v in bm.verts]
    ys = [v.co.y for v in bm.verts]
    zs = [v.co.z for v in bm.verts]
    cx = 0.5 * (min(xs) + max(xs))
    cy = 0.5 * (min(ys) + max(ys))
    cz = 0.5 * (min(zs) + max(zs))

    # Knuckles front eye span is ~(0.249, 0.088, 0.222) -> scale cleanly to Vector's socket ~(0.76, 0.20, 0.50)
    sx, sy, sz = 3.05, 2.25, 2.25
    target = Vector((0.0, -0.535, 4.555))
    for v in bm.verts:
        v.co = Vector((
            target.x + (v.co.x - cx) * sx,
            target.y + (v.co.y - cy) * sy,
            target.z + (v.co.z - cz) * sz,
        ))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(kn_obj.data)
    bm.free()

    # Keep ONLY the clean Eyes material slot on slot 0
    eye_mat = kn_obj.data.materials[eye_mi]
    kn_obj.data.materials.clear()
    kn_obj.data.materials.append(eye_mat)
    for p in kn_obj.data.polygons:
        p.material_index = 0

    # Ensure UV layer is named "UVMap"
    if kn_obj.data.uv_layers:
        kn_obj.data.uv_layers[0].name = "UVMap"
        kn_obj.data.uv_layers.active = kn_obj.data.uv_layers[0]

    # Retint Knuckles' violet iris pixels -> blazing Super Vector crimson-ruby while keeping sclera crisp white!
    e_img = None
    if eye_mat and eye_mat.use_nodes:
        for n in eye_mat.node_tree.nodes:
            if n.type == 'TEX_IMAGE' and n.image is not None:
                e_img = n.image
                break
    if e_img is None:
        e_img = bpy.data.images.get("eyes")

    if e_img and e_img.size[0] > 0:
        w, h = e_img.size[0], e_img.size[1]
        px = np.array(e_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
        # Colored iris pixels (purple/violet/amber — saturated & not pure black pupil or white sclera)
        iris_m = np.clip((sat - 0.10) / 0.14, 0.0, 1.0) * np.clip((lum - 0.10) / 0.14, 0.0, 1.0)
        px[:, :, 0] = r * (1.0 - iris_m) + np.clip(0.95 + 0.05 * lum, 0.0, 1.0) * iris_m
        px[:, :, 1] = g * (1.0 - iris_m) + np.clip(0.14 * lum + 0.04, 0.0, 0.45) * iris_m
        px[:, :, 2] = b * (1.0 - iris_m) + np.clip(0.08 * lum + 0.02, 0.0, 0.25) * iris_m
        e_img.pixels.foreach_set(px.ravel())
        e_img.update()

    # Rebuild Eyes material cleanly with explicit UVMap node -> Principled BSDF (for 100% exact Cycles bake!)
    eye_mat.use_nodes = True
    nt = eye_mat.node_tree; nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    bsdf.inputs['Roughness'].default_value = 0.10
    if 'Specular IOR Level' in bsdf.inputs:
        bsdf.inputs['Specular IOR Level'].default_value = 0.55
    uvn = nt.nodes.new('ShaderNodeUVMap'); uvn.uv_map = "UVMap"
    tex = nt.nodes.new('ShaderNodeTexImage'); tex.image = e_img
    nt.links.new(uvn.outputs['UV'], tex.inputs['Vector'])
    nt.links.new(tex.outputs['Color'], bsdf.inputs['Base Color'])
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    kn_obj.name = "Vec_KnucklesEyes"
    core.set_smooth(kn_obj)
    return kn_obj


def make_vector_head_and_snout(mat_skin, mat_belly, mat_wht, mat_iris, mat_pup, mat_black):
    """
    Build Vector's unmistakable fierce angular crocodile head:
      - Sculpted cranium with strong angry V-sloped green brow ridges overhanging the eyes
      - Large sleek almond Sonic-style white eyes with tall amber/crimson irises & pupils
      - Long wide flattened tapering crocodile snout (-Y out to -2.18) with raised nostrils,
        pale yellow-green lower cheek/lip band, zigzag mouth groove & 4 sharp white fangs!
      - Separate articulated lower Jaw mesh (weighted 100% to Jaw bone!)
    """
    upper_parts = []
    jaw_parts = []

    # 1. Cranium + Cheek Base (Z = 3.72..4.96, Y = -0.52..+0.68)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=28, v_segments=20, radius=1.0)
    for v in bm.verts:
        x, y, z = v.co.x, v.co.y, v.co.z
        rx = 0.70 * (1.0 + 0.12 * max(0.0, -z) * max(0.0, -y))
        ry = 0.64
        rz = 0.62
        px = x * rx
        py = y * ry + 0.06
        pz = 4.30 + z * rz
        # Slightly recess the front eye-socket plane (y < -0.30, z in 4.28..4.68) so white eyes sit cleanly proud inside sockets!
        if py < -0.32 and 4.26 <= pz <= 4.70 and abs(px) < 0.56:
            py = max(py, -0.46)
        v.co = Vector((px, py, pz))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    m_cr = bpy.data.meshes.new("Vec_Cranium"); bm.to_mesh(m_cr); bm.free()
    o_cr = bpy.data.objects.new("Vec_Cranium", m_cr)
    core.link_obj(o_cr); core.set_smooth(o_cr); core.assign_material(o_cr, mat_skin)
    upper_parts.append(o_cr)

    # 2. Iconic Long Tapered Flattened Upper Snout (lofted smoothly from face Y=-0.42 out to Y=-2.18!)
    # Each ring: (y, z_center, half_w, h_top, h_bot)
    snout_rings = [
        (-0.32, 4.02, 0.70, 0.34, 0.22),
        (-0.62, 3.99, 0.62, 0.26, 0.21),
        (-0.96, 3.97, 0.52, 0.21, 0.19),
        (-1.32, 3.96, 0.44, 0.18, 0.17),
        (-1.68, 3.96, 0.38, 0.17, 0.15),
        (-1.96, 3.98, 0.34, 0.19, 0.14),  # flared nostril tip!
        (-2.14, 3.97, 0.24, 0.14, 0.11),
        (-2.22, 3.96, 0.08, 0.06, 0.05),
    ]
    n_s = 28
    bm = bmesh.new()
    s_loops = []
    for y_pos, z_c, hw, ht, hb in snout_rings:
        ring = []
        for i in range(n_s):
            ang = (2.0 * math.pi * i) / n_s
            ca = math.cos(ang)  # ±1 sides (X)
            sa = math.sin(ang)  # +1 top, -1 bottom (Z)
            # Squared-oval croc snout cross-section (flat top bridge & crisp lip edge!)
            sx = math.copysign(abs(ca) ** 0.78, ca) * hw
            sz = (sa ** 1) * (ht if sa >= 0 else hb)
            # Subtle twin nostril bumps on the top of ring y=-1.96
            if -2.06 <= y_pos <= -1.80 and sa > 0.35 and 0.10 <= abs(sx) <= 0.28:
                sz += 0.065 * math.exp(-(((abs(sx) - 0.18) / 0.08) ** 2))
            # Subtle cheek lip flare along bottom half
            ring.append(bm.verts.new(Vector((sx, y_pos, z_c + sz))))
        s_loops.append(ring)

    for r in range(len(s_loops) - 1):
        for i in range(n_s):
            inext = (i + 1) % n_s
            f = bm.faces.new((s_loops[r][i], s_loops[r][inext], s_loops[r + 1][inext], s_loops[r + 1][i]))
            # Upper snout green (mat 0), lower cheek/lip stripe pale lime-yellow (mat 1) — iconic Vector bicolor snout!
            ang_mid = (2.0 * math.pi * (i + 0.5)) / n_s
            f.material_index = 1 if math.sin(ang_mid) < 0.08 else 0
    bm.faces.new(list(reversed(s_loops[0]))).material_index = 0
    bm.faces.new(s_loops[-1]).material_index = 0
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    m_sn = bpy.data.meshes.new("Vec_Snout"); bm.to_mesh(m_sn); bm.free()
    o_sn = bpy.data.objects.new("Vec_Snout", m_sn)
    core.link_obj(o_sn)
    o_sn.data.materials.append(mat_skin)
    o_sn.data.materials.append(mat_belly)
    core.set_smooth(o_sn)
    upper_parts.append(o_sn)

    # Dark nostril slits on snout tip!
    for sx in (-1.0, 1.0):
        nos = make_sphere(f"Vec_Nostril_{'L' if sx > 0 else 'R'}", radius=1.0, segs=10, rings=8,
                                 loc=(sx * 0.16, -2.02, 4.13), scale=(0.042, 0.065, 0.032))
        core.assign_material(nos, mat_black)
        upper_parts.append(nos)

    # 3. Expressive Sculpted Fierce V-Brow Eyelid Arches + REAL Knuckles Eyes copied from Knuckles.blend!
    # Center V-bridge ridge diving cleanly down between the eyes
    bridge = make_sphere("Vec_BrowBridge", radius=1.0, segs=14, rings=10,
                         loc=(0.0, -0.59, 4.62), scale=(0.11, 0.17, 0.16))
    core.assign_material(bridge, mat_skin)
    upper_parts.append(bridge)

    for tag, sx in (("L", 1.0), ("R", -1.0)):
        # Sweeping sculpted V-brow overhang hugging the cranium snugly (zero sticking-out horn tips!)
        bm = bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=18, v_segments=12, radius=1.0)
        for v in bm.verts:
            v.co = Vector((v.co.x * 0.30, v.co.y * 0.22, v.co.z * 0.095))
        m_br = bpy.data.meshes.new(f"Vec_Brow_{tag}"); bm.to_mesh(m_br); bm.free()
        o_br = bpy.data.objects.new(f"Vec_Brow_{tag}", m_br)
        o_br.location = Vector((sx * 0.23, -0.55, 4.74))
        o_br.rotation_euler = Euler((math.radians(-10), math.radians(-sx * 16), math.radians(-sx * 18)), 'XYZ')
        core.link_obj(o_br)
        bpy.context.view_layer.objects.active = o_br; o_br.select_set(True)
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        o_br.select_set(False)
        core.set_smooth(o_br); core.assign_material(o_br, mat_skin)
        upper_parts.append(o_br)

    # Copy actual front Eyes mesh + UV + Eyes texture directly from Knuckles.blend!
    knuck_eyes = load_knuckles_eyes_for_croc()
    upper_parts.append(knuck_eyes)

    # 4. Crisp Sharp White Crocodile Fangs peeking beneath the upper lip (2 per side, just like ref!)
    for sx in (-1.0, 1.0):
        for idx, (fx, fy, fz, rad, h) in enumerate((
            (0.28, -1.94, 3.84, 0.042, 0.13),  # front tip fang
            (0.39, -1.52, 3.83, 0.046, 0.14),  # mid-snout fang
            (0.50, -1.04, 3.83, 0.042, 0.12),  # back fang
        )):
            bm = bmesh.new()
            bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=8, radius1=rad, radius2=0.005, depth=h)
            # Point fang DOWN (-Z)
            bmesh.ops.transform(bm, matrix=Matrix.Translation(Vector((sx * fx, fy, fz - h * 0.35))) @ Matrix.Rotation(math.pi, 4, 'X'), verts=bm.verts)
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            mt = bpy.data.meshes.new(f"Vec_Fang_{sx}_{idx}"); bm.to_mesh(mt); bm.free()
            ot = bpy.data.objects.new(f"Vec_Fang_{sx}_{idx}", mt)
            core.link_obj(ot); core.set_smooth(ot); core.assign_material(ot, mat_wht)
            upper_parts.append(ot)

    # 5. Articulated Lower Jaw (sleek pale yellow-green lower croc jaw, weighted to Jaw bone!)
    jaw_rings = [
        (-0.26, 3.74, 0.56, 0.10, 0.12),
        (-0.66, 3.74, 0.48, 0.09, 0.11),
        (-1.14, 3.76, 0.39, 0.08, 0.10),
        (-1.62, 3.78, 0.31, 0.07, 0.08),
        (-1.98, 3.80, 0.22, 0.06, 0.06),
        (-2.12, 3.82, 0.08, 0.04, 0.04),
    ]
    bm = bmesh.new()
    j_loops = []
    for y_pos, z_c, hw, ht, hb in jaw_rings:
        ring = []
        for i in range(20):
            ang = (2.0 * math.pi * i) / 20
            ca, sa = math.cos(ang), math.sin(ang)
            sx = math.copysign(abs(ca) ** 0.80, ca) * hw
            sz = sa * (ht if sa >= 0 else hb)
            ring.append(bm.verts.new(Vector((sx, y_pos, z_c + sz))))
        j_loops.append(ring)
    for r in range(len(j_loops) - 1):
        for i in range(20):
            inext = (i + 1) % 20
            bm.faces.new((j_loops[r][i], j_loops[r][inext], j_loops[r + 1][inext], j_loops[r + 1][i]))
    bm.faces.new(list(reversed(j_loops[0])))
    bm.faces.new(j_loops[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mj = bpy.data.meshes.new("Vec_LowerJaw"); bm.to_mesh(mj); bm.free()
    oj = bpy.data.objects.new("Vec_LowerJaw", mj)
    core.link_obj(oj); core.set_smooth(oj); core.assign_material(oj, mat_belly)
    jaw_parts.append(oj)

    # Dark mouth-line shadow strip along underside of upper lip so the grin reads crisply!
    m_line = make_sphere("Vec_MouthShadow", radius=1.0, segs=16, rings=10,
                                loc=(0.0, -1.10, 3.82), scale=(0.40, 0.88, 0.065))
    core.assign_material(m_line, mat_black)
    upper_parts.append(m_line)

    return upper_parts, jaw_parts


def make_vector_headphones(mat_black, mat_silver):
    """Iconic Vector chunky matte-black headband + sleek square black & brushed-silver earcups!"""
    parts = []
    # 1. Thick arched rectangular headband over the top of the head
    n_arc = 20
    bm = bmesh.new()
    rings = []
    for i in range(n_arc + 1):
        u = i / n_arc
        ang = math.radians(-84.0 + 168.0 * u)
        cx = math.sin(ang) * 0.78
        cz = 4.46 + math.cos(ang) * 0.72
        cy = 0.06
        # Tangent & radial out
        rad = Vector((math.sin(ang), 0.0, math.cos(ang))).normalized()
        hw = 0.14  # band depth (Y)
        th = 0.085 # band thickness (radial)
        pts = [
            Vector((cx, cy - hw, cz)) - rad * th,
            Vector((cx, cy + hw, cz)) - rad * th,
            Vector((cx, cy + hw, cz)) + rad * th,
            Vector((cx, cy - hw, cz)) + rad * th,
        ]
        rings.append([bm.verts.new(p) for p in pts])
    for r in range(len(rings) - 1):
        for k in range(4):
            kn = (k + 1) % 4
            bm.faces.new((rings[r][k], rings[r][kn], rings[r + 1][kn], rings[r + 1][k]))
    bm.faces.new(list(reversed(rings[0])))
    bm.faces.new(rings[-1])
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.025, segments=2, affect='EDGES')
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    m_hb = bpy.data.meshes.new("Vec_Headband"); bm.to_mesh(m_hb); bm.free()
    o_hb = bpy.data.objects.new("Vec_Headband", m_hb)
    core.link_obj(o_hb); core.set_smooth(o_hb); core.assign_material(o_hb, mat_black)
    parts.append(o_hb)

    # 2. Chunky rectangular matte-black earcups + crisp brushed silver square outer plates!
    for tag, sx in (("L", 1.0), ("R", -1.0)):
        # Outer black housing (beveled box angled slightly to match Vector ref!)
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.14, segments=3, affect='EDGES')
        bmesh.ops.transform(bm, matrix=Matrix.Diagonal((0.26, 0.44, 0.46, 1.0)), verts=bm.verts)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        mc = bpy.data.meshes.new(f"Vec_CupBlk_{tag}"); bm.to_mesh(mc); bm.free()
        oc = bpy.data.objects.new(f"Vec_CupBlk_{tag}", mc)
        oc.location = Vector((sx * 0.78, 0.08, 4.44))
        oc.rotation_euler = Euler((math.radians(-10), math.radians(sx * 12), 0), 'XYZ')
        core.link_obj(oc)
        bpy.context.view_layer.objects.active = oc; oc.select_set(True)
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        oc.select_set(False)
        core.set_smooth(oc); core.assign_material(oc, mat_black)
        parts.append(oc)

        # Brushed silver square inset panel on the outside of each earcup (iconic ref detail!)
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.10, segments=2, affect='EDGES')
        bmesh.ops.transform(bm, matrix=Matrix.Diagonal((0.10, 0.30, 0.32, 1.0)), verts=bm.verts)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        ms = bpy.data.meshes.new(f"Vec_CupSilv_{tag}"); bm.to_mesh(ms); bm.free()
        os_obj = bpy.data.objects.new(f"Vec_CupSilv_{tag}", ms)
        os_obj.location = Vector((sx * 0.89, 0.08, 4.44))
        os_obj.rotation_euler = Euler((math.radians(-10), math.radians(sx * 12), 0), 'XYZ')
        core.link_obj(os_obj)
        bpy.context.view_layer.objects.active = os_obj; os_obj.select_set(True)
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        os_obj.select_set(False)
        core.set_smooth(os_obj); core.assign_material(os_obj, mat_silver)
        parts.append(os_obj)

    return parts


def make_flat_gold_link(name: str, loc, rot_deg, mat_gold):
    """Chunky rectangular beveled flat gold chain link matching Vector's iconic collar chain!"""
    bm = bmesh.new()
    # Hollow rectangular link built from 4 beveled bars!
    L = 0.24; W = 0.14; T = 0.048
    bars = [
        ((0,  W * 0.5, 0), (L, T, T)),
        ((0, -W * 0.5, 0), (L, T, T)),
        (( L * 0.5, 0, 0), (T, W + T, T)),
        ((-L * 0.5, 0, 0), (T, W + T, T)),
    ]
    for b_loc, b_sz in bars:
        b2 = bmesh.new()
        bmesh.ops.create_cube(b2, size=1.0)
        bmesh.ops.bevel(b2, geom=list(b2.edges), offset=0.18, segments=2, affect='EDGES')
        bmesh.ops.transform(b2, matrix=Matrix.Translation(Vector(b_loc)) @ Matrix.Diagonal((*b_sz, 1.0)), verts=b2.verts)
        for v in b2.verts:
            bm.verts.new(v.co)
        bm.verts.ensure_lookup_table()
        off = len(bm.verts) - len(b2.verts)
        for f in b2.faces:
            bm.faces.new([bm.verts[off + v.index] for v in f.verts])
        b2.free()
    m_r = Euler([math.radians(a) for a in rot_deg], 'XYZ').to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation(Vector(loc)) @ m_r, verts=bm.verts)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name); bm.to_mesh(mesh); bm.free()
    obj = bpy.data.objects.new(name, mesh)
    core.link_obj(obj); core.set_smooth(obj); core.assign_material(obj, mat_gold)
    return obj


def make_vector_gold_chain(mat_gold):
    """Heavy interlocking gold link collar hugging Vector's neck & upper chest!"""
    parts = []
    n_links = 16
    for i in range(n_links):
        ang = (2.0 * math.pi * i) / n_links
        # Hugs Vector's neck & upper chest snugly!
        cx = math.sin(ang) * 0.72
        cy = -math.cos(ang) * 0.60 - 0.03
        front_dip = max(0.0, math.cos(ang))
        cz = 3.68 - 0.22 * front_dip + 0.16 * max(0.0, -math.cos(ang))
        yaw = math.degrees(ang)
        roll = 36.0 if (i % 2 == 0) else -36.0
        tilt = 20.0 * front_dip
        parts.append(make_flat_gold_link(f"Vec_Chain_{i}", (cx, cy, cz), (90.0 - tilt, roll, yaw), mat_gold))
    return parts


def make_dorsal_triangle_fin(name: str, loc, length, height, thickness, pitch_deg, mat_spine):
    """Bold flat sharp-edged triangular orange crocodile dorsal plate (exact ref shape!)."""
    bm = bmesh.new()
    # Flat 3D wedge triangle in YZ plane, extruded along X by thickness
    pts_2d = [
        (0.0, -length * 0.48, 0.0),        # front base
        (0.0,  length * 0.52, 0.0),        # back base
        (0.0,  length * 0.14, height),     # swept-back sharp peak
    ]
    front_v = [bm.verts.new(Vector((-thickness * 0.5, y, z))) for _, y, z in pts_2d]
    back_v  = [bm.verts.new(Vector(( thickness * 0.5, y, z))) for _, y, z in pts_2d]
    bm.faces.new(front_v)
    bm.faces.new(list(reversed(back_v)))
    for k in range(3):
        kn = (k + 1) % 3
        bm.faces.new((front_v[k], back_v[k], back_v[kn], front_v[kn]))
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.024, segments=2, affect='EDGES')
    m_r = Euler((math.radians(pitch_deg), 0.0, 0.0), 'XYZ').to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation(Vector(loc)) @ m_r, verts=bm.verts)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name); bm.to_mesh(mesh); bm.free()
    obj = bpy.data.objects.new(name, mesh)
    core.link_obj(obj); core.set_smooth(obj); core.assign_material(obj, mat_spine)
    return obj


def make_vector_arm_and_gauntlet(tag: str, sx: float, mat_black, mat_arm, mat_gold, mat_wht):
    """
    Build Vector's exact arm from the reference:
      - Glossy black spherical shoulder pad
      - Slender lighter-lime green upper/lower arm
      - HUGE chunky matte-black cylindrical wrist gauntlet cuff w/ bright gold band & 3D gold buckle!
      - Big sculpted white gloved Sonic hand!
    """
    upper_parts = []
    lower_parts = []
    hand_parts = []

    p_sh = Vector((sx * 0.86, 0.06, 3.34))
    p_el = Vector((sx * 1.24, 0.02, 2.66))
    p_wr = Vector((sx * 1.38, -0.10, 2.02))

    # 1. Glossy black spherical shoulder pad!
    sh_pad = make_sphere(f"Vec_ShPad_{tag}", radius=0.29, segs=18, rings=14, loc=p_sh)
    core.assign_material(sh_pad, mat_black)
    upper_parts.append(sh_pad)

    # 2. Slender lime-green upper arm & forearm tubes
    u_arm = make_tube(f"Vec_UArm_{tag}", p_sh, p_el, 0.145, 0.132, segs=16)
    core.assign_material(u_arm, mat_arm)
    upper_parts.append(u_arm)

    l_arm = make_tube(f"Vec_LArm_{tag}", p_el, p_wr, 0.132, 0.125, segs=16)
    core.assign_material(l_arm, mat_arm)
    lower_parts.append(l_arm)

    el_cap = make_sphere(f"Vec_Elbow_{tag}", radius=0.132, segs=12, rings=10, loc=p_el)
    core.assign_material(el_cap, mat_arm)
    lower_parts.append(el_cap)

    # 3. MASSIVE chunky black cylindrical wrist gauntlet cuff w/ crisp gold band & 3D outer gold buckle!
    arm_dir = (p_wr - p_el).normalized()
    cuff_top = p_wr - arm_dir * 0.34
    cuff_bot = p_wr + arm_dir * 0.16
    cuff_mid = (cuff_top + cuff_bot) * 0.5

    # Build gauntlet cylinder aligned along arm_dir
    q_rot = Vector((0, 0, -1)).rotation_difference(arm_dir)
    rot_m = q_rot.to_matrix().to_4x4()

    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=22, radius1=0.34, radius2=0.38, depth=0.52)
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.05, segments=2, affect='EDGES')
    bmesh.ops.transform(bm, matrix=Matrix.Translation(cuff_mid) @ rot_m, verts=bm.verts)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mc = bpy.data.meshes.new(f"Vec_Gauntlet_{tag}"); bm.to_mesh(mc); bm.free()
    oc = bpy.data.objects.new(f"Vec_Gauntlet_{tag}", mc)
    core.link_obj(oc); core.set_smooth(oc); core.assign_material(oc, mat_black)
    lower_parts.append(oc)

    # Bright gold stripe band wrapped cleanly around the gauntlet!
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=22, radius1=0.372, radius2=0.384, depth=0.095)
    bmesh.ops.transform(bm, matrix=Matrix.Translation(cuff_mid - arm_dir * 0.04) @ rot_m, verts=bm.verts)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mg = bpy.data.meshes.new(f"Vec_GauntGold_{tag}"); bm.to_mesh(mg); bm.free()
    og = bpy.data.objects.new(f"Vec_GauntGold_{tag}", mg)
    core.link_obj(og); core.set_smooth(og); core.assign_material(og, mat_gold)
    lower_parts.append(og)

    # Chunky 3D rectangular gold buckle on the outer side of the gauntlet (exact ref detail!)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.16, segments=2, affect='EDGES')
    bmesh.ops.transform(bm, matrix=Matrix.Diagonal((0.12, 0.24, 0.22, 1.0)), verts=bm.verts)
    bmesh.ops.transform(bm, matrix=Matrix.Translation(cuff_mid + Vector((sx * 0.37, 0.0, 0.0))) @ rot_m, verts=bm.verts)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mb = bpy.data.meshes.new(f"Vec_GauntBuckle_{tag}"); bm.to_mesh(mb); bm.free()
    ob = bpy.data.objects.new(f"Vec_GauntBuckle_{tag}", mb)
    core.link_obj(ob); core.set_smooth(ob); core.assign_material(ob, mat_gold)
    lower_parts.append(ob)

    # 4. Big Chunky White Gloved Sonic Hand (palm + 4 curved fingers + thumb!)
    palm_c = cuff_bot + arm_dir * 0.22 + Vector((0.0, -0.04, 0.0))
    palm = make_sphere(f"Vec_Palm_{tag}", radius=1.0, segs=16, rings=12,
                              loc=palm_c, scale=(0.24, 0.28, 0.25))
    core.assign_material(palm, mat_wht)
    hand_parts.append(palm)

    # 4 expressive slightly curled white glove fingers
    for fi, fy in enumerate((-0.15, -0.05, 0.06, 0.16)):
        f0 = palm_c + Vector((sx * 0.04, fy, -0.14))
        f1 = f0 + Vector((-sx * 0.04, -0.04, -0.22))
        f2 = f1 + Vector((-sx * 0.10, -0.02, -0.16))
        s1 = make_tube(f"Vec_F1_{tag}_{fi}", f0, f1, 0.072, 0.064, segs=10)
        s2 = make_tube(f"Vec_F2_{tag}_{fi}", f1, f2, 0.064, 0.052, segs=10)
        tip = make_sphere(f"Vec_FT_{tag}_{fi}", radius=0.052, segs=8, rings=6, loc=f2)
        for o in (s1, s2, tip):
            core.assign_material(o, mat_wht)
            hand_parts.append(o)

    # Thick glove thumb
    t0 = palm_c + Vector((-sx * 0.14, -0.18, -0.02))
    t1 = t0 + Vector((-sx * 0.10, -0.14, -0.16))
    th = make_tube(f"Vec_Th_{tag}", t0, t1, 0.078, 0.062, segs=10)
    tt = make_sphere(f"Vec_ThT_{tag}", radius=0.062, segs=8, rings=6, loc=t1)
    for o in (th, tt):
        core.assign_material(o, mat_wht)
        hand_parts.append(o)

    return upper_parts, lower_parts, hand_parts, p_sh, p_el, p_wr, palm_c + Vector((0, 0, -0.35))


def make_vector_leg_and_boot(tag: str, sx: float, mat_skin, mat_black, mat_wht, mat_gold, mat_sole):
    """
    Build Vector's exact short green legs + tall sleek black high-top boots
    with crisp white trim piping, gold ankle strap & dark-grey flat rubber sole standing at Z = 0!
    """
    thigh_parts = []
    shin_parts = []
    boot_parts = []

    p_hip = Vector((sx * 0.56, 0.12, 1.72))
    p_kne = Vector((sx * 0.64, -0.04, 1.24))
    p_ank = Vector((sx * 0.64, 0.04, 0.72))

    # Short sturdy green thigh & shin
    th = make_tube(f"Vec_Thigh_{tag}", p_hip, p_kne, 0.18, 0.155, segs=16)
    sh = make_tube(f"Vec_Shin_{tag}", p_kne, p_ank, 0.155, 0.145, segs=16)
    kn = make_sphere(f"Vec_Knee_{tag}", radius=0.155, segs=12, rings=10, loc=p_kne)
    core.assign_material(th, mat_skin); thigh_parts.append(th)
    core.assign_material(sh, mat_skin); shin_parts.append(sh)
    core.assign_material(kn, mat_skin); shin_parts.append(kn)

    # Tall sleek matte-black high-top boot (Z = 0.00..1.04)
    cx = p_ank.x
    cy = p_ank.y

    # 1. Dark-grey flat rubber sole (strictly bottom at Z = 0.0!)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.22, segments=3, affect='EDGES')
    for v in bm.verts:
        x, y, z = v.co.x, v.co.y, v.co.z
        w = 0.34 * (1.02 if y < 0 else 0.86)
        v.co = Vector((cx + x * w * 2.0, cy - 0.24 + y * 1.18, 0.09 + z * 0.18))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    ms = bpy.data.meshes.new(f"Vec_Sole_{tag}"); bm.to_mesh(ms); bm.free()
    os_obj = bpy.data.objects.new(f"Vec_Sole_{tag}", ms)
    core.link_obj(os_obj); core.set_smooth(os_obj); core.assign_material(os_obj, mat_sole)
    boot_parts.append(os_obj)

    # 2. Matte-black boot forefoot & tall ankle collar
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=20, v_segments=14, radius=1.0)
    for v in bm.verts:
        x, y, z = v.co.x, v.co.y, v.co.z
        z_cl = max(-0.45, z)
        v.co = Vector((cx + x * 0.33, cy - 0.28 + y * 0.56, 0.36 + z_cl * 0.38))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mf = bpy.data.meshes.new(f"Vec_BootFoot_{tag}"); bm.to_mesh(mf); bm.free()
    of = bpy.data.objects.new(f"Vec_BootFoot_{tag}", mf)
    core.link_obj(of); core.set_smooth(of); core.assign_material(of, mat_black)
    boot_parts.append(of)

    # Tall boot shaft (Z = 0.42..1.02)
    shaft = make_tube(f"Vec_BootShaft_{tag}", Vector((cx, cy, 0.40)), Vector((cx, cy, 1.02)), 0.29, 0.30, segs=18)
    core.assign_material(shaft, mat_black)
    boot_parts.append(shaft)

    # 3. Crisp white trim collar rim + front toe white trim piping (exact ref look!)
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=20, radius1=0.315, radius2=0.315, depth=0.065)
    bmesh.ops.transform(bm, matrix=Matrix.Translation(Vector((cx, cy, 1.01))), verts=bm.verts)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mw = bpy.data.meshes.new(f"Vec_BootRimW_{tag}"); bm.to_mesh(mw); bm.free()
    ow = bpy.data.objects.new(f"Vec_BootRimW_{tag}", mw)
    core.link_obj(ow); core.set_smooth(ow); core.assign_material(ow, mat_wht)
    boot_parts.append(ow)

    # White sole/toe piping line hugging snugly along the boot seam
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.22, segments=2, affect='EDGES')
    for v in bm.verts:
        x, y, z = v.co.x, v.co.y, v.co.z
        w = 0.325 * (0.98 if y < 0 else 0.85)
        v.co = Vector((cx + x * w * 2.0, cy - 0.26 + y * 1.12, 0.185 + z * 0.045))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mp = bpy.data.meshes.new(f"Vec_BootPipeW_{tag}"); bm.to_mesh(mp); bm.free()
    op = bpy.data.objects.new(f"Vec_BootPipeW_{tag}", mp)
    core.link_obj(op); core.set_smooth(op); core.assign_material(op, mat_wht)
    boot_parts.append(op)

    # Gold ankle strap band around the boot shaft!
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=20, radius1=0.312, radius2=0.312, depth=0.085)
    bmesh.ops.transform(bm, matrix=Matrix.Translation(Vector((cx, cy, 0.80))), verts=bm.verts)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mga = bpy.data.meshes.new(f"Vec_BootGold_{tag}"); bm.to_mesh(mga); bm.free()
    oga = bpy.data.objects.new(f"Vec_BootGold_{tag}", mga)
    core.link_obj(oga); core.set_smooth(oga); core.assign_material(oga, mat_gold)
    boot_parts.append(oga)

    return thigh_parts, shin_parts, boot_parts, p_hip, p_kne, p_ank, Vector((cx, cy - 0.72, 0.10))


def assign_vg(obj, bone_name: str):
    obj.vertex_groups.clear()
    vg = obj.vertex_groups.new(name=bone_name)
    vg.add(list(range(len(obj.data.vertices))), 1.0, 'REPLACE')


def weight_torso_and_tail_smooth(obj, hip_z: float, waist_z: float, tail_y0: float):
    """Smooth R15 weights along the continuous sweeping Torso -> LowerTorso -> Tail mesh!"""
    obj.vertex_groups.clear()
    vg_up = obj.vertex_groups.new(name="UpperTorso")
    vg_lo = obj.vertex_groups.new(name="LowerTorso")
    vg_tl = obj.vertex_groups.new(name="Tail")

    for v in obj.data.vertices:
        y, z = v.co.y, v.co.z
        # Tail region starts curving back past y > tail_y0 and below z < 1.55
        if y > tail_y0 - 0.15 and z < 1.55:
            t_tail = max(0.0, min(1.0, (y - (tail_y0 - 0.15)) / 0.55))
            w_tl = t_tail * t_tail * (3.0 - 2.0 * t_tail)
            w_lo = 1.0 - w_tl
            if w_tl > 0.01: vg_tl.add([v.index], w_tl, 'REPLACE')
            if w_lo > 0.01: vg_lo.add([v.index], w_lo, 'REPLACE')
        else:
            t_up = max(0.0, min(1.0, (z - (waist_z - 0.35)) / 0.75))
            w_up = t_up * t_up * (3.0 - 2.0 * t_up)
            w_lo = 1.0 - w_up
            if w_up > 0.01: vg_up.add([v.index], w_up, 'REPLACE')
            if w_lo > 0.01: vg_lo.add([v.index], w_lo, 'REPLACE')


def crocodile_pose(arm_obj):
    """Confident heavy bruiser showcase pose matching the user's Vector reference!"""
    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True); bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode='POSE')

    def rot(bname, rx, ry, rz):
        pb = arm_obj.pose.bones.get(bname)
        if pb:
            pb.rotation_mode = 'XYZ'
            pb.rotation_euler = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), 'XYZ')

    rot("LowerTorso", 0, -14, 0)
    rot("UpperTorso", -4, 18, 0)
    rot("Head", 4, -14, 4)
    rot("Jaw", 12, 0, 0)
    rot("Tail", 8, 18, 0)
    rot("LeftUpperArm", 12, 0, -16)
    rot("LeftLowerArm", -52, 0, 12)
    rot("RightUpperArm", -18, 0, 18)
    rot("RightLowerArm", -40, 0, -10)
    rot("LeftUpperLeg", -8, 0, -8)
    rot("LeftLowerLeg", 14, 0, 0)
    rot("RightUpperLeg", 10, 0, 8)
    rot("RightLowerLeg", 10, 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')


def build_crocodile(variant: str = "Base"):
    pal = PALETTES[variant]
    model_name = pal["name"]
    core.reset_scene()

    mat_skin   = make_ao_mat(f"V_{variant}_Skin",   pal["skin_main"],   pal["skin_ao"],   rough=0.42)
    mat_arm    = make_ao_mat(f"V_{variant}_Arm",    pal["arm_lime"],    pal["arm_ao"],    rough=0.44)
    mat_belly  = make_belly_scute_mat(f"V_{variant}_Belly", pal["belly_base"], pal["belly_ao"], pal["belly_line"])
    mat_spine  = make_ao_mat(f"V_{variant}_Spine",  pal["spine_base"],  pal["spine_ao"],  rough=0.38)
    mat_gold   = make_ao_mat(f"V_{variant}_Gold",   pal["gold_base"],   pal["gold_ao"],   rough=0.18, met=0.55)
    mat_silver = make_ao_mat(f"V_{variant}_Silver", pal["silver_base"], pal["silver_ao"], rough=0.22, met=0.45)
    mat_black  = make_ao_mat(f"V_{variant}_Black",  pal["black_base"],  pal["black_ao"],  rough=0.28)
    mat_sole   = make_ao_mat(f"V_{variant}_Sole",   pal["sole_base"],   pal["sole_ao"],   rough=0.58)
    mat_wht    = make_ao_mat(f"V_{variant}_White",  (0.97, 0.97, 0.99), (0.76, 0.78, 0.84), rough=0.36)
    mat_iris   = make_ao_mat(f"V_{variant}_Iris",   pal["iris"],        pal["iris"],      rough=0.10, emit=0.25 if variant == "Super" else 0.0)
    mat_pup    = make_ao_mat(f"V_{variant}_Pupil",  (0.012, 0.012, 0.018), (0.005, 0.005, 0.008), rough=0.06)

    # 1. Continuous Torso + Sweeping Tail
    torso_tail = make_vector_torso_and_tail(mat_skin, mat_belly)
    weight_torso_and_tail_smooth(torso_tail, hip_z=1.68, waist_z=2.45, tail_y0=0.52)

    # 2. Fierce Head + Long Tapered Snout + Separate Jaw
    head_parts, jaw_parts = make_vector_head_and_snout(mat_skin, mat_belly, mat_wht, mat_iris, mat_pup, mat_black)
    hp_parts = make_vector_headphones(mat_black, mat_silver)
    for o in head_parts + hp_parts:
        assign_vg(o, "Head")
    for o in jaw_parts:
        assign_vg(o, "Jaw")

    # 3. Interlocking Gold Chain Collar
    chain_parts = make_vector_gold_chain(mat_gold)
    for o in chain_parts:
        assign_vg(o, "UpperTorso")

    # 4. Bold Flat Sharp-Edged Triangular Orange Dorsal Spines (neck -> back -> tail!)
    spine_specs = [
        # (y, z, len, h, thick, pitch_deg, bone)
        (0.56, 3.62, 0.56, 0.44, 0.14, -76.0, "UpperTorso"),
        (0.60, 3.04, 0.54, 0.42, 0.14, -84.0, "UpperTorso"),
        (0.64, 2.48, 0.50, 0.38, 0.13, -82.0, "UpperTorso"),
        (0.72, 1.94, 0.46, 0.34, 0.12, -70.0, "LowerTorso"),
        (0.92, 1.40, 0.42, 0.30, 0.11, -50.0, "Tail"),
        (1.34, 0.96, 0.38, 0.26, 0.10, -28.0, "Tail"),
        (1.84, 0.68, 0.34, 0.22, 0.09, -14.0, "Tail"),
        (2.32, 0.52, 0.28, 0.17, 0.08,  -6.0, "Tail"),
    ]
    spine_parts = []
    for idx, (sy, sz, slen, sh, sth, spitch, sbone) in enumerate(spine_specs):
        fin = make_dorsal_triangle_fin(f"Vec_Fin_{idx}", (0.0, sy, sz), slen, sh, sth, spitch, mat_spine)
        assign_vg(fin, sbone)
        spine_parts.append(fin)

    # 5. Arms (Black shoulder pads + lime arms + huge black/gold gauntlets + white hands!)
    lu, ll, lh, l_sh, l_el, l_wr, l_he = make_vector_arm_and_gauntlet("L",  1.0, mat_black, mat_arm, mat_gold, mat_wht)
    ru, rl, rh, r_sh, r_el, r_wr, r_he = make_vector_arm_and_gauntlet("R", -1.0, mat_black, mat_arm, mat_gold, mat_wht)
    for o in lu: assign_vg(o, "LeftUpperArm")
    for o in ll: assign_vg(o, "LeftLowerArm")
    for o in lh: assign_vg(o, "LeftHand")
    for o in ru: assign_vg(o, "RightUpperArm")
    for o in rl: assign_vg(o, "RightLowerArm")
    for o in rh: assign_vg(o, "RightHand")

    # 6. Short green legs + tall sleek black/white/gold high-top boots!
    lth, lsh, lbt, l_hip, l_kne, l_ank, l_toe = make_vector_leg_and_boot("L",  1.0, mat_skin, mat_black, mat_wht, mat_gold, mat_sole)
    rth, rsh, rbt, r_hip, r_kne, r_ank, r_toe = make_vector_leg_and_boot("R", -1.0, mat_skin, mat_black, mat_wht, mat_gold, mat_sole)
    for o in lth: assign_vg(o, "LeftUpperLeg")
    for o in lsh: assign_vg(o, "LeftLowerLeg")
    for o in lbt: assign_vg(o, "LeftFoot")
    for o in rth: assign_vg(o, "RightUpperLeg")
    for o in rsh: assign_vg(o, "RightLowerLeg")
    for o in rbt: assign_vg(o, "RightFoot")

    all_parts = (
        [torso_tail] + head_parts + jaw_parts + hp_parts + chain_parts + spine_parts
        + lu + ll + lh + ru + rl + rh
        + lth + lsh + lbt + rth + rsh + rbt
    )
    joints = {
        "root":       Vector((0.0, 0.14, 1.72)),
        "pelvis":     Vector((0.0, 0.18, 1.66)),
        "waist":      Vector((0.0, 0.06, 2.48)),
        "chest":      Vector((0.0, -0.02, 3.24)),
        "neck":       Vector((0.0, -0.04, 3.74)),
        "head_top":   Vector((0.0, 0.00, 5.18)),
        "jaw_base":   Vector((0.0, -0.32, 3.76)),
        "jaw_tip":    Vector((0.0, -1.85, 3.80)),
        "tail_base":  Vector((0.0, 0.56, 1.12)),
        "tail_tip":   Vector((0.0, 2.86, 0.34)),
        "l_shoulder": l_sh, "l_elbow": l_el, "l_wrist": l_wr, "l_hand_end": l_he,
        "r_shoulder": r_sh, "r_elbow": r_el, "r_wrist": r_wr, "r_hand_end": r_he,
        "l_hip": l_hip, "l_knee": l_kne, "l_ankle": l_ank, "l_toe": l_toe,
        "r_hip": r_hip, "r_knee": r_kne, "r_ankle": r_ank, "r_toe": r_toe,
    }

    # Normalize strictly to 5.30 studs tall standing flush on Z = 0.0!
    joints_norm, _ = om_retarget.normalize_meshes_and_joints(all_parts, joints, target_height=5.30)
    mesh_obj = core.join_objects(all_parts, f"{model_name}_Mesh")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=14800)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature(model_name, joints_norm)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    # Bake unified 1024x1024 Albedo+AO + Roughness PBR via Cycles GPU!
    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, model_name, tex_size=1024, ao_mix=0.22)

    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, model_name)
    core.render_check_sheet(
        arm_obj, mesh_obj,
        os.path.join(RENDER_DIR, pal["sheet"]),
        pose_fn=crocodile_pose,
        height_center=2.60,
        ortho_scale=24.5,
    )
    print(f"DONE {model_name}:", info)


def main():
    build_crocodile("Super")


if __name__ == "__main__":
    main()
