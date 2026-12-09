"""
Build Batch 2 Model 3: CHOSEN_v5_ModernSpeedster_Super (11th Hero — Modern Super Sonic!)
Matched closely to user's Sonic 06 / Generations Modern Sonic references:
  - Authentic TALL, SLIM, LONG-LEGGED Modern Sonic proportions (5.25 studs tall!):
      * Long slender legs (~48% of height, +90% leg stretch vs Classic!)
      * Slim athletic upright torso (0.80x width, 1.22x taller!)
      * Long slender arms reaching down to upper-mid thigh (1.42x arm stretch!)
      * Sleeker proportional Modern head (0.82x head-to-body ratio!)
  - Includes BOTH iconic spiky back spine quills (`spinequills.smd`) + tail!
  - Long, sleek, aerodynamically swept-up-and-back Modern Super Sonic quills
  - Warm radiant sunburst Super Gold fur + blazing RUBY-CRIMSON Modern Super eyes
  - Spotless sleek Modern crimson/white shoes with grey heel counter & rubber sole +
    true hollow-framed 3D gold rectangular buckles on the outer white strap!
  - 17-bone Roblox Skinned R15 + Tail rig, Dual-UV Cycles baked into ONE 1024x1024 PBR!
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


OM_SONIC_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Sonic.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

SONIC_BONE_MAP = {
    "MainTorso":    "__SPLIT_TORSO__",
    "LSpineQuill":  "UpperTorso",
    "RSpineQuill":  "UpperTorso",
    "Tail":         "Tail",

    "Head":         "Head",
    "REye":         "Head",
    "LEye":         "Head",
    "TopQuill":     "Head",
    "MiddleQuill":  "Head",
    "MiddleQuills": "Head",
    "BottomQuills": "Head",
    "LEar":         "Head",
    "REar":         "Head",

    "LArm1": "LeftUpperArm", "LArm2": "LeftUpperArm",
    "LArm3": "LeftLowerArm", "LArm4": "LeftLowerArm", "LArm5": "LeftLowerArm",
    "LHand": "LeftHand",
    "LM1": "LeftHand", "LM2": "LeftHand",
    "LI1": "LeftHand", "LI2": "LeftHand",
    "LP1": "LeftHand", "LP2": "LeftHand",
    "LT1": "LeftHand", "LT2": "LeftHand",

    "RArm1": "RightUpperArm", "RArm2": "RightUpperArm",
    "RArm3": "RightLowerArm", "RArm4": "RightLowerArm", "RArm5": "RightLowerArm",
    "RHand": "RightHand",
    "RM1": "RightHand", "RM2": "RightHand",
    "RI1": "RightHand", "RI2": "RightHand",
    "RP1": "RightHand", "RP2": "RightHand",
    "RT1": "RightHand", "RT2": "RightHand",

    "LLeg1": "LeftUpperLeg", "LLeg2": "LeftUpperLeg",
    "LLeg3": "LeftLowerLeg", "LLeg4": "LeftLowerLeg", "LLeg5": "LeftLowerLeg",
    "LFoot": "LeftFoot",

    "RLeg1": "RightUpperLeg", "RLeg2": "RightUpperLeg",
    "RLeg3": "RightLowerLeg", "RLeg4": "RightLowerLeg", "RLeg5": "RightLowerLeg",
    "RFoot": "RightFoot",
}

HEAD_BONES = {"Head", "REye", "LEye", "TopQuill", "MiddleQuill", "MiddleQuills", "BottomQuills", "LEar", "REar"}
QUILL_BONES = {"TopQuill", "MiddleQuill", "MiddleQuills", "BottomQuills"}
LARM_BONES = {"LArm1", "LArm2", "LArm3", "LArm4", "LArm5"}
RARM_BONES = {"RArm1", "RArm2", "RArm3", "RArm4", "RArm5"}
LHAND_BONES = {"LHand", "LM1", "LM2", "LI1", "LI2", "LP1", "LP2", "LT1", "LT2"}
RHAND_BONES = {"RHand", "RM1", "RM2", "RI1", "RI2", "RP1", "RP2", "RT1", "RT2"}
LLEG_BONES = {"LLeg1", "LLeg2", "LLeg3", "LLeg4", "LLeg5"}
RLEG_BONES = {"RLeg1", "RLeg2", "RLeg3", "RLeg4", "RLeg5"}


def apply_authentic_modern_sonic_proportions(meshes, joints_raw: dict, quill_lift: float = 0.145, quill_len: float = 0.135):
    """
    Smooth weight-blended per-region anatomical re-proportioning matching user's
    Sonic 06 / Generations Modern Sonic references (ZERO seam tearing, ZERO shoe/hand squashing!):
      - Long slender legs (1.88x hip-to-ankle stretch!) + sleeker modern boots (1.14x length)
      - Slim athletic torso (0.80x X/Y, 1.22x height) + prominent 2 back spine quills
      - Long slender arms (1.38x shoulder-to-wrist stretch!) + clean proportional gloves
      - Sleek Modern head-to-body ratio (0.81x) with long aerodynamic swept-back Super quills!
    """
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

    torso_x, torso_y, torso_z = 0.80, 0.82, 1.22
    leg_stretch = 1.88
    arm_stretch = 1.38
    head_scale = 0.81

    def xform_torso(p: Vector) -> Vector:
        return Vector((
            p.x * torso_x,
            neck.y + (p.y - neck.y) * torso_y,
            hip_z + (p.z - hip_z) * torso_z,
        ))

    neck_new = xform_torso(neck)
    l_sh_new = xform_torso(l_sh)
    r_sh_new = xform_torso(r_sh)
    l_hip_new = Vector((l_hip.x * 0.90, l_hip.y, hip_z))
    r_hip_new = Vector((r_hip.x * 0.90, r_hip.y, hip_z))

    l_arm_vec = l_wr - l_sh
    r_arm_vec = r_wr - r_sh
    l_wr_new = l_sh_new + l_arm_vec * arm_stretch
    r_wr_new = r_sh_new + r_arm_vec * arm_stretch

    l_leg_vec = l_ank - l_hip
    r_leg_vec = r_ank - r_hip
    l_ank_new = l_hip_new + Vector((l_leg_vec.x * 1.15, l_leg_vec.y, l_leg_vec.z * leg_stretch))
    r_ank_new = r_hip_new + Vector((r_leg_vec.x * 1.15, r_leg_vec.y, r_leg_vec.z * leg_stretch))

    def xform_head(p: Vector, is_quill: bool = False) -> Vector:
        rel = p - neck
        rel.x *= head_scale * 0.96
        rel.y *= head_scale * 1.04
        rel.z *= head_scale * 0.98
        # C-infinity SMOOTH continuous Modern Super Sonic quill curve:
        # Slightly shorter & sleeker than v5.8, with a genuine curved crescent upward swoop
        # (cubic/2.6-power lift so base sweeps back horizontally then curves gracefully UP at the tips!)
        t = max(0.0, min(1.0, (rel.y - 0.08) / 0.42))
        s = t * t * (3.0 - 2.0 * t)
        if s > 0.0:
            rel.y += quill_len * (s ** 1.05)     # balanced sleek Modern length
            rel.z += quill_lift * (s ** 2.35)    # smooth curved crescent arc (+up for Super, -down for Base!)
            rel.x *= (1.0 - 0.08 * (s ** 1.5))
        return neck_new + rel

    def xform_arm(p: Vector, sh: Vector, sh_n: Vector, arm_v: Vector) -> Vector:
        axis = arm_v.normalized()
        alen = max(1e-4, arm_v.length)
        d = p - sh
        along = d.dot(axis)
        perp = d - axis * along
        t = max(0.0, min(1.0, along / alen))
        # Stretch bare arm (t <= 0.74) cleanly, keep glove wrist cuff (t > 0.74) 1:1 compact!
        cuff_t = 0.74
        if t <= cuff_t:
            new_along = along * ((arm_stretch - (1.0 - cuff_t)) / cuff_t)
        else:
            new_along = alen * (arm_stretch - (1.0 - cuff_t)) + (along - alen * cuff_t) * 1.0
        return sh_n + axis * new_along + perp * (0.86 + 0.08 * t)

    def xform_hand(p: Vector, wr: Vector, wr_n: Vector) -> Vector:
        return wr_n + (p - wr) * 0.92

    def xform_leg(p: Vector, hip: Vector, hip_n: Vector, ank: Vector, ank_n: Vector) -> Vector:
        dz = max(1e-4, hip.z - ank.z)
        t = max(0.0, min(1.0, (hip.z - p.z) / dz))
        # Stretch thigh+shin (t <= 0.68) dramatically, keep rolled white sock cuff (t > 0.68) 1:1 compact!
        cuff_t = 0.68
        if t <= cuff_t:
            t_out = t * ((leg_stretch - (1.0 - cuff_t)) / cuff_t) / leg_stretch
        else:
            t_out = ((leg_stretch - (1.0 - cuff_t)) + (t - cuff_t)) / leg_stretch
        orig_c = hip.lerp(ank, t)
        new_c = hip_n.lerp(ank_n, t_out)
        off = p - orig_c
        w_rad = 0.86 if t <= cuff_t else 0.95
        return new_c + Vector((off.x * w_rad, off.y * w_rad, off.z * (0.94 if t <= cuff_t else 1.0)))

    def xform_foot(p: Vector, ank: Vector, ank_n: Vector) -> Vector:
        rel = p - ank
        # Sleeker slightly elongated Modern Sonic running shoes!
        return ank_n + Vector((rel.x * 0.94, rel.y * 1.12, rel.z * 0.95))

    # Apply smooth per-vertex weight-blended deformation across all meshes!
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
                if bn in HEAD_BONES:
                    pt = xform_head(p, is_quill=(bn in QUILL_BONES))
                elif bn in LARM_BONES:
                    pt = xform_arm(p, l_sh, l_sh_new, l_arm_vec)
                elif bn in RARM_BONES:
                    pt = xform_arm(p, r_sh, r_sh_new, r_arm_vec)
                elif bn in LHAND_BONES:
                    pt = xform_hand(p, l_wr, l_wr_new)
                elif bn in RHAND_BONES:
                    pt = xform_hand(p, r_wr, r_wr_new)
                elif bn in LLEG_BONES:
                    pt = xform_leg(p, l_hip, l_hip_new, l_ank, l_ank_new)
                elif bn in RLEG_BONES:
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

    # Update joints dictionary to match exact deformed anatomy!
    joints_raw["pelvis"]     = Vector((0.0, joints_raw["pelvis"].y, hip_z))
    joints_raw["root"]       = Vector((0.0, joints_raw["root"].y, hip_z + 0.03))
    joints_raw["waist"]      = xform_torso(joints_raw["waist"])
    joints_raw["chest"]      = xform_torso(joints_raw["chest"])
    joints_raw["neck"]       = neck_new
    joints_raw["head_top"]   = xform_head(joints_raw["head_top"])
    joints_raw["tail_base"]  = xform_torso(joints_raw["tail_base"])
    joints_raw["tail_tip"]   = xform_torso(joints_raw["tail_tip"])

    joints_raw["l_shoulder"] = l_sh_new
    joints_raw["l_elbow"]    = xform_arm(joints_raw["l_elbow"], l_sh, l_sh_new, l_arm_vec)
    joints_raw["l_wrist"]    = l_wr_new
    joints_raw["l_hand_end"] = xform_hand(joints_raw["l_hand_end"], l_wr, l_wr_new)

    joints_raw["r_shoulder"] = r_sh_new
    joints_raw["r_elbow"]    = xform_arm(joints_raw["r_elbow"], r_sh, r_sh_new, r_arm_vec)
    joints_raw["r_wrist"]    = r_wr_new
    joints_raw["r_hand_end"] = xform_hand(joints_raw["r_hand_end"], r_wr, r_wr_new)

    joints_raw["l_hip"]      = l_hip_new
    joints_raw["l_knee"]     = xform_leg(joints_raw["l_knee"], l_hip, l_hip_new, l_ank, l_ank_new)
    joints_raw["l_ankle"]    = l_ank_new
    joints_raw["l_toe"]      = xform_foot(joints_raw["l_toe"], l_ank, l_ank_new)

    joints_raw["r_hip"]      = r_hip_new
    joints_raw["r_knee"]     = xform_leg(joints_raw["r_knee"], r_hip, r_hip_new, r_ank, r_ank_new)
    joints_raw["r_ankle"]    = r_ank_new
    joints_raw["r_toe"]      = xform_foot(joints_raw["r_toe"], r_ank, r_ank_new)


def add_modern_shoes_and_framed_buckles(boots_mesh):
    """
    Modern Sonic shoes (matching user's 06/Generations refs!):
      - Glossy crimson-red shoe body + spotless pure-white midfoot strap
      - Clean grey rubber sole AND curved grey heel counter at the rear of the shoe (Ref 1 back view!)
      - True 3D hollow-framed gold rectangular side buckles seated flush over the white straps!
    """
    boot_pts = [Vector(v.co) for v in boots_mesh.data.vertices if v.co.z < 0.62]
    max_x = max(p.x for p in boot_pts)
    min_y = min(p.y for p in boot_pts)
    max_y = max(p.y for p in boot_pts)
    mid_y = min_y * 0.44 + max_y * 0.56

    acc_mat = bpy.data.materials.get("Accessories")
    if acc_mat and acc_mat.use_nodes:
        nt = acc_mat.node_tree
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if bsdf and bsdf.inputs['Base Color'].is_linked:
            orig = bsdf.inputs['Base Color'].links[0].from_socket
            geom = nt.nodes.new('ShaderNodeNewGeometry')
            sep = nt.nodes.new('ShaderNodeSeparateXYZ')
            nt.links.new(geom.outputs['Position'], sep.inputs['Vector'])

            # Shoe height mask (below sock cuffs, z < 0.48)
            z_shoe = nt.nodes.new('ShaderNodeMapRange'); z_shoe.clamp = True
            z_shoe.inputs['From Min'].default_value = 0.44; z_shoe.inputs['From Max'].default_value = 0.49
            z_shoe.inputs['To Min'].default_value = 1.0; z_shoe.inputs['To Max'].default_value = 0.0
            nt.links.new(sep.outputs['Z'], z_shoe.inputs['Value'])

            # Grey rubber sole (z < 0.08) + curved grey rear heel bumper (y > max_y - 0.22 and z < 0.24)
            sole_m = nt.nodes.new('ShaderNodeMapRange'); sole_m.clamp = True
            sole_m.inputs['From Min'].default_value = 0.068; sole_m.inputs['From Max'].default_value = 0.088
            sole_m.inputs['To Min'].default_value = 1.0; sole_m.inputs['To Max'].default_value = 0.0
            nt.links.new(sep.outputs['Z'], sole_m.inputs['Value'])

            heel_y = nt.nodes.new('ShaderNodeMapRange'); heel_y.clamp = True
            heel_y.inputs['From Min'].default_value = max_y - 0.20; heel_y.inputs['From Max'].default_value = max_y - 0.14
            nt.links.new(sep.outputs['Y'], heel_y.inputs['Value'])
            heel_z = nt.nodes.new('ShaderNodeMapRange'); heel_z.clamp = True
            heel_z.inputs['From Min'].default_value = 0.20; heel_z.inputs['From Max'].default_value = 0.24
            heel_z.inputs['To Min'].default_value = 1.0; heel_z.inputs['To Max'].default_value = 0.0
            nt.links.new(sep.outputs['Z'], heel_z.inputs['Value'])
            heel_m = nt.nodes.new('ShaderNodeMath'); heel_m.operation = 'MULTIPLY'
            nt.links.new(heel_y.outputs['Result'], heel_m.inputs[0])
            nt.links.new(heel_z.outputs['Result'], heel_m.inputs[1])

            grey_m = nt.nodes.new('ShaderNodeMath'); grey_m.operation = 'MAXIMUM'
            nt.links.new(sole_m.outputs['Result'], grey_m.inputs[0])
            nt.links.new(heel_m.outputs['Value'], grey_m.inputs[1])

            # Spotless pure-white midfoot strap!
            y_a = nt.nodes.new('ShaderNodeMapRange'); y_a.clamp = True
            y_a.inputs['From Min'].default_value = mid_y - 0.195; y_a.inputs['From Max'].default_value = mid_y - 0.165
            nt.links.new(sep.outputs['Y'], y_a.inputs['Value'])
            y_b = nt.nodes.new('ShaderNodeMapRange'); y_b.clamp = True
            y_b.inputs['From Min'].default_value = mid_y + 0.155; y_b.inputs['From Max'].default_value = mid_y + 0.185
            y_b.inputs['To Min'].default_value = 1.0; y_b.inputs['To Max'].default_value = 0.0
            nt.links.new(sep.outputs['Y'], y_b.inputs['Value'])
            strap = nt.nodes.new('ShaderNodeMath'); strap.operation = 'MULTIPLY'
            nt.links.new(y_a.outputs['Result'], strap.inputs[0])
            nt.links.new(y_b.outputs['Result'], strap.inputs[1])

            # Layer 1: glossy Modern crimson red + pure white strap
            red_white = nt.nodes.new('ShaderNodeMix'); red_white.data_type = 'RGBA'
            red_white.inputs['A'].default_value = (0.86, 0.03, 0.04, 1.0)
            red_white.inputs['B'].default_value = (0.97, 0.97, 0.99, 1.0)
            nt.links.new(strap.outputs['Value'], red_white.inputs['Factor'])

            # Layer 2: grey rubber sole & heel counter
            shoe_col = nt.nodes.new('ShaderNodeMix'); shoe_col.data_type = 'RGBA'
            shoe_col.inputs['B'].default_value = (0.42, 0.44, 0.46, 1.0)
            nt.links.new(grey_m.outputs['Value'], shoe_col.inputs['Factor'])
            nt.links.new(red_white.outputs['Result'], shoe_col.inputs['A'])

            final_mix = nt.nodes.new('ShaderNodeMix'); final_mix.data_type = 'RGBA'
            nt.links.new(z_shoe.outputs['Result'], final_mix.inputs['Factor'])
            nt.links.new(orig, final_mix.inputs['A'])
            nt.links.new(shoe_col.outputs['Result'], final_mix.inputs['B'])
            nt.links.new(final_mix.outputs['Result'], bsdf.inputs['Base Color'])

    # True 3D hollow-framed rectangular Modern gold buckles (4 beveled frame bars -> authentic Sonic buckle!)
    mat_bk = core.make_ao_shader_material("MS_GoldBuckle", base_rgb=(1.0, 0.82, 0.12), ao_rgb=(0.64, 0.40, 0.03), roughness=0.18, metallic=0.50)
    buckles = []
    for sx, bone_name, tag in ((1.0, "LeftFoot", "L"), (-1.0, "RightFoot", "R")):
        near = [p for p in boot_pts if (p.x >= 0 if sx > 0 else p.x < 0) and abs(p.y - mid_y) < 0.22 and 0.12 < p.z < 0.42]
        bx = (max(p.x for p in near) if sx > 0 else min(p.x for p in near)) - sx * 0.018 if near else sx * (max_x - 0.025)

        bm = bmesh.new()
        # Build 4 crisp rectangular buckle frame bars (top, bottom, front, back) so the white strap shows inside!
        fw, fh, ft, bar = 0.25, 0.21, 0.065, 0.052
        bars = [
            ((0.0, 0.0,  (fh - bar) * 0.5), (ft, fw, bar)),          # top bar
            ((0.0, 0.0, -(fh - bar) * 0.5), (ft, fw, bar)),          # bottom bar
            ((0.0, -(fw - bar) * 0.5, 0.0), (ft, bar, fh)),          # front bar
            ((0.0,  (fw - bar) * 0.5, 0.0), (ft, bar, fh)),          # back bar
        ]
        for (ox, oy, oz), (sx_b, sy_b, sz_b) in bars:
            ret = bmesh.ops.create_cube(bm, size=1.0)
            bmesh.ops.transform(
                bm,
                matrix=Matrix.Translation(Vector((ox, oy, oz))) @ Matrix.Diagonal((sx_b, sy_b, sz_b, 1.0)),
                verts=ret["verts"],
            )
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.012, segments=2, affect='EDGES')
        m_rot = Euler((0.0, math.radians(-10 * sx), math.radians(-8 * sx)), 'XYZ').to_matrix().to_4x4()
        m_loc = Matrix.Translation(Vector((bx, mid_y, 0.24)))
        bmesh.ops.transform(bm, matrix=m_loc @ m_rot, verts=bm.verts)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)

        mb = bpy.data.meshes.new(f"MS_Buckle_{tag}"); bm.to_mesh(mb); bm.free()
        ob = bpy.data.objects.new(f"MS_Buckle_{tag}", mb)
        core.link_obj(ob); core.set_smooth(ob); core.assign_material(ob, mat_bk)
        ob.vertex_groups.new(name=bone_name).add(list(range(len(ob.data.vertices))), 1.0, 'REPLACE')
        buckles.append(ob)
    return buckles


def add_modern_ruby_super_eyes(sonic_mesh):
    """Blazing RUBY-CRIMSON Modern Super Sonic irises with crisp black inner pupil cores!"""
    vg_names = {g.index: g.name for g in sonic_mesh.vertex_groups}
    l_polys, r_polys = [], []
    for p in sonic_mesh.data.polygons:
        bns = {vg_names.get(max(sonic_mesh.data.vertices[vi].groups, key=lambda g: g.weight).group, "")
               for vi in p.vertices if sonic_mesh.data.vertices[vi].groups}
        if "LEye" in bns:
            l_polys.append(p)
        elif "REye" in bns:
            r_polys.append(p)

    for tag, polys in (("L", l_polys), ("R", r_polys)):
        if not polys:
            continue
        pts = [sonic_mesh.data.vertices[vi].co for p in polys for vi in p.vertices]
        cx = (min(p.x for p in pts) + max(p.x for p in pts)) * 0.5
        cz = (min(p.z for p in pts) + max(p.z for p in pts)) * 0.5
        rx = max(0.025, (max(p.x for p in pts) - min(p.x for p in pts)) * 0.5)
        rz = max(0.055, (max(p.z for p in pts) - min(p.z for p in pts)) * 0.5)

        mat = bpy.data.materials.new(f"MS_RubyIris_{tag}")
        mat.use_nodes = True
        nt = mat.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial')
        bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        bsdf.inputs['Roughness'].default_value = 0.08

        geom = nt.nodes.new('ShaderNodeNewGeometry')
        sep = nt.nodes.new('ShaderNodeSeparateXYZ')
        nt.links.new(geom.outputs['Position'], sep.inputs['Vector'])

        dx = nt.nodes.new('ShaderNodeMath'); dx.operation = 'SUBTRACT'; dx.inputs[1].default_value = cx
        nt.links.new(sep.outputs['X'], dx.inputs[0])
        dxn = nt.nodes.new('ShaderNodeMath'); dxn.operation = 'DIVIDE'; dxn.inputs[1].default_value = rx
        nt.links.new(dx.outputs['Value'], dxn.inputs[0])
        dx2 = nt.nodes.new('ShaderNodeMath'); dx2.operation = 'MULTIPLY'
        nt.links.new(dxn.outputs['Value'], dx2.inputs[0]); nt.links.new(dxn.outputs['Value'], dx2.inputs[1])

        dz = nt.nodes.new('ShaderNodeMath'); dz.operation = 'SUBTRACT'; dz.inputs[1].default_value = cz
        nt.links.new(sep.outputs['Z'], dz.inputs[0])
        dzn = nt.nodes.new('ShaderNodeMath'); dzn.operation = 'DIVIDE'; dzn.inputs[1].default_value = rz
        nt.links.new(dz.outputs['Value'], dzn.inputs[0])
        dz2 = nt.nodes.new('ShaderNodeMath'); dz2.operation = 'MULTIPLY'
        nt.links.new(dzn.outputs['Value'], dz2.inputs[0]); nt.links.new(dzn.outputs['Value'], dz2.inputs[1])

        r2 = nt.nodes.new('ShaderNodeMath'); r2.operation = 'ADD'
        nt.links.new(dx2.outputs['Value'], r2.inputs[0]); nt.links.new(dz2.outputs['Value'], r2.inputs[1])

        iris_m = nt.nodes.new('ShaderNodeMapRange'); iris_m.clamp = True
        iris_m.inputs['From Min'].default_value = 0.20
        iris_m.inputs['From Max'].default_value = 0.34
        nt.links.new(r2.outputs['Value'], iris_m.inputs['Value'])

        col = nt.nodes.new('ShaderNodeMix'); col.data_type = 'RGBA'
        col.inputs['A'].default_value = (0.015, 0.010, 0.012, 1.0)
        col.inputs['B'].default_value = (0.98, 0.04, 0.08, 1.0)
        nt.links.new(iris_m.outputs['Result'], col.inputs['Factor'])
        nt.links.new(col.outputs['Result'], bsdf.inputs['Base Color'])
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

        sonic_mesh.data.materials.append(mat)
        mi = len(sonic_mesh.data.materials) - 1
        for p in polys:
            p.material_index = mi


def ring_boost_pose(arm_obj):
    """High-speed Modern Super Sonic Ring Boost dash pose (arms swept cleanly back!)."""
    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode='POSE')

    def rot(bname, rx, ry, rz):
        pb = arm_obj.pose.bones.get(bname)
        if pb:
            pb.rotation_mode = 'XYZ'
            pb.rotation_euler = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), 'XYZ')

    pb_root = arm_obj.pose.bones.get("LowerTorso")
    if pb_root:
        pb_root.location = Vector((0.0, 0.0, 0.40))
    rot("LowerTorso", -26, 8, -4)
    rot("UpperTorso", -16, -8, 4)
    rot("Head", 34, 6, 0)

    rot("LeftUpperArm", 62, 0, -28)
    rot("LeftLowerArm", 12, 0, 0)
    rot("RightUpperArm", 62, 0, 28)
    rot("RightLowerArm", 12, 0, 0)

    rot("LeftUpperLeg", -42, 0, -6)
    rot("LeftLowerLeg", 68, 0, 0)
    rot("LeftFoot", 32, 0, 0)
    rot("RightUpperLeg", 28, 0, 6)
    rot("RightLowerLeg", 42, 0, 0)
    rot("RightFoot", 28, 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')


def main():
    # Include spinequills.smd (the 2 iconic Modern Sonic back quills from user's refs!)
    arm_src, meshes = om_retarget.load_om_scene(
        OM_SONIC_BLEND,
        keep_meshes=["sonic.smd", "boots.smd", "spinequills.smd"],
    )

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Balanced Modern Super Sonic quills: base sweeps back smoothly so the s^2.55 curve arcs gracefully UP!
    om_retarget.pose_bone_world(arm_src, "TopQuill",     rot_world_deg=(0.0,   0.0, 0.0), scale=(0.86, 1.26, 1.08))
    om_retarget.pose_bone_world(arm_src, "MiddleQuill",  rot_world_deg=(12.0,  0.0, 0.0), scale=(0.86, 1.30, 1.10))
    om_retarget.pose_bone_world(arm_src, "MiddleQuills", rot_world_deg=(16.0,  0.0, 0.0), scale=(0.92, 1.28, 1.08))
    om_retarget.pose_bone_world(arm_src, "BottomQuills", rot_world_deg=(8.0,   0.0, 0.0), scale=(0.92, 1.24, 1.06))
    # Prominent sleek Modern back spine quills (slightly shorter & crisper!)
    om_retarget.pose_bone_world(arm_src, "LSpineQuill",  rot_world_deg=(-4.0,  0.0, 0.0), scale=(0.88, 1.38, 1.16))
    om_retarget.pose_bone_world(arm_src, "RSpineQuill",  rot_world_deg=(-4.0,  0.0, 0.0), scale=(0.88, 1.38, 1.16))

    # Relaxed sleek Modern Sonic A-pose arms (arms angled nicely down at ~70 deg like Sonic 06 ref!)
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  32.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  20.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  16.0, -5.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    for fb in ("LM1", "LI1", "LP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 18.0, -14.0))
    for fb in ("LM2", "LI2", "LP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 22.0, -12.0))

    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -32.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -20.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -16.0,  5.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
    for fb in ("RM1", "RI1", "RP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -18.0, 14.0))
    for fb in ("RM2", "RI2", "RP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -22.0, 12.0))

    # Clean athletic stance (matching Sonic 06 back ref!)
    om_retarget.pose_bone_world(arm_src, "LLeg1", rot_world_deg=(0.0, -5.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LLeg3", rot_world_deg=(0.0,  2.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "LFoot", rot_world_deg=(0.0,  2.5,  9.0))
    om_retarget.pose_bone_world(arm_src, "RLeg1", rot_world_deg=(0.0,  5.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RLeg3", rot_world_deg=(0.0, -2.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "RFoot", rot_world_deg=(0.0, -2.5, -9.0))

    p_pelvis = om_retarget.get_posed_bone_world(arm_src, "MainTorso")
    p_neck   = om_retarget.get_posed_bone_world(arm_src, "Head")
    p_lhip   = om_retarget.get_posed_bone_world(arm_src, "LLeg1")
    p_rhip   = om_retarget.get_posed_bone_world(arm_src, "RLeg1")
    p_tail   = om_retarget.get_posed_bone_world(arm_src, "Tail")
    p_tail_e = om_retarget.get_posed_bone_world(arm_src, "Tail", use_tail=True)

    joints_raw = {
        "root":       Vector((0.0, p_pelvis.y, p_lhip.z + 0.03)),
        "pelvis":     Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist":      Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest":      Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck":       Vector((0.0, p_neck.y,   p_neck.z)),
        "head_top":   Vector((0.0, p_neck.y,   p_neck.z + 0.48)),
        "tail_base":  p_tail,
        "tail_tip":   p_tail_e,

        "l_shoulder": om_retarget.get_posed_bone_world(arm_src, "LArm1"),
        "l_elbow":    om_retarget.get_posed_bone_world(arm_src, "LArm3"),
        "l_wrist":    om_retarget.get_posed_bone_world(arm_src, "LHand"),
        "l_hand_end": om_retarget.get_posed_bone_world(arm_src, "LM2"),

        "r_shoulder": om_retarget.get_posed_bone_world(arm_src, "RArm1"),
        "r_elbow":    om_retarget.get_posed_bone_world(arm_src, "RArm3"),
        "r_wrist":    om_retarget.get_posed_bone_world(arm_src, "RHand"),
        "r_hand_end": om_retarget.get_posed_bone_world(arm_src, "RM2"),

        "l_hip":      p_lhip,
        "l_knee":     om_retarget.get_posed_bone_world(arm_src, "LLeg3"),
        "l_ankle":    om_retarget.get_posed_bone_world(arm_src, "LFoot"),
        "l_toe":      om_retarget.get_posed_bone_world(arm_src, "LFoot") + Vector((0.0, -0.22, -0.09)),

        "r_hip":      p_rhip,
        "r_knee":     om_retarget.get_posed_bone_world(arm_src, "RLeg3"),
        "r_ankle":    om_retarget.get_posed_bone_world(arm_src, "RFoot"),
        "r_toe":      om_retarget.get_posed_bone_world(arm_src, "RFoot") + Vector((0.0, -0.22, -0.09)),
    }

    bpy.ops.object.mode_set(mode='OBJECT')
    om_retarget.bake_pose_into_meshes(arm_src, meshes)
    bpy.data.objects.remove(arm_src, do_unlink=True)

    # Apply true long-legged, slim-torso, sleek-headed Modern Sonic proportions (06/Generations refs!)
    apply_authentic_modern_sonic_proportions(meshes, joints_raw)

    # Rich warm sunburst Modern Super Gold fur
    fur_img = bpy.data.images.get("fur")
    if fur_img:
        om_retarget.recolor_blue_fur_to_super_yellow(
            fur_img,
            target_rgb=(1.00, 0.87, 0.16),
            shadow_rgb=(0.84, 0.58, 0.05),
        )

    # Bright snow-white gloves & double-rolled socks
    acc_img = bpy.data.images.get("acc")
    if acc_img:
        w, h = acc_img.size[0], acc_img.size[1]
        px = np.array(acc_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        red_m = np.clip(((r - np.maximum(g, b)) - 0.18) / 0.16, 0.0, 1.0) * np.clip((0.55 - g) / 0.20, 0.0, 1.0)
        wht_m = np.clip((lum - 0.45) / 0.18, 0.0, 1.0) * (1.0 - red_m)
        px[:, :, 0] = px[:, :, 0] * (1.0 - wht_m) + np.clip(lum * 1.10 + 0.05, 0.0, 1.0) * wht_m
        px[:, :, 1] = px[:, :, 1] * (1.0 - wht_m) + np.clip(lum * 1.10 + 0.05, 0.0, 1.0) * wht_m
        px[:, :, 2] = px[:, :, 2] * (1.0 - wht_m) + np.clip(lum * 1.12 + 0.05, 0.0, 1.0) * wht_m
        acc_img.pixels.foreach_set(px.ravel())
        acc_img.pack()

    for m in bpy.data.materials:
        if not m.use_nodes:
            continue
        bsdf = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if bsdf:
            bsdf.inputs['Metallic'].default_value = 0.0
            if m.name == "Eyes":
                bsdf.inputs['Roughness'].default_value = 0.14
            elif m.name == "Accessories":
                bsdf.inputs['Roughness'].default_value = 0.34
            else:
                bsdf.inputs['Roughness'].default_value = 0.46

    # Tall agile Modern Super Sonic height = 5.20 studs!
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=5.20)

    sonic_mesh = next((m for m in meshes if "sonic" in m.name.lower()), meshes[0])
    add_modern_ruby_super_eyes(sonic_mesh)

    boots_mesh = next((m for m in meshes if "boots" in m.name.lower()), meshes[0])
    extras = add_modern_shoes_and_framed_buckles(boots_mesh)

    joined_src = core.join_objects(meshes, "ModernSpeedster_Src")
    om_retarget.remap_vertex_groups_to_r15(joined_src, SONIC_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(joined_src, target_tris=14000)

    mesh_obj = core.join_objects([joined_src] + extras, "ModernSpeedster_Super_Mesh")
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_ModernSpeedster_Super", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_ModernSpeedster_Super", tex_size=1024, ao_mix=0.20)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_ModernSpeedster_Super")

    check_png = os.path.join(RENDER_DIR, "check_v5_ModernSpeedster_Super.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=ring_boost_pose, height_center=2.55, ortho_scale=23.2)
    print("DONE ModernSpeedster_Super v5.7:", info)


if __name__ == "__main__":
    main()
