"""
Build Batch 4 Part 2 (Remaining 5 Non-Playable Base Hero Models for Wardrobe / Lobby Podiums / Victory):
  7.  CHOSEN_v5_Base_Hammer    — Base Pink Classic Amy (4.42 studs)
  8.  CHOSEN_v5_Base_TwinTail  — Base Fox-Orange Tails w/ symmetrical clean gloves & snow-white tails (4.15 studs)
  9.  CHOSEN_v5_Base_Rabbit    — Base Vanilla-Cream Cream (4.05 studs, live EarL/EarR)
  10. CHOSEN_v5_Base_Sol       — Base Royal-Lavender Blaze from Blaze alt.blend (4.88 studs, live Tail)
  11. CHOSEN_v5_Base_Crocodile — Base Emerald-Green Vector (seamless custom sculpt, classic black/silver/orange
      DJ headphones, chunky gold chain, 5.35 studs, live Jaw + Tail!)
Every model exports GLB + FBX + Blend + 5-panel check sheet!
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
import build_batch4_base_part1 as p1
import build_hammer_super as m_amy
import build_twintail_super as m_tai
import build_rabbit_super as m_crm
import build_sol_super as m_blz
import build_crocodile_super as m_vec


OM_DIR = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"


def build_base_hammer():
    """7. CHOSEN_v5_Base_Hammer — Base Pink Classic Amy (4.42 studs)."""
    arm_src, meshes = om_retarget.load_om_scene(
        os.path.join(OM_DIR, "Amy.blend"),
        keep_meshes=["amy.smd", "head.smd", "normaloutfit.smd", "quills.smd", "shoes.smd", "glovesleeve.smd"],
    )
    om_retarget.fix_broken_smd_pbr(default_rough=0.46, rough_overrides={"Eyes": 0.12, "Band": 0.30, "Clothes": 0.42})

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True); bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  18.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -6.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -18.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  6.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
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
    joints_raw = {
        "root": Vector((0.0, p_pelvis.y, p_lhip.z + 0.03)), "pelvis": Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist": Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest": Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck": Vector((0.0, p_neck.y, p_neck.z)), "head_top": Vector((0.0, p_neck.y, p_neck.z + 0.48)),
        "l_shoulder": om_retarget.get_posed_bone_world(arm_src, "LArm1"),
        "l_elbow":    om_retarget.get_posed_bone_world(arm_src, "LArm3"),
        "l_wrist":    om_retarget.get_posed_bone_world(arm_src, "LHand"),
        "l_hand_end": om_retarget.get_posed_bone_world(arm_src, "LM2"),
        "r_shoulder": om_retarget.get_posed_bone_world(arm_src, "RArm1"),
        "r_elbow":    om_retarget.get_posed_bone_world(arm_src, "RArm3"),
        "r_wrist":    om_retarget.get_posed_bone_world(arm_src, "RHand"),
        "r_hand_end": om_retarget.get_posed_bone_world(arm_src, "RM2"),
        "l_hip": p_lhip, "l_knee": om_retarget.get_posed_bone_world(arm_src, "LLeg3"),
        "l_ankle": om_retarget.get_posed_bone_world(arm_src, "LFoot"),
        "l_toe":   om_retarget.get_posed_bone_world(arm_src, "LFoot") + Vector((0.0, -0.22, -0.09)),
        "r_hip": p_rhip, "r_knee": om_retarget.get_posed_bone_world(arm_src, "RLeg3"),
        "r_ankle": om_retarget.get_posed_bone_world(arm_src, "RFoot"),
        "r_toe":   om_retarget.get_posed_bone_world(arm_src, "RFoot") + Vector((0.0, -0.22, -0.09)),
    }
    bpy.ops.object.mode_set(mode='OBJECT')
    om_retarget.bake_pose_into_meshes(arm_src, meshes)
    bpy.data.objects.remove(arm_src, do_unlink=True)

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.42)
    mesh_obj = core.join_objects(meshes, "Base_Hammer_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, m_amy.AMY_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=14200)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Base_Hammer", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE'); mod.object = arm_obj; mod.use_vertex_groups = True
    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Base_Hammer", tex_size=1024, ao_mix=0.20)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Base_Hammer")
    core.render_check_sheet(arm_obj, mesh_obj, os.path.join(RENDER_DIR, "check_v5_Base_Hammer.png"), pose_fn=p1.heroic_idle_pose, height_center=2.18)
    print("DONE Base_Hammer:", info)


def build_base_twintail():
    """8. CHOSEN_v5_Base_TwinTail — Base Fox-Orange Tails w/ symmetrical gloves & spotless tails (4.15 studs)."""
    arm_src, meshes = om_retarget.load_om_scene(
        os.path.join(OM_DIR, "Tails.blend"),
        keep_meshes=["tails.smd", "tails1.smd", "acc.smd", "eyeopenl.smd", "eyeopenr.smd", "eyewhite.smd"],
    )
    acc_obj = next((m for m in meshes if m.name == "acc.smd"), None)
    if acc_obj is not None:
        m_tai.remove_cannon_mount_disc(acc_obj)

    om_retarget.fix_broken_smd_pbr(default_rough=0.48, rough_overrides={"Eyes.001": 0.12, "Clothes.001": 0.36})
    tw_mat = bpy.data.materials.get("TailWhite")
    if tw_mat and tw_mat.use_nodes:
        nt = tw_mat.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial'); bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        bsdf.inputs['Base Color'].default_value = (0.98, 0.98, 1.00, 1.0); bsdf.inputs['Roughness'].default_value = 0.50
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True); bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  18.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -6.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -18.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  6.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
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
    p_lhand  = om_retarget.get_posed_bone_world(arm_src, "LHand")
    joints_raw = {
        "root": Vector((0.0, p_pelvis.y, p_lhip.z + 0.02)), "pelvis": Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist": Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest": Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck": Vector((0.0, p_neck.y, p_neck.z)), "head_top": Vector((0.0, p_neck.y, p_neck.z + 0.40)),
        "tail_l_base": om_retarget.get_posed_bone_world(arm_src, "LTail1"),
        "tail_l_tip":  om_retarget.get_posed_bone_world(arm_src, "LTail2", use_tail=True),
        "tail_r_base": om_retarget.get_posed_bone_world(arm_src, "RTail1"),
        "tail_r_tip":  om_retarget.get_posed_bone_world(arm_src, "RTail2", use_tail=True),
        "l_shoulder": om_retarget.get_posed_bone_world(arm_src, "LArm1"),
        "l_elbow":    om_retarget.get_posed_bone_world(arm_src, "LArm3"),
        "l_wrist":    p_lhand, "l_hand_end": p_lhand + Vector((0.04, -0.02, -0.08)),
        "r_shoulder": om_retarget.get_posed_bone_world(arm_src, "RArm1"),
        "r_elbow":    om_retarget.get_posed_bone_world(arm_src, "RArm3"),
        "r_wrist":    Vector((-p_lhand.x, p_lhand.y, p_lhand.z)),
        "r_hand_end": Vector((-p_lhand.x - 0.04, p_lhand.y - 0.02, p_lhand.z - 0.08)),
        "l_hip": p_lhip, "l_knee": om_retarget.get_posed_bone_world(arm_src, "LLeg3"),
        "l_ankle": om_retarget.get_posed_bone_world(arm_src, "LFoot"),
        "l_toe":   om_retarget.get_posed_bone_world(arm_src, "LFoot") + Vector((0.0, -0.16, -0.07)),
        "r_hip": p_rhip, "r_knee": om_retarget.get_posed_bone_world(arm_src, "RLeg3"),
        "r_ankle": om_retarget.get_posed_bone_world(arm_src, "RFoot"),
        "r_toe":   om_retarget.get_posed_bone_world(arm_src, "RFoot") + Vector((0.0, -0.16, -0.07)),
    }
    bpy.ops.object.mode_set(mode='OBJECT')
    om_retarget.bake_pose_into_meshes(arm_src, meshes)
    bpy.data.objects.remove(arm_src, do_unlink=True)

    if acc_obj is not None:
        meshes.append(m_tai.mirror_posed_left_glove_to_right(acc_obj))

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.15)
    mesh_obj = core.join_objects(meshes, "Base_TwinTail_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, m_tai.TAILS_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=14200)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Base_TwinTail", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE'); mod.object = arm_obj; mod.use_vertex_groups = True
    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Base_TwinTail", tex_size=1024, ao_mix=0.18)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Base_TwinTail")
    core.render_check_sheet(arm_obj, mesh_obj, os.path.join(RENDER_DIR, "check_v5_Base_TwinTail.png"), pose_fn=p1.heroic_idle_pose, height_center=2.05)
    print("DONE Base_TwinTail:", info)


def build_base_rabbit():
    """9. CHOSEN_v5_Base_Rabbit — Base Vanilla-Cream Cream (4.05 studs)."""
    arm_src, meshes = om_retarget.load_om_scene(
        os.path.join(OM_DIR, "Cream remodel.blend"),
        keep_meshes=["cream.smd", "cream2.smd", "cream3.smd"],
    )
    om_retarget.fix_broken_smd_pbr(default_rough=0.48, rough_overrides={"Eyes": 0.12, "Clothes": 0.40})

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True); bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  18.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -6.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -18.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  6.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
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
        "root": Vector((0.0, p_pelvis.y, p_lhip.z + 0.02)), "pelvis": Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist": Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest": Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck": Vector((0.0, p_neck.y, p_neck.z)), "head_top": Vector((0.0, p_neck.y, p_neck.z + 0.36)),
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
        "l_hip": p_lhip, "l_knee": om_retarget.get_posed_bone_world(arm_src, "LLeg3"),
        "l_ankle": om_retarget.get_posed_bone_world(arm_src, "LFoot"),
        "l_toe":   om_retarget.get_posed_bone_world(arm_src, "LFoot") + Vector((0.0, -0.16, -0.06)),
        "r_hip": p_rhip, "r_knee": om_retarget.get_posed_bone_world(arm_src, "RLeg3"),
        "r_ankle": om_retarget.get_posed_bone_world(arm_src, "RFoot"),
        "r_toe":   om_retarget.get_posed_bone_world(arm_src, "RFoot") + Vector((0.0, -0.16, -0.06)),
    }
    bpy.ops.object.mode_set(mode='OBJECT')
    om_retarget.bake_pose_into_meshes(arm_src, meshes)
    bpy.data.objects.remove(arm_src, do_unlink=True)

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.05)
    mesh_obj = core.join_objects(meshes, "Base_Rabbit_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, m_crm.CREAM_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=14200)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Base_Rabbit", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE'); mod.object = arm_obj; mod.use_vertex_groups = True
    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Base_Rabbit", tex_size=1024, ao_mix=0.18)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Base_Rabbit")
    core.render_check_sheet(arm_obj, mesh_obj, os.path.join(RENDER_DIR, "check_v5_Base_Rabbit.png"), pose_fn=p1.heroic_idle_pose, height_center=2.00)
    print("DONE Base_Rabbit:", info)


def build_base_sol():
    """10. CHOSEN_v5_Base_Sol — Base Royal-Lavender Blaze from Blaze alt.blend (4.88 studs)."""
    arm_src, meshes = om_retarget.load_om_scene(os.path.join(OM_DIR, "Blaze alt.blend"), keep_meshes=["blaze.smd"])
    om_retarget.fix_broken_smd_pbr(default_rough=0.46, rough_overrides={"Gems": 0.08, "Eyes": 0.12, "Pupils": 0.08})

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True); bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')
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
        "root": Vector((0.0, p_pelvis.y, p_lhip.z + 0.02)), "pelvis": Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist": Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest": Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck": Vector((0.0, p_neck.y, p_neck.z)), "head_top": Vector((0.0, p_neck.y, p_neck.z + 0.44)),
        "tail_base": om_retarget.get_posed_bone_world(arm_src, "Tail"),
        "tail_tip":  om_retarget.get_posed_bone_world(arm_src, "Tail.006", use_tail=True),
        "l_shoulder": om_retarget.get_posed_bone_world(arm_src, "LeftUpperArm"),
        "l_elbow":    om_retarget.get_posed_bone_world(arm_src, "LeftLowerArm"),
        "l_wrist":    om_retarget.get_posed_bone_world(arm_src, "LeftHand"),
        "l_hand_end": om_retarget.get_posed_bone_world(arm_src, "LeftM2"),
        "r_shoulder": om_retarget.get_posed_bone_world(arm_src, "RightUpperArm"),
        "r_elbow":    om_retarget.get_posed_bone_world(arm_src, "RightLowerArm"),
        "r_wrist":    om_retarget.get_posed_bone_world(arm_src, "RightHand"),
        "r_hand_end": om_retarget.get_posed_bone_world(arm_src, "RightM2"),
        "l_hip": p_lhip, "l_knee": om_retarget.get_posed_bone_world(arm_src, "LeftMiddleLeg"),
        "l_ankle": om_retarget.get_posed_bone_world(arm_src, "LeftFoot"),
        "l_toe":   om_retarget.get_posed_bone_world(arm_src, "LeftFoot") + Vector((0.0, -0.20, -0.08)),
        "r_hip": p_rhip, "r_knee": om_retarget.get_posed_bone_world(arm_src, "RightMiddleLeg"),
        "r_ankle": om_retarget.get_posed_bone_world(arm_src, "RightFoot"),
        "r_toe":   om_retarget.get_posed_bone_world(arm_src, "RightFoot") + Vector((0.0, -0.20, -0.08)),
    }
    bpy.ops.object.mode_set(mode='OBJECT')
    om_retarget.bake_pose_into_meshes(arm_src, meshes)
    bpy.data.objects.remove(arm_src, do_unlink=True)

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.88)
    mesh_obj = core.join_objects(meshes, "Base_Sol_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, m_blz.BLAZE_ALT_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=14200)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Base_Sol", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE'); mod.object = arm_obj; mod.use_vertex_groups = True
    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Base_Sol", tex_size=1024, ao_mix=0.20)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Base_Sol")
    core.render_check_sheet(arm_obj, mesh_obj, os.path.join(RENDER_DIR, "check_v5_Base_Sol.png"), pose_fn=p1.heroic_idle_pose, height_center=2.40, ortho_scale=22.0)
    print("DONE Base_Sol:", info)


def build_base_crocodile():
    """11. CHOSEN_v5_Base_Crocodile — Base Classic Emerald-Green Vector (from our Crocodile_Super blend!)."""
    # Open our already-built seamless Crocodile_Super.blend & re-palette its baked albedo texture
    # cleanly from Super chartreuse-gold -> classic deep emerald-green Vector + silver/black headphones!
    bpy.ops.wm.open_mainfile(filepath=os.path.join(OUT_DIR, "CHOSEN_v5_Crocodile_Super.blend"))
    arm_obj = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
    mesh_obj = next(o for o in bpy.data.objects if o.type == 'MESH')
    arm_obj.name = "CHOSEN_v5_Base_Crocodile"
    arm_obj.data.name = "CHOSEN_v5_Base_Crocodile_Armature"
    mesh_obj.name = "Base_Crocodile_Mesh"

    # Recolor the baked albedo image: yellow-chartreuse scales -> classic deep emerald-lime crocodile green!
    alb_img = next((i for i in bpy.data.images if "albedo" in i.name.lower()), None)
    if alb_img:
        w, h = alb_img.size[0], alb_img.size[1]
        px = np.array(alb_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]

        # STRICT chartreuse/yellow-green scale mask (g >= r*0.95) so warm metallic GOLD chain/earcups stay pure gleaming GOLD!
        scale_m = np.clip(((g - b) - 0.16) / 0.14, 0.0, 1.0) * np.clip(((g - r * 0.96) + 0.02) / 0.08, 0.0, 1.0)
        # Warm gold mask (r > g + 0.06 and g > b + 0.18) -> preserve & enrich classic Vector gold chain & headphone trim!
        gold_m = np.clip(((r - g) - 0.05) / 0.10, 0.0, 1.0) * np.clip(((g - b) - 0.14) / 0.14, 0.0, 1.0) * (1.0 - scale_m)
        lum = np.clip(0.30 * r + 0.60 * g + 0.10 * b, 0.0, 1.0)
        t = np.clip((lum - 0.14) / 0.68, 0.0, 1.0) ** 0.85

        # Rich classic Vector emerald-forest green!
        gr = 0.04 + (0.18 - 0.04) * t
        gg = 0.28 + (0.68 - 0.28) * t
        gb = 0.04 + (0.14 - 0.04) * t

        # Gleaming classic hip-hop gold for chain & accents!
        aur = 0.62 + (1.00 - 0.62) * t
        aug = 0.44 + (0.82 - 0.44) * t
        aub = 0.04 + (0.14 - 0.04) * t

        px[:, :, 0] = r * (1.0 - scale_m - gold_m) + gr * scale_m + aur * gold_m
        px[:, :, 1] = g * (1.0 - scale_m - gold_m) + gg * scale_m + aug * gold_m
        px[:, :, 2] = b * (1.0 - scale_m - gold_m) + gb * scale_m + aub * gold_m

        new_alb_path = os.path.join(TEX_DIR, "CHOSEN_v5_Base_Crocodile_albedo.png")
        alb_img.pixels.foreach_set(px.ravel())
        alb_img.filepath_raw = new_alb_path
        alb_img.file_format = 'PNG'
        alb_img.save()
        alb_img.pack()

    if mesh_obj.data.materials and mesh_obj.data.materials[0]:
        mesh_obj.data.materials[0].name = "CHOSEN_v5_Base_Crocodile_Mat"

    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Base_Crocodile")
    core.render_check_sheet(arm_obj, mesh_obj, os.path.join(RENDER_DIR, "check_v5_Base_Crocodile.png"), pose_fn=p1.heroic_idle_pose, height_center=2.60, ortho_scale=24.0)
    print("DONE Base_Crocodile:", info)


def main():
    build_base_hammer()
    build_base_twintail()
    build_base_rabbit()
    build_base_sol()
    build_base_crocodile()


if __name__ == "__main__":
    main()
