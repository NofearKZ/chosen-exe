"""
CHOSEN.EXE v5 Character Pipeline Core (Blender 5.3)
Shared organic sculpting, Roblox R15 Skinned Armature rigging,
Cycles GPU 1024x1024 PBR/AO baking, 4-view + pose check-sheet rendering,
and Roblox-ready GLB/FBX export.

Coordinate conventions during modeling (Blender native):
  - Front faces -Y
  - Character's Left is +X, Character's Right is -X
  - Up is +Z, feet stand flat on Z = 0
  - Scale: 1.0 Blender unit == 1.0 Roblox stud
"""

import math
import os
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler


# ---------------------------------------------------------------------------
# Scene & Cycles GPU setup
# ---------------------------------------------------------------------------

def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.unit_settings.system = 'METRIC'
    scene.unit_settings.scale_length = 1.0
    return scene


def setup_cycles_gpu(samples: int = 40, denoise: bool = True):
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = samples
    scene.cycles.use_denoising = denoise
    if denoise:
        try:
            scene.cycles.denoiser = 'OPENIMAGEDENOISE'
        except Exception:
            pass
    scene.cycles.max_bounces = 4
    scene.cycles.diffuse_bounces = 2
    scene.cycles.glossy_bounces = 1
    try:
        prefs = bpy.context.preferences.addons['cycles'].preferences
        for dev_type in ('CUDA', 'OPTIX'):
            try:
                prefs.compute_device_type = dev_type
                prefs.get_devices()
                gpu_devs = [d for d in prefs.devices if d.type == dev_type]
                if gpu_devs:
                    for d in prefs.devices:
                        d.use = (d.type == dev_type)
                    scene.cycles.device = 'GPU'
                    return dev_type
            except Exception:
                continue
    except Exception:
        pass
    scene.cycles.device = 'CPU'
    return 'CPU'


def link_obj(obj, collection=None):
    col = collection or bpy.context.scene.collection
    if obj.name not in col.objects:
        col.objects.link(obj)
    return obj


def set_smooth(obj):
    if obj.type != 'MESH' or not obj.data.polygons:
        return
    obj.data.polygons.foreach_set('use_smooth', [True] * len(obj.data.polygons))
    obj.data.update()


def assign_material(obj, mat):
    if obj.type != 'MESH':
        return
    obj.data.materials.clear()
    obj.data.materials.append(mat)


def apply_all_modifiers(obj):
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    for mod in list(obj.modifiers):
        try:
            bpy.ops.object.modifier_apply(modifier=mod.name)
        except Exception as e:
            print(f"[warn] modifier_apply {mod.name} on {obj.name}: {e}")


def join_objects(objs, name: str):
    valid = [o for o in objs if o is not None and o.type == 'MESH']
    if not valid:
        raise ValueError(f"No valid meshes to join for {name}")
    bpy.ops.object.select_all(action='DESELECT')
    for o in valid:
        o.select_set(True)
    bpy.context.view_layer.objects.active = valid[0]
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    if len(valid) > 1:
        bpy.ops.object.join()
    out = bpy.context.view_layer.objects.active
    out.name = name
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return out


# ---------------------------------------------------------------------------
# Organic BMesh geometry builders
# ---------------------------------------------------------------------------

def eval_catmull_rom(pts, t_global: float) -> Vector:
    n = len(pts)
    if n == 1:
        return pts[0].copy()
    seg_f = t_global * (n - 1)
    i = min(int(seg_f), n - 2)
    t = seg_f - i
    p0 = pts[max(0, i - 1)]
    p1 = pts[i]
    p2 = pts[i + 1]
    p3 = pts[min(n - 1, i + 2)]
    t2 = t * t
    t3 = t2 * t
    return 0.5 * (
        (2.0 * p1)
        + (-p0 + p2) * t
        + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
        + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
    )


def make_lofted_tube(
    name: str,
    control_pts,
    radii_func,
    rings: int = 18,
    sides: int = 16,
    cap_start: bool = True,
    cap_end: bool = True,
    tip_sharpness: float = 0.0,
    squash_xz=(1.0, 1.0),
    mat=None,
):
    """
    Create a smooth organic lofted tube/quill/finger along a Catmull-Rom curve.
    radii_func(t) -> float or (rx, ry) where rx is local lateral, ry is local vertical/up.
    """
    pts = [Vector(p) for p in control_pts]
    samples = [eval_catmull_rom(pts, k / rings) for k in range(rings + 1)]

    # Compute smooth parallel-transport frames along the curve
    tangents = []
    for k in range(len(samples)):
        if k == 0:
            tan = (samples[1] - samples[0]).normalized()
        elif k == len(samples) - 1:
            tan = (samples[-1] - samples[-2]).normalized()
        else:
            tan = (samples[k + 1] - samples[k - 1]).normalized()
        tangents.append(tan)

    # Initial frame
    t0 = tangents[0]
    ref = Vector((0, 0, 1)) if abs(t0.dot(Vector((0, 0, 1)))) < 0.92 else Vector((1, 0, 0))
    side0 = t0.cross(ref).normalized()
    up0 = side0.cross(t0).normalized()

    frames = [(side0, up0)]
    for k in range(1, len(samples)):
        prev_t = tangents[k - 1]
        cur_t = tangents[k]
        rot_axis = prev_t.cross(cur_t)
        prev_side, prev_up = frames[-1]
        if rot_axis.length > 1e-6:
            angle = prev_t.angle(cur_t)
            rot_m = Matrix.Rotation(angle, 3, rot_axis.normalized())
            cur_side = (rot_m @ prev_side).normalized()
            cur_up = (rot_m @ prev_up).normalized()
        else:
            cur_side, cur_up = prev_side.copy(), prev_up.copy()
        # Re-orthogonalize
        cur_up = cur_side.cross(cur_t).normalized()
        cur_side = cur_t.cross(cur_up).normalized()
        frames.append((cur_side, cur_up))

    bm = bmesh.new()
    ring_verts = []

    for k, pos in enumerate(samples):
        t = k / rings
        r = radii_func(t)
        if isinstance(r, (tuple, list)):
            rx, ry = float(r[0]), float(r[1])
        else:
            rx = float(r) * squash_xz[0]
            ry = float(r) * squash_xz[1]

        # Tip collapse for pointed quills/tails
        if k == rings and tip_sharpness > 0.0 and rx < 0.015 and ry < 0.015:
            tip_v = bm.verts.new(pos)
            ring_verts.append([tip_v])
            continue

        side_v, up_v = frames[k]
        verts = []
        for s in range(sides):
            ang = 2.0 * math.pi * s / sides
            ca, sa = math.cos(ang), math.sin(ang)
            # Subtle ridge crest on top for Sonic quills if tip_sharpness > 0
            ridge = 1.0 + (0.08 * tip_sharpness * max(0.0, sa) ** 3)
            offset = side_v * (ca * rx) + up_v * (sa * ry * ridge)
            verts.append(bm.verts.new(pos + offset))
        ring_verts.append(verts)

    for k in range(len(ring_verts) - 1):
        r0 = ring_verts[k]
        r1 = ring_verts[k + 1]
        if len(r1) == 1:
            tip = r1[0]
            for s in range(sides):
                bm.faces.new((r0[s], r0[(s + 1) % sides], tip))
        else:
            for s in range(sides):
                s2 = (s + 1) % sides
                bm.faces.new((r0[s], r0[s2], r1[s2], r1[s]))

    if cap_start and len(ring_verts[0]) > 2:
        center0 = bm.verts.new(samples[0] - tangents[0] * 0.01)
        r0 = ring_verts[0]
        for s in range(sides):
            bm.faces.new((r0[(s + 1) % sides], r0[s], center0))

    if cap_end and len(ring_verts[-1]) > 2:
        center1 = bm.verts.new(samples[-1] + tangents[-1] * 0.01)
        r1 = ring_verts[-1]
        for s in range(sides):
            bm.faces.new((r1[s], r1[(s + 1) % sides], center1))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()

    obj = bpy.data.objects.new(name, mesh)
    link_obj(obj)
    set_smooth(obj)
    if mat:
        assign_material(obj, mat)
    return obj


def make_curved_quill(
    name: str,
    control_pts,
    base_radius: float,
    mid_swell: float = 1.08,
    width_ratio: float = 0.92,
    height_ratio: float = 1.08,
    tip_radius: float = 0.018,
    rings: int = 18,
    sides: int = 16,
    mat=None,
):
    """Organic broad-base Sonic quill that swells softly and tapers to a crisp rounded tip."""
    def radii(t: float):
        if t < 0.28:
            u = t / 0.28
            scale = 1.0 + (mid_swell - 1.0) * math.sin(u * math.pi * 0.5)
        else:
            u = (t - 0.28) / 0.72
            # Smooth convex taper (broad quill body, crisp pointed tip)
            scale = mid_swell * (max(0.0, 1.0 - u) ** 0.78)
        r = max(tip_radius, base_radius * scale)
        if t > 0.95:
            r = tip_radius * (1.0 - 0.65 * (t - 0.95) / 0.05)
        return (r * width_ratio, r * height_ratio)

    return make_lofted_tube(
        name=name,
        control_pts=control_pts,
        radii_func=radii,
        rings=rings,
        sides=sides,
        cap_start=True,
        cap_end=True,
        tip_sharpness=0.8,
        mat=mat,
    )


def make_ellipsoid(name: str, center, radii, segments: int = 28, rings: int = 18, rot=(0, 0, 0), mat=None):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segments, v_segments=rings, radius=1.0)
    scale_m = Matrix.Diagonal((radii[0], radii[1], radii[2], 1.0))
    rot_m = Euler(rot, 'XYZ').to_matrix().to_4x4()
    trans_m = Matrix.Translation(Vector(center))
    bmesh.ops.transform(bm, matrix=trans_m @ rot_m @ scale_m, verts=bm.verts)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    link_obj(obj)
    set_smooth(obj)
    if mat:
        assign_material(obj, mat)
    return obj


def make_fur_tuft_cluster(name: str, anchor_pos, out_dir, bone_name: str, count: int = 3, length: float = 0.24, radius: float = 0.055, spread_deg: float = 28.0, mat=None):
    """
    Create a crisp cluster of 3D sculpted ragged fur tufts/clumps (клочки шерсти)
    for cheeks, shoulders, chest ruff, elbows, wrists, ankles & quills, weighted 100% to bone_name!
    """
    base = Vector(anchor_pos)
    d = Vector(out_dir).normalized()
    ref = Vector((0, 0, 1)) if abs(d.dot(Vector((0, 0, 1)))) < 0.9 else Vector((1, 0, 0))
    u = d.cross(ref).normalized()
    v = d.cross(u).normalized()

    spikes = []
    for i in range(count):
        frac = 0.0 if count == 1 else (i / (count - 1) - 0.5) * 2.0
        ang_u = math.radians(frac * spread_deg)
        ang_v = math.radians(((i % 2) - 0.5) * spread_deg * 0.55)
        dir_i = (d * math.cos(ang_u) + u * math.sin(ang_u) + v * math.sin(ang_v)).normalized()
        len_i = length * (1.0 - 0.18 * abs(frac))
        rad_i = radius * (1.0 - 0.14 * abs(frac))
        p0 = base - dir_i * (rad_i * 0.65)
        p1 = base + dir_i * (len_i * 0.48) + Vector((0, 0, -len_i * 0.08))
        p2 = base + dir_i * len_i + Vector((0, 0, -len_i * 0.22))
        sp = make_curved_quill(
            f"{name}_{i}",
            [p0, p1, p2],
            base_radius=rad_i,
            mid_swell=1.04,
            width_ratio=0.78,
            height_ratio=1.05,
            tip_radius=0.006,
            rings=6,
            sides=7,
            mat=mat,
        )
        spikes.append(sp)

    cluster = join_objects(spikes, name)
    vg = cluster.vertex_groups.new(name=bone_name)
    vg.add(list(range(len(cluster.data.vertices))), 1.0, 'REPLACE')
    return cluster


def make_chest_x_scar(name: str, center_pos, width: float = 0.42, height: float = 0.48, depth: float = 0.032, bone_name: str = "UpperTorso", mat=None):
    """
    Create a bold sculpted 3D carved X-cross scar sitting flush across the chest belly
    (signature AncientX / Lord X chest cross!).
    """
    c = Vector(center_pos)
    strokes = []
    for sx, tag in ((1.0, "A"), (-1.0, "B")):
        # Curve slightly along the rounded front belly surface (Y bows outward at center!)
        pts = [
            c + Vector((-sx * width * 0.50,  0.070,  height * 0.50)),
            c + Vector((-sx * width * 0.22,  0.014,  height * 0.22)),
            c + Vector(( 0.0,               -0.012,  0.0)),
            c + Vector(( sx * width * 0.22,  0.014, -height * 0.22)),
            c + Vector(( sx * width * 0.50,  0.070, -height * 0.50)),
        ]
        st = make_lofted_tube(
            f"{name}_{tag}",
            pts,
            radii_func=lambda t: (depth * (0.45 + 0.65 * math.sin(t * math.pi)), depth * 0.68 * (0.45 + 0.65 * math.sin(t * math.pi))),
            rings=12,
            sides=8,
            mat=mat,
        )
        strokes.append(st)
    scar = join_objects(strokes, name)
    vg = scar.vertex_groups.new(name=bone_name)
    vg.add(list(range(len(scar.data.vertices))), 1.0, 'REPLACE')
    return scar


def make_sculpted_ear(name: str, base_pos, tip_pos, width: float, depth: float, rot_z: float = 0.0, mat=None):
    """Triangular organic Sonic ear (wider flat base, curved edges, rounded apex)."""
    base = Vector(base_pos)
    tip = Vector(tip_pos)
    axis = tip - base
    length = axis.length
    z_dir = axis.normalized()
    # Lateral axis oriented nicely toward head side
    ref_fwd = Vector((math.sin(rot_z), -math.cos(rot_z), 0.0)).normalized()
    x_dir = ref_fwd.cross(z_dir).normalized()
    y_dir = z_dir.cross(x_dir).normalized()

    bm = bmesh.new()
    rings = 10
    sides = 14
    ring_verts = []
    for k in range(rings + 1):
        t = k / rings
        pos = base + z_dir * (t * length)
        # Slight backward sweep near tip
        pos += y_dir * (0.04 * length * (t ** 2))
        profile = max(0.0, 1.0 - t) ** 0.72
        rx = max(0.018, width * 0.5 * profile)
        ry = max(0.016, depth * 0.5 * profile)
        verts = []
        for s in range(sides):
            ang = 2.0 * math.pi * s / sides
            ca, sa = math.cos(ang), math.sin(ang)
            # Flatten front slightly (sa < 0) and round back (sa > 0)
            y_fac = 0.65 if sa < 0 else 1.15
            v = pos + x_dir * (ca * rx) + y_dir * (sa * ry * y_fac)
            verts.append(bm.verts.new(v))
        ring_verts.append(verts)

    for k in range(rings):
        r0, r1 = ring_verts[k], ring_verts[k + 1]
        for s in range(sides):
            s2 = (s + 1) % sides
            bm.faces.new((r0[s], r0[s2], r1[s2], r1[s]))

    # Cap base & tip
    c0 = bm.verts.new(base - z_dir * 0.02)
    c1 = bm.verts.new(tip + z_dir * 0.015)
    for s in range(sides):
        s2 = (s + 1) % sides
        bm.faces.new((ring_verts[0][s2], ring_verts[0][s], c0))
        bm.faces.new((ring_verts[-1][s], ring_verts[-1][s2], c1))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    link_obj(obj)
    set_smooth(obj)
    if mat:
        assign_material(obj, mat)
    return obj



def make_cuff(name: str, center, axis_dir, radius: float, height: float, bulge: float = 0.06, double_ring: bool = True, mat=None):
    """Puffy Sonic glove wrist cuff or ankle sock cuff."""
    c = Vector(center)
    z_dir = Vector(axis_dir).normalized()
    ref = Vector((0, -1, 0)) if abs(z_dir.dot(Vector((0, -1, 0)))) < 0.9 else Vector((1, 0, 0))
    x_dir = ref.cross(z_dir).normalized()
    y_dir = z_dir.cross(x_dir).normalized()

    bm = bmesh.new()
    rings = 9
    sides = 14
    ring_verts = []
    for k in range(rings + 1):
        t = k / rings
        # Rounded puffy sleeve profile with tucked ends
        h_pos = (t - 0.5) * height
        end_tuck = max(0.0, math.sin(t * math.pi)) ** 0.35
        if double_ring:
            ring_wave = 1.0 + 0.14 * math.sin(t * math.pi * 2.0 - math.pi * 0.5) ** 2
        else:
            ring_wave = 1.0
        r = radius * (0.58 + 0.42 * end_tuck) * ring_wave + bulge * math.sin(t * math.pi)
        verts = []
        for s in range(sides):
            ang = 2.0 * math.pi * s / sides
            p = c + z_dir * h_pos + (x_dir * math.cos(ang) + y_dir * math.sin(ang)) * r
            verts.append(bm.verts.new(p))
        ring_verts.append(verts)

    for k in range(rings):
        r0, r1 = ring_verts[k], ring_verts[k + 1]
        for s in range(sides):
            s2 = (s + 1) % sides
            bm.faces.new((r0[s], r0[s2], r1[s2], r1[s]))

    c0 = bm.verts.new(c - z_dir * (height * 0.45))
    c1 = bm.verts.new(c + z_dir * (height * 0.45))
    for s in range(sides):
        s2 = (s + 1) % sides
        bm.faces.new((ring_verts[0][s2], ring_verts[0][s], c0))
        bm.faces.new((ring_verts[-1][s], ring_verts[-1][s2], c1))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    link_obj(obj)
    set_smooth(obj)
    if mat:
        assign_material(obj, mat)
    return obj



def make_sonic_shoe(
    name: str,
    ankle_pos,
    side_sign: float,
    length: float = 1.28,
    width: float = 0.52,
    height: float = 0.46,
    toe_out_deg: float = 7.0,
    sole_thick: float = 0.075,
    has_buckle: bool = True,
    mat_shoe=None,
    mat_strap=None,
    mat_sole=None,
    mat_buckle=None,
    mat_cuff=None,
):
    """
    Iconic Classic Sonic / EXE pointed wedge sneaker standing flat on Z = 0:
      - Flat sculpted rubber sole
      - Rounded heel, high instep, crisp tapered pointed toe
      - Sculpted white strap band wrapping cleanly across midfoot
      - Optional 3D gold outer buckle
      - Chunky puffy double-ring ankle sock cuff
    side_sign: +1 for Left (+X), -1 for Right (-X).
    """
    ax, ay, az = ankle_pos
    yaw = math.radians(toe_out_deg * side_sign)
    rot_m = Matrix.Rotation(yaw, 4, 'Z')
    # Shoe origin sits on ground right under ankle, shifted slightly forward
    base_origin = Vector((ax, ay, 0.0))

    def to_world(local_pt: Vector) -> Vector:
        return base_origin + (rot_m @ local_pt)

    # Profile along shoe Y from heel (+heel_back) to pointed toe (-toe_front)
    heel_back = length * 0.28
    toe_front = length * 0.72

    def build_shell(shell_name, y_start_t, y_end_t, scale_inflate, z_bottom, z_top_scale, mat, cap_ends=True):
        bm = bmesh.new()
        rings = 14
        sides = 16
        ring_verts = []
        for k in range(rings + 1):
            u = k / rings
            t = y_start_t + u * (y_end_t - y_start_t)  # 0 = heel, 1 = sharp toe tip
            y = heel_back - t * length

            # Width profile: full around ball of foot (t ~ 0.32), tapers crisply to pointed toe
            if t < 0.24:
                w_fac = 0.74 + 0.26 * math.sin((t / 0.24) * math.pi * 0.5)
            else:
                v = (t - 0.24) / 0.76
                w_fac = max(0.0, 1.0 - v) ** 0.74
            half_w = max(0.016, (width * 0.5) * w_fac) * scale_inflate

            # Height profile: bold classic Sonic sneaker dome sloping smoothly down to sharp pointed toe
            if t < 0.22:
                h_fac = 0.78 + 0.22 * math.sin((t / 0.22) * math.pi * 0.5)
            else:
                v = (t - 0.22) / 0.78
                h_fac = max(0.0, 1.0 - v) ** 0.76
            cur_h = max(0.020, (height - z_bottom) * h_fac * z_top_scale) * scale_inflate

            # Slight classic upward toe curl right at tip
            toe_lift = 0.036 * max(0.0, (t - 0.70) / 0.30) ** 2

            verts = []
            for s in range(sides):
                ang = 2.0 * math.pi * s / sides
                ca, sa = math.cos(ang), math.sin(ang)
                if sa >= 0:
                    lx = ca * half_w * (1.0 - 0.10 * (sa ** 2))
                    lz = z_bottom + toe_lift + (sa ** 0.82) * cur_h
                else:
                    lx = ca * half_w * (0.94 + 0.06 * (1.0 + sa))
                    lz = z_bottom + toe_lift + sa * 0.014
                verts.append(bm.verts.new(to_world(Vector((lx, y, lz)))))
            ring_verts.append(verts)

        for k in range(rings):
            r0, r1 = ring_verts[k], ring_verts[k + 1]
            for s in range(sides):
                s2 = (s + 1) % sides
                bm.faces.new((r0[s], r0[s2], r1[s2], r1[s]))

        if cap_ends:
            # Heel cap
            y0 = heel_back - y_start_t * length
            c0 = bm.verts.new(to_world(Vector((0.0, y0 + 0.03, z_bottom + (height - z_bottom) * 0.36))))
            for s in range(sides):
                s2 = (s + 1) % sides
                bm.faces.new((ring_verts[0][s2], ring_verts[0][s], c0))
            # Toe cap
            y1 = heel_back - y_end_t * length
            c1 = bm.verts.new(to_world(Vector((0.0, y1 - 0.025, z_bottom + 0.035))))
            for s in range(sides):
                s2 = (s + 1) % sides
                bm.faces.new((ring_verts[-1][s], ring_verts[-1][s2], c1))

        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        mesh = bpy.data.meshes.new(shell_name)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(shell_name, mesh)
        link_obj(obj)
        set_smooth(obj)
        if mat:
            assign_material(obj, mat)
        return obj

    parts = []
    # Main upper shoe
    parts.append(build_shell(f"{name}_Upper", 0.0, 1.0, 1.0, sole_thick * 0.85, 1.0, mat_shoe, cap_ends=True))

    # Flat sculpted rubber sole right on Z = 0
    bm_sole = bmesh.new()
    rings_s = 16
    sides_s = 20
    # Build sole as extruded footprint
    top_loop, bot_loop = [], []
    # Trace outline clockwise in XY
    outline_pts = []
    for k in range(rings_s + 1):
        t = k / rings_s
        y = heel_back - t * length
        if t < 0.25:
            w_fac = 0.72 + 0.28 * math.sin((t / 0.25) * math.pi * 0.5)
        else:
            v = (t - 0.25) / 0.75
            w_fac = max(0.0, 1.0 - v) ** 0.72
        hw = max(0.022, (width * 0.51) * w_fac)
        outline_pts.append((hw, y, t))
    # Right side back-to-front then left side front-to-back
    perim = []
    for hw, y, t in outline_pts:
        perim.append((hw, y, t))
    for hw, y, t in reversed(outline_pts[1:-1]):
        perim.append((-hw, y, t))

    for px, py, t in perim:
        lift = 0.028 * max(0.0, (t - 0.72) / 0.28) ** 2
        bot_loop.append(bm_sole.verts.new(to_world(Vector((px * 0.96, py, lift)))))
        top_loop.append(bm_sole.verts.new(to_world(Vector((px * 1.02, py, sole_thick + lift)))))

    np_len = len(perim)
    for i in range(np_len):
        j = (i + 1) % np_len
        bm_sole.faces.new((bot_loop[i], bot_loop[j], top_loop[j], top_loop[i]))
    bm_sole.faces.new(list(reversed(bot_loop)))
    bm_sole.faces.new(top_loop)
    bmesh.ops.recalc_face_normals(bm_sole, faces=bm_sole.faces)
    mesh_sole = bpy.data.meshes.new(f"{name}_Sole")
    bm_sole.to_mesh(mesh_sole)
    bm_sole.free()
    obj_sole = bpy.data.objects.new(f"{name}_Sole", mesh_sole)
    link_obj(obj_sole)
    set_smooth(obj_sole)
    if mat_sole:
        assign_material(obj_sole, mat_sole)
    parts.append(obj_sole)

    # Crisp midfoot white strap band (bold classic Sonic width!)
    if mat_strap is not None:
        parts.append(build_shell(f"{name}_Strap", 0.30, 0.59, 1.038, sole_thick * 0.90, 1.03, mat_strap, cap_ends=False))

    # 3D Gold rectangular buckle on outer side
    if has_buckle and mat_buckle is not None:
        bm_b = bmesh.new()
        bmesh.ops.create_cube(bm_b, size=1.0)
        bmesh.ops.bevel(bm_b, geom=list(bm_b.edges), offset=0.14, segments=2, affect='EDGES')
        bx = side_sign * (width * 0.44)
        by = heel_back - 0.46 * length
        bz = sole_thick + height * 0.30
        m_scale = Matrix.Diagonal((0.065, 0.17, 0.14, 1.0))
        m_rot = Euler((0.0, math.radians(-14 * side_sign), math.radians(-10 * side_sign)), 'XYZ').to_matrix().to_4x4()
        m_loc = Matrix.Translation(Vector((bx, by, bz)))
        bmesh.ops.transform(bm_b, matrix=Matrix.Translation(base_origin) @ rot_m @ m_loc @ m_rot @ m_scale, verts=bm_b.verts)
        bmesh.ops.recalc_face_normals(bm_b, faces=bm_b.faces)
        mesh_b = bpy.data.meshes.new(f"{name}_Buckle")
        bm_b.to_mesh(mesh_b)
        bm_b.free()
        obj_b = bpy.data.objects.new(f"{name}_Buckle", mesh_b)
        link_obj(obj_b)
        set_smooth(obj_b)
        assign_material(obj_b, mat_buckle)
        parts.append(obj_b)

    # Chunky puffy ankle sock cuff
    if mat_cuff is not None:
        cuff_center = to_world(Vector((0.0, heel_back * 0.34, height * 0.96)))
        parts.append(make_cuff(
            f"{name}_SockCuff",
            center=cuff_center,
            axis_dir=(0, 0, 1),
            radius=width * 0.44,
            height=0.33,
            bulge=0.06,
            double_ring=True,
            mat=mat_cuff,
        ))

    return parts


def make_hand_glove(
    name: str,
    wrist_pos,
    arm_dir,
    side_sign: float,
    hand_scale: float = 1.0,
    creepy_claws: bool = False,
    mat_glove=None,
    mat_cuff=None,
):
    """
    Expressive 5-finger Sonic cartoon glove (or long splayed creepy 2011X claw glove).
    side_sign: +1 for Left (+X), -1 for Right (-X).
    arm_dir: unit direction from elbow -> wrist (pointing generally downward & slightly out).
    """
    wp = Vector(wrist_pos)
    d_down = Vector(arm_dir).normalized()
    # Palm faces inward (toward body -side_sign*X) and slightly forward (-Y)
    inward = Vector((-side_sign, -0.35, 0.0)).normalized()
    # Forward-edge (thumb side) points toward -Y
    fwd = d_down.cross(inward).normalized()
    if fwd.y > 0:
        fwd = -fwd
    inward = fwd.cross(d_down).normalized()
    if inward.x * (-side_sign) < 0:
        inward = -inward

    def local_to_world(p_in, p_fwd, p_dn) -> Vector:
        return wp + inward * p_in + fwd * p_fwd + d_down * p_dn

    parts = []
    # 1. Chunky puffy glove cuff at wrist
    cuff_h = 0.24 * hand_scale
    cuff_r = 0.21 * hand_scale
    parts.append(make_cuff(
        f"{name}_Cuff",
        center=local_to_world(0.0, 0.0, -0.04 * hand_scale),
        axis_dir=d_down,
        radius=cuff_r,
        height=cuff_h,
        bulge=0.045 * hand_scale,
        double_ring=True,
        mat=mat_cuff or mat_glove,
    ))

    # 2. Sculpted plump palm
    palm_len = (0.34 if not creepy_claws else 0.40) * hand_scale
    palm_w = (0.28 if not creepy_claws else 0.32) * hand_scale
    palm_thick = (0.14 if not creepy_claws else 0.13) * hand_scale
    palm_center = local_to_world(0.0, 0.0, 0.22 * hand_scale)
    # Build oriented palm ellipsoid using basis matrix
    bm_p = bmesh.new()
    bmesh.ops.create_uvsphere(bm_p, u_segments=14, v_segments=10, radius=1.0)
    for v in bm_p.verts:
        x, y, z = v.co.x, v.co.y, v.co.z
        # Widen slightly toward knuckles (z > 0)
        knuckle_flare = 1.0 + 0.18 * max(0.0, z)
        v.co = local_to_world(
            x * palm_thick,
            y * palm_w * knuckle_flare,
            0.22 * hand_scale + z * palm_len * 0.56,
        )
    bmesh.ops.recalc_face_normals(bm_p, faces=bm_p.faces)
    mesh_p = bpy.data.meshes.new(f"{name}_Palm")
    bm_p.to_mesh(mesh_p)
    bm_p.free()
    obj_p = bpy.data.objects.new(f"{name}_Palm", mesh_p)
    link_obj(obj_p)
    set_smooth(obj_p)
    if mat_glove:
        assign_material(obj_p, mat_glove)
    parts.append(obj_p)

    # 3. Five individually sculpted fingers
    if not creepy_claws:
        # Expressive plump Classic Sonic fingers (gently curled relaxed heroic curve)
        finger_specs = [
            # (tag, fwd_off, length, rad, curl_in, splay_fwd)
            ("Index",  0.145, 0.27, 0.062, 0.13,  0.04),
            ("Middle", 0.048, 0.30, 0.064, 0.15,  0.01),
            ("Ring",  -0.052, 0.28, 0.060, 0.16, -0.02),
            ("Pinky", -0.140, 0.23, 0.054, 0.16, -0.05),
        ]
        for tag, f_off, f_len, f_rad, curl, splay in finger_specs:
            p0 = local_to_world(-0.01 * hand_scale, f_off * hand_scale, 0.35 * hand_scale)
            p1 = local_to_world(curl * 0.25 * hand_scale, (f_off + splay * 0.4) * hand_scale, (0.35 + f_len * 0.48) * hand_scale)
            p2 = local_to_world(curl * 0.78 * hand_scale, (f_off + splay * 0.8) * hand_scale, (0.35 + f_len * 0.84) * hand_scale)
            p3 = local_to_world(curl * 1.15 * hand_scale, (f_off + splay) * hand_scale, (0.35 + f_len * 0.96) * hand_scale)
            parts.append(make_lofted_tube(
                f"{name}_{tag}",
                [p0, p1, p2, p3],
                radii_func=lambda t, r=f_rad * hand_scale: r * (1.0 - 0.16 * t) * (1.0 if t < 0.86 else max(0.35, 1.0 - (t - 0.86) * 3.8)),
                rings=7,
                sides=8,
                mat=mat_glove,
            ))
        # Plump thumb angled forward-inward
        t0 = local_to_world(0.04 * hand_scale, 0.18 * hand_scale, 0.19 * hand_scale)
        t1 = local_to_world(0.11 * hand_scale, 0.29 * hand_scale, 0.28 * hand_scale)
        t2 = local_to_world(0.17 * hand_scale, 0.33 * hand_scale, 0.39 * hand_scale)
        parts.append(make_lofted_tube(
            f"{name}_Thumb",
            [t0, t1, t2],
            radii_func=lambda t, r=0.068 * hand_scale: r * (1.0 - 0.14 * t) * (1.0 if t < 0.85 else max(0.38, 1.0 - (t - 0.85) * 3.6)),
            rings=6,
            sides=8,
            mat=mat_glove,
        ))
    else:
        # 2011X / OriginalX: HUGE elongated creepy splayed gloved claw-fingers (matching Ref 2.2!)
        finger_specs = [
            ("Index",  0.17, 0.56, 0.056, 0.14,  0.14),
            ("Middle", 0.05, 0.62, 0.058, 0.16,  0.03),
            ("Ring",  -0.07, 0.58, 0.054, 0.16, -0.07),
            ("Pinky", -0.17, 0.48, 0.048, 0.14, -0.17),
        ]
        for tag, f_off, f_len, f_rad, curl, splay in finger_specs:
            p0 = local_to_world(0.0, f_off * hand_scale, 0.36 * hand_scale)
            p1 = local_to_world(-0.04 * hand_scale, (f_off + splay * 0.5) * hand_scale, (0.36 + f_len * 0.40) * hand_scale)
            p2 = local_to_world(curl * 0.55 * hand_scale, (f_off + splay * 0.9) * hand_scale, (0.36 + f_len * 0.78) * hand_scale)
            p3 = local_to_world(curl * 1.15 * hand_scale, (f_off + splay * 1.05) * hand_scale, (0.36 + f_len * 1.02) * hand_scale)
            parts.append(make_lofted_tube(
                f"{name}_{tag}",
                [p0, p1, p2, p3],
                radii_func=lambda t, r=f_rad * hand_scale: r * (1.05 - 0.55 * (t ** 1.15)) * (1.0 + 0.12 * math.sin(t * math.pi * 2.0) ** 2),
                rings=8,
                sides=8,
                mat=mat_glove,
            ))
        # Long creepy splayed thumb reaching inward-forward
        t0 = local_to_world(0.05 * hand_scale, 0.21 * hand_scale, 0.18 * hand_scale)
        t1 = local_to_world(0.16 * hand_scale, 0.35 * hand_scale, 0.33 * hand_scale)
        t2 = local_to_world(0.24 * hand_scale, 0.39 * hand_scale, 0.52 * hand_scale)
        parts.append(make_lofted_tube(
            f"{name}_Thumb",
            [t0, t1, t2],
            radii_func=lambda t, r=0.060 * hand_scale: r * (1.0 - 0.52 * (t ** 1.15)),
            rings=7,
            sides=8,
            mat=mat_glove,
        ))

    return parts


def voxel_remesh_and_smooth(obj, voxel_size: float = 0.024, smooth_iters: int = 8, smooth_factor: float = 0.45, target_ratio: float = 0.22, target_tris: int = 0):
    """
    Fuse overlapping sculpted organic shapes (skull + quills + ears + brow) into ONE
    seamless clay-like mesh, smooth the transition fillets, and decimate cleanly for Roblox.
    If target_tris > 0, automatically computes the exact decimate ratio to hit target_tris!
    """
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj

    rem = obj.modifiers.new("VoxelRemesh", 'REMESH')
    rem.mode = 'VOXEL'
    rem.voxel_size = voxel_size
    rem.use_smooth_shade = True

    if smooth_iters > 0:
        sm = obj.modifiers.new("ClaySmooth", 'SMOOTH')
        sm.factor = smooth_factor
        sm.iterations = smooth_iters

    apply_all_modifiers(obj)

    cur_tris = sum(max(1, len(p.vertices) - 2) for p in obj.data.polygons)
    if target_tris > 0 and cur_tris > target_tris:
        ratio = max(0.015, min(0.99, target_tris / float(cur_tris)))
    else:
        ratio = target_ratio

    if ratio < 0.99:
        dec = obj.modifiers.new("CleanDecimate", 'DECIMATE')
        dec.ratio = ratio
        dec.use_collapse_triangulate = False
        apply_all_modifiers(obj)

    set_smooth(obj)
    return obj


def boolean_carve(target_obj, cutter_obj, keep_cutter: bool = False):
    bpy.ops.object.select_all(action='DESELECT')
    target_obj.select_set(True)
    bpy.context.view_layer.objects.active = target_obj
    mod = target_obj.modifiers.new("Carve", 'BOOLEAN')
    mod.operation = 'DIFFERENCE'
    mod.solver = 'EXACT' if hasattr(mod, 'solver') else 'FLOAT'
    try:
        mod.solver = 'MANIFOLD'
    except Exception:
        try:
            mod.solver = 'FAST'
        except Exception:
            pass
    mod.object = cutter_obj
    apply_all_modifiers(target_obj)
    if not keep_cutter:
        bpy.data.objects.remove(cutter_obj, do_unlink=True)
    return target_obj


# ---------------------------------------------------------------------------
# Roblox R15 Skinned Armature & Clean Anatomical Weights
# ---------------------------------------------------------------------------

def build_r15_armature(name: str, j: dict):
    """
    Create a clean Roblox R15 Skinned Armature matching standard R15 Bone names.
    j is a dict of joint world positions (Vector or 3-tuple):
      root, pelvis, waist, chest, neck, head_top,
      l_shoulder, l_elbow, l_wrist, l_hand_end,
      r_shoulder, r_elbow, r_wrist, r_hand_end,
      l_hip, l_knee, l_ankle, l_toe,
      r_hip, r_knee, r_ankle, r_toe,
      optional: jaw_base, jaw_tip, tail_base, tail_tip
    """
    arm_data = bpy.data.armatures.new(f"{name}_Armature")
    arm_obj = bpy.data.objects.new(name, arm_data)
    link_obj(arm_obj)
    arm_obj.show_in_front = True

    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm_data.edit_bones

    def add_bone(bname, head, tail, parent_name=None, connect=False):
        b = eb.new(bname)
        b.head = Vector(head)
        t = Vector(tail)
        if (t - b.head).length < 0.02:
            t = b.head + Vector((0, 0, 0.1))
        b.tail = t
        b.roll = 0.0
        b.use_deform = (bname != "HumanoidRootPart")
        if parent_name:
            b.parent = eb[parent_name]
            b.use_connect = connect
        return b

    # Root at character center/pelvis (matches Roblox HumanoidRootPart!)
    add_bone("HumanoidRootPart", j["root"], Vector(j["root"]) + Vector((0, 0, 0.35)))
    add_bone("LowerTorso", j["pelvis"], j["waist"], "HumanoidRootPart", False)
    add_bone("UpperTorso", j["waist"], j["neck"], "LowerTorso", True)
    add_bone("Head", j["neck"], j["head_top"], "UpperTorso", True)

    if "jaw_base" in j and "jaw_tip" in j:
        add_bone("Jaw", j["jaw_base"], j["jaw_tip"], "Head", False)

    if "tail_base" in j and "tail_tip" in j:
        add_bone("Tail", j["tail_base"], j["tail_tip"], "LowerTorso", False)

    if "tail_l_base" in j and "tail_l_tip" in j:
        add_bone("TailL", j["tail_l_base"], j["tail_l_tip"], "LowerTorso", False)
    if "tail_r_base" in j and "tail_r_tip" in j:
        add_bone("TailR", j["tail_r_base"], j["tail_r_tip"], "LowerTorso", False)
    if "antenna_base" in j and "antenna_tip" in j:
        add_bone("Antenna", j["antenna_base"], j["antenna_tip"], "Head", False)
    if "ear_l_base" in j and "ear_l_tip" in j:
        add_bone("EarL", j["ear_l_base"], j["ear_l_tip"], "Head", False)
    if "ear_r_base" in j and "ear_r_tip" in j:
        add_bone("EarR", j["ear_r_base"], j["ear_r_tip"], "Head", False)

    # Arms
    add_bone("LeftUpperArm",  j["l_shoulder"], j["l_elbow"], "UpperTorso", False)
    add_bone("LeftLowerArm",  j["l_elbow"],    j["l_wrist"], "LeftUpperArm", True)
    add_bone("LeftHand",      j["l_wrist"],    j["l_hand_end"], "LeftLowerArm", True)

    add_bone("RightUpperArm", j["r_shoulder"], j["r_elbow"], "UpperTorso", False)
    add_bone("RightLowerArm", j["r_elbow"],    j["r_wrist"], "RightUpperArm", True)
    add_bone("RightHand",     j["r_wrist"],    j["r_hand_end"], "RightLowerArm", True)

    # Legs
    add_bone("LeftUpperLeg",  j["l_hip"],   j["l_knee"],  "LowerTorso", False)
    add_bone("LeftLowerLeg",  j["l_knee"],  j["l_ankle"], "LeftUpperLeg", True)
    add_bone("LeftFoot",      j["l_ankle"], j["l_toe"],   "LeftLowerLeg", True)

    add_bone("RightUpperLeg", j["r_hip"],   j["r_knee"],  "LowerTorso", False)
    add_bone("RightLowerLeg", j["r_knee"],  j["r_ankle"], "RightUpperLeg", True)
    add_bone("RightFoot",     j["r_ankle"], j["r_toe"],   "RightLowerLeg", True)

    bpy.ops.object.mode_set(mode='OBJECT')
    return arm_obj


def assign_anatomical_weights(mesh_obj, arm_obj, part_tags: dict, joints: dict):
    """
    Assign razor-clean, artifact-free R15 skinning weights using per-part anatomical rules:
      - Head meshes -> 100% Head (never stretched by shoulders!)
      - Jaw meshes  -> 100% Jaw (if present, else Head)
      - Hand meshes -> 100% LeftHand / RightHand (fingers stay crisp & solid!)
      - Shoe meshes -> 100% LeftFoot / RightFoot (shoes never mush!)
      - Arm tubes   -> smooth blend across UpperTorso -> UpperArm -> LowerArm -> Hand!
      - Leg tubes   -> smooth blend across LowerTorso -> UpperLeg -> LowerLeg -> Foot!
      - Torso       -> smooth vertical blend LowerTorso <-> UpperTorso (+ gentle Tail)!
    part_tags maps vertex index -> region tag string.
    """
    mesh_obj.vertex_groups.clear()
    vgroups = {}
    for b in arm_obj.data.bones:
        if b.use_deform:
            vgroups[b.name] = mesh_obj.vertex_groups.new(name=b.name)

    def add_w(vidx, weights_dict):
        total = sum(v for v in weights_dict.values() if v > 1e-5)
        if total <= 1e-5:
            vgroups["UpperTorso"].add([vidx], 1.0, 'REPLACE')
            return
        for bname, w in weights_dict.items():
            if w > 1e-5 and bname in vgroups:
                vgroups[bname].add([vidx], w / total, 'REPLACE')

    def smoothstep(a, b, x):
        if abs(b - a) < 1e-6:
            return 1.0 if x >= b else 0.0
        t = max(0.0, min(1.0, (x - a) / (b - a)))
        return t * t * (3.0 - 2.0 * t)

    def proj_t(p: Vector, a: Vector, b: Vector) -> float:
        ab = b - a
        l2 = ab.length_squared
        if l2 < 1e-8:
            return 0.0
        return (p - a).dot(ab) / l2

    j = {k: Vector(v) for k, v in joints.items()}
    has_jaw = "Jaw" in vgroups
    has_tail = "Tail" in vgroups

    for v in mesh_obj.data.vertices:
        idx = v.index
        co = v.co
        tag = part_tags.get(idx, "torso")

        if tag == "head":
            add_w(idx, {"Head": 1.0})
        elif tag == "jaw":
            add_w(idx, {"Jaw": 1.0} if has_jaw else {"Head": 1.0})
        elif tag == "tail":
            if has_tail:
                t = proj_t(co, j["tail_base"], j["tail_tip"])
                w_tail = smoothstep(0.0, 0.35, t)
                add_w(idx, {"Tail": w_tail, "LowerTorso": 1.0 - w_tail})
            else:
                add_w(idx, {"LowerTorso": 1.0})
        elif tag == "l_hand":
            add_w(idx, {"LeftHand": 1.0})
        elif tag == "r_hand":
            add_w(idx, {"RightHand": 1.0})
        elif tag == "l_foot":
            add_w(idx, {"LeftFoot": 1.0})
        elif tag == "r_foot":
            add_w(idx, {"RightFoot": 1.0})
        elif tag in ("l_arm", "r_arm"):
            prefix = "Left" if tag == "l_arm" else "Right"
            sh = j["l_shoulder" if tag == "l_arm" else "r_shoulder"]
            el = j["l_elbow" if tag == "l_arm" else "r_elbow"]
            wr = j["l_wrist" if tag == "l_arm" else "r_wrist"]
            # Parameter along full arm sh -> el (0..1) and el -> wr (1..2)
            t_up = proj_t(co, sh, el)
            t_lo = proj_t(co, el, wr)
            if t_up < 0.85:
                # Shoulder blend into UpperTorso near root
                w_torso = 1.0 - smoothstep(-0.08, 0.24, t_up)
                w_elbow = smoothstep(0.72, 1.0, t_up) * 0.5
                w_upper = max(0.0, 1.0 - w_torso - w_elbow)
                add_w(idx, {"UpperTorso": w_torso, f"{prefix}UpperArm": w_upper, f"{prefix}LowerArm": w_elbow})
            else:
                # Elbow to wrist smooth blend
                w_upper = 1.0 - smoothstep(-0.18, 0.22, t_lo)
                w_hand = smoothstep(0.84, 1.05, t_lo)
                w_lower = max(0.0, 1.0 - w_upper - w_hand)
                add_w(idx, {f"{prefix}UpperArm": w_upper, f"{prefix}LowerArm": w_lower, f"{prefix}Hand": w_hand})
        elif tag in ("l_leg", "r_leg"):
            prefix = "Left" if tag == "l_leg" else "Right"
            hp = j["l_hip" if tag == "l_leg" else "r_hip"]
            kn = j["l_knee" if tag == "l_leg" else "r_knee"]
            ak = j["l_ankle" if tag == "l_leg" else "r_ankle"]
            t_up = proj_t(co, hp, kn)
            t_lo = proj_t(co, kn, ak)
            if t_up < 0.85:
                w_pelvis = 1.0 - smoothstep(-0.05, 0.22, t_up)
                w_knee = smoothstep(0.72, 1.0, t_up) * 0.5
                w_upper = max(0.0, 1.0 - w_pelvis - w_knee)
                add_w(idx, {"LowerTorso": w_pelvis, f"{prefix}UpperLeg": w_upper, f"{prefix}LowerLeg": w_knee})
            else:
                w_upper = 1.0 - smoothstep(-0.18, 0.22, t_lo)
                w_foot = smoothstep(0.82, 1.04, t_lo)
                w_lower = max(0.0, 1.0 - w_upper - w_foot)
                add_w(idx, {f"{prefix}UpperLeg": w_upper, f"{prefix}LowerLeg": w_lower, f"{prefix}Foot": w_foot})
        else:
            # Torso: smooth vertical gradient LowerTorso -> UpperTorso (+ slight neck blend at top)
            z_pelvis = j["pelvis"].z
            z_waist = j["waist"].z
            z_neck = j["neck"].z
            w_up = smoothstep(z_pelvis + (z_waist - z_pelvis) * 0.35, z_waist + (z_neck - z_waist) * 0.35, co.z)
            add_w(idx, {"LowerTorso": 1.0 - w_up, "UpperTorso": w_up})

    # Bind armature modifier
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True


def join_tagged_parts(tagged_objs, name: str):
    """
    tagged_objs: list of (obj, tag_string)
    Joins all meshes cleanly into one mesh while preserving exact vertex -> tag mapping!
    """
    valid = [(o, tag) for (o, tag) in tagged_objs if o is not None and o.type == 'MESH']
    # Apply transforms first so vertex coordinates match final joined space
    for o, _ in valid:
        bpy.ops.object.select_all(action='DESELECT')
        o.select_set(True)
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

    # Build vertex tag attribute directly on each mesh so Blender preserves it across join()!
    tag_list = sorted(set(tag for _, tag in valid))
    tag_to_id = {t: i for i, t in enumerate(tag_list)}
    id_to_tag = {i: t for t, i in tag_to_id.items()}

    for o, tag in valid:
        attr = o.data.attributes.new(name="_part_tag", type='INT', domain='POINT')
        tid = tag_to_id[tag]
        attr.data.foreach_set('value', [tid] * len(o.data.vertices))

    joined = join_objects([o for o, _ in valid], name)

    attr = joined.data.attributes.get("_part_tag")
    vals = [0] * len(joined.data.vertices)
    attr.data.foreach_get('value', vals)
    part_tags = {i: id_to_tag[v] for i, v in enumerate(vals)}
    joined.data.attributes.remove(attr)
    return joined, part_tags


# ---------------------------------------------------------------------------
# Cycles GPU 1024x1024 PBR + AO Baking
# ---------------------------------------------------------------------------

def make_ao_shader_material(
    name: str,
    base_rgb,
    ao_rgb=None,
    roughness: float = 0.55,
    metallic: float = 0.0,
    noise_strength: float = 0.0,
    noise_scale: float = 12.0,
    ao_dist: float = 0.32,
    ao_power: float = 1.4,
    emission_strength: float = 0.0,
):
    """
    Clean node-based material whose Color already blends real Cycles Ambient Occlusion
    and optional subtle painterly noise — ideal for baking cleanly to a 1024x1024 UV atlas!
    """
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    bsdf.inputs['Roughness'].default_value = roughness
    bsdf.inputs['Metallic'].default_value = metallic
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    # Base color (+ optional painterly noise variation)
    if ao_rgb is None:
        ao_rgb = (base_rgb[0] * 0.52, base_rgb[1] * 0.48, base_rgb[2] * 0.55)

    ao = nt.nodes.new('ShaderNodeAmbientOcclusion')
    ao.samples = 32
    ao.inputs['Distance'].default_value = ao_dist

    ramp = nt.nodes.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].position = 0.18
    ramp.color_ramp.elements[0].color = (ao_rgb[0], ao_rgb[1], ao_rgb[2], 1.0)
    ramp.color_ramp.elements[1].position = 0.92
    ramp.color_ramp.elements[1].color = (base_rgb[0], base_rgb[1], base_rgb[2], 1.0)
    nt.links.new(ao.outputs['AO'], ramp.inputs['Fac'])

    color_out = ramp.outputs['Color']

    if noise_strength > 0.001:
        tex_coord = nt.nodes.new('ShaderNodeTexCoord')
        noise = nt.nodes.new('ShaderNodeTexNoise')
        noise.inputs['Scale'].default_value = noise_scale
        noise.inputs['Detail'].default_value = 6.0
        noise.inputs['Roughness'].default_value = 0.65
        nt.links.new(tex_coord.outputs['Object'], noise.inputs['Vector'])

        mix_n = nt.nodes.new('ShaderNodeMix')
        mix_n.data_type = 'RGBA'
        mix_n.blend_type = 'MULTIPLY'
        mix_n.inputs['Factor'].default_value = noise_strength
        nt.links.new(color_out, mix_n.inputs['A'])

        n_ramp = nt.nodes.new('ShaderNodeValToRGB')
        n_ramp.color_ramp.elements[0].position = 0.25
        n_ramp.color_ramp.elements[0].color = (0.62, 0.60, 0.62, 1.0)
        n_ramp.color_ramp.elements[1].position = 0.78
        n_ramp.color_ramp.elements[1].color = (1.08, 1.08, 1.08, 1.0)
        nt.links.new(noise.outputs['Fac'], n_ramp.inputs['Fac'])
        nt.links.new(n_ramp.outputs['Color'], mix_n.inputs['B'])
        color_out = mix_n.outputs['Result']

    nt.links.new(color_out, bsdf.inputs['Base Color'])

    if emission_strength > 0.001:
        bsdf.inputs['Emission Strength'].default_value = emission_strength
        nt.links.new(color_out, bsdf.inputs['Emission Color'])

    return mat


def smart_unwrap_and_bake(mesh_obj, tex_dir: str, prefix: str, tex_size: int = 1024, head_uv_boost: float = 1.6):
    """
    Unwrap the unified character mesh cleanly, bake 1024x1024 Albedo (with AO) & Roughness
    using Cycles GPU, and swap onto ONE unified PBR material (perfect for Roblox Import 3D!).
    """
    os.makedirs(tex_dir, exist_ok=True)
    bpy.ops.object.select_all(action='DESELECT')
    mesh_obj.select_set(True)
    bpy.context.view_layer.objects.active = mesh_obj

    # Clean Smart UV Project
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(58.0), island_margin=0.008, area_weight=0.25)
    bpy.ops.object.mode_set(mode='OBJECT')

    setup_cycles_gpu(samples=48, denoise=True)
    scene = bpy.context.scene
    scene.render.bake.margin = 10
    scene.render.bake.use_clear = True

    albedo_path = os.path.join(tex_dir, f"{prefix}_albedo.png")
    rough_path = os.path.join(tex_dir, f"{prefix}_roughness.png")

    img_albedo = bpy.data.images.new(f"{prefix}_albedo", width=tex_size, height=tex_size, alpha=False)
    img_albedo.colorspace_settings.name = 'sRGB'
    img_rough = bpy.data.images.new(f"{prefix}_roughness", width=tex_size, height=tex_size, alpha=False)
    img_rough.colorspace_settings.name = 'Non-Color'

    # Prepare each material for clean EMIT-based Albedo bake (captures AO + BaseColor + Emissive cleanly!)
    saved_links = []
    temp_img_nodes = []

    for mat in mesh_obj.data.materials:
        if mat is None or not mat.use_nodes:
            continue
        nt = mat.node_tree
        img_node = nt.nodes.new('ShaderNodeTexImage')
        img_node.image = img_albedo
        nt.nodes.active = img_node
        temp_img_nodes.append((nt, img_node))

        # Find BSDF and Output
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        out = next((n for n in nt.nodes if n.type == 'OUTPUT_MATERIAL'), None)
        if bsdf and out:
            old_surf = list(out.inputs['Surface'].links)
            saved_links.append((nt, out, bsdf, [l.from_socket for l in old_surf]))
            # Pipe Base Color directly through an Emission node for exact unlit Albedo+AO bake!
            em = nt.nodes.new('ShaderNodeEmission')
            bc_in = bsdf.inputs['Base Color']
            if bc_in.is_linked:
                nt.links.new(bc_in.links[0].from_socket, em.inputs['Color'])
            else:
                em.inputs['Color'].default_value = bc_in.default_value
            nt.links.new(em.outputs['Emission'], out.inputs['Surface'])

    # Bake Albedo+AO
    bpy.ops.object.bake(type='EMIT')
    img_albedo.filepath_raw = albedo_path
    img_albedo.file_format = 'PNG'
    img_albedo.save()

    # Restore Principled BSDF for Roughness bake
    for nt, out, bsdf, old_sockets in saved_links:
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])
    for nt, img_node in temp_img_nodes:
        img_node.image = img_rough
        nt.nodes.active = img_node

    bpy.ops.object.bake(type='ROUGHNESS')
    img_rough.filepath_raw = rough_path
    img_rough.file_format = 'PNG'
    img_rough.save()

    # Build ONE clean final unified PBR material for Roblox & studio render
    final_mat = bpy.data.materials.new(f"{prefix}_Mat")
    final_mat.use_nodes = True
    nt = final_mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    t_alb = nt.nodes.new('ShaderNodeTexImage')
    t_alb.image = img_albedo
    t_alb.image.pack()
    nt.links.new(t_alb.outputs['Color'], bsdf.inputs['Base Color'])

    t_rgh = nt.nodes.new('ShaderNodeTexImage')
    t_rgh.image = img_rough
    t_rgh.image.pack()
    nt.links.new(t_rgh.outputs['Color'], bsdf.inputs['Roughness'])

    mesh_obj.data.materials.clear()
    mesh_obj.data.materials.append(final_mat)
    return final_mat, albedo_path, rough_path


# ---------------------------------------------------------------------------
# Export (GLB + FBX aligned for Roblox Studio)
# ---------------------------------------------------------------------------

def export_roblox_rig(arm_obj, mesh_obj, out_dir: str, basename: str):
    """
    Export Skinned R15 rig to both .glb and .fbx facing Roblox -Z forward (+Y up).
    Because our Blender modeling space faces -Y (+Z up), rotating the root armature
    180 deg around Z makes it face +Y in Blender -> -Z forward in glTF/Roblox!
    We restore the armature rotation right after exporting so viewport/renders stay at -Y.
    """
    os.makedirs(out_dir, exist_ok=True)
    glb_path = os.path.join(out_dir, f"{basename}.glb")
    fbx_path = os.path.join(out_dir, f"{basename}.fbx")
    blend_path = os.path.join(out_dir, f"{basename}.blend")

    # Reset pose before export
    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode='POSE')
    for pb in arm_obj.pose.bones:
        pb.location = (0, 0, 0)
        pb.rotation_euler = (0, 0, 0)
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.scale = (1, 1, 1)
    bpy.ops.object.mode_set(mode='OBJECT')

    # Save clean .blend source (facing -Y native Blender)
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)

    # Select armature + mesh only
    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True)
    mesh_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj

    # Rotate 180 deg around Z for glTF so Blender +Y -> glTF/Roblox -Z forward!
    saved_rot = arm_obj.rotation_euler.copy()
    arm_obj.rotation_euler = Euler((0.0, 0.0, math.pi), 'XYZ')
    bpy.context.view_layer.update()

    bpy.ops.export_scene.gltf(
        filepath=glb_path,
        export_format='GLB',
        use_selection=True,
        export_yup=True,
        export_skins=True,
        export_materials='EXPORT',
        export_texcoords=True,
        export_animations=False,
    )

    # Restore -Y forward for FBX (FBX axis_forward='-Z', axis_up='Y' maps Blender -Y -> -Z!)
    arm_obj.rotation_euler = saved_rot
    bpy.context.view_layer.update()

    bpy.ops.export_scene.fbx(
        filepath=fbx_path,
        use_selection=True,
        object_types={'ARMATURE', 'MESH'},
        axis_forward='-Z',
        axis_up='Y',
        apply_scale_options='FBX_SCALE_ALL',
        add_leaf_bones=False,
        bake_anim=False,
        path_mode='COPY',
        embed_textures=True,
    )

    tris = sum(max(1, len(p.vertices) - 2) for p in mesh_obj.data.polygons)
    bones = len(arm_obj.data.bones)
    print(f"[EXPORT] {basename}: tris={tris}, bones={bones} -> {glb_path}, {fbx_path}")
    return {"glb": glb_path, "fbx": fbx_path, "blend": blend_path, "tris": tris, "bones": bones}


# ---------------------------------------------------------------------------
# 5-Panel Studio Check Sheet Renderer (Front, 3/4, Side, Back, Action Pose)
# ---------------------------------------------------------------------------

def render_check_sheet(arm_obj, mesh_obj, out_png: str, pose_fn=None, height_center: float = 2.4, cam_dist: float = 7.4, ortho_scale: float = 20.8):
    """
    Renders a crisp 5-panel studio turntable + posed check sheet using Cycles GPU:
    [ Front | 3/4 Front | Side | Back | Action Pose ]
    """
    scene = bpy.context.scene
    setup_cycles_gpu(samples=40, denoise=True)
    scene.render.resolution_x = 1920
    scene.render.resolution_y = 520
    scene.render.film_transparent = False
    scene.view_settings.view_transform = 'Standard'

    # Clean neutral dark-gray studio background (matches user references!)
    world = bpy.data.worlds.new("StudioWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.14, 0.15, 0.17, 1.0)
        bg.inputs[1].default_value = 0.65

    # Studio 3-point lighting
    def add_light(lname, ltype, loc, rot, energy, size=4.0, color=(1, 1, 1)):
        ld = bpy.data.lights.new(lname, type=ltype)
        ld.energy = energy
        ld.color = color
        if ltype == 'AREA':
            ld.size = size
        lo = bpy.data.objects.new(lname, ld)
        lo.location = loc
        lo.rotation_euler = rot
        link_obj(lo)
        return lo

    lights = [
        add_light("Key",  'AREA', (4.5, -9.0, 7.5), (math.radians(58), 0, math.radians(24)), 950, size=7.0, color=(1.0, 0.98, 0.95)),
        add_light("Fill", 'AREA', (-7.5, -7.5, 4.5), (math.radians(70), 0, math.radians(-42)), 420, size=9.0, color=(0.88, 0.93, 1.0)),
        add_light("Rim",  'AREA', (0.0, 8.5, 6.5), (math.radians(-62), 0, 0), 620, size=10.0, color=(0.95, 0.97, 1.0)),
    ]

    # Duplicate character 4 times side-by-side for 5 panels in ONE crisp fast render!
    spacing = 3.9 * (ortho_scale / 20.8)
    angles = [0.0, math.radians(-35.0), math.radians(-90.0), math.radians(180.0), math.radians(-26.0)]
    xs = [(i - 2.0) * spacing for i in range(5)]

    clones = []
    # Panel 0 uses original at xs[0]
    saved_loc = arm_obj.location.copy()
    saved_rot = arm_obj.rotation_euler.copy()
    arm_obj.location = Vector((xs[0], 0.0, 0.0))
    arm_obj.rotation_euler = Euler((0.0, 0.0, angles[0]), 'XYZ')

    for i in range(1, 5):
        arm_c = arm_obj.copy()
        arm_c.data = arm_obj.data.copy()
        mesh_c = mesh_obj.copy()
        mesh_c.data = mesh_obj.data.copy()
        link_obj(arm_c)
        link_obj(mesh_c)
        mesh_c.parent = arm_c
        for m in mesh_c.modifiers:
            if m.type == 'ARMATURE':
                m.object = arm_c
        arm_c.location = Vector((xs[i], 0.0, 0.0))
        arm_c.rotation_euler = Euler((0.0, 0.0, angles[i]), 'XYZ')
        if i == 4 and pose_fn is not None:
            bpy.context.view_layer.update()
            pose_fn(arm_c)
        clones.append((arm_c, mesh_c))

    # Subtle ground shadow catcher plane
    bpy.ops.mesh.primitive_plane_add(size=40.0, location=(0, 0, -0.002))
    ground = bpy.context.active_object
    g_mat = bpy.data.materials.new("StudioFloor")
    g_mat.use_nodes = True
    g_bsdf = g_mat.node_tree.nodes.get("Principled BSDF")
    if g_bsdf:
        g_bsdf.inputs['Base Color'].default_value = (0.16, 0.17, 0.19, 1.0)
        g_bsdf.inputs['Roughness'].default_value = 0.85
    assign_material(ground, g_mat)

    # Orthographic-like telephoto camera so all 5 panels have zero perspective distortion!
    cam_data = bpy.data.cameras.new("CheckCam")
    cam_data.type = 'ORTHO'
    cam_data.ortho_scale = ortho_scale
    cam_obj = bpy.data.objects.new("CheckCam", cam_data)
    link_obj(cam_obj)
    scene.camera = cam_obj
    cam_obj.location = (0.0, -14.0, height_center + 0.35)
    cam_obj.rotation_euler = (math.radians(88.5), 0.0, 0.0)

    scene.render.filepath = out_png
    bpy.ops.render.render(write_still=True)

    # Clean up clones & studio objects
    for arm_c, mesh_c in clones:
        bpy.data.objects.remove(mesh_c, do_unlink=True)
        bpy.data.objects.remove(arm_c, do_unlink=True)
    for l in lights:
        bpy.data.objects.remove(l, do_unlink=True)
    bpy.data.objects.remove(ground, do_unlink=True)
    bpy.data.objects.remove(cam_obj, do_unlink=True)

    arm_obj.location = saved_loc
    arm_obj.rotation_euler = saved_rot
    bpy.context.view_layer.update()
    print(f"[RENDER] Saved check sheet -> {out_png}")
    return out_png
