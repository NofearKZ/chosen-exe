"""
Build Model: CHOSEN_v5_Project50_Super (Tall Modern Comic Variant A Super Shadow!)
Built from Shadow remodel.blend (shadowremodel.smd only — skipping gun.smd) and restyled
for CHOSEN.EXE into tall Modern IDW/Manga Comic Super Shadow (5.12 studs):
  - Tall slender Modern Sonic 06 / IDW proportions (long legs, slim torso, compact head & cuffs)
  - Luminous pale champagne-cream gold fur + blazing crimson-scarlet quill/limb stripes
  - Snow-cream chest fur, jet-black nose, crimson Super Shadow eyes & gleaming gold Inhibitor Rings
  - Swept-up flared Super Shadow quills + sleek red/white/black hover Air Shoes
  - Comic/Manga Variant A: 2-band directional cel-shading + 45-deg Manga Ben-Day halftone +
    Sobel color-border ink + true 3D Inverted-Hull Black Ink Silhouette (doubleSided=False, <= 18k tris!)
  - 17-bone Roblox Skinned R15 + Tail rig!
"""

import math
import os
import sys
import bpy
from mathutils import Vector, Euler

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import core
import om_retarget
import comic_style


OM_SHADOW_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Shadow remodel.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

SHADOW_BONE_MAP = {
    "MainTorso":    "__SPLIT_TORSO__",
    "SpineQuills":  "UpperTorso",
    "Tail":         "Tail",

    "Head":         "Head",
    "REye":         "Head",
    "LEye":         "Head",
    "TopQuills":    "Head",
    "CenterQuill":  "Head",
    "BottomQuills": "Head",
    "REar":         "Head",
    "LEar":         "Head",

    "LArm1": "LeftUpperArm", "LArm2": "LeftUpperArm",
    "LArm3": "LeftLowerArm", "LArm4": "LeftLowerArm", "LArm5": "LeftLowerArm",
    "LHand": "LeftHand",
    "LM1": "LeftHand", "LM2": "LeftHand",
    "LI1": "LeftHand", "LI2": "LeftHand",
    "LP1": "LeftHand", "LP2": "LeftHand",
    "LT1": "LeftHand", "LT2": "LeftHand",

    "RArm1": "RightUpperArm", "RArm2": "RightUpperArm",
    "RArm3": "RightLowerArm", "RArm4": "RightLowerArm", "RArm5": "RightLowerArm",
    "RHand": "RightHand", "Gun": "RightHand",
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


def chaos_spear_pose(arm_obj):
    """Super Shadow levitating Chaos Spear charge pose (right arm aimed forward, left drawn back!)."""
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
    rot("LowerTorso", 6, -16, 4)
    rot("UpperTorso", -6, 26, -4)
    rot("Head", -4, -18, 2)

    rot("RightUpperArm", -72, -16, 24)
    rot("RightLowerArm", -8, 0, 0)
    rot("LeftUpperArm", 28, 0, -34)
    rot("LeftLowerArm", -48, 0, 14)

    rot("LeftUpperLeg", -26, 0, -6)
    rot("LeftLowerLeg", 46, 0, 0)
    rot("LeftFoot", 26, 0, 0)
    rot("RightUpperLeg", 18, 0, 6)
    rot("RightLowerLeg", 34, 0, 0)
    rot("RightFoot", 24, 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')


def main():
    arm_src, meshes = om_retarget.load_om_scene(
        OM_SHADOW_BLEND,
        keep_meshes=["shadowremodel.smd"],
    )

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Dramatic Super Shadow upward-flared quills!
    om_retarget.pose_bone_world(arm_src, "TopQuills",    rot_world_deg=(22.0, 0.0, 0.0), scale=(1.02, 1.15, 1.15))
    om_retarget.pose_bone_world(arm_src, "CenterQuill",  rot_world_deg=(28.0, 0.0, 0.0), scale=(0.98, 1.15, 1.14))
    om_retarget.pose_bone_world(arm_src, "BottomQuills", rot_world_deg=(24.0, 0.0, 0.0), scale=(1.02, 1.12, 1.10))

    # Relaxed confident R15 A-pose arms
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  32.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  20.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -5.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    for fb in ("LM1", "LI1", "LP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 18.0, -10.0))
    for fb in ("LM2", "LI2", "LP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 22.0, -8.0))

    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -32.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -20.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  5.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
    for fb in ("RM1", "RI1", "RP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -18.0, 10.0))
    for fb in ("RM2", "RI2", "RP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -22.0, 8.0))

    # Clean separated stance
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

    # Tall sleek Modern Shadow proportions (exact approved pilot dimensions!)
    comic_style.apply_modern_hedgehog_proportions(
        meshes, joints_raw,
        leg_stretch=1.62, arm_stretch=1.28, torso_xy=0.88, torso_z=1.22, head_scale=0.84,
        leg_cuff_t=0.52, leg_cuff_z_scale=0.90,
        arm_cuff_t=0.68, arm_cuff_scale=0.92,
        leg_rad=1.14, arm_rad=1.08,
        shoe_xy=0.88, shoe_len=1.04, shoe_z=0.90,
    )

    om_retarget.fix_broken_smd_pbr(default_rough=0.48, rough_overrides={"Rings": 0.16, "Eyes": 0.10, "Acc": 0.36})

    def set_comic_mat(mat_name, base_rgb, rough=0.46):
        m = bpy.data.materials.get(mat_name)
        if not m or not m.use_nodes:
            return
        nt = m.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial')
        bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        bsdf.inputs['Base Color'].default_value = (*base_rgb, 1.0)
        bsdf.inputs['Roughness'].default_value = rough
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    # Iconic IDW Comic Super Shadow: pale champagne-cream gold fur + fiery crimson stripes + snow chest fur!
    # (Leave Skin & Eyes textures untouched so jet-black nose & sharp crimson irises remain crisp!)
    set_comic_mat("Body",      (1.00, 0.93, 0.54), rough=0.46)
    set_comic_mat("Red",       (0.96, 0.05, 0.06), rough=0.38)
    set_comic_mat("ChestFur",  (1.00, 0.98, 0.92), rough=0.56)
    set_comic_mat("Rings",     (1.00, 0.78, 0.06), rough=0.16)
    set_comic_mat("EyeFlare1", (0.98, 0.06, 0.06), rough=0.30)

    e_img = bpy.data.images.get("eyes")
    e_mat = bpy.data.materials.get("Eyes")
    if e_mat and e_mat.use_nodes and e_img:
        nt = e_mat.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial')
        bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        tex = nt.nodes.new('ShaderNodeTexImage'); tex.image = e_img
        nt.links.new(tex.outputs['Color'], bsdf.inputs['Base Color'])
        bsdf.inputs['Roughness'].default_value = 0.10
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    # Normalize to tall Modern Shadow height (5.12 studs)
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=5.12)

    mesh_obj = core.join_objects(meshes, "Project50_Super_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, SHADOW_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=11400)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Project50_Super", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    # Bake Comic/Manga Cel + Halftone + Sobel Ink + attach 3D Inverted-Hull Black Ink Outline (Variant A!)
    comic_style.dual_uv_bake_comic_pbr(
        mesh_obj, TEX_DIR, "CHOSEN_v5_Project50_Super",
        tex_size=1024, halftone_strength=0.32, ink_edge_strength=0.88,
    )
    comic_style.add_3d_comic_ink_outline(
        mesh_obj, base_thickness=0.022, model_name="CHOSEN_v5_Project50_Super", hull_target_tris=6200,
    )

    # Export cleanly with glTF/Roblox doubleSided=False Principled BSDF ink material
    comic_style.set_comic_ink_export_mode(mesh_obj, for_gltf=True)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Project50_Super")

    # Switch to Cycles camera-only backfacing ink shader for 1:1 check-sheet verification render
    comic_style.set_comic_ink_export_mode(mesh_obj, for_gltf=False)
    check_png = os.path.join(RENDER_DIR, "check_v5_Project50_Super.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=chaos_spear_pose, height_center=2.55, ortho_scale=23.5)
    print("DONE Project50_Super (Comic Variant A):", info)


if __name__ == "__main__":
    main()
