"""
Build Batch 3 Model 5: CHOSEN_v5_Sol_Super (Burning Blaze!)
Built from complete single-mesh Blaze alt.blend (full coat, skirt, arms, head, tail & boots!)
and restyled for CHOSEN.EXE into radiant Sol Emerald Burning Blaze:
  - Iconic fiery Burning Blaze hot-magenta / coral-rose fur with warm flame glow
  - Regal blazing crimson-burgundy royal coat & skirt with gleaming flame-gold & snow-white trim
  - Radiant glowing ruby-amber Sol forehead gem & fierce golden-amber cat eyes
  - 17-bone Roblox Skinned R15 + live Tail Armature, tall regal height 4.88 studs,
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


OM_BLAZE_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Blaze alt.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

BLAZE_ALT_BONE_MAP = {
    "Torso":      "__SPLIT_TORSO__",
    "LCoat":      "LowerTorso", "LCoat.001":  "LowerTorso", "LCoat.002":  "LowerTorso",
    "R.Coat":     "LowerTorso", "R.Coat.001": "LowerTorso", "R.Coat.002": "LowerTorso",
    "skirt":      "LowerTorso", "Bone":       "LowerTorso",

    "Head":    "Head",
    "LEar":    "Head", "REar":    "Head",
    "HairTop": "Head", "Hair1":   "Head", "Hair2": "Head",
    "LEye":    "Head", "REye":    "Head",

    "Tail":     "Tail", "Tail.001": "Tail", "Tail.002": "Tail", "Tail.003": "Tail",
    "Tail.004": "Tail", "Tail.005": "Tail", "Tail.006": "Tail",

    "LeftUpperArm": "LeftUpperArm", "LeftLowerArm": "LeftLowerArm", "LeftHand": "LeftHand",
    "LeftM1": "LeftHand", "LeftM2": "LeftHand", "LeftI1": "LeftHand", "LeftI2": "LeftHand",
    "LeftP1": "LeftHand", "LeftP2": "LeftHand", "LeftT1": "LeftHand", "LeftT2": "LeftHand",

    "RightUpperArm": "RightUpperArm", "RightLowerArm": "RightLowerArm", "RightHand": "RightHand",
    "RightM1": "RightHand", "RightM2": "RightHand", "RightI1": "RightHand", "RightI2": "RightHand",
    "RightP1": "RightHand", "RightP2": "RightHand", "RightT1": "RightHand", "RightT2": "RightHand",

    "LeftUpperLeg":  "LeftUpperLeg",  "LeftMiddleLeg":  "LeftLowerLeg",
    "LeftLowerLeg":  "LeftLowerLeg",  "LeftFoot":       "LeftFoot",
    "RightUpperLeg": "RightUpperLeg", "RightMiddleLeg": "RightLowerLeg",
    "RightLowerLeg": "RightLowerLeg", "RightFoot":      "RightFoot",
}


def regrade_burning_blaze():
    """Transform lavender Blaze -> iconic fiery magenta-rose & blazing crimson Burning Blaze!"""
    # 1. Fur -> fiery hot coral-magenta Burning Blaze fur (preserving snow-white muzzle & inner ears!)
    fur_img = bpy.data.images.get("fur")
    if fur_img:
        w, h = fur_img.size[0], fur_img.size[1]
        px = np.array(fur_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        purple_m = np.clip(((b - g) - 0.025) / 0.12, 0.0, 1.0)
        plum_m = np.clip(((r - g) - 0.05) / 0.12, 0.0, 1.0) * np.clip(((b - g) - 0.01) / 0.10, 0.0, 1.0)
        mask = np.maximum(purple_m, plum_m)
        lum = np.clip(0.35 * r + 0.30 * g + 0.35 * b, 0.0, 1.0)
        t = np.clip((lum - 0.16) / 0.65, 0.0, 1.0) ** 0.78

        fr = 0.88 + (1.00 - 0.88) * t
        fg = 0.16 + (0.46 - 0.16) * t
        fb = 0.38 + (0.58 - 0.38) * t

        px[:, :, 0] = r * (1.0 - mask) + fr * mask
        px[:, :, 1] = g * (1.0 - mask) + fg * mask
        px[:, :, 2] = b * (1.0 - mask) + fb * mask
        fur_img.pixels.foreach_set(px.ravel())
        fur_img.pack()

    # 2. Robe & Skirt -> blazing royal Burning Blaze crimson-ruby with glowing gold/magenta trim!
    for img_name, dark_col, bright_col in [
        ("robe",  (0.46, 0.025, 0.10), (0.94, 0.12, 0.24)),
        ("skirt", (0.52, 0.030, 0.12), (0.98, 0.16, 0.28)),
    ]:
        img = bpy.data.images.get(img_name)
        if not img:
            continue
        w, h = img.size[0], img.size[1]
        px = np.array(img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        # Shift cool purple/magenta fabric -> blazing fiery crimson; leave warm gold/white trim!
        is_fabric = np.clip(((b - g) - 0.02) / 0.12, 0.0, 1.0)
        lum = np.clip(0.35 * r + 0.30 * g + 0.35 * b, 0.0, 1.0)
        t = np.clip((lum - 0.08) / 0.58, 0.0, 1.0) ** 0.82
        px[:, :, 0] = r * (1.0 - is_fabric) + (dark_col[0] + (bright_col[0] - dark_col[0]) * t) * is_fabric
        px[:, :, 1] = g * (1.0 - is_fabric) + (dark_col[1] + (bright_col[1] - dark_col[1]) * t) * is_fabric
        px[:, :, 2] = b * (1.0 - is_fabric) + (dark_col[2] + (bright_col[2] - dark_col[2]) * t) * is_fabric
        img.pixels.foreach_set(px.ravel())
        img.pack()

    om_retarget.fix_broken_smd_pbr(
        default_rough=0.44,
        rough_overrides={"Gems": 0.06, "Eyes": 0.12, "Pupils": 0.08, "Robe": 0.38, "Skirt": 0.38},
    )

    # Radiant fiery ruby-amber Sol Gem!
    gem_mat = bpy.data.materials.get("Gems")
    if gem_mat and gem_mat.use_nodes:
        nt = gem_mat.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial')
        bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        bsdf.inputs['Base Color'].default_value = (1.00, 0.24, 0.06, 1.0)
        bsdf.inputs['Roughness'].default_value = 0.06
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    # Gleaming warm flame-gold tail tip (`TailWhite`)!
    tw_mat = bpy.data.materials.get("TailWhite")
    if tw_mat and tw_mat.use_nodes:
        nt = tw_mat.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial')
        bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        bsdf.inputs['Base Color'].default_value = (1.00, 0.78, 0.22, 1.0)
        bsdf.inputs['Roughness'].default_value = 0.36
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])


def fire_tornado_pose(arm_obj):
    """Regal Burning Blaze Fire Tornado levitation pose!"""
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
    rot("LowerTorso", 8, -14, 4)
    rot("UpperTorso", -8, 22, -4)
    rot("Head", -4, -14, 4)

    rot("RightUpperArm", -56, -24, 34)
    rot("RightLowerArm", -18, 0, 0)
    rot("LeftUpperArm", 24, 18, -36)
    rot("LeftLowerArm", -46, 0, 12)

    rot("LeftUpperLeg", -32, 0, -6)
    rot("LeftLowerLeg", 54, 0, 0)
    rot("LeftFoot", 30, 0, 0)
    rot("RightUpperLeg", 14, 0, 6)
    rot("RightLowerLeg", 30, 0, 0)
    rot("RightFoot", 28, 0, 0)
    rot("Tail", 18, 0, -24)
    bpy.ops.object.mode_set(mode='OBJECT')


def main():
    arm_src, meshes = om_retarget.load_om_scene(OM_BLAZE_BLEND, keep_meshes=["blaze.smd"])
    regrade_burning_blaze()

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Already in sleek A-pose! Refine arm & stance subtly
    om_retarget.pose_bone_world(arm_src, "LeftUpperArm",  rot_world_deg=(0.0,  6.0, -4.0))
    om_retarget.pose_bone_world(arm_src, "LeftLowerArm",  rot_world_deg=(0.0,  4.0, -8.0))
    om_retarget.pose_bone_world(arm_src, "RightUpperArm", rot_world_deg=(0.0, -6.0,  4.0))
    om_retarget.pose_bone_world(arm_src, "RightLowerArm", rot_world_deg=(0.0, -4.0,  8.0))

    om_retarget.pose_bone_world(arm_src, "LeftUpperLeg",  rot_world_deg=(0.0, -3.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "LeftLowerLeg",  rot_world_deg=(0.0,  2.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LeftFoot",      rot_world_deg=(0.0,  1.5,  7.0))
    om_retarget.pose_bone_world(arm_src, "RightUpperLeg", rot_world_deg=(0.0,  3.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "RightLowerLeg", rot_world_deg=(0.0, -2.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RightFoot",     rot_world_deg=(0.0, -1.5, -7.0))

    p_pelvis = om_retarget.get_posed_bone_world(arm_src, "Torso")
    p_neck   = om_retarget.get_posed_bone_world(arm_src, "Head")
    p_lhip   = om_retarget.get_posed_bone_world(arm_src, "LeftUpperLeg")
    p_rhip   = om_retarget.get_posed_bone_world(arm_src, "RightUpperLeg")

    joints_raw = {
        "root":       Vector((0.0, p_pelvis.y, p_lhip.z + 0.02)),
        "pelvis":     Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist":      Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest":      Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck":       Vector((0.0, p_neck.y,   p_neck.z)),
        "head_top":   Vector((0.0, p_neck.y,   p_neck.z + 0.44)),

        "tail_base":  om_retarget.get_posed_bone_world(arm_src, "Tail"),
        "tail_tip":   om_retarget.get_posed_bone_world(arm_src, "Tail.006", use_tail=True),

        "l_shoulder": om_retarget.get_posed_bone_world(arm_src, "LeftUpperArm"),
        "l_elbow":    om_retarget.get_posed_bone_world(arm_src, "LeftLowerArm"),
        "l_wrist":    om_retarget.get_posed_bone_world(arm_src, "LeftHand"),
        "l_hand_end": om_retarget.get_posed_bone_world(arm_src, "LeftM2"),

        "r_shoulder": om_retarget.get_posed_bone_world(arm_src, "RightUpperArm"),
        "r_elbow":    om_retarget.get_posed_bone_world(arm_src, "RightLowerArm"),
        "r_wrist":    om_retarget.get_posed_bone_world(arm_src, "RightHand"),
        "r_hand_end": om_retarget.get_posed_bone_world(arm_src, "RightM2"),

        "l_hip":      p_lhip,
        "l_knee":     om_retarget.get_posed_bone_world(arm_src, "LeftMiddleLeg"),
        "l_ankle":    om_retarget.get_posed_bone_world(arm_src, "LeftFoot"),
        "l_toe":      om_retarget.get_posed_bone_world(arm_src, "LeftFoot") + Vector((0.0, -0.20, -0.08)),

        "r_hip":      p_rhip,
        "r_knee":     om_retarget.get_posed_bone_world(arm_src, "RightMiddleLeg"),
        "r_ankle":    om_retarget.get_posed_bone_world(arm_src, "RightFoot"),
        "r_toe":      om_retarget.get_posed_bone_world(arm_src, "RightFoot") + Vector((0.0, -0.20, -0.08)),
    }

    bpy.ops.object.mode_set(mode='OBJECT')
    om_retarget.bake_pose_into_meshes(arm_src, meshes)
    bpy.data.objects.remove(arm_src, do_unlink=True)

    # Tall regal Burning Blaze height (4.88 studs)
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.88)

    mesh_obj = core.join_objects(meshes, "Sol_Super_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, BLAZE_ALT_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=14400)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Sol_Super", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Sol_Super", tex_size=1024, ao_mix=0.20)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Sol_Super")

    check_png = os.path.join(RENDER_DIR, "check_v5_Sol_Super.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=fire_tornado_pose, height_center=2.40, ortho_scale=22.0)
    print("DONE Sol_Super:", info)


if __name__ == "__main__":
    main()
