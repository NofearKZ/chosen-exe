"""
Build Batch 4 Part 1 (6 Non-Playable Base Hero Models for Wardrobe / Lobby Podiums / Victory):
  1. CHOSEN_v5_Base_Speedster       — Classic Blue Sonic (4.40 studs, downward classic quills, black eyes)
  2. CHOSEN_v5_Base_ModernSpeedster — Modern Blue Sonic (5.15 studs, exact Sonic 06/Generations refs:
     long flowing downward-curved blue quills + 2 back spine quills, emerald-green eyes, grey heel/sole,
     hollow 3D gold frame buckles!)
  3. CHOSEN_v5_Base_Project50       — Base Black/Crimson Shadow (4.68 studs, gold inhibitor rings, Air Shoes)
  4. CHOSEN_v5_Base_Overdrive       — Classic Blue Metal Sonic from Metal sonic.blend (4.55 studs, red optics!)
  5. CHOSEN_v5_Base_Psychic         — Base Silver-White Silver (4.85 studs, crisp white gloves, cyan rings!)
  6. CHOSEN_v5_Base_Guardian        — Base Crimson-Red Knuckles (4.72 studs, white chest crescent!)
Every model is a full Roblox Skinned R15 rig (<=15k tris, ONE 1024x1024 PBR, GLB + FBX + Blend + check sheet)!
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
import build_modern_speedster_super as m_mod
import build_project50_super as m_shd
import build_psychic_super as m_sil
import build_guardian_super as m_knx


OM_DIR = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"


def heroic_idle_pose(arm_obj):
    """Confident showcase podium pose for non-playable Base Heroes."""
    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode='POSE')

    def rot(bname, rx, ry, rz):
        pb = arm_obj.pose.bones.get(bname)
        if pb:
            pb.rotation_mode = 'XYZ'
            pb.rotation_euler = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), 'XYZ')

    rot("LowerTorso", 0, -10, 0)
    rot("UpperTorso", -4, 16, 0)
    rot("Head", -2, -10, 4)
    rot("LeftUpperArm", 10, 0, -18)
    rot("LeftLowerArm", -46, 0, 14)
    rot("RightUpperArm", -18, -10, 20)
    rot("RightLowerArm", -34, 0, -8)
    rot("LeftUpperLeg", -8, 0, -6)
    rot("LeftLowerLeg", 12, 0, 0)
    rot("RightUpperLeg", 8, 0, 6)
    rot("RightLowerLeg", 10, 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')


def add_colored_iris_eyes(sonic_mesh, iris_rgb=(0.06, 0.82, 0.24)):
    """Paint crisp Modern Sonic emerald-green irises with black inner pupil core on LEye/REye."""
    vg_names = {g.index: g.name for g in sonic_mesh.vertex_groups}
    for tag, bkey in (("L", "LEye"), ("R", "REye")):
        polys = [
            p for p in sonic_mesh.data.polygons
            if any(vg_names.get(max(sonic_mesh.data.vertices[vi].groups, key=lambda g: g.weight).group, "") == bkey
                   for vi in p.vertices if sonic_mesh.data.vertices[vi].groups)
        ]
        if not polys:
            continue
        pts = [sonic_mesh.data.vertices[vi].co for p in polys for vi in p.vertices]
        cx = (min(p.x for p in pts) + max(p.x for p in pts)) * 0.5
        cz = (min(p.z for p in pts) + max(p.z for p in pts)) * 0.5
        rx = max(0.025, (max(p.x for p in pts) - min(p.x for p in pts)) * 0.5)
        rz = max(0.055, (max(p.z for p in pts) - min(p.z for p in pts)) * 0.5)

        mat = bpy.data.materials.new(f"Base_Iris_{tag}")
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
        iris_m.inputs['From Min'].default_value = 0.22; iris_m.inputs['From Max'].default_value = 0.36
        nt.links.new(r2.outputs['Value'], iris_m.inputs['Value'])

        col = nt.nodes.new('ShaderNodeMix'); col.data_type = 'RGBA'
        col.inputs['A'].default_value = (0.015, 0.015, 0.020, 1.0)
        col.inputs['B'].default_value = (*iris_rgb, 1.0)
        nt.links.new(iris_m.outputs['Result'], col.inputs['Factor'])
        nt.links.new(col.outputs['Result'], bsdf.inputs['Base Color'])
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

        sonic_mesh.data.materials.append(mat)
        mi = len(sonic_mesh.data.materials) - 1
        for p in polys:
            p.material_index = mi


def clean_sonic_royal_blue_fur(richness_rgb=(0.06, 0.22, 0.88), shadow_rgb=(0.02, 0.08, 0.44)):
    """Give Base Classic & Modern Sonic a rich, clean iconic royal cobalt blue (distinct from raw OM)."""
    fur_img = bpy.data.images.get("fur")
    if not fur_img:
        return
    om_retarget.recolor_blue_fur_to_super_yellow(fur_img, target_rgb=richness_rgb, shadow_rgb=shadow_rgb)


def build_base_speedster():
    """1. CHOSEN_v5_Base_Speedster — Classic Blue Sonic (4.40 studs)."""
    arm_src, meshes = om_retarget.load_om_scene(
        os.path.join(OM_DIR, "Sonic.blend"),
        keep_meshes=["sonic.smd", "boots.smd"],
    )
    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True); bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Classic relaxed downward blue quills (NOT swept up!)
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  18.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -6.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    for fb in ("LM1", "LI1", "LP1"): om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 18.0, -14.0))
    for fb in ("LM2", "LI2", "LP2"): om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 22.0, -12.0))

    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -18.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  6.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
    for fb in ("RM1", "RI1", "RP1"): om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -18.0, 14.0))
    for fb in ("RM2", "RI2", "RP2"): om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -22.0, 12.0))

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
        "tail_base": om_retarget.get_posed_bone_world(arm_src, "Tail"),
        "tail_tip":  om_retarget.get_posed_bone_world(arm_src, "Tail", use_tail=True),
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

    clean_sonic_royal_blue_fur(richness_rgb=(0.08, 0.28, 0.90), shadow_rgb=(0.02, 0.10, 0.48))
    om_retarget.fix_broken_smd_pbr(default_rough=0.48, rough_overrides={"Eyes": 0.14, "Accessories": 0.36})
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.40)

    boots_mesh = next((m for m in meshes if "boots" in m.name.lower()), meshes[0])
    extras = m_mod.add_modern_shoes_and_framed_buckles(boots_mesh)

    src = core.join_objects(meshes, "Base_Speedster_Src")
    om_retarget.remap_vertex_groups_to_r15(src, m_mod.SONIC_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(src, target_tris=13600)
    mesh_obj = core.join_objects([src] + extras, "Base_Speedster_Mesh")
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Base_Speedster", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE'); mod.object = arm_obj; mod.use_vertex_groups = True
    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Base_Speedster", tex_size=1024, ao_mix=0.20)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Base_Speedster")
    core.render_check_sheet(arm_obj, mesh_obj, os.path.join(RENDER_DIR, "check_v5_Base_Speedster.png"), pose_fn=heroic_idle_pose, height_center=2.15)
    print("DONE Base_Speedster:", info)


def build_base_modern_speedster():
    """2. CHOSEN_v5_Base_ModernSpeedster — Exact user Sonic 06/Generations Modern Blue Sonic (5.15 studs!)."""
    arm_src, meshes = om_retarget.load_om_scene(
        os.path.join(OM_DIR, "Sonic.blend"),
        keep_meshes=["sonic.smd", "boots.smd", "spinequills.smd"],
    )
    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True); bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Long flowing downward-sweeping Modern Sonic blue quills (1:1 to user's 2 Modern Sonic refs!)
    om_retarget.pose_bone_world(arm_src, "TopQuill",     rot_world_deg=(-8.0, 0.0, 0.0), scale=(0.90, 1.18, 1.04))
    om_retarget.pose_bone_world(arm_src, "MiddleQuill",  rot_world_deg=(-10.0, 0.0, 0.0), scale=(0.90, 1.22, 1.04))
    om_retarget.pose_bone_world(arm_src, "MiddleQuills", rot_world_deg=(-12.0, 0.0, 0.0), scale=(0.92, 1.22, 1.04))
    om_retarget.pose_bone_world(arm_src, "BottomQuills", rot_world_deg=(-14.0, 0.0, 0.0), scale=(0.92, 1.20, 1.02))
    om_retarget.pose_bone_world(arm_src, "LSpineQuill",  rot_world_deg=(-18.0, 0.0, 0.0), scale=(0.86, 1.24, 1.08))
    om_retarget.pose_bone_world(arm_src, "RSpineQuill",  rot_world_deg=(-18.0, 0.0, 0.0), scale=(0.86, 1.24, 1.08))

    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  32.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  20.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  16.0, -5.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    for fb in ("LM1", "LI1", "LP1"): om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 18.0, -14.0))
    for fb in ("LM2", "LI2", "LP2"): om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 22.0, -12.0))

    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -32.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -20.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -16.0,  5.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
    for fb in ("RM1", "RI1", "RP1"): om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -18.0, 14.0))
    for fb in ("RM2", "RI2", "RP2"): om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -22.0, 12.0))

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
    joints_raw = {
        "root": Vector((0.0, p_pelvis.y, p_lhip.z + 0.03)), "pelvis": Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist": Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest": Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck": Vector((0.0, p_neck.y, p_neck.z)), "head_top": Vector((0.0, p_neck.y, p_neck.z + 0.48)),
        "tail_base": om_retarget.get_posed_bone_world(arm_src, "Tail"),
        "tail_tip":  om_retarget.get_posed_bone_world(arm_src, "Tail", use_tail=True),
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

    # Apply exact tall Modern Sonic proportions with smooth downward-curving blue quills (no upward tip hook!)
    m_mod.apply_authentic_modern_sonic_proportions(meshes, joints_raw, quill_lift=-0.11, quill_len=0.11)

    clean_sonic_royal_blue_fur(richness_rgb=(0.05, 0.22, 0.90), shadow_rgb=(0.015, 0.07, 0.46))
    om_retarget.fix_broken_smd_pbr(default_rough=0.46, rough_overrides={"Eyes": 0.14, "Accessories": 0.34})
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=5.05)

    sonic_mesh = next((m for m in meshes if "sonic" in m.name.lower()), meshes[0])
    add_colored_iris_eyes(sonic_mesh, iris_rgb=(0.06, 0.84, 0.24))  # Iconic Modern Sonic Emerald-Green eyes!

    boots_mesh = next((m for m in meshes if "boots" in m.name.lower()), meshes[0])
    extras = m_mod.add_modern_shoes_and_framed_buckles(boots_mesh)

    src = core.join_objects(meshes, "Base_Modern_Src")
    om_retarget.remap_vertex_groups_to_r15(src, m_mod.SONIC_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(src, target_tris=14000)
    mesh_obj = core.join_objects([src] + extras, "Base_ModernSpeedster_Mesh")
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Base_ModernSpeedster", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE'); mod.object = arm_obj; mod.use_vertex_groups = True
    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Base_ModernSpeedster", tex_size=1024, ao_mix=0.20)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Base_ModernSpeedster")
    core.render_check_sheet(arm_obj, mesh_obj, os.path.join(RENDER_DIR, "check_v5_Base_ModernSpeedster.png"), pose_fn=heroic_idle_pose, height_center=2.50, ortho_scale=23.0)
    print("DONE Base_ModernSpeedster:", info)


def build_base_project50():
    """3. CHOSEN_v5_Base_Project50 — Base Black & Crimson Shadow (4.68 studs)."""
    arm_src, meshes = om_retarget.load_om_scene(
        os.path.join(OM_DIR, "Shadow remodel.blend"),
        keep_meshes=["shadowremodel.smd"],
    )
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
    om_retarget.pose_bone_world(arm_src, "LLeg1", rot_world_deg=(0.0, -4.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "LLeg3", rot_world_deg=(0.0,  3.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LFoot", rot_world_deg=(0.0,  1.5,  8.0))
    om_retarget.pose_bone_world(arm_src, "RLeg1", rot_world_deg=(0.0,  4.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "RLeg3", rot_world_deg=(0.0, -3.0,  0.0))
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
        "tail_base": om_retarget.get_posed_bone_world(arm_src, "Tail"),
        "tail_tip":  om_retarget.get_posed_bone_world(arm_src, "Tail", use_tail=True),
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

    om_retarget.fix_broken_smd_pbr(default_rough=0.48, rough_overrides={"Rings": 0.16, "Eyes": 0.12, "Acc": 0.36})
    def set_mat(mn, base, ao_c, rgh=0.48, met=0.0):
        m = bpy.data.materials.get(mn)
        if not m or not m.use_nodes: return
        nt = m.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial'); bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        ao = nt.nodes.new('ShaderNodeAmbientOcclusion'); ao.samples = 16; ao.inputs['Distance'].default_value = 0.28
        mix = nt.nodes.new('ShaderNodeMix'); mix.data_type = 'RGBA'
        mix.inputs['A'].default_value = (*ao_c, 1.0); mix.inputs['B'].default_value = (*base, 1.0)
        nt.links.new(ao.outputs['AO'], mix.inputs['Factor']); nt.links.new(mix.outputs['Result'], bsdf.inputs['Base Color'])
        bsdf.inputs['Roughness'].default_value = rgh; bsdf.inputs['Metallic'].default_value = met
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    # Classic jet-black Shadow fur + blazing crimson stripes + snow-white chest fur + gleaming gold rings!
    set_mat("Body",      (0.055, 0.058, 0.072), (0.014, 0.015, 0.024), rgh=0.46)
    set_mat("Red",       (0.92, 0.05, 0.07),    (0.52, 0.02, 0.03),    rgh=0.40)
    set_mat("ChestFur",  (0.96, 0.96, 0.98),    (0.76, 0.78, 0.84),    rgh=0.58)
    set_mat("Rings",     (1.00, 0.80, 0.12),    (0.64, 0.42, 0.03),    rgh=0.16, met=0.45)
    set_mat("EyeFlare1", (0.94, 0.06, 0.08),    (0.54, 0.02, 0.02),    rgh=0.32)
    e_img = bpy.data.images.get("eyes"); e_mat = bpy.data.materials.get("Eyes")
    if e_mat and e_mat.use_nodes and e_img:
        nt = e_mat.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial'); bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        tex = nt.nodes.new('ShaderNodeTexImage'); tex.image = e_img
        nt.links.new(tex.outputs['Color'], bsdf.inputs['Base Color']); bsdf.inputs['Roughness'].default_value = 0.10
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.68)
    mesh_obj = core.join_objects(meshes, "Base_Project50_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, m_shd.SHADOW_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=14200)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Base_Project50", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE'); mod.object = arm_obj; mod.use_vertex_groups = True
    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Base_Project50", tex_size=1024, ao_mix=0.20)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Base_Project50")
    core.render_check_sheet(arm_obj, mesh_obj, os.path.join(RENDER_DIR, "check_v5_Base_Project50.png"), pose_fn=heroic_idle_pose, height_center=2.30)
    print("DONE Base_Project50:", info)


def build_base_overdrive():
    """4. CHOSEN_v5_Base_Overdrive — Classic Blue Metal Sonic from Metal sonic.blend (4.55 studs!)."""
    arm_src, meshes = om_retarget.load_om_scene(os.path.join(OM_DIR, "Metal sonic.blend"))
    om_retarget.fix_broken_smd_pbr(default_rough=0.28, rough_overrides={"Eyes": 0.06, "EyeBack": 0.14, "Turbine": 0.18})
    # Make Metal Sonic's iconic glowing crimson LED optics shine brightly inside the black visor!
    for mn in list(bpy.data.materials.keys()):
        if "eye" in mn.lower() and "back" not in mn.lower():
            emat = bpy.data.materials[mn]
            if emat.use_nodes:
                nt = emat.node_tree; nt.nodes.clear()
                out = nt.nodes.new('ShaderNodeOutputMaterial')
                bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
                bsdf.inputs['Base Color'].default_value = (1.00, 0.06, 0.08, 1.0)
                bsdf.inputs['Roughness'].default_value = 0.06
                if 'Emission Color' in bsdf.inputs:
                    bsdf.inputs['Emission Color'].default_value = (1.00, 0.10, 0.08, 1.0)
                    bsdf.inputs['Emission Strength'].default_value = 2.4
                nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    METAL_MAP = {
        "Torso": "__SPLIT_TORSO__", "Head": "Head", "REye": "Head", "LEye": "Head", "LEar": "Head", "REar": "Head",
        "LArm1": "LeftUpperArm", "LArm2": "LeftLowerArm", "LHand": "LeftHand",
        "LT1": "LeftHand", "LT2": "LeftHand", "LT3": "LeftHand", "LM1": "LeftHand", "LM2": "LeftHand",
        "LI1": "LeftHand", "LI2": "LeftHand", "LR1": "LeftHand", "LR2": "LeftHand", "LP1": "LeftHand", "LP2": "LeftHand",
        "RArm1": "RightUpperArm", "RArm2": "RightLowerArm", "RHand": "RightHand",
        "RT1": "RightHand", "RT2": "RightHand", "RT3": "RightHand", "RM1": "RightHand", "RM2": "RightHand",
        "RI1": "RightHand", "RI2": "RightHand", "RR1": "RightHand", "RR2": "RightHand", "RP1": "RightHand", "RP2": "RightHand",
        "LLeg1": "LeftUpperLeg", "LLeg2": "LeftLowerLeg", "LFoot": "LeftFoot", "LFrontFoot": "LeftFoot", "LBackFoot": "LeftFoot",
        "RLeg1": "RightUpperLeg", "RLeg2": "RightLowerLeg", "RFoot": "RightFoot", "RFrontFoot": "RightFoot", "RBackFoot": "RightFoot",
    }

    p_pelvis = om_retarget.get_posed_bone_world(arm_src, "Torso")
    p_neck   = om_retarget.get_posed_bone_world(arm_src, "Head")
    p_lhip   = om_retarget.get_posed_bone_world(arm_src, "LLeg1")
    p_rhip   = om_retarget.get_posed_bone_world(arm_src, "RLeg1")
    joints_raw = {
        "root": Vector((0.0, p_pelvis.y, p_lhip.z + 0.02)), "pelvis": Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist": Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest": Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck": Vector((0.0, p_neck.y, p_neck.z)), "head_top": Vector((0.0, p_neck.y, p_neck.z + 0.44)),
        "l_shoulder": om_retarget.get_posed_bone_world(arm_src, "LArm1"),
        "l_elbow":    om_retarget.get_posed_bone_world(arm_src, "LArm2"),
        "l_wrist":    om_retarget.get_posed_bone_world(arm_src, "LHand"),
        "l_hand_end": om_retarget.get_posed_bone_world(arm_src, "LM2"),
        "r_shoulder": om_retarget.get_posed_bone_world(arm_src, "RArm1"),
        "r_elbow":    om_retarget.get_posed_bone_world(arm_src, "RArm2"),
        "r_wrist":    om_retarget.get_posed_bone_world(arm_src, "RHand"),
        "r_hand_end": om_retarget.get_posed_bone_world(arm_src, "RM2"),
        "l_hip": p_lhip, "l_knee": om_retarget.get_posed_bone_world(arm_src, "LLeg2"),
        "l_ankle": om_retarget.get_posed_bone_world(arm_src, "LFoot"),
        "l_toe":   om_retarget.get_posed_bone_world(arm_src, "LFrontFoot"),
        "r_hip": p_rhip, "r_knee": om_retarget.get_posed_bone_world(arm_src, "RLeg2"),
        "r_ankle": om_retarget.get_posed_bone_world(arm_src, "RFoot"),
        "r_toe":   om_retarget.get_posed_bone_world(arm_src, "RFrontFoot"),
    }
    om_retarget.bake_pose_into_meshes(arm_src, meshes)
    bpy.data.objects.remove(arm_src, do_unlink=True)

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.55)
    mesh_obj = core.join_objects(meshes, "Base_Overdrive_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, METAL_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=14200)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Base_Overdrive", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE'); mod.object = arm_obj; mod.use_vertex_groups = True
    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Base_Overdrive", tex_size=1024, ao_mix=0.22)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Base_Overdrive")
    core.render_check_sheet(arm_obj, mesh_obj, os.path.join(RENDER_DIR, "check_v5_Base_Overdrive.png"), pose_fn=heroic_idle_pose, height_center=2.25)
    print("DONE Base_Overdrive:", info)


def build_base_psychic():
    """5. CHOSEN_v5_Base_Psychic — Base Silver-White Silver (4.85 studs)."""
    arm_src, meshes = om_retarget.load_om_scene(
        os.path.join(OM_DIR, "Silver.blend"),
        keep_meshes=["silver.smd", "head.smd", "blank"],
    )
    om_retarget.fix_broken_smd_pbr(default_rough=0.48, rough_overrides={"Eyes": 0.12, "Glow": 0.06, "Accessories": 0.34})
    glow_mat = bpy.data.materials.get("Glow")
    if glow_mat and glow_mat.use_nodes:
        nt = glow_mat.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial'); bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        bsdf.inputs['Base Color'].default_value = (0.08, 0.94, 1.00, 1.0); bsdf.inputs['Roughness'].default_value = 0.08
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
    om_retarget.pose_bone_world(arm_src, "LLeg1", rot_world_deg=(0.0, -4.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "LLeg3", rot_world_deg=(0.0,  3.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LFoot", rot_world_deg=(0.0,  1.5,  8.0))
    om_retarget.pose_bone_world(arm_src, "RLeg1", rot_world_deg=(0.0,  4.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "RLeg3", rot_world_deg=(0.0, -3.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RFoot", rot_world_deg=(0.0, -1.5, -8.0))

    p_pelvis = om_retarget.get_posed_bone_world(arm_src, "MainTorso")
    p_neck   = om_retarget.get_posed_bone_world(arm_src, "Head")
    p_lhip   = om_retarget.get_posed_bone_world(arm_src, "LLeg1")
    p_rhip   = om_retarget.get_posed_bone_world(arm_src, "RLeg1")
    joints_raw = {
        "root": Vector((0.0, p_pelvis.y, p_lhip.z + 0.03)), "pelvis": Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist": Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest": Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck": Vector((0.0, p_neck.y, p_neck.z)), "head_top": Vector((0.0, p_neck.y, p_neck.z + 0.62)),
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

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.85)
    mesh_obj = core.join_objects(meshes, "Base_Psychic_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, m_sil.SILVER_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=14200)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Base_Psychic", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE'); mod.object = arm_obj; mod.use_vertex_groups = True
    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Base_Psychic", tex_size=1024, ao_mix=0.18)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Base_Psychic")
    core.render_check_sheet(arm_obj, mesh_obj, os.path.join(RENDER_DIR, "check_v5_Base_Psychic.png"), pose_fn=heroic_idle_pose, height_center=2.35, ortho_scale=22.0)
    print("DONE Base_Psychic:", info)


def build_base_guardian():
    """6. CHOSEN_v5_Base_Guardian — Base Crimson-Red Knuckles (4.72 studs)."""
    arm_src, meshes = om_retarget.load_om_scene(os.path.join(OM_DIR, "Knuckles.blend"), keep_meshes=["knuckles.smd"])
    om_retarget.fix_broken_smd_pbr(default_rough=0.48, rough_overrides={"Eyes": 0.12, "Acc": 0.36})

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True); bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  16.0, -4.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -8.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -16.0,  4.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  8.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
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
    joints_raw = {
        "root": Vector((0.0, p_pelvis.y, p_lhip.z + 0.03)), "pelvis": Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist": Vector((0.0, p_pelvis.y, (p_lhip.z + p_chest.z) * 0.55)),
        "chest": Vector((0.0, p_chest.y, p_chest.z)),
        "neck": Vector((0.0, p_neck.y, p_neck.z)), "head_top": Vector((0.0, p_neck.y, p_neck.z + 0.44)),
        "tail_base": om_retarget.get_posed_bone_world(arm_src, "Tail"),
        "tail_tip":  om_retarget.get_posed_bone_world(arm_src, "Tail", use_tail=True),
        "l_shoulder": om_retarget.get_posed_bone_world(arm_src, "LArm1"),
        "l_elbow":    om_retarget.get_posed_bone_world(arm_src, "LArm3"),
        "l_wrist":    om_retarget.get_posed_bone_world(arm_src, "LHand"),
        "l_hand_end": om_retarget.get_posed_bone_world(arm_src, "LHand2", use_tail=True),
        "r_shoulder": om_retarget.get_posed_bone_world(arm_src, "RArm1"),
        "r_elbow":    om_retarget.get_posed_bone_world(arm_src, "RArm3"),
        "r_wrist":    om_retarget.get_posed_bone_world(arm_src, "RHand"),
        "r_hand_end": om_retarget.get_posed_bone_world(arm_src, "RHand2", use_tail=True),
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

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.72)
    mesh_obj = core.join_objects(meshes, "Base_Guardian_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, m_knx.KNUCKLES_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=14200)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Base_Guardian", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE'); mod.object = arm_obj; mod.use_vertex_groups = True
    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Base_Guardian", tex_size=1024, ao_mix=0.20)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Base_Guardian")
    core.render_check_sheet(arm_obj, mesh_obj, os.path.join(RENDER_DIR, "check_v5_Base_Guardian.png"), pose_fn=heroic_idle_pose, height_center=2.30)
    print("DONE Base_Guardian:", info)


def main():
    build_base_speedster()
    build_base_modern_speedster()
    build_base_project50()
    build_base_overdrive()
    build_base_psychic()
    build_base_guardian()


if __name__ == "__main__":
    main()
