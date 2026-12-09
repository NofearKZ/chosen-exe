"""
Comic / Manga Style A/B Pilot Test on Tall Modern Shadow (Project50) & Silver (Psychic):
Builds BOTH models with authentic tall Modern proportions (~5.15 studs, matching user's 2 refs!)
and renders BOTH Comic/Manga options side-by-side so the user can choose before applying further:
  - Variant A: Full 3D Comic/Manga (3D Inverted-Hull Black Ink Outline + 2-Band Cel + Manga Halftone + Sobel Ink)
  - Variant B: Baked Comic/Manga Texture ONLY (2-Band Cel + Manga Halftone + Sobel Ink, NO 3D outline shell)
Does NOT overwrite existing validated GLBs until user picks their favorite variant!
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
import comic_style
import build_project50_super as m_shd
import build_psychic_super as m_sil


OM_DIR = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models"
TMP_TEX_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch\comic_pilot_tex"
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"


def comic_hero_pose(arm_obj):
    """Dynamic IDW/Archie comic cover stance (matches user's Shadow & Silver references!)."""
    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True); bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode='POSE')

    def rot(bname, rx, ry, rz):
        pb = arm_obj.pose.bones.get(bname)
        if pb:
            pb.rotation_mode = 'XYZ'
            pb.rotation_euler = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), 'XYZ')

    rot("LowerTorso", 4, -18, 0)
    rot("UpperTorso", -8, 24, 0)
    rot("Head", 4, -16, 4)
    rot("LeftUpperArm", 18, 0, -24)
    rot("LeftLowerArm", -52, 0, 14)
    rot("RightUpperArm", -34, -14, 28)
    rot("RightLowerArm", -46, 0, -10)
    rot("LeftUpperLeg", -12, 0, -8)
    rot("LeftLowerLeg", 18, 0, 0)
    rot("RightUpperLeg", 14, 0, 8)
    rot("RightLowerLeg", 14, 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')


def enhance_silver_comic_textures():
    """
    Brighten Silver's muted olive-gold cuffs -> gleaming Sonic 06 comic gold,
    keep deep navy boots & bright cyan glow super crisp, and lift dull fur to icy silver-white!
    """
    acc_img = bpy.data.images.get("acc")
    if acc_img and acc_img.size[0] > 0:
        w, h = acc_img.size
        px = np.array(acc_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        # Muted gold/olive cuff regions: warm yellow-brown (r > b * 1.45 & g > b * 1.2 & r > 0.14)
        is_gold = (r > b * 1.45) & (g > b * 1.18) & (r > 0.14)
        px[:, :, 0] = np.where(is_gold, np.clip(r * 1.75 + 0.20, 0.0, 1.0), r)
        px[:, :, 1] = np.where(is_gold, np.clip(g * 1.65 + 0.12, 0.0, 0.92), g)
        px[:, :, 2] = np.where(is_gold, np.clip(b * 0.70, 0.0, 0.24), b)
        # Bright cyan toes / trims
        is_cyan = (b > r * 1.35) & (g > r * 1.25) & (b > 0.25)
        px[:, :, 1] = np.where(is_cyan, np.clip(g * 1.25 + 0.08, 0.0, 1.0), px[:, :, 1])
        px[:, :, 2] = np.where(is_cyan, np.clip(b * 1.25 + 0.10, 0.0, 1.0), px[:, :, 2])
        acc_img.pixels.foreach_set(px.ravel())
        acc_img.update()

    body_img = bpy.data.images.get("body")
    if body_img and body_img.size[0] > 0:
        w, h = body_img.size
        px = np.array(body_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        # Cool silver-white fur (neutral low-saturation grey/white): lift softly to crisp bright silver-white!
        sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
        is_silver_fur = (sat < 0.14) & (r > 0.25)
        px[:, :, 0] = np.where(is_silver_fur, np.clip(r * 1.18 + 0.06, 0.0, 0.96), r)
        px[:, :, 1] = np.where(is_silver_fur, np.clip(g * 1.20 + 0.07, 0.0, 0.97), g)
        px[:, :, 2] = np.where(is_silver_fur, np.clip(b * 1.22 + 0.09, 0.0, 0.99), b)
        body_img.pixels.foreach_set(px.ravel())
        body_img.update()


def prepare_tall_modern_shadow(with_3d_outline: bool, tag: str):
    """Build tall Modern Shadow (5.12 studs, exact ref proportions) in Comic Variant A or B."""
    arm_src, meshes = om_retarget.load_om_scene(
        os.path.join(OM_DIR, "Shadow remodel.blend"),
        keep_meshes=["shadowremodel.smd"],
    )
    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True); bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Flare Shadow's swept-up sharp comic quills for bold iconic silhouette!
    om_retarget.pose_bone_world(arm_src, "TopQuills",    rot_world_deg=(8.0, 0.0, 0.0), scale=(1.02, 1.08, 1.06))
    om_retarget.pose_bone_world(arm_src, "CenterQuill",  rot_world_deg=(6.0, 0.0, 0.0), scale=(1.02, 1.08, 1.06))
    om_retarget.pose_bone_world(arm_src, "BottomQuills", rot_world_deg=(4.0, 0.0, 0.0), scale=(1.02, 1.06, 1.04))

    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  32.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  20.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -5.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -32.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -20.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  5.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
    om_retarget.pose_bone_world(arm_src, "LLeg1", rot_world_deg=(0.0, -5.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LLeg3", rot_world_deg=(0.0,  2.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "LFoot", rot_world_deg=(0.0,  2.0,  8.0))
    om_retarget.pose_bone_world(arm_src, "RLeg1", rot_world_deg=(0.0,  5.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RLeg3", rot_world_deg=(0.0, -2.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "RFoot", rot_world_deg=(0.0, -2.0, -8.0))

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

    # Apply tall sleek athletic Modern Shadow proportions matching user's comic Shadow reference!
    comic_style.apply_modern_hedgehog_proportions(
        meshes, joints_raw,
        leg_stretch=1.62, arm_stretch=1.28, torso_xy=0.88, torso_z=1.22, head_scale=0.84,
        leg_cuff_t=0.52, leg_cuff_z_scale=0.90,
        arm_cuff_t=0.68, arm_cuff_scale=0.92,
        leg_rad=1.14, arm_rad=1.08,
        shoe_xy=0.88, shoe_len=1.04, shoe_z=0.90,
    )

    om_retarget.fix_broken_smd_pbr(default_rough=0.50, rough_overrides={"Rings": 0.16, "Eyes": 0.12, "Acc": 0.36})

    def set_comic_mat(mn, base, rgh=0.50):
        m = bpy.data.materials.get(mn)
        if not m or not m.use_nodes: return
        nt = m.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial'); bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        bsdf.inputs['Base Color'].default_value = (*base, 1.0)
        bsdf.inputs['Roughness'].default_value = rgh
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    # Authentic deep IDW/Archie comic jet-charcoal Shadow fur + fiery crimson stripes (keep Skin texture intact for jet-black nose!)
    set_comic_mat("Body",      (0.026, 0.029, 0.040), rgh=0.52)
    set_comic_mat("Red",       (0.95, 0.04, 0.04),    rgh=0.40)
    set_comic_mat("ChestFur",  (0.96, 0.97, 1.00),    rgh=0.58)
    set_comic_mat("Rings",     (1.00, 0.78, 0.06),    rgh=0.16)
    set_comic_mat("EyeFlare1", (0.96, 0.06, 0.05),    rgh=0.30)
    e_img = bpy.data.images.get("eyes"); e_mat = bpy.data.materials.get("Eyes")
    if e_mat and e_mat.use_nodes and e_img:
        nt = e_mat.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial'); bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        tex = nt.nodes.new('ShaderNodeTexImage'); tex.image = e_img
        nt.links.new(tex.outputs['Color'], bsdf.inputs['Base Color']); bsdf.inputs['Roughness'].default_value = 0.10
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=5.12)
    mesh_obj = core.join_objects(meshes, f"Pilot_Shadow_{tag}")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, m_shd.SHADOW_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=(11400 if with_3d_outline else 14200))
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature(f"Pilot_Shadow_{tag}", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE'); mod.object = arm_obj; mod.use_vertex_groups = True

    comic_style.dual_uv_bake_comic_pbr(
        mesh_obj, TMP_TEX_DIR, f"Pilot_Shadow_{tag}",
        tex_size=1024, halftone_strength=0.32, ink_edge_strength=0.88,
    )
    if with_3d_outline:
        comic_style.add_3d_comic_ink_outline(mesh_obj, base_thickness=0.022, model_name=f"Pilot_Shadow_{tag}", hull_target_tris=6200)

    tris = sum(len(p.vertices) - 2 for p in mesh_obj.data.polygons)
    print(f"PILOT Shadow {tag}: tris={tris}")
    out_png = os.path.join(RENDER_DIR, f"pilot_comic_{tag}_Shadow.png")
    core.render_check_sheet(arm_obj, mesh_obj, out_png, pose_fn=comic_hero_pose, height_center=2.55, ortho_scale=23.5)
    return out_png


def prepare_tall_modern_silver(with_3d_outline: bool, tag: str):
    """Build tall Modern Silver (5.18 studs, exact ref proportions) in Comic Variant A or B."""
    arm_src, meshes = om_retarget.load_om_scene(
        os.path.join(OM_DIR, "Silver.blend"),
        keep_meshes=["silver.smd", "head.smd", "blank"],
    )
    om_retarget.fix_broken_smd_pbr(default_rough=0.48, rough_overrides={"Eyes": 0.12, "Glow": 0.06, "Accessories": 0.34})
    enhance_silver_comic_textures()

    glow_mat = bpy.data.materials.get("Glow")
    if glow_mat and glow_mat.use_nodes:
        nt = glow_mat.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial'); bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        bsdf.inputs['Base Color'].default_value = (0.04, 0.96, 1.00, 1.0); bsdf.inputs['Roughness'].default_value = 0.08
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True); bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  32.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  20.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -5.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -32.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -20.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  5.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
    om_retarget.pose_bone_world(arm_src, "LLeg1", rot_world_deg=(0.0, -5.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LLeg3", rot_world_deg=(0.0,  2.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "LFoot", rot_world_deg=(0.0,  2.0,  8.0))
    om_retarget.pose_bone_world(arm_src, "RLeg1", rot_world_deg=(0.0,  5.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RLeg3", rot_world_deg=(0.0, -2.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "RFoot", rot_world_deg=(0.0, -2.0, -8.0))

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

    # Apply tall sleek Modern Silver proportions (exact leg_cuff_t=0.24 keeps gold boot cuff compact 0.72x!)
    comic_style.apply_modern_hedgehog_proportions(
        meshes, joints_raw,
        leg_stretch=1.66, arm_stretch=1.30, torso_xy=0.86, torso_z=1.22, head_scale=0.82,
        leg_cuff_t=0.24, leg_cuff_z_scale=0.72,
        arm_cuff_t=0.55, arm_cuff_scale=0.78,
        leg_rad=1.16, arm_rad=1.08,
        shoe_xy=0.88, shoe_len=1.06, shoe_z=0.86,
    )

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=5.18)
    mesh_obj = core.join_objects(meshes, f"Pilot_Silver_{tag}")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, m_sil.SILVER_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=(11400 if with_3d_outline else 14200))
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature(f"Pilot_Silver_{tag}", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE'); mod.object = arm_obj; mod.use_vertex_groups = True

    comic_style.dual_uv_bake_comic_pbr(
        mesh_obj, TMP_TEX_DIR, f"Pilot_Silver_{tag}",
        tex_size=1024, halftone_strength=0.32, ink_edge_strength=0.88,
    )
    if with_3d_outline:
        comic_style.add_3d_comic_ink_outline(mesh_obj, base_thickness=0.022, model_name=f"Pilot_Silver_{tag}", hull_target_tris=6200)

    tris = sum(len(p.vertices) - 2 for p in mesh_obj.data.polygons)
    print(f"PILOT Silver {tag}: tris={tris}")
    out_png = os.path.join(RENDER_DIR, f"pilot_comic_{tag}_Silver.png")
    core.render_check_sheet(arm_obj, mesh_obj, out_png, pose_fn=comic_hero_pose, height_center=2.58, ortho_scale=23.8)
    return out_png


def main():
    prepare_tall_modern_shadow(with_3d_outline=True,  tag="A_3DOutline")
    prepare_tall_modern_shadow(with_3d_outline=False, tag="B_BakedOnly")
    prepare_tall_modern_silver(with_3d_outline=True,  tag="A_3DOutline")
    prepare_tall_modern_silver(with_3d_outline=False, tag="B_BakedOnly")


if __name__ == "__main__":
    main()
