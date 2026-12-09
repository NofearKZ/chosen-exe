"""
Build Batch 1 Model 3: CHOSEN_v5_Mimic_Disguise (Faker Form 1 — matched 1:1 to Mimic Ref 1)
Uses Outcome Memories Sonic.blend Classic topology with ALL iconic uncanny Faker traits:
  - Heavy downward-drooping dark royal-blue quills
  - DARK BLUE ARMS (instead of peach! Assigned cleanly to arm faces via vertex groups)
  - Peach belly oval, peach muzzle & peach inner ears
  - GRAY gloves & GRAY sock cuffs (instead of white!)
  - SOLID DARK CRIMSON shoes with NO white strap & dark soles!
  - Unsettling blank wide-eyed stare with straight oval pupils
  - 17-bone Roblox Skinned R15 Armature (+Tail), ~13.6k tris, 1024x1024 unified PBR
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
from build_retro_super import SONIC_BONE_MAP


OM_SONIC_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Sonic.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"


def deepen_faker_fur(img):
    """Deepen Sonic's bright blue fur into Faker's heavier, darker cobalt-indigo blue (Mimic Ref 1)."""
    w, h = img.size[0], img.size[1]
    px = np.array(img.pixels[:], dtype=np.float32).reshape((h, w, 4))
    r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
    blue_mask = np.clip(((b - np.maximum(r, g * 0.92)) - 0.02) / 0.10, 0.0, 1.0)
    # Deeper, slightly desaturated ominous royal-indigo blue
    px[:, :, 0] = r * (1.0 - blue_mask) + (r * 0.72 + 0.015) * blue_mask
    px[:, :, 1] = g * (1.0 - blue_mask) + (g * 0.62 + 0.015) * blue_mask
    px[:, :, 2] = b * (1.0 - blue_mask) + (b * 0.76 + 0.020) * blue_mask
    img.pixels.foreach_set(px.ravel())
    img.pack()


def recolor_acc_to_faker_gray_and_crimson(img):
    """
    Convert white gloves & sock cuffs -> weathered Faker MEDIUM GRAY (#787D86),
    and bright red shoes -> deep Faker DARK CRIMSON (#6E090E) with NO white strap!
    """
    w, h = img.size[0], img.size[1]
    px = np.array(img.pixels[:], dtype=np.float32).reshape((h, w, 4))
    r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
    # Bright neutral white areas (gloves, cuffs, shoe straps) -> weathered medium gray
    sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
    lum = 0.299 * r + 0.587 * g + 0.114 * b
    white_mask = np.clip((lum - 0.45) / 0.25, 0.0, 1.0) * np.clip((0.18 - sat) / 0.12, 0.0, 1.0)
    px[:, :, 0] = r * (1.0 - white_mask) + (lum * 0.48) * white_mask
    px[:, :, 1] = g * (1.0 - white_mask) + (lum * 0.50) * white_mask
    px[:, :, 2] = b * (1.0 - white_mask) + (lum * 0.54) * white_mask

    # Red shoe areas -> deeper ominous crimson
    red_mask = np.clip(((r - np.maximum(g, b)) - 0.12) / 0.18, 0.0, 1.0)
    px[:, :, 0] = px[:, :, 0] * (1.0 - red_mask) + (r * 0.64) * red_mask
    px[:, :, 1] = px[:, :, 1] * (1.0 - red_mask) + (g * 0.45) * red_mask
    px[:, :, 2] = px[:, :, 2] * (1.0 - red_mask) + (b * 0.48) * red_mask

    img.pixels.foreach_set(px.ravel())
    img.pack()


def override_faker_arms_and_shoes(mesh_obj):
    """
    Signature Faker details from Mimic Ref 1 (media_1796723762479_a784c473.jpg):
      1. ARMS are dark royal-blue fur (NOT peach!)
      2. SHOES below the gray sock cuff are SOLID DARK CRIMSON (NO white midfoot stripe!)
    Uses exact R15 vertex groups so boundaries are razor-clean!
    """
    mat_arm_blue = core.make_ao_shader_material(
        "Faker_ArmBlue",
        base_rgb=(0.075, 0.095, 0.46),
        ao_rgb=(0.018, 0.022, 0.14),
        roughness=0.56,
        ao_dist=0.30,
    )
    mat_shoe_red = core.make_ao_shader_material(
        "Faker_ShoeCrimson",
        base_rgb=(0.56, 0.032, 0.045),
        ao_rgb=(0.14, 0.008, 0.012),
        roughness=0.46,
        ao_dist=0.28,
    )
    mat_sole = core.make_ao_shader_material(
        "Faker_ShoeSole",
        base_rgb=(0.12, 0.12, 0.14),
        ao_rgb=(0.03, 0.03, 0.04),
        roughness=0.76,
    )

    mesh_obj.data.materials.append(mat_arm_blue)
    idx_arm_blue = len(mesh_obj.data.materials) - 1
    mesh_obj.data.materials.append(mat_shoe_red)
    idx_shoe_red = len(mesh_obj.data.materials) - 1
    mesh_obj.data.materials.append(mat_sole)
    idx_sole = len(mesh_obj.data.materials) - 1

    # Find material index of Fur and Accessories
    fur_idx = next((i for i, m in enumerate(mesh_obj.data.materials) if m and m.name == "Fur"), -1)
    acc_idx = next((i for i, m in enumerate(mesh_obj.data.materials) if m and m.name == "Accessories"), -1)

    arm_vgs = {
        mesh_obj.vertex_groups[bn].index
        for bn in ("LeftUpperArm", "LeftLowerArm", "RightUpperArm", "RightLowerArm")
        if bn in mesh_obj.vertex_groups
    }
    foot_vgs = {
        mesh_obj.vertex_groups[bn].index
        for bn in ("LeftFoot", "RightFoot")
        if bn in mesh_obj.vertex_groups
    }

    verts = mesh_obj.data.vertices
    for poly in mesh_obj.data.polygons:
        # 1. Any Fur polygon whose vertices belong strongly to Arm bones -> DARK BLUE FAKER ARMS!
        if poly.material_index == fur_idx:
            arm_w = 0.0
            for vi in poly.vertices:
                for g in verts[vi].groups:
                    if g.group in arm_vgs:
                        arm_w += g.weight
            if arm_w / len(poly.vertices) > 0.55:
                poly.material_index = idx_arm_blue
                continue

        # 2. Any Foot polygon below the gray sock cuff (Z < 0.52) -> SOLID DARK CRIMSON SHOE (no white strap!)
        if poly.material_index == acc_idx:
            foot_w = 0.0
            avg_z = 0.0
            for vi in poly.vertices:
                avg_z += verts[vi].co.z
                for g in verts[vi].groups:
                    if g.group in foot_vgs:
                        foot_w += g.weight
            avg_z /= len(poly.vertices)
            if foot_w / len(poly.vertices) > 0.70 and avg_z < 0.52:
                if avg_z < 0.08:
                    poly.material_index = idx_sole
                else:
                    poly.material_index = idx_shoe_red


def faker_uncanny_pose(arm_obj):
    """Unsettling slightly-tilted deceptive Faker stalk pose (arms hanging low like Ref 1!)."""
    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode='POSE')

    def rot(bname, rx, ry, rz):
        pb = arm_obj.pose.bones.get(bname)
        if pb:
            pb.rotation_mode = 'XYZ'
            pb.rotation_euler = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), 'XYZ')

    rot("LowerTorso", -4, 6, 2)
    rot("UpperTorso", -8, -4, -3)
    # Eerie slight head tilt staring straight into soul
    rot("Head", 10, -4, 9)

    rot("LeftUpperArm", -12, 0, -6)
    rot("LeftLowerArm", -18, 0, 4)
    rot("RightUpperArm", -10, 0, 6)
    rot("RightLowerArm", -16, 0, -4)

    rot("LeftUpperLeg", -8, 0, -3)
    rot("LeftLowerLeg", 12, 0, 0)
    rot("RightUpperLeg", 8, 0, 3)
    rot("RightLowerLeg", 6, 0, 0)

    bpy.ops.object.mode_set(mode='OBJECT')


def main():
    arm_src, meshes = om_retarget.load_om_scene(
        OM_SONIC_BLEND,
        keep_meshes=["sonic.smd", "boots.smd"],
    )

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Heavy drooping downward Faker quills (exact Ref 1 heavy silhouette!)
    om_retarget.pose_bone_world(arm_src, "TopQuill",     rot_world_deg=(-14.0, 0.0, 0.0), scale=(1.04, 1.04, 1.04))
    om_retarget.pose_bone_world(arm_src, "MiddleQuill",  rot_world_deg=(-16.0, 0.0, 0.0), scale=(1.04, 1.04, 1.04))
    om_retarget.pose_bone_world(arm_src, "MiddleQuills", rot_world_deg=(-18.0, 0.0, 0.0), scale=(1.05, 1.04, 1.04))
    om_retarget.pose_bone_world(arm_src, "BottomQuills", rot_world_deg=(-14.0, 0.0, 0.0), scale=(1.05, 1.04, 1.04))

    # Slightly longer, heavier downward hanging arms (Ref 1 uncanny low hands!)
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  34.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  22.0, -2.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  16.0, -4.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   6.0, -3.0))
    for fb in ("LM1", "LI1", "LP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 22.0, -14.0))
    for fb in ("LM2", "LI2", "LP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 26.0, -12.0))

    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -34.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -22.0,  2.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -16.0,  4.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -6.0,  3.0))
    for fb in ("RM1", "RI1", "RP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -22.0, 14.0))
    for fb in ("RM2", "RI2", "RP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -26.0, 12.0))

    om_retarget.pose_bone_world(arm_src, "LLeg1", rot_world_deg=(0.0,  2.5, 0.0))
    om_retarget.pose_bone_world(arm_src, "LLeg3", rot_world_deg=(0.0, -2.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "LFoot", rot_world_deg=(0.0,  0.0,  7.0))
    om_retarget.pose_bone_world(arm_src, "RLeg1", rot_world_deg=(0.0, -2.5, 0.0))
    om_retarget.pose_bone_world(arm_src, "RLeg3", rot_world_deg=(0.0,  2.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "RFoot", rot_world_deg=(0.0,  0.0, -7.0))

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

    # Recolor textures to exact Faker palette
    fur_img = bpy.data.images.get("fur")
    if fur_img:
        deepen_faker_fur(fur_img)
    acc_img = bpy.data.images.get("acc")
    if acc_img:
        recolor_acc_to_faker_gray_and_crimson(acc_img)
    om_retarget.fix_broken_smd_pbr(default_rough=0.55, rough_overrides={"Eyes": 0.16, "Accessories": 0.52})

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.42)
    mesh_obj = core.join_objects(meshes, "Mimic_Disguise_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, SONIC_BONE_MAP, joints, default_bone="UpperTorso")

    # Apply signature Faker blue arms + solid dark crimson shoes (NO white strap!)
    override_faker_arms_and_shoes(mesh_obj)

    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=13600)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Mimic_Disguise", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Mimic_Disguise", tex_size=1024, ao_mix=0.26)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Mimic_Disguise")

    check_png = os.path.join(RENDER_DIR, "check_v5_Mimic_Disguise.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=faker_uncanny_pose, height_center=2.15)
    print("DONE Mimic_Disguise v5.3:", info)


if __name__ == "__main__":
    main()
