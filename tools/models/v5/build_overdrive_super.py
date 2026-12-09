"""
Build Batch 2 Model 5: CHOSEN_v5_Overdrive_Super (Golden Super Neo Metal Sonic!)
Built from Neo metal sonic.blend and restyled for CHOSEN.EXE into Golden Super Overdrive:
  - Radiant polished Super-Gold metallic armor plates (preserving white trim & crimson vents!)
  - Subtly swept-up aggressive Super crown fins & broadened shoulder silhouette
  - Gleaming platinum-white waist collar/bolts, dark titanium-chrome mechanical joints
  - Blazing scarlet-crimson visor optics & radiant fiery gold-amber chest reactor core
  - Imposing 5.10-stud robotic Super stature, 16-bone Roblox Skinned R15 rig,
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


OM_NEO_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Neo metal sonic.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

NEO_BONE_MAP = {
    "Torso":         "__SPLIT_TORSO__",
    "Head":          "Head",
    "RightEye":      "Head",
    "LeftEye":       "Head",

    "LeftUpperArm":  "LeftUpperArm",
    "LeftLowerArm":  "LeftLowerArm",
    "LeftHand":      "LeftHand",
    "LeftMiddle1":   "LeftHand", "LeftMiddle2": "LeftHand", "LeftMiddle3": "LeftHand",
    "LeftIndex1":    "LeftHand", "LeftIndex2":  "LeftHand", "LeftIndex3":  "LeftHand",
    "LeftRing1":     "LeftHand", "LeftRing2":   "LeftHand", "LeftRing3":   "LeftHand",
    "LeftPinky1":    "LeftHand", "LeftPinky2":  "LeftHand", "LeftPinky3":  "LeftHand",
    "LeftThumb1":    "LeftHand", "LeftThumb2":  "LeftHand", "LeftThumb3":  "LeftHand",

    "RightUpperArm": "RightUpperArm",
    "RightLowerArm": "RightLowerArm",
    "RightHand":     "RightHand",
    "RightMiddle1":  "RightHand", "RightMiddle2": "RightHand", "RightMiddle3": "RightHand",
    "RightIndex1":   "RightHand", "RightIndex2":  "RightHand", "RightIndex3":  "RightHand",
    "RightRing1":    "RightHand", "RightRing2":   "RightHand", "RightRing3":   "RightHand",
    "RightPinky1":   "RightHand", "RightPinky2":  "RightHand", "RightPinky3":  "RightHand",
    "RightThumb1":   "RightHand", "RightThumb2":  "RightHand", "RightThumb3":  "RightHand",

    "LeftThigh":     "LeftUpperLeg",
    "LeftCalf":      "LeftLowerLeg",
    "LeftFoot":      "LeftFoot",

    "RightThigh":    "RightUpperLeg",
    "RightCalf":     "RightLowerLeg",
    "RightFoot":     "RightFoot",
}


def flare_super_neo_crown(mesh_obj):
    """Subtly flare & sharpen Super Overdrive's rear head fins upward for a fiercer Super silhouette!"""
    for v in mesh_obj.data.vertices:
        p = v.co
        if p.z > 1.48 and p.y > 0.08:
            t = min(1.0, (p.y - 0.08) / 0.55)
            p.z += 0.14 * (t ** 1.15)
            p.y += 0.08 * (t ** 1.2)
            p.x *= (1.0 + 0.06 * t)
    mesh_obj.data.update()


def regrade_super_overdrive_gold():
    """Transform blue Neo Metal Sonic plates -> blazing polished Golden Super Overdrive armor!"""
    # Recolor blue armor textures -> luminous Super Gold (preserving white stripes, dark panel seams & red accents!)
    for img in bpy.data.images:
        if img.size[0] <= 4 or img.name.endswith(("n", "r", "Result")):
            continue
        lname = img.name.lower()
        if any(k in lname for k in ("head", "spike", "torso", "shoulder", "arm", "leg", "feet", "skirt", "nose")):
            om_retarget.recolor_blue_fur_to_super_yellow(
                img,
                target_rgb=(1.00, 0.84, 0.18),
                shadow_rgb=(0.64, 0.42, 0.04),
            )

    # Clean broken SMD Metallic/Roughness & set crisp metallic-satin armor roughness
    om_retarget.fix_broken_smd_pbr(
        default_rough=0.28,
        rough_overrides={
            "Head": 0.24, "Spikes": 0.22, "Torso": 0.24, "Shoulders": 0.22,
            "Arms": 0.26, "Legs": 0.26, "Feet": 0.26, "SkirtThing": 0.28,
            "WaistCollar": 0.20, "WaistBolts": 0.18, "Joints": 0.34, "Limbs": 0.32,
            "Hands": 0.30, "Fingers": 0.26, "Thumb": 0.26,
            "Eyes": 0.06, "TorsoThing": 0.10,
        },
    )

    # Make Eyes blazing glowing crimson-scarlet optics (with dark visor surround preserved!)
    eye_mat = bpy.data.materials.get("Eyes")
    if eye_mat and eye_mat.use_nodes:
        nt = eye_mat.node_tree
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if bsdf and bsdf.inputs['Base Color'].is_linked:
            src = bsdf.inputs['Base Color'].links[0].from_socket
            hs = nt.nodes.new('ShaderNodeHueSaturation')
            hs.inputs['Saturation'].default_value = 1.40
            hs.inputs['Value'].default_value = 1.65
            nt.links.new(src, hs.inputs['Color'])
            nt.links.new(hs.outputs['Color'], bsdf.inputs['Base Color'])

    # Make central chest reactor core (`TorsoThing`) glow radiant golden-amber plasma!
    core_mat = bpy.data.materials.get("TorsoThing")
    if core_mat and core_mat.use_nodes:
        nt = core_mat.node_tree
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if bsdf:
            for lk in list(bsdf.inputs['Base Color'].links):
                nt.links.remove(lk)
            bsdf.inputs['Base Color'].default_value = (1.00, 0.72, 0.08, 1.0)
            bsdf.inputs['Roughness'].default_value = 0.08


def overdrive_hover_pose(arm_obj):
    """Menacing floating Super Overdrive jet-hover command pose!"""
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
        pb_root.location = Vector((0.0, 0.0, 0.38))
    rot("LowerTorso", -8, 10, 0)
    rot("UpperTorso", -10, -14, 0)
    rot("Head", 12, 12, 0)

    rot("RightUpperArm", -52, -12, 26)
    rot("RightLowerArm", -22, 0, 0)
    rot("LeftUpperArm", 24, 0, -30)
    rot("LeftLowerArm", -34, 0, 12)

    rot("LeftUpperLeg", 14, 0, -6)
    rot("LeftLowerLeg", 22, 0, 0)
    rot("LeftFoot", 32, 0, 0)
    rot("RightUpperLeg", -16, 0, 6)
    rot("RightLowerLeg", 42, 0, 0)
    rot("RightFoot", 28, 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')


def main():
    arm_src, meshes = om_retarget.load_om_scene(OM_NEO_BLEND)
    for m in meshes:
        flare_super_neo_crown(m)
    regrade_super_overdrive_gold()

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Already in a great A-pose! Just refine elbow/claw poise & clean stance
    om_retarget.pose_bone_world(arm_src, "LeftUpperArm",  rot_world_deg=(0.0,  10.0, -4.0))
    om_retarget.pose_bone_world(arm_src, "LeftLowerArm",  rot_world_deg=(0.0,   6.0, -10.0))
    om_retarget.pose_bone_world(arm_src, "RightUpperArm", rot_world_deg=(0.0, -10.0,  4.0))
    om_retarget.pose_bone_world(arm_src, "RightLowerArm", rot_world_deg=(0.0,  -6.0,  10.0))

    for side, sgn in (("Left", 1.0), ("Right", -1.0)):
        for f in ("Index", "Middle", "Ring", "Pinky"):
            om_retarget.pose_bone_world(arm_src, f"{side}{f}1", rot_world_deg=(0.0, sgn * 16.0, -sgn * 8.0))
            om_retarget.pose_bone_world(arm_src, f"{side}{f}2", rot_world_deg=(0.0, sgn * 22.0, -sgn * 6.0))
            om_retarget.pose_bone_world(arm_src, f"{side}{f}3", rot_world_deg=(0.0, sgn * 18.0, -sgn * 4.0))

    p_pelvis = om_retarget.get_posed_bone_world(arm_src, "Torso")
    p_neck   = om_retarget.get_posed_bone_world(arm_src, "Head")
    p_lhip   = om_retarget.get_posed_bone_world(arm_src, "LeftThigh")
    p_rhip   = om_retarget.get_posed_bone_world(arm_src, "RightThigh")

    joints_raw = {
        "root":       Vector((0.0, p_pelvis.y, p_lhip.z + 0.04)),
        "pelvis":     Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist":      Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest":      Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck":       Vector((0.0, p_neck.y,   p_neck.z)),
        "head_top":   Vector((0.0, p_neck.y,   p_neck.z + 0.85)),

        "l_shoulder": om_retarget.get_posed_bone_world(arm_src, "LeftUpperArm"),
        "l_elbow":    om_retarget.get_posed_bone_world(arm_src, "LeftLowerArm"),
        "l_wrist":    om_retarget.get_posed_bone_world(arm_src, "LeftHand"),
        "l_hand_end": om_retarget.get_posed_bone_world(arm_src, "LeftMiddle3"),

        "r_shoulder": om_retarget.get_posed_bone_world(arm_src, "RightUpperArm"),
        "r_elbow":    om_retarget.get_posed_bone_world(arm_src, "RightLowerArm"),
        "r_wrist":    om_retarget.get_posed_bone_world(arm_src, "RightHand"),
        "r_hand_end": om_retarget.get_posed_bone_world(arm_src, "RightMiddle3"),

        "l_hip":      p_lhip,
        "l_knee":     om_retarget.get_posed_bone_world(arm_src, "LeftCalf"),
        "l_ankle":    om_retarget.get_posed_bone_world(arm_src, "LeftFoot"),
        "l_toe":      om_retarget.get_posed_bone_world(arm_src, "LeftFoot") + Vector((0.0, -0.32, -0.10)),

        "r_hip":      p_rhip,
        "r_knee":     om_retarget.get_posed_bone_world(arm_src, "RightCalf"),
        "r_ankle":    om_retarget.get_posed_bone_world(arm_src, "RightFoot"),
        "r_toe":      om_retarget.get_posed_bone_world(arm_src, "RightFoot") + Vector((0.0, -0.32, -0.10)),
    }

    bpy.ops.object.mode_set(mode='OBJECT')
    om_retarget.bake_pose_into_meshes(arm_src, meshes)
    bpy.data.objects.remove(arm_src, do_unlink=True)

    # Tall commanding Super Overdrive stature (5.10 studs)
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=5.10)

    mesh_obj = core.join_objects(meshes, "Overdrive_Super_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, NEO_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=15000)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Overdrive_Super", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Overdrive_Super", tex_size=1024, ao_mix=0.22)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Overdrive_Super")

    check_png = os.path.join(RENDER_DIR, "check_v5_Overdrive_Super.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=overdrive_hover_pose, height_center=2.50, ortho_scale=22.4)
    print("DONE Overdrive_Super:", info)


if __name__ == "__main__":
    main()
