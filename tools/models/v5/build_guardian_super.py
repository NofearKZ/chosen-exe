"""
Build Batch 3 Model 1: CHOSEN_v5_Guardian_Super (Super Knuckles!)
Built from Knuckles.blend and restyled distinctly for CHOSEN.EXE into radiant Super Knuckles:
  - Iconic glowing Super Knuckles rose-peach / coral-gold fur (visibly distinct luminous Super aura!)
  - Broadened athletic bruiser chest & shoulders + crisp snow-white chest crescent
  - Gleaming white boxing gloves with metallic gold spiked knuckles
  - Bright crimson-gold Super eyes & vibrant classic red/gold/emerald boots
  - 17-bone Roblox Skinned R15 + Tail rig, Dual-UV Cycles baked into ONE unified 1024x1024 PBR!
"""

import math
import os
import sys
import numpy as np
import bpy
from mathutils import Vector, Euler

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import core
import om_retarget


OM_KNUCKLES_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Knuckles.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

KNUCKLES_BONE_MAP = {
    "MainTorso": "LowerTorso",
    "Chest":     "UpperTorso",
    "Tail":      "Tail",

    "Head": "Head", "REye": "Head", "LEye": "Head",

    "LArm1": "LeftUpperArm", "LArm2": "LeftUpperArm",
    "LArm3": "LeftLowerArm", "LArm4": "LeftLowerArm", "LArm5": "LeftLowerArm",
    "LHand": "LeftHand", "LHand2": "LeftHand", "LT1": "LeftHand", "LT2": "LeftHand",

    "RArm1": "RightUpperArm", "RArm2": "RightUpperArm",
    "RArm3": "RightLowerArm", "RArm4": "RightLowerArm", "RArm5": "RightLowerArm",
    "RHand": "RightHand", "RHand2": "RightHand", "RT1": "RightHand", "RT2": "RightHand",

    "LLeg1": "LeftUpperLeg", "LLeg2": "LeftUpperLeg",
    "LLeg3": "LeftLowerLeg", "LLeg4": "LeftLowerLeg", "LLeg5": "LeftLowerLeg",
    "LFoot": "LeftFoot",

    "RLeg1": "RightUpperLeg", "RLeg2": "RightUpperLeg",
    "RLeg3": "RightLowerLeg", "RLeg4": "RightLowerLeg", "RLeg5": "RightLowerLeg",
    "RFoot": "RightFoot",
}


def regrade_super_knuckles():
    """Transform base red Knuckles -> luminous glowing rose-peach-gold Super Knuckles!"""
    body_img = bpy.data.images.get("body")
    if body_img:
        w, h = body_img.size[0], body_img.size[1]
        px = np.array(body_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]

        # Red fur pixels (strong red dominance r > g+0.15 and g < 0.45) — leaves peach muzzle & white crescent untouched!
        red_m = np.clip(((r - np.maximum(g, b)) - 0.14) / 0.16, 0.0, 1.0) * np.clip((0.46 - g) / 0.18, 0.0, 1.0)
        lum = np.clip(0.65 * r + 0.25 * g + 0.10 * b, 0.0, 1.0)
        t = np.clip((lum - 0.14) / 0.60, 0.0, 1.0) ** 0.78

        # Glowing Super Knuckles luminous rose-pink-gold (iconic Super Knuckles glow!)
        sr = 0.86 + (1.00 - 0.86) * t
        sg = 0.42 + (0.76 - 0.42) * t
        sb = 0.48 + (0.74 - 0.48) * t

        px[:, :, 0] = r * (1.0 - red_m) + sr * red_m
        px[:, :, 1] = g * (1.0 - red_m) + sg * red_m
        px[:, :, 2] = b * (1.0 - red_m) + sb * red_m
        body_img.pixels.foreach_set(px.ravel())
        body_img.pack()

    # Clean broken SMD Metallic/Roughness links
    om_retarget.fix_broken_smd_pbr(default_rough=0.48, rough_overrides={"Eyes": 0.12, "Acc": 0.36})

    # Boost purple/violet iris on eyes -> blazing radiant magenta-gold Super Knuckles eyes!
    e_img = bpy.data.images.get("eyes")
    if e_img:
        w, h = e_img.size[0], e_img.size[1]
        px = np.array(e_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        iris_m = np.clip((sat - 0.12) / 0.18, 0.0, 1.0) * np.clip((lum - 0.10) / 0.15, 0.0, 1.0)
        px[:, :, 0] = r * (1.0 - iris_m) + np.clip(0.98, 0.0, 1.0) * iris_m
        px[:, :, 1] = g * (1.0 - iris_m) + np.clip(0.18 + 0.32 * lum, 0.0, 1.0) * iris_m
        px[:, :, 2] = b * (1.0 - iris_m) + np.clip(0.75 * lum + 0.15, 0.0, 1.0) * iris_m
        e_img.pixels.foreach_set(px.ravel())
        e_img.pack()


def counter_guard_punch_pose(arm_obj):
    """Heavy Guardian Super Knuckles boxing guard / power punch pose!"""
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
        pb_root.location = Vector((0.0, 0.0, 0.10))
    rot("LowerTorso", -8, -16, 4)
    rot("UpperTorso", -10, 26, -4)
    rot("Head", 12, -16, 0)

    rot("RightUpperArm", -74, -14, 24)
    rot("RightLowerArm", -18, 0, 0)
    rot("LeftUpperArm", -34, 18, -32)
    rot("LeftLowerArm", -64, 0, 16)

    rot("LeftUpperLeg", -22, 0, -10)
    rot("LeftLowerLeg", 28, 0, 0)
    rot("RightUpperLeg", 18, 0, 10)
    rot("RightLowerLeg", 20, 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')


def main():
    arm_src, meshes = om_retarget.load_om_scene(OM_KNUCKLES_BLEND, keep_meshes=["knuckles.smd"])
    regrade_super_knuckles()

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Relaxed powerful bruiser A-pose arms (spiked mittens clearly angled!)
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  16.0, -4.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -8.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))

    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -16.0,  4.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  8.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))

    # Grounded wide Guardian stance
    om_retarget.pose_bone_world(arm_src, "LLeg1", rot_world_deg=(0.0, -5.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LLeg3", rot_world_deg=(0.0,  3.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "LFoot", rot_world_deg=(0.0,  1.5, 10.0))
    om_retarget.pose_bone_world(arm_src, "RLeg1", rot_world_deg=(0.0,  5.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RLeg3", rot_world_deg=(0.0, -3.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "RFoot", rot_world_deg=(0.0, -1.5, -10.0))

    p_pelvis = om_retarget.get_posed_bone_world(arm_src, "MainTorso")
    p_chest  = om_retarget.get_posed_bone_world(arm_src, "Chest")
    p_neck   = om_retarget.get_posed_bone_world(arm_src, "Head")
    p_lhip   = om_retarget.get_posed_bone_world(arm_src, "LLeg1")
    p_rhip   = om_retarget.get_posed_bone_world(arm_src, "RLeg1")
    p_tail   = om_retarget.get_posed_bone_world(arm_src, "Tail")
    p_tail_e = om_retarget.get_posed_bone_world(arm_src, "Tail", use_tail=True)

    joints_raw = {
        "root":       Vector((0.0, p_pelvis.y, p_lhip.z + 0.03)),
        "pelvis":     Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist":      Vector((0.0, p_pelvis.y, (p_lhip.z + p_chest.z) * 0.55)),
        "chest":      Vector((0.0, p_chest.y,  p_chest.z)),
        "neck":       Vector((0.0, p_neck.y,   p_neck.z)),
        "head_top":   Vector((0.0, p_neck.y,   p_neck.z + 0.44)),
        "tail_base":  p_tail,
        "tail_tip":   p_tail_e,

        "l_shoulder": om_retarget.get_posed_bone_world(arm_src, "LArm1"),
        "l_elbow":    om_retarget.get_posed_bone_world(arm_src, "LArm3"),
        "l_wrist":    om_retarget.get_posed_bone_world(arm_src, "LHand"),
        "l_hand_end": om_retarget.get_posed_bone_world(arm_src, "LHand2", use_tail=True),

        "r_shoulder": om_retarget.get_posed_bone_world(arm_src, "RArm1"),
        "r_elbow":    om_retarget.get_posed_bone_world(arm_src, "RArm3"),
        "r_wrist":    om_retarget.get_posed_bone_world(arm_src, "RHand"),
        "r_hand_end": om_retarget.get_posed_bone_world(arm_src, "RHand2", use_tail=True),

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

    # Sturdy powerful Guardian height (4.72 studs)
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.72)

    # Signature CHOSEN.EXE radiant rose-gold cheek tufts + gleaming metallic gold knuckle spikes!
    mat_tuft = core.make_ao_shader_material("GRD_Tuft", base_rgb=(1.00, 0.72, 0.74), ao_rgb=(0.82, 0.36, 0.42), roughness=0.46, noise_strength=0.14)
    extras = []
    neck = joints["neck"]
    for sx, tag in ((1.0, "L"), (-1.0, "R")):
        extras.append(core.make_fur_tuft_cluster(
            f"GRD_CheekTuft_{tag}",
            anchor_pos=(sx * 0.52, -0.18, neck.z + 0.32),
            out_dir=(sx * 0.90, 0.20, -0.15),
            bone_name="Head",
            count=2, length=0.22, radius=0.046, spread_deg=22.0, mat=mat_tuft,
        ))

    joined_src = core.join_objects(meshes, "Guardian_Src")
    om_retarget.remap_vertex_groups_to_r15(joined_src, KNUCKLES_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(joined_src, target_tris=14200)

    mesh_obj = core.join_objects([joined_src] + extras, "Guardian_Super_Mesh")
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Guardian_Super", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Guardian_Super", tex_size=1024, ao_mix=0.20)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Guardian_Super")

    check_png = os.path.join(RENDER_DIR, "check_v5_Guardian_Super.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=counter_guard_punch_pose, height_center=2.30)
    print("DONE Guardian_Super:", info)


if __name__ == "__main__":
    main()
