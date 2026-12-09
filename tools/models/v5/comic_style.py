"""
CHOSEN.EXE — Comic / Manga Stylization & Tall Modern Proportion Engine (Blender 5.3 -> Roblox Skinned R15)
Provides:
  1. apply_modern_hedgehog_proportions(meshes, joints_raw, ...) — Smooth weight-blended tall Modern Sonic
     proportions (~5.15 studs, long slender athletic legs ~48%, slim torso, compact head, ZERO stretched
     boots/cuffs/gloves via character-tuned cuff_t & cuff_z_scale!).
  2. dual_uv_bake_comic_pbr(mesh_obj, tex_dir, model_name, ...) — Cycles GPU bake of Diffuse + high-sample AO +
     smooth Object Normal -> crisp zero-blotch IDW/Anime 2-band directional cel-shading + subtle cool comic
     rim highlight + 45-degree Manga Ben-Day halftone dots along shadow terminator + razor-clean Sobel
     color-boundary & deep-crevice ink pen lines!
  3. add_3d_comic_ink_outline(mesh_obj, ...) — True 3D Inverted-Hull Black Ink Silhouette Shell (welded smooth
     normals, anatomical variable thickness, eyes/glow excluded so expressions stay spotless), 100% rigged to
     the exact same R15 Bones, doubleSided=False for native Roblox Studio rendering + LightPath Camera-Only
     Backfacing shader for exact Cycles renders!
"""

import math
import os
import numpy as np
import bpy
import bmesh
from mathutils import Vector

import core
import om_retarget


def apply_modern_hedgehog_proportions(
    meshes,
    joints_raw: dict,
    leg_stretch: float = 1.62,
    arm_stretch: float = 1.28,
    torso_xy: float = 0.88,
    torso_z: float = 1.22,
    head_scale: float = 0.84,
    leg_cuff_t: float = 0.52,
    leg_cuff_z_scale: float = 0.90,
    arm_cuff_t: float = 0.68,
    arm_cuff_scale: float = 0.90,
    leg_rad: float = 1.12,
    arm_rad: float = 1.06,
    shoe_xy: float = 0.88,
    shoe_len: float = 1.04,
    shoe_z: float = 0.88,
    head_bones=None,
):
    """
    Smooth C0-continuous, weight-blended anatomical re-proportioning matching Modern Sonic 06 / IDW Comic
    proportions (Shadow & Silver references): tall slender athletic legs (~46-48%), slim heroic torso,
    long arms, sleek head, ZERO seam tearing and ZERO stretched cuffs/boots/gloves!
    """
    if head_bones is None:
        head_bones = {
            "Head", "REye", "LEye", "LEar", "REar",
            "TopQuill", "TopQuills", "MiddleQuill", "MiddleQuills",
            "CenterQuill", "BottomQuills",
        }
    larm_bones = {"LArm1", "LArm2", "LArm3", "LArm4", "LArm5"}
    rarm_bones = {"RArm1", "RArm2", "RArm3", "RArm4", "RArm5"}
    lhand_bones = {"LHand", "LM1", "LM2", "LI1", "LI2", "LP1", "LP2", "LR1", "LR2", "LT1", "LT2"}
    rhand_bones = {"RHand", "Gun", "RM1", "RM2", "RI1", "RI2", "RP1", "RP2", "RR1", "RR2", "RT1", "RT2"}
    lleg_bones = {"LLeg1", "LLeg2", "LLeg3", "LLeg4", "LLeg5"}
    rleg_bones = {"RLeg1", "RLeg2", "RLeg3", "RLeg4", "RLeg5"}

    hip_z = (joints_raw["l_hip"].z + joints_raw["r_hip"].z) * 0.5
    neck = joints_raw["neck"].copy()
    l_sh = joints_raw["l_shoulder"].copy()
    r_sh = joints_raw["r_shoulder"].copy()
    l_wr = joints_raw["l_wrist"].copy()
    r_wr = joints_raw["r_wrist"].copy()
    l_hip = joints_raw["l_hip"].copy()
    r_hip = joints_raw["r_hip"].copy()
    l_ank = joints_raw["l_ankle"].copy()
    r_ank = joints_raw["r_ankle"].copy()

    def xform_torso(p: Vector) -> Vector:
        return Vector((p.x * torso_xy, p.y * torso_xy, hip_z + (p.z - hip_z) * torso_z))

    neck_new = xform_torso(neck)
    l_sh_new = xform_torso(l_sh)
    r_sh_new = xform_torso(r_sh)
    l_hip_new = xform_torso(l_hip)
    r_hip_new = xform_torso(r_hip)

    l_arm_vec = l_wr - l_sh
    r_arm_vec = r_wr - r_sh
    l_wr_new = l_sh_new + l_arm_vec * arm_stretch
    r_wr_new = r_sh_new + r_arm_vec * arm_stretch

    l_ank_new = Vector((
        l_hip_new.x + (l_ank.x - l_hip.x) * 0.94,
        l_hip_new.y + (l_ank.y - l_hip.y) * 0.95,
        hip_z + (l_ank.z - hip_z) * leg_stretch,
    ))
    r_ank_new = Vector((
        r_hip_new.x + (r_ank.x - r_hip.x) * 0.94,
        r_hip_new.y + (r_ank.y - r_hip.y) * 0.95,
        hip_z + (r_ank.z - hip_z) * leg_stretch,
    ))

    def smoothstep(a: float, b: float, x: float) -> float:
        u = max(0.0, min(1.0, (x - a) / max(1e-5, b - a)))
        return u * u * (3.0 - 2.0 * u)

    def xform_head(p: Vector) -> Vector:
        return neck_new + (p - neck) * head_scale

    def xform_arm(p: Vector, sh: Vector, sh_n: Vector, arm_v: Vector) -> Vector:
        axis = arm_v.normalized()
        alen = max(1e-4, arm_v.length)
        d = p - sh
        along = d.dot(axis)
        perp = d - axis * along
        t = max(0.0, min(1.0, along / alen))
        # C0-continuous: keep wrist cuff (t > arm_cuff_t) compact at arm_cuff_scale, stretch bare arm cleanly!
        cuff_len_new = (1.0 - arm_cuff_t) * arm_cuff_scale
        bare_len_new = max(0.25, arm_stretch - cuff_len_new)
        if t <= arm_cuff_t:
            new_along = (t / max(1e-4, arm_cuff_t)) * bare_len_new * alen
        else:
            new_along = (bare_len_new + (t - arm_cuff_t) * arm_cuff_scale) * alen
        # Handle vertices slightly past wrist smoothly
        if along > alen:
            new_along += (along - alen) * arm_cuff_scale
        elif along < 0.0:
            new_along += along * torso_xy
        blend = smoothstep(arm_cuff_t - 0.05, arm_cuff_t + 0.05, t)
        rad = arm_rad * (1.0 - blend) + 0.92 * blend
        return sh_n + axis * new_along + perp * rad

    def xform_hand(p: Vector, wr: Vector, wr_n: Vector) -> Vector:
        return wr_n + (p - wr) * 0.92

    def xform_leg(p: Vector, hip: Vector, hip_n: Vector, ank: Vector, ank_n: Vector) -> Vector:
        dz = max(1e-4, hip.z - ank.z)
        t_raw = (hip.z - p.z) / dz
        t = max(0.0, min(1.0, t_raw))
        # C0-continuous: keep boot + ankle cuff (t > leg_cuff_t) compact at leg_cuff_z_scale,
        # stretch bare upper/lower leg cleanly into sleek tall Modern legs!
        cuff_frac = (1.0 - leg_cuff_t) * leg_cuff_z_scale
        bare_frac = max(0.25, leg_stretch - cuff_frac)
        if t <= leg_cuff_t:
            t_out = ((t / max(1e-4, leg_cuff_t)) * bare_frac) / leg_stretch
        else:
            t_out = (bare_frac + (t - leg_cuff_t) * leg_cuff_z_scale) / leg_stretch
        orig_c = hip.lerp(ank, t)
        new_c = hip_n.lerp(ank_n, t_out)
        off = p - orig_c
        blend = smoothstep(leg_cuff_t - 0.05, leg_cuff_t + 0.05, t)
        rad_x = leg_rad * (1.0 - blend) + shoe_xy * blend
        rad_y = leg_rad * (1.0 - blend) + (shoe_xy * 0.5 + shoe_len * 0.5) * blend
        z_extra = off.z * (shoe_z if t_raw > 1.0 else torso_z)
        return new_c + Vector((off.x * rad_x, off.y * rad_y, z_extra))

    def xform_foot(p: Vector, ank: Vector, ank_n: Vector) -> Vector:
        rel = p - ank
        return ank_n + Vector((rel.x * shoe_xy, rel.y * shoe_len, rel.z * shoe_z))

    for m in meshes:
        vg_names = {g.index: g.name for g in m.vertex_groups}
        for v in m.data.vertices:
            p = v.co.copy()
            if not v.groups:
                v.co = xform_torso(p)
                continue
            acc = Vector((0.0, 0.0, 0.0))
            w_tot = 0.0
            for g in v.groups:
                if g.weight <= 1e-5:
                    continue
                bn = vg_names.get(g.group, "")
                w = g.weight
                if bn in head_bones:
                    pt = xform_head(p)
                elif bn in larm_bones:
                    pt = xform_arm(p, l_sh, l_sh_new, l_arm_vec)
                elif bn in rarm_bones:
                    pt = xform_arm(p, r_sh, r_sh_new, r_arm_vec)
                elif bn in lhand_bones:
                    pt = xform_hand(p, l_wr, l_wr_new)
                elif bn in rhand_bones:
                    pt = xform_hand(p, r_wr, r_wr_new)
                elif bn in lleg_bones:
                    pt = xform_leg(p, l_hip, l_hip_new, l_ank, l_ank_new)
                elif bn in rleg_bones:
                    pt = xform_leg(p, r_hip, r_hip_new, r_ank, r_ank_new)
                elif bn == "LFoot":
                    pt = xform_foot(p, l_ank, l_ank_new)
                elif bn == "RFoot":
                    pt = xform_foot(p, r_ank, r_ank_new)
                else:
                    pt = xform_torso(p)
                acc += pt * w
                w_tot += w
            if w_tot > 1e-5:
                v.co = acc / w_tot
        m.data.update()

    # Update every joint coordinate cleanly (put knees anatomically at 48% down the tall leg!)
    joints_raw["pelvis"]     = Vector((0.0, joints_raw["pelvis"].y * torso_xy, hip_z))
    joints_raw["root"]       = Vector((0.0, joints_raw["root"].y * torso_xy, hip_z + 0.03))
    joints_raw["waist"]      = xform_torso(joints_raw["waist"])
    joints_raw["chest"]      = xform_torso(joints_raw["chest"])
    joints_raw["neck"]       = neck_new
    joints_raw["head_top"]   = xform_head(joints_raw["head_top"])
    if "tail_base" in joints_raw:
        joints_raw["tail_base"] = xform_torso(joints_raw["tail_base"])
        joints_raw["tail_tip"]  = xform_torso(joints_raw["tail_tip"])
    joints_raw["l_shoulder"] = l_sh_new
    joints_raw["l_elbow"]    = l_sh_new.lerp(l_wr_new, 0.48)
    joints_raw["l_wrist"]    = l_wr_new
    joints_raw["l_hand_end"] = xform_hand(joints_raw["l_hand_end"], l_wr, l_wr_new)
    joints_raw["r_shoulder"] = r_sh_new
    joints_raw["r_elbow"]    = r_sh_new.lerp(r_wr_new, 0.48)
    joints_raw["r_wrist"]    = r_wr_new
    joints_raw["r_hand_end"] = xform_hand(joints_raw["r_hand_end"], r_wr, r_wr_new)
    joints_raw["l_hip"]      = l_hip_new
    joints_raw["l_knee"]     = l_hip_new.lerp(l_ank_new, 0.48)
    joints_raw["l_ankle"]    = l_ank_new
    joints_raw["l_toe"]      = xform_foot(joints_raw["l_toe"], l_ank, l_ank_new)
    joints_raw["r_hip"]      = r_hip_new
    joints_raw["r_knee"]     = r_hip_new.lerp(r_ank_new, 0.48)
    joints_raw["r_ankle"]    = r_ank_new
    joints_raw["r_toe"]      = xform_foot(joints_raw["r_toe"], r_ank, r_ank_new)


def _sobel_color_edge(rgb: np.ndarray) -> np.ndarray:
    """Clean 2D Sobel edge detector across RGB channels to ink sharp color boundaries without mesh blotches."""
    p = np.pad(rgb, ((1, 1), (1, 1), (0, 0)), mode='edge')
    gx = (
        -1.0 * p[:-2, :-2] + 1.0 * p[:-2, 2:]
        - 2.0 * p[1:-1, :-2] + 2.0 * p[1:-1, 2:]
        - 1.0 * p[2:, :-2] + 1.0 * p[2:, 2:]
    )
    gy = (
        -1.0 * p[:-2, :-2] - 2.0 * p[:-2, 1:-1] - 1.0 * p[:-2, 2:]
        + 1.0 * p[2:, :-2] + 2.0 * p[2:, 1:-1] + 1.0 * p[2:, 2:]
    )
    mag = np.sqrt(np.sum(gx * gx + gy * gy, axis=-1))
    return mag


def _apply_comic_postprocess_to_pixels(
    diff_px: np.ndarray,
    ao_px: np.ndarray,
    nrm_px: np.ndarray,
    halftone_strength: float = 0.28,
    ink_edge_strength: float = 0.85,
    protect_red_glow: bool = False,
):
    """
    Zero-blotch IDW / Manga Comic Art Compositor:
      - Punchy comic saturation (+20%) protecting pure blacks & crisp whites
      - Razor-crisp 2-band directional + AO cel-shading (smooth surface normal + high-sample AO!)
      - Adaptive cel shadow tint (icy sky-blue for white/silver fur, warm amber for Super gold,
        vibrant deep shadow for colors, cool comic slate highlight band on deep black fur!)
      - Crisp 45-degree Manga Ben-Day halftone screentone dots concentrated along the cel-shadow terminator!
      - Clean Sobel color-boundary ink pen lines + tight anatomical deep-AO crevice lines (zero mesh smudges!)
    """
    h, w, _ = diff_px.shape
    rgb = np.clip(diff_px[:, :, :3].copy(), 0.0, 1.0)
    ao = np.clip(ao_px[:, :, 0], 0.0, 1.0)
    # Decode encoded object-space smooth normal from [0..1] -> [-1..1]
    nrm = nrm_px[:, :, :3] * 2.0 - 1.0
    nlen = np.maximum(1e-5, np.sqrt(np.sum(nrm * nrm, axis=-1, keepdims=True)))
    nrm = nrm / nlen

    # Identify glowing accents (cyan rings/palms, and optionally blazing horror crimson eyes/gems!)
    is_bright_glow = (rgb[:, :, 2] > 0.80) & (rgb[:, :, 1] > 0.72) & (rgb[:, :, 0] < 0.35)
    if protect_red_glow:
        is_red_glow = (rgb[:, :, 0] > 0.70) & (rgb[:, :, 1] < 0.24) & (rgb[:, :, 2] < 0.24)
        is_bright_glow = is_bright_glow | is_red_glow

    # 1. Punchy Comic Color Saturation Boost
    luma = 0.299 * rgb[:, :, 0] + 0.587 * rgb[:, :, 1] + 0.114 * rgb[:, :, 2]
    sat_boost = 1.20
    rgb = np.clip(luma[:, :, None] + (rgb - luma[:, :, None]) * sat_boost, 0.0, 1.0)
    luma = 0.299 * rgb[:, :, 0] + 0.587 * rgb[:, :, 1] + 0.114 * rgb[:, :, 2]

    # 2. Smooth Directional + Clean AO 2-Band Graphic Cel-Shading!
    # Key light from upper-front-right (character faces -Y in Blender)
    key_dir = np.array([0.28, -0.58, 0.76], dtype=np.float32)
    key_dir /= np.linalg.norm(key_dir)
    ndotl = np.clip(np.sum(nrm * key_dir[None, None, :], axis=-1) * 0.5 + 0.5, 0.0, 1.0)

    # Lift dark AO floor slightly on smooth bright fur so overlapping chest-fur feathers stay crisp!
    ao_clean = np.clip(0.18 + ao * 0.92, 0.0, 1.0)
    shade = 0.62 * ndotl + 0.38 * ao_clean

    # Crisp IDW comic 2-band step around shade=0.53 (sharp graphic shadow edge!)
    cel_shadow = np.clip((0.555 - shade) / 0.055, 0.0, 1.0)
    cel_shadow = cel_shadow * cel_shadow * (3.0 - 2.0 * cel_shadow)
    cel_shadow = np.where(is_bright_glow, 0.0, cel_shadow)

    # Adaptive Comic Shadow Tint:
    # - Bright white/silver fur (luma > 0.62 & low sat): crisp anime icy-blue cel shadow (never muddy grey!)
    # - Golden/yellow Super fur (warm r & g > b + 0.14): radiant warm golden-amber shadow (never olive-grey!)
    # - Rich colors: deep vibrant cool-shifted shadow
    # - Deep black fur (luma < 0.16): deep blue-black ink shadow
    sat_rgb = np.maximum(np.maximum(rgb[:, :, 0], rgb[:, :, 1]), rgb[:, :, 2]) - np.minimum(np.minimum(rgb[:, :, 0], rgb[:, :, 1]), rgb[:, :, 2])
    w_white = np.clip((luma - 0.58) / 0.22, 0.0, 1.0) * np.clip((0.18 - sat_rgb) / 0.10, 0.0, 1.0)
    w_gold  = np.clip((np.minimum(rgb[:, :, 0], rgb[:, :, 1]) - rgb[:, :, 2] - 0.12) / 0.16, 0.0, 1.0) * np.clip((luma - 0.35) / 0.25, 0.0, 1.0)
    w_black = np.clip((0.20 - luma) / 0.12, 0.0, 1.0)

    sh_color = np.stack([
        rgb[:, :, 0] * 0.64,
        rgb[:, :, 1] * 0.62,
        np.minimum(1.0, rgb[:, :, 2] * 0.76 + 0.02),
    ], axis=-1)
    sh_white = np.stack([
        rgb[:, :, 0] * 0.76,
        rgb[:, :, 1] * 0.81,
        np.minimum(1.0, rgb[:, :, 2] * 0.91 + 0.02),
    ], axis=-1)
    sh_gold = np.stack([
        np.minimum(1.0, rgb[:, :, 0] * 0.86 + 0.02),
        rgb[:, :, 1] * 0.68,
        rgb[:, :, 2] * 0.38,
    ], axis=-1)
    sh_black = np.stack([
        rgb[:, :, 0] * 0.45,
        rgb[:, :, 1] * 0.48,
        rgb[:, :, 2] * 0.62,
    ], axis=-1)

    shadow_tint = sh_color * (1.0 - w_white[:, :, None]) + sh_white * w_white[:, :, None]
    shadow_tint = shadow_tint * (1.0 - w_gold[:, :, None]) + sh_gold * w_gold[:, :, None]
    shadow_tint = shadow_tint * (1.0 - w_black[:, :, None]) + sh_black * w_black[:, :, None]

    # Subtle crisp comic cel-highlight rim on top-lit edges (makes black Shadow quills & gold cuffs POP!)
    cel_hi = np.clip((ndotl - 0.83) / 0.05, 0.0, 1.0) * (1.0 - cel_shadow)
    hi_add = np.stack([
        0.045 + 0.055 * w_black,
        0.050 + 0.065 * w_black,
        0.065 + 0.095 * w_black,
    ], axis=-1)

    rgb = rgb * (1.0 - cel_shadow[:, :, None]) + shadow_tint * cel_shadow[:, :, None]
    rgb = np.clip(rgb + hi_add * cel_hi[:, :, None] * np.where(is_bright_glow, 0.0, 1.0)[:, :, None], 0.0, 1.0)

    # 3. Crisp 45-degree Manga Ben-Day Halftone Dots right along the cel-shadow band!
    if halftone_strength > 0.0:
        yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
        u = (xx + yy) * 0.7071 / 5.4
        v = (xx - yy) * 0.7071 / 5.4
        du = (u - np.floor(u)) - 0.5
        dv = (v - np.floor(v)) - 0.5
        dist_dot = np.sqrt(du * du + dv * dv)
        # Concentrated in the cel-shadow terminator (shade in 0.28..0.54) so lit areas stay spotless!
        band = np.clip((0.55 - shade) / 0.07, 0.0, 1.0) * np.clip((shade - 0.24) / 0.12, 0.0, 1.0)
        band = np.where(is_bright_glow, 0.0, band)
        dot_radius = 0.23 + 0.14 * band
        dot_mask = np.clip((dot_radius - dist_dot) / 0.06, 0.0, 1.0) * band * halftone_strength
        # Warm amber dots on golden Super fur, cool-slate dots on white fur, dark ink dots on dark colors!
        dot_col = (
            np.array([0.05, 0.05, 0.10], dtype=np.float32)[None, None, :] * (1.0 - w_white[:, :, None])
            + np.array([0.42, 0.48, 0.62], dtype=np.float32)[None, None, :] * w_white[:, :, None]
        )
        dot_col = (
            dot_col * (1.0 - w_gold[:, :, None])
            + np.array([0.58, 0.34, 0.06], dtype=np.float32)[None, None, :] * w_gold[:, :, None]
        )
        rgb = rgb * (1.0 - dot_mask[:, :, None]) + dot_col * dot_mask[:, :, None]

    # 4. Razor-Clean Hand-Inked Comic Lines:
    #   (a) Sobel Color-Boundary Ink along sharp material/color transitions (red stripes, cuffs, muzzle, boots)
    #   (b) Tight Anatomical Crevice Ink ONLY in true deep AO seams (ao < 0.26) — ZERO triangular mesh smudges!
    edge_mag = _sobel_color_edge(diff_px[:, :, :3])
    # Suppress micro noise; ink genuine color borders sharply!
    edge_ink = np.clip((edge_mag - 0.58) / 0.45, 0.0, 1.0) * ink_edge_strength
    ao_ink = np.clip((0.26 - ao) / 0.09, 0.0, 1.0) * 0.78

    ink = np.clip(np.maximum(edge_ink, ao_ink), 0.0, 1.0)
    # Keep glowing cyan clean
    ink = np.where(is_bright_glow, ink * 0.15, ink)
    ink_dark = np.array([0.018, 0.018, 0.028], dtype=np.float32)
    rgb = rgb * (1.0 - ink[:, :, None]) + ink_dark * ink[:, :, None]

    out = diff_px.copy()
    out[:, :, :3] = np.clip(rgb, 0.0, 1.0)
    out[:, :, 3] = 1.0
    return out


def dual_uv_bake_comic_pbr(
    mesh_obj,
    tex_dir: str,
    model_name: str,
    tex_size: int = 1024,
    halftone_strength: float = 0.30,
    ink_edge_strength: float = 0.85,
):
    """
    Bake unified 1024x1024 IDW/Manga Comic Cel-Shaded Albedo (smooth directional cel + crisp halftone +
    Sobel color-border ink + deep-AO seams) + Graphic Matte Roughness via Dual-UV Cycles GPU!
    """
    os.makedirs(tex_dir, exist_ok=True)
    me = mesh_obj.data

    src_uv_name = me.uv_layers.active.name if me.uv_layers.active else None
    bake_uv = me.uv_layers.new(name="BakeUV")
    me.uv_layers.active = bake_uv
    bake_uv.active_render = True

    bpy.ops.object.select_all(action='DESELECT')
    mesh_obj.select_set(True)
    bpy.context.view_layer.objects.active = mesh_obj
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.012, area_weight=1.0)
    bpy.ops.object.mode_set(mode='OBJECT')

    for mat in me.materials:
        if not mat or not mat.use_nodes:
            continue
        nt = mat.node_tree
        if src_uv_name:
            uv_node = nt.nodes.new('ShaderNodeUVMap')
            uv_node.uv_map = src_uv_name
            for n in list(nt.nodes):
                if n.type == 'TEX_IMAGE' and not n.inputs['Vector'].is_linked:
                    nt.links.new(uv_node.outputs['UV'], n.inputs['Vector'])

    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    try:
        prefs = bpy.context.preferences.addons['cycles'].preferences
        prefs.compute_device_type = 'CUDA'
        prefs.get_devices()
        for d in prefs.devices:
            d.use = (d.type == 'CUDA')
        scene.cycles.device = 'GPU'
    except Exception:
        scene.cycles.device = 'CPU'
    scene.cycles.samples = 40
    scene.cycles.use_denoising = False

    def new_img(tag, colorspace='sRGB'):
        img = bpy.data.images.new(f"{model_name}_{tag}", width=tex_size, height=tex_size, alpha=False)
        img.colorspace_settings.name = colorspace
        return img

    img_diff = new_img("diff_tmp", 'sRGB')
    img_ao   = new_img("ao_tmp", 'Non-Color')
    img_nrm  = new_img("nrm_tmp", 'Non-Color')
    img_rgh  = new_img("rgh", 'Non-Color')

    def wire_bake_target(img):
        for mat in me.materials:
            if not mat or not mat.use_nodes:
                continue
            nt = mat.node_tree
            old = nt.nodes.get("__BAKE_TARGET__")
            if old:
                nt.nodes.remove(old)
            tn = nt.nodes.new('ShaderNodeTexImage')
            tn.name = "__BAKE_TARGET__"
            tn.image = img
            for n in nt.nodes:
                n.select = False
            tn.select = True
            nt.nodes.active = tn

    # 1. Bake pure Diffuse Color
    wire_bake_target(img_diff)
    scene.render.bake.use_pass_direct = False
    scene.render.bake.use_pass_indirect = False
    scene.render.bake.use_pass_color = True
    scene.render.bake.margin = 10
    bpy.ops.object.bake(type='DIFFUSE')

    # 2. Bake clean high-sample Ambient Occlusion
    wire_bake_target(img_ao)
    bpy.ops.object.bake(type='AO')

    # 3. Bake Roughness
    wire_bake_target(img_rgh)
    bpy.ops.object.bake(type='ROUGHNESS')

    # 4. Bake smooth World/Object Normal encoded to [0..1] for noise-free directional comic cel-shading!
    nrm_mat = bpy.data.materials.new("__NRM_BAKE__")
    nrm_mat.use_nodes = True
    nnt = nrm_mat.node_tree; nnt.nodes.clear()
    n_out  = nnt.nodes.new('ShaderNodeOutputMaterial')
    n_emit = nnt.nodes.new('ShaderNodeEmission')
    n_geom = nnt.nodes.new('ShaderNodeNewGeometry')
    n_mul  = nnt.nodes.new('ShaderNodeVectorMath'); n_mul.operation = 'MULTIPLY'
    n_mul.inputs[1].default_value = (0.5, 0.5, 0.5)
    n_add  = nnt.nodes.new('ShaderNodeVectorMath'); n_add.operation = 'ADD'
    n_add.inputs[1].default_value = (0.5, 0.5, 0.5)
    nnt.links.new(n_geom.outputs['Normal'], n_mul.inputs[0])
    nnt.links.new(n_mul.outputs['Vector'], n_add.inputs[0])
    nnt.links.new(n_add.outputs['Vector'], n_emit.inputs['Color'])
    nnt.links.new(n_emit.outputs['Emission'], n_out.inputs['Surface'])
    n_tn = nnt.nodes.new('ShaderNodeTexImage'); n_tn.image = img_nrm; n_tn.select = True; nnt.nodes.active = n_tn

    saved_mats = list(me.materials)
    saved_poly_mi = [p.material_index for p in me.polygons]
    me.materials.clear(); me.materials.append(nrm_mat)
    for p in me.polygons:
        p.material_index = 0
    scene.cycles.samples = 8
    bpy.ops.object.bake(type='EMIT')

    # Composite final Comic/Manga Albedo + Roughness in NumPy!
    px_diff = np.array(img_diff.pixels[:], dtype=np.float32).reshape((tex_size, tex_size, 4))
    px_ao   = np.array(img_ao.pixels[:],   dtype=np.float32).reshape((tex_size, tex_size, 4))
    px_nrm  = np.array(img_nrm.pixels[:],  dtype=np.float32).reshape((tex_size, tex_size, 4))
    px_rgh  = np.array(img_rgh.pixels[:],  dtype=np.float32).reshape((tex_size, tex_size, 4))

    px_comic = _apply_comic_postprocess_to_pixels(
        px_diff, px_ao, px_nrm,
        halftone_strength=halftone_strength,
        ink_edge_strength=ink_edge_strength,
    )

    # Graphic matte-comic finish (keep eyes/gold glossy < 0.25, push fur/cloth to crisp 0.76 matte!)
    r_ch = px_rgh[:, :, 0]
    r_comic = np.where(r_ch < 0.24, r_ch, np.clip(0.60 + r_ch * 0.36, 0.68, 0.86))
    px_rgh[:, :, 0] = r_comic
    px_rgh[:, :, 1] = r_comic
    px_rgh[:, :, 2] = r_comic

    alb_path = os.path.join(tex_dir, f"{model_name}_albedo.png")
    rgh_path = os.path.join(tex_dir, f"{model_name}_roughness.png")

    img_alb = new_img("albedo", 'sRGB')
    img_alb.pixels.foreach_set(px_comic.ravel())
    img_alb.filepath_raw = alb_path
    img_alb.file_format = 'PNG'
    img_alb.save()

    img_rgh.pixels.foreach_set(px_rgh.ravel())
    img_rgh.filepath_raw = rgh_path
    img_rgh.file_format = 'PNG'
    img_rgh.save()

    for tmp in (img_diff, img_ao, img_nrm):
        bpy.data.images.remove(tmp)
    bpy.data.materials.remove(nrm_mat)

    for uv in list(me.uv_layers):
        if uv.name != "BakeUV":
            me.uv_layers.remove(uv)
    me.uv_layers["BakeUV"].name = "UVMap"

    final_mat = bpy.data.materials.new(f"{model_name}_Mat")
    final_mat.use_nodes = True
    nt = final_mat.node_tree; nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    if 'Specular IOR Level' in bsdf.inputs:
        bsdf.inputs['Specular IOR Level'].default_value = 0.22

    t_alb = nt.nodes.new('ShaderNodeTexImage'); t_alb.image = img_alb
    t_rgh = nt.nodes.new('ShaderNodeTexImage'); t_rgh.image = img_rgh
    nt.links.new(t_alb.outputs['Color'], bsdf.inputs['Base Color'])
    nt.links.new(t_rgh.outputs['Color'], bsdf.inputs['Roughness'])
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    me.materials.clear()
    me.materials.append(final_mat)
    for p in me.polygons:
        p.material_index = 0
    return final_mat


def _build_ink_cycles_nodes(ink_mat):
    """
    Cycles-accurate inverted-hull shader:
      - Invisible to Shadow / Diffuse / Glossy / Transmission rays (Is Camera Ray == 0 -> Transparent!),
        so the outline shell NEVER blocks lighting or casts shadows on the character!
      - For Camera rays: Backfacing == 1 (near wall facing away) -> Transparent,
        Backfacing == 0 (far silhouette wall peeking around edges) -> Pure Flat Black Comic Ink!
    """
    ink_mat.use_nodes = True
    ink_mat.use_backface_culling = True
    nt = ink_mat.node_tree; nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    geom = nt.nodes.new('ShaderNodeNewGeometry')
    lp   = nt.nodes.new('ShaderNodeLightPath')
    transp = nt.nodes.new('ShaderNodeBsdfTransparent')
    emit = nt.nodes.new('ShaderNodeEmission')
    emit.inputs['Color'].default_value = (0.008, 0.008, 0.014, 1.0)
    emit.inputs['Strength'].default_value = 1.0

    # Near wall (Backfacing=1) -> Transparent; Far silhouette edge (Backfacing=0) -> Pure Black Ink
    mix_back = nt.nodes.new('ShaderNodeMixShader')
    nt.links.new(geom.outputs['Backfacing'], mix_back.inputs['Fac'])
    nt.links.new(emit.outputs['Emission'], mix_back.inputs[1])
    nt.links.new(transp.outputs['BSDF'], mix_back.inputs[2])

    # Non-camera rays (Shadow/Diffuse/Glossy/etc.) -> 100% Transparent so zero light is blocked!
    mix_cam = nt.nodes.new('ShaderNodeMixShader')
    nt.links.new(lp.outputs['Is Camera Ray'], mix_cam.inputs['Fac'])
    nt.links.new(transp.outputs['BSDF'], mix_cam.inputs[1])
    nt.links.new(mix_back.outputs['Shader'], mix_cam.inputs[2])

    nt.links.new(mix_cam.outputs['Shader'], out.inputs['Surface'])


def set_comic_ink_export_mode(mesh_obj, for_gltf: bool = True):
    """
    Switch the *_ComicInk material between:
      - for_gltf=True  -> clean glTF-standard Principled BSDF black (use_backface_culling=True ->
                          doubleSided=False in Roblox Studio!)
      - for_gltf=False -> Cycles Camera-Only Backfacing shader for 1:1 check-sheet renders!
    """
    for mat in mesh_obj.data.materials:
        if not mat or not mat.name.endswith("_ComicInk"):
            continue
        if for_gltf:
            mat.use_nodes = True
            mat.use_backface_culling = True
            nt = mat.node_tree; nt.nodes.clear()
            out = nt.nodes.new('ShaderNodeOutputMaterial')
            bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
            bsdf.inputs['Base Color'].default_value = (0.010, 0.010, 0.016, 1.0)
            bsdf.inputs['Roughness'].default_value = 1.0
            if 'Specular IOR Level' in bsdf.inputs:
                bsdf.inputs['Specular IOR Level'].default_value = 0.0
            nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])
        else:
            _build_ink_cycles_nodes(mat)


def add_3d_comic_ink_outline(mesh_obj, base_thickness: float = 0.022, model_name: str = "ComicModel", hull_target_tris: int = 6200):
    """
    Add a true 3D Inverted-Hull Black Ink Manga/Comic Outline directly to `mesh_obj`:
      - Decimates ONLY the silhouette hull to `hull_target_tris` (~6.2k) so the visible character mesh
        keeps high detail (~11.4k tris) while staying safely under Roblox's 18,000 tri budget!
      - Welds micro-split seam verts before normal inflation so outlines never crack open!
      - Variable anatomical thickness: ultra-delicate (0.06x) on front face/eyes/muzzle,
        crisp (0.45x) on fingers/hands, bold (0.95x-1.08x) on body, limbs, boots & outer quills!
      - Preserves 100% identical R15 Skinned Bone vertex weights so outlines deform smoothly in Roblox!
      - Uses Camera-Only Backfacing shader in Cycles and glTF doubleSided=False for Roblox Studio!
    """
    ink_mat = bpy.data.materials.new(f"{model_name}_ComicInk")
    _build_ink_cycles_nodes(ink_mat)

    hull = mesh_obj.copy()
    hull.data = mesh_obj.data.copy()
    hull.name = f"{model_name}_InkHull"
    bpy.context.collection.objects.link(hull)

    # Decimate ONLY the hull silhouette shell cleanly (keeps visible body high-res!)
    if hull_target_tris and hull_target_tris > 0:
        cur_h = sum(max(1, len(p.vertices) - 2) for p in hull.data.polygons)
        if cur_h > hull_target_tris:
            bpy.ops.object.select_all(action='DESELECT')
            hull.select_set(True)
            bpy.context.view_layer.objects.active = hull
            dmod = hull.modifiers.new("HullDecimate", 'DECIMATE')
            dmod.decimate_type = 'COLLAPSE'
            dmod.ratio = max(0.25, hull_target_tris / float(cur_h))
            bpy.ops.object.modifier_apply(modifier=dmod.name)

    # Welded smooth normals + anatomical variable-thickness inflation via bmesh
    bm = bmesh.new()
    bm.from_mesh(hull.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0012)
    bm.verts.ensure_lookup_table()
    bm.normal_update()

    # Compute bounds & dominant bone per vertex using deform layer
    deform_layer = bm.verts.layers.deform.active
    vg_names = {g.index: g.name for g in hull.vertex_groups}
    max_z = max(v.co.z for v in bm.verts)
    min_y = min(v.co.y for v in bm.verts)

    # Compute Head-specific front/back span (handles both standard hedgehogs AND long-snout Crocodile cleanly!)
    head_ys = []
    for v in bm.verts:
        if deform_layer is not None and v[deform_layer]:
            dom_idx = max(v[deform_layer].items(), key=lambda kv: kv[1])[0]
            if vg_names.get(dom_idx, "") == "Head":
                head_ys.append(v.co.y)
    head_min_y = min(head_ys) if head_ys else min_y
    head_max_y = max(head_ys) if head_ys else (min_y + 1.5)
    head_front_cutoff = head_min_y + max(0.62, (head_max_y - head_min_y) * 0.56)

    for v in bm.verts:
        dom_b = ""
        if deform_layer is not None and v[deform_layer]:
            dom_idx = max(v[deform_layer].items(), key=lambda kv: kv[1])[0]
            dom_b = vg_names.get(dom_idx, "")
        sc = 0.96
        # Keep front face / eyes / muzzle / Crocodile eyes super clean so zero black artifacts cover facial expression!
        if dom_b == "Head" and v.co.y < head_front_cutoff and v.co.z > (max_z - 1.65):
            sc = 0.08
        elif dom_b == "Jaw":
            sc = 0.42
        elif dom_b in ("LeftHand", "RightHand"):
            sc = 0.45
        elif dom_b in ("LeftFoot", "RightFoot"):
            sc = 0.90
        elif dom_b == "Head":
            sc = 1.04  # crisp graphic manga silhouette on outer quills without concave bleed!
        orig_z = v.co.z
        v.co += v.normal * (base_thickness * sc)
        if orig_z < 0.08 and v.co.z < 0.0:
            v.co.z = 0.0

    bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bm.to_mesh(hull.data)
    bm.free()
    hull.data.update()

    hull.data.materials.clear()
    hull.data.materials.append(ink_mat)
    for p in hull.data.polygons:
        p.material_index = 0
    core.set_smooth(hull)

    bpy.ops.object.select_all(action='DESELECT')
    mesh_obj.select_set(True)
    hull.select_set(True)
    bpy.context.view_layer.objects.active = mesh_obj
    bpy.ops.object.join()
    return mesh_obj
