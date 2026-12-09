"""
Build Batch 3 Model 4: CHOSEN_v5_Rabbit_Super (Super Cream!)
Built from Cream remodel.blend (cream.smd + cream2.smd + cream3.smd) and restyled
for CHOSEN.EXE into radiant Super Cream:
  - Luminous warm sunlit cream-gold / glowing vanilla-gold fur + radiant golden-apricot ear/brow markings
  - Bright golden-orange & radiant sky-blue bow dress + crisp white gloves & golden-trimmed shoes
  - Gently lifted dynamic glide ears mapped to LIVE EarL & EarR bones (18-bone R15 + EarL + EarR!)
  - Bright warm amber-gold Super eyes, compact agile height 4.05 studs,
    Dual-UV Cycles GPU baked into ONE unified 1024x1024 PBR material!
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


OM_CREAM_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Cream remodel.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

CREAM_BONE_MAP = {
    "MainBody": "__SPLIT_TORSO__",
    "Head":     "Head",
    "REye":     "Head",
    "LEye":     "Head",

    "LEar1": "EarL", "LEar2": "EarL", "LEar3": "EarL", "LEar4": "EarL", "LEar5": "EarL", "LEar6": "EarL",
    "REar1": "EarR", "REar2": "EarR", "REar3": "EarR", "REar4": "EarR", "REar5": "EarR", "REar6": "EarR",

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
    "LLeg3": "LeftLowerLeg", "LLeg4": "LeftLowerLeg",
    "LFoot": "LeftFoot",

    "RLeg1": "RightUpperLeg", "RLeg2": "RightUpperLeg",
    "RLeg3": "RightLowerLeg", "RLeg4": "RightLowerLeg",
    "RFoot": "RightFoot",
}


def regrade_super_cream():
    """Transform base Cream -> radiant sunlit vanilla-gold & bright golden-apricot Super Cream!"""
    body_img = bpy.data.images.get("body")
    if body_img:
        w, h = body_img.size[0], body_img.size[1]
        px = np.array(body_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        lum = 0.299 * r + 0.587 * g + 0.114 * b

        # Cream-beige main fur -> brighter luminous sunlit cream-gold!
        cream_m = np.clip((lum - 0.35) / 0.25, 0.0, 1.0) * np.clip((0.35 - (r - b)) / 0.20, 0.0, 1.0)
        # Orange-brown ear/brow patches -> radiant glowing golden-amber!
        patch_m = np.clip(((r - b) - 0.20) / 0.18, 0.0, 1.0) * np.clip((lum - 0.12) / 0.15, 0.0, 1.0)

        px[:, :, 0] = r * (1.0 - cream_m) + np.clip(r * 1.06 + 0.06, 0.0, 1.0) * cream_m
        px[:, :, 1] = g * (1.0 - cream_m) + np.clip(g * 1.04 + 0.04, 0.0, 1.0) * cream_m
        px[:, :, 2] = b * (1.0 - cream_m) + np.clip(b * 0.80, 0.0, 1.0) * cream_m

        px[:, :, 0] = px[:, :, 0] * (1.0 - patch_m) + np.clip(r * 1.16 + 0.08, 0.0, 1.0) * patch_m
        px[:, :, 1] = px[:, :, 1] * (1.0 - patch_m) + np.clip(g * 1.24 + 0.06, 0.0, 1.0) * patch_m
        px[:, :, 2] = px[:, :, 2] * (1.0 - patch_m) + (b * 0.65) * patch_m
        body_img.pixels.foreach_set(px.ravel())
        body_img.pack()

    # Brighten dress/bow slightly into radiant golden-tangerine & vivid sky-cyan!
    cl_img = bpy.data.images.get("clothes")
    if cl_img:
        w, h = cl_img.size[0], cl_img.size[1]
        px = np.array(cl_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        orange_m = np.clip(((r - b) - 0.16) / 0.18, 0.0, 1.0)
        px[:, :, 0] = r * (1.0 - orange_m) + np.clip(r * 1.12 + 0.06, 0.0, 1.0) * orange_m
        px[:, :, 1] = g * (1.0 - orange_m) + np.clip(g * 1.18 + 0.04, 0.0, 1.0) * orange_m
        px[:, :, 2] = b * (1.0 - orange_m) + (b * 0.72) * orange_m
        cl_img.pixels.foreach_set(px.ravel())
        cl_img.pack()

    om_retarget.fix_broken_smd_pbr(default_rough=0.46, rough_overrides={"Eyes": 0.12, "Clothes": 0.38})


def ear_glide_heal_pose(arm_obj):
    """Joyful Super Cream floating ear-flap hover / heal-pulse pose (ears lifted wide!)."""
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
        pb_root.location = Vector((0.0, 0.0, 0.36))
    rot("LowerTorso", 8, 0, -4)
    rot("UpperTorso", -6, 8, 4)
    rot("Head", -4, -8, 6)

    # Flapping rabbit glide ears flared outward & upward!
    rot("EarL", 16, 48, 12)
    rot("EarR", 16, -48, -12)

    rot("LeftUpperArm", -28, 0, -34)
    rot("LeftLowerArm", -38, 0, 14)
    rot("RightUpperArm", -28, 0, 34)
    rot("RightLowerArm", -38, 0, -14)

    rot("LeftUpperLeg", -22, 0, -6)
    rot("LeftLowerLeg", 46, 0, 0)
    rot("LeftFoot", 26, 0, 0)
    rot("RightUpperLeg", 10, 0, 6)
    rot("RightLowerLeg", 38, 0, 0)
    rot("RightFoot", 26, 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')


def main():
    arm_src, meshes = om_retarget.load_om_scene(
        OM_CREAM_BLEND,
        keep_meshes=["cream.smd", "cream2.smd", "cream3.smd"],
    )
    regrade_super_cream()

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Gently perk floppy ears back-outward slightly so they frame the head cleanly!
    om_retarget.pose_bone_world(arm_src, "LEar1", rot_world_deg=(6.0, -10.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "REar1", rot_world_deg=(6.0,  10.0, 0.0))

    # Relaxed heroic R15 A-pose arms
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  18.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -6.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    for fb in ("LM1", "LI1", "LP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 16.0, -12.0))
    for fb in ("LM2", "LI2", "LP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 20.0, -10.0))

    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -18.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  6.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
    for fb in ("RM1", "RI1", "RP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -16.0, 12.0))
    for fb in ("RM2", "RI2", "RP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -20.0, 10.0))

    # Clean separated stance
    om_retarget.pose_bone_world(arm_src, "LLeg1", rot_world_deg=(0.0, -4.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LLeg3", rot_world_deg=(0.0,  2.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "LFoot", rot_world_deg=(0.0,  1.5,  8.0))
    om_retarget.pose_bone_world(arm_src, "RLeg1", rot_world_deg=(0.0,  4.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RLeg3", rot_world_deg=(0.0, -2.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "RFoot", rot_world_deg=(0.0, -1.5, -8.0))

    p_pelvis = om_retarget.get_posed_bone_world(arm_src, "MainBody")
    p_neck   = om_retarget.get_posed_bone_world(arm_src, "Head")
    p_lhip   = om_retarget.get_posed_bone_world(arm_src, "LLeg1")
    p_rhip   = om_retarget.get_posed_bone_world(arm_src, "RLeg1")

    joints_raw = {
        "root":       Vector((0.0, p_pelvis.y, p_lhip.z + 0.02)),
        "pelvis":     Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist":      Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest":      Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck":       Vector((0.0, p_neck.y,   p_neck.z)),
        "head_top":   Vector((0.0, p_neck.y,   p_neck.z + 0.36)),

        "ear_l_base": om_retarget.get_posed_bone_world(arm_src, "LEar1"),
        "ear_l_tip":  om_retarget.get_posed_bone_world(arm_src, "LEar6", use_tail=True),
        "ear_r_base": om_retarget.get_posed_bone_world(arm_src, "REar1"),
        "ear_r_tip":  om_retarget.get_posed_bone_world(arm_src, "REar6", use_tail=True),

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
        "l_toe":      om_retarget.get_posed_bone_world(arm_src, "LFoot") + Vector((0.0, -0.16, -0.06)),

        "r_hip":      p_rhip,
        "r_knee":     om_retarget.get_posed_bone_world(arm_src, "RLeg3"),
        "r_ankle":    om_retarget.get_posed_bone_world(arm_src, "RFoot"),
        "r_toe":      om_retarget.get_posed_bone_world(arm_src, "RFoot") + Vector((0.0, -0.16, -0.06)),
    }

    bpy.ops.object.mode_set(mode='OBJECT')
    om_retarget.bake_pose_into_meshes(arm_src, meshes)
    bpy.data.objects.remove(arm_src, do_unlink=True)

    # Compact cute Super Cream height (4.05 studs)
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.05)

    mesh_obj = core.join_objects(meshes, "Rabbit_Super_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, CREAM_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=14400)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Rabbit_Super", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Rabbit_Super", tex_size=1024, ao_mix=0.18)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Rabbit_Super")

    check_png = os.path.join(RENDER_DIR, "check_v5_Rabbit_Super.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=ear_glide_heal_pose, height_center=2.00)
    print("DONE Rabbit_Super:", info)


if __name__ == "__main__":
    main()
