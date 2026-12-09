"""
Build Batch 2 Models 1 & 2 (Speedster GamePass Super Skins — Ref 2.1 center & right):
  1. CHOSEN_v5_Speedster_Hyper — Radiant Hyper Classic Sonic (pearlescent snow-white fur w/
     subtle icy iridescent shadow sheen, peach muzzle/belly/arms, ALL-WHITE boots with
     3D platinum-crystal buckles, energetic wide-swept quills + subtle cheek speed-tufts!)
  2. CHOSEN_v5_Speedster_Dark  — Dark Super Classic Sonic (obsidian void-black fur w/
     dark-indigo rim sheen, dark espresso-charcoal muzzle/belly/arms, BLAZING PURE-WHITE
     BLANK EYES with zero pupils, sharp jagged flared quills + cheek/shoulder tufts,
     crisp white gloves & vivid crimson/white boots with 3D dark-gold buckles!)
Both export as 17-bone Roblox Skinned R15 + Tail rigs with ONE unified 1024x1024 PBR!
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


def add_shoe_buckles(boots_mesh, mat_buckle, prefix: str):
    """Seat crisp 3D beveled buckles flush on the outer midfoot strap of both boots."""
    boot_pts = [Vector(v.co) for v in boots_mesh.data.vertices if v.co.z < 0.58]
    max_x = max(p.x for p in boot_pts)
    min_y = min(p.y for p in boot_pts)
    max_y = max(p.y for p in boot_pts)
    mid_y = min_y * 0.45 + max_y * 0.55

    buckles = []
    for sx, bone_name, tag in ((1.0, "LeftFoot", "L"), (-1.0, "RightFoot", "R")):
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.18, segments=2, affect='EDGES')
        bx = sx * (max_x - 0.03)
        bz = 0.24
        m_scale = Matrix.Diagonal((0.075, 0.21, 0.18, 1.0))
        m_rot = Euler((0.0, math.radians(-12 * sx), math.radians(-8 * sx)), 'XYZ').to_matrix().to_4x4()
        m_loc = Matrix.Translation(Vector((bx, mid_y, bz)))
        bmesh.ops.transform(bm, matrix=m_loc @ m_rot @ m_scale, verts=bm.verts)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        mesh_b = bpy.data.meshes.new(f"{prefix}_Buckle_{tag}")
        bm.to_mesh(mesh_b)
        bm.free()
        obj_b = bpy.data.objects.new(f"{prefix}_Buckle_{tag}", mesh_b)
        core.link_obj(obj_b)
        core.set_smooth(obj_b)
        core.assign_material(obj_b, mat_buckle)
        vg = obj_b.vertex_groups.new(name=bone_name)
        vg.add(list(range(len(obj_b.data.vertices))), 1.0, 'REPLACE')
        buckles.append(obj_b)
    return buckles


def hyper_kick_pose(arm_obj):
    """Energetic Hyper Sonic floating kick / dash pose (inspired by Ref 2.1 center!)."""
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
        pb_root.location = Vector((0.0, 0.0, 0.34))
    rot("LowerTorso", 12, -10, 6)
    rot("UpperTorso", -8, 18, -4)
    rot("Head", -6, -12, 4)

    rot("LeftUpperArm", -18, 0, -42)
    rot("LeftLowerArm", -28, 0, 10)
    rot("RightUpperArm", 24, 0, 32)
    rot("RightLowerArm", -54, 0, -14)

    rot("LeftUpperLeg", -58, 0, -12)
    rot("LeftLowerLeg", 14, 0, 0)
    rot("LeftFoot", -12, 0, 0)
    rot("RightUpperLeg", 18, 0, 6)
    rot("RightLowerLeg", 46, 0, 0)
    rot("RightFoot", 26, 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')


def dark_wrath_pose(arm_obj):
    """Fierce Dark Super Sonic hovering wrath pose (clenched fists, tense predatory lean!)."""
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
        pb_root.location = Vector((0.0, 0.0, 0.30))
    rot("LowerTorso", -10, 0, 0)
    rot("UpperTorso", -12, 8, 0)
    rot("Head", 18, -8, 0)

    rot("LeftUpperArm", -18, 0, -34)
    rot("LeftLowerArm", -52, 0, 22)
    rot("RightUpperArm", -18, 0, 34)
    rot("RightLowerArm", -52, 0, -22)

    rot("LeftUpperLeg", 16, 0, -8)
    rot("LeftLowerLeg", 30, 0, 0)
    rot("LeftFoot", 28, 0, 0)
    rot("RightUpperLeg", -12, 0, 8)
    rot("RightLowerLeg", 48, 0, 0)
    rot("RightFoot", 26, 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')


def build_variant(mode: str):
    """Build either 'Hyper' or 'Dark' Speedster GamePass Super variant."""
    is_hyper = (mode == "Hyper")
    name = "CHOSEN_v5_Speedster_Hyper" if is_hyper else "CHOSEN_v5_Speedster_Dark"
    target_h = 4.42 if is_hyper else 4.46

    arm_src, meshes = om_retarget.load_om_scene(
        OM_SONIC_BLEND,
        keep_meshes=["sonic.smd", "boots.smd"],
    )

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Distinct Super quill flare: Hyper = wide radiant energetic sweep; Dark = jagged furious upward spikes!
    if is_hyper:
        om_retarget.pose_bone_world(arm_src, "TopQuill",     rot_world_deg=(22.0, 0.0, 0.0), scale=(0.98, 1.16, 1.18))
        om_retarget.pose_bone_world(arm_src, "MiddleQuill",  rot_world_deg=(36.0, 0.0, 0.0), scale=(0.98, 1.18, 1.15))
        om_retarget.pose_bone_world(arm_src, "MiddleQuills", rot_world_deg=(38.0, 0.0, 0.0), scale=(1.02, 1.16, 1.14))
        om_retarget.pose_bone_world(arm_src, "BottomQuills", rot_world_deg=(30.0, 0.0, 0.0), scale=(1.00, 1.12, 1.10))
    else:
        om_retarget.pose_bone_world(arm_src, "TopQuill",     rot_world_deg=(26.0, 0.0, 0.0), scale=(0.92, 1.22, 1.24))
        om_retarget.pose_bone_world(arm_src, "MiddleQuill",  rot_world_deg=(40.0, 0.0, 0.0), scale=(0.92, 1.22, 1.18))
        om_retarget.pose_bone_world(arm_src, "MiddleQuills", rot_world_deg=(42.0, 0.0, 0.0), scale=(0.96, 1.20, 1.16))
        om_retarget.pose_bone_world(arm_src, "BottomQuills", rot_world_deg=(34.0, 0.0, 0.0), scale=(0.95, 1.16, 1.12))

    # Clean relaxed downward Roblox R15 A-pose arms
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  18.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -6.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    for fb in ("LM1", "LI1", "LP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 22.0 if not is_hyper else 18.0, -14.0))
    for fb in ("LM2", "LI2", "LP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 26.0 if not is_hyper else 22.0, -12.0))

    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -18.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  6.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
    for fb in ("RM1", "RI1", "RP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -22.0 if not is_hyper else -18.0, 14.0))
    for fb in ("RM2", "RI2", "RP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -26.0 if not is_hyper else -22.0, 12.0))

    # Clean separated stance (negative +Y on LeftLeg spreads legs cleanly apart!)
    om_retarget.pose_bone_world(arm_src, "LLeg1", rot_world_deg=(0.0, -4.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LLeg3", rot_world_deg=(0.0,  2.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "LFoot", rot_world_deg=(0.0,  1.5,  8.0))
    om_retarget.pose_bone_world(arm_src, "RLeg1", rot_world_deg=(0.0,  4.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RLeg3", rot_world_deg=(0.0, -2.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "RFoot", rot_world_deg=(0.0, -1.5, -8.0))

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

    # Recolor textures cleanly for Hyper (Ref 2.1 center) or Dark (Ref 2.1 right)!
    fur_img = bpy.data.images.get("fur")
    if fur_img:
        if is_hyper:
            # Radiant pearlescent diamond-white fur with soft cool iridescent ice-cyan shadows!
            om_retarget.recolor_blue_fur_to_super_yellow(
                fur_img,
                target_rgb=(0.99, 0.995, 1.00),
                shadow_rgb=(0.76, 0.84, 0.96),
            )
        else:
            # Dark Super: jet-obsidian fur (w/ subtle dark-indigo shading) + dark espresso-charcoal skin!
            w, h = fur_img.size[0], fur_img.size[1]
            px = np.array(fur_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
            r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]

            blue_excess = b - np.maximum(r, g * 0.92)
            blue_m = np.clip((blue_excess - 0.02) / 0.10, 0.0, 1.0)
            dark_blue = np.clip(((b - r) - 0.015) / 0.06, 0.0, 1.0) * np.clip((0.35 - r) / 0.25, 0.0, 1.0)
            blue_m = np.maximum(blue_m, dark_blue)

            # Peach skin mask (muzzle, belly, arms, inner ears -> dark charcoal-espresso like Ref 2.1 right!)
            skin_m = (1.0 - blue_m) * np.clip(((r - b) - 0.05) / 0.14, 0.0, 1.0)
            lum_f = np.clip(0.18 * r + 0.42 * g + 0.85 * b, 0.0, 1.0)
            lum_s = np.clip(0.35 * r + 0.45 * g + 0.20 * b, 0.0, 1.0)

            # Obsidian-charcoal fur with deep cool-indigo edge shading so quills read cleanly!
            fr = 0.012 + 0.040 * lum_f
            fg = 0.014 + 0.044 * lum_f
            fb = 0.024 + 0.072 * lum_f

            # Dark smoky espresso-brown skin (Ref 2.1 right!)
            sr = 0.075 + 0.165 * lum_s
            sg = 0.052 + 0.115 * lum_s
            sb = 0.038 + 0.082 * lum_s

            px[:, :, 0] = r * (1.0 - blue_m - skin_m) + fr * blue_m + sr * skin_m
            px[:, :, 1] = g * (1.0 - blue_m - skin_m) + fg * blue_m + sg * skin_m
            px[:, :, 2] = b * (1.0 - blue_m - skin_m) + fb * blue_m + sb * skin_m
            fur_img.pixels.foreach_set(px.ravel())
            fur_img.pack()

    acc_img = bpy.data.images.get("acc")
    if acc_img:
        w, h = acc_img.size[0], acc_img.size[1]
        px = np.array(acc_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        red_m = np.clip(((r - np.maximum(g, b)) - 0.18) / 0.16, 0.0, 1.0) * np.clip((0.55 - g) / 0.20, 0.0, 1.0)
        if is_hyper:
            # ALL-WHITE gleaming boots + gloves (Ref 2.1 center!) with subtle cool platinum sole & strap shading
            wht = np.clip(0.84 + 0.16 * lum, 0.0, 1.0)
            px[:, :, 0] = r * (1.0 - red_m) + (wht * 0.96) * red_m
            px[:, :, 1] = g * (1.0 - red_m) + (wht * 0.98) * red_m
            px[:, :, 2] = b * (1.0 - red_m) + (wht * 1.00) * red_m
            # Also brighten stray specks on straps/gloves into crisp pure diamond-white!
            bright_m = np.clip((lum - 0.45) / 0.20, 0.0, 1.0) * (1.0 - red_m)
            px[:, :, 0] = px[:, :, 0] * (1.0 - bright_m) + np.clip(lum * 1.12 + 0.06, 0.0, 1.0) * bright_m
            px[:, :, 1] = px[:, :, 1] * (1.0 - bright_m) + np.clip(lum * 1.14 + 0.06, 0.0, 1.0) * bright_m
            px[:, :, 2] = px[:, :, 2] * (1.0 - bright_m) + np.clip(lum * 1.16 + 0.08, 0.0, 1.0) * bright_m
        else:
            # Vivid crimson-red boots + razor-clean stark white gloves & straps (Ref 2.1 right!)
            px[:, :, 0] = r * (1.0 - red_m) + np.clip(r * 1.20 + 0.06, 0.0, 1.0) * red_m
            px[:, :, 1] = g * (1.0 - red_m) + (g * 0.38) * red_m
            px[:, :, 2] = b * (1.0 - red_m) + (b * 0.38) * red_m
            wht_m = np.clip((lum - 0.48) / 0.18, 0.0, 1.0) * (1.0 - red_m)
            px[:, :, 0] = px[:, :, 0] * (1.0 - wht_m) + np.clip(lum * 1.10 + 0.05, 0.0, 1.0) * wht_m
            px[:, :, 1] = px[:, :, 1] * (1.0 - wht_m) + np.clip(lum * 1.10 + 0.05, 0.0, 1.0) * wht_m
            px[:, :, 2] = px[:, :, 2] * (1.0 - wht_m) + np.clip(lum * 1.12 + 0.05, 0.0, 1.0) * wht_m
        acc_img.pixels.foreach_set(px.ravel())
        acc_img.pack()

    # Materials & Eyes: Hyper = glossy icy-bright eyes; Dark = BLAZING BLANK PURE-WHITE EYES (no pupils!)
    for m in bpy.data.materials:
        if not m.use_nodes:
            continue
        nt = m.node_tree
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if not bsdf:
            continue
        bsdf.inputs['Metallic'].default_value = 0.0
        if m.name == "Eyes":
            if not is_hyper:
                # Pure blazing blank white wrathful eyes (matching Ref 2.1 right 100%!)
                for lk in list(bsdf.inputs['Base Color'].links):
                    nt.links.remove(lk)
                bsdf.inputs['Base Color'].default_value = (1.0, 1.0, 1.0, 1.0)
                bsdf.inputs['Roughness'].default_value = 0.06
            else:
                bsdf.inputs['Roughness'].default_value = 0.14
        elif m.name == "Accessories":
            bsdf.inputs['Roughness'].default_value = 0.34 if is_hyper else 0.42
        else:
            bsdf.inputs['Roughness'].default_value = 0.46 if is_hyper else 0.52

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=target_h)

    boots_mesh = next((m for m in meshes if "boots" in m.name.lower()), meshes[0])
    # Wipe any stray UV red specks on Dark's white shoe strap using crisp 3D shoe band shader!
    if not is_hyper:
        bpts = [Vector(v.co) for v in boots_mesh.data.vertices if v.co.z < 0.56]
        mid_y = min(p.y for p in bpts) * 0.45 + max(p.y for p in bpts) * 0.55
        acc_mat = bpy.data.materials.get("Accessories")
        if acc_mat and acc_mat.use_nodes:
            nt = acc_mat.node_tree
            bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
            if bsdf and bsdf.inputs['Base Color'].is_linked:
                orig = bsdf.inputs['Base Color'].links[0].from_socket
                geom = nt.nodes.new('ShaderNodeNewGeometry')
                sep = nt.nodes.new('ShaderNodeSeparateXYZ')
                nt.links.new(geom.outputs['Position'], sep.inputs['Vector'])

                z_lo = nt.nodes.new('ShaderNodeMapRange'); z_lo.clamp = True
                z_lo.inputs['From Min'].default_value = 0.085; z_lo.inputs['From Max'].default_value = 0.115
                nt.links.new(sep.outputs['Z'], z_lo.inputs['Value'])
                z_hi = nt.nodes.new('ShaderNodeMapRange'); z_hi.clamp = True
                z_hi.inputs['From Min'].default_value = 0.44; z_hi.inputs['From Max'].default_value = 0.48
                z_hi.inputs['To Min'].default_value = 1.0; z_hi.inputs['To Max'].default_value = 0.0
                nt.links.new(sep.outputs['Z'], z_hi.inputs['Value'])
                z_shoe = nt.nodes.new('ShaderNodeMath'); z_shoe.operation = 'MULTIPLY'
                nt.links.new(z_lo.outputs['Result'], z_shoe.inputs[0])
                nt.links.new(z_hi.outputs['Result'], z_shoe.inputs[1])

                y_a = nt.nodes.new('ShaderNodeMapRange'); y_a.clamp = True
                y_a.inputs['From Min'].default_value = mid_y - 0.175; y_a.inputs['From Max'].default_value = mid_y - 0.145
                nt.links.new(sep.outputs['Y'], y_a.inputs['Value'])
                y_b = nt.nodes.new('ShaderNodeMapRange'); y_b.clamp = True
                y_b.inputs['From Min'].default_value = mid_y + 0.145; y_b.inputs['From Max'].default_value = mid_y + 0.175
                y_b.inputs['To Min'].default_value = 1.0; y_b.inputs['To Max'].default_value = 0.0
                nt.links.new(sep.outputs['Y'], y_b.inputs['Value'])
                strap = nt.nodes.new('ShaderNodeMath'); strap.operation = 'MULTIPLY'
                nt.links.new(y_a.outputs['Result'], strap.inputs[0])
                nt.links.new(y_b.outputs['Result'], strap.inputs[1])

                shoe_col = nt.nodes.new('ShaderNodeMix'); shoe_col.data_type = 'RGBA'
                shoe_col.inputs['A'].default_value = (0.86, 0.03, 0.04, 1.0)
                shoe_col.inputs['B'].default_value = (0.97, 0.97, 0.99, 1.0)
                nt.links.new(strap.outputs['Value'], shoe_col.inputs['Factor'])

                final_mix = nt.nodes.new('ShaderNodeMix'); final_mix.data_type = 'RGBA'
                nt.links.new(z_shoe.outputs['Value'], final_mix.inputs['Factor'])
                nt.links.new(orig, final_mix.inputs['A'])
                nt.links.new(shoe_col.outputs['Result'], final_mix.inputs['B'])
                nt.links.new(final_mix.outputs['Result'], bsdf.inputs['Base Color'])
    if is_hyper:
        mat_bk = core.make_ao_shader_material("HS_PlatinumBuckle", base_rgb=(0.82, 0.94, 1.00), ao_rgb=(0.42, 0.62, 0.85), roughness=0.14, metallic=0.45)
        mat_tuft = core.make_ao_shader_material("HS_Tuft", base_rgb=(0.98, 0.99, 1.00), ao_rgb=(0.74, 0.84, 0.96), roughness=0.46, noise_strength=0.10)
    else:
        mat_bk = core.make_ao_shader_material("DS_ObsidianGoldBuckle", base_rgb=(0.92, 0.72, 0.16), ao_rgb=(0.35, 0.22, 0.04), roughness=0.22, metallic=0.45)
        mat_tuft = core.make_ao_shader_material("DS_Tuft", base_rgb=(0.032, 0.036, 0.056), ao_rgb=(0.010, 0.012, 0.024), roughness=0.52, noise_strength=0.18)

    extras = add_shoe_buckles(boots_mesh, mat_bk, "HS" if is_hyper else "DS")

    # Signature CHOSEN.EXE cheek speed-tufts (sleek & cohesive!)
    neck = joints["neck"]
    for sx, tag in ((1.0, "L"), (-1.0, "R")):
        extras.append(core.make_fur_tuft_cluster(
            f"{mode}_CheekTuft_{tag}",
            anchor_pos=(sx * 0.58, -0.14, neck.z + 0.34),
            out_dir=(sx * 0.92, 0.15, -0.16),
            bone_name="Head",
            count=2, length=0.22 if is_hyper else 0.26, radius=0.048, spread_deg=22.0, mat=mat_tuft,
        ))
        if not is_hyper:
            sh = joints["l_shoulder" if sx > 0 else "r_shoulder"]
            extras.append(core.make_fur_tuft_cluster(
                f"Dark_ShTuft_{tag}",
                anchor_pos=sh + Vector((-sx * 0.05, 0.05, 0.06)),
                out_dir=(sx * 0.72, 0.32, 0.45),
                bone_name="UpperTorso",
                count=2, length=0.22, radius=0.046, spread_deg=24.0, mat=mat_tuft,
            ))

    joined_src = core.join_objects(meshes, f"{mode}_Src")
    om_retarget.remap_vertex_groups_to_r15(joined_src, SONIC_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(joined_src, target_tris=13400)

    mesh_obj = core.join_objects([joined_src] + extras, f"Speedster_{mode}_Mesh")
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature(name, joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, name, tex_size=1024, ao_mix=0.14 if is_hyper else 0.22)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, name)

    check_png = os.path.join(RENDER_DIR, f"check_v5_Speedster_{mode}.png")
    core.render_check_sheet(
        arm_obj, mesh_obj, check_png,
        pose_fn=hyper_kick_pose if is_hyper else dark_wrath_pose,
        height_center=2.18,
    )
    print(f"DONE {name}:", info)


def main():
    build_variant("Hyper")
    build_variant("Dark")


if __name__ == "__main__":
    main()
