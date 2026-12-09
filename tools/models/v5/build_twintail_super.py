"""
Build Batch 3 Model 3: CHOSEN_v5_TwinTail_Super (Super Tails!)
Built from Tails.blend (tails.smd + tails1.smd + acc.smd + eyeopenl/r + eyewhite, skipping canon & emotes)
and restyled for CHOSEN.EXE into radiant Super Tails:
  - Luminous bright sunlit golden-yellow Super Tails fur (clearly brighter & more radiant than base orange!)
  - Gleaming snow-white belly, cheek fluff & twin tail tips
  - Sparkling sky-aqua Super eyes & crisp glossy crimson/white boots + snow-white gloves
  - 18-bone Roblox Skinned R15 + live TailL & TailR Armature (helicopter twin-tail spin ready!)
  - Dual-UV Cycles GPU baked into ONE unified 1024x1024 PBR material!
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


OM_TAILS_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Tails.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

TAILS_BONE_MAP = {
    "MainTorso": "__SPLIT_TORSO__",
    "Head":      "Head",
    "LEar":      "Head",
    "REar":      "Head",
    "LEye":      "Head",
    "REye":      "Head",

    "LTail1": "TailL", "LTail2": "TailL",
    "RTail1": "TailR", "RTail2": "TailR",

    "LArm1": "LeftUpperArm", "LArm2": "LeftUpperArm",
    "LArm3": "LeftLowerArm", "LArm4": "LeftLowerArm", "LArm5": "LeftLowerArm",
    "LHand": "LeftHand",

    "RArm1": "RightUpperArm", "RArm2": "RightUpperArm",
    "RArm3": "RightLowerArm", "RArm4": "RightLowerArm", "RArm5": "RightLowerArm",
    "RHand": "RightHand",

    "LLeg1": "LeftUpperLeg", "LLeg2": "LeftUpperLeg",
    "LLeg3": "LeftLowerLeg", "LLeg4": "LeftLowerLeg",
    "LFoot": "LeftFoot",

    "RLeg1": "RightUpperLeg", "RLeg2": "RightUpperLeg",
    "RLeg3": "RightLowerLeg", "RLeg4": "RightLowerLeg",
    "RFoot": "RightFoot",
}


def regrade_super_tails():
    """Recolor warm orange Tails fur -> radiant glowing sunlit Super Tails gold!"""
    body_img = bpy.data.images.get("body.001")
    if body_img:
        w, h = body_img.size[0], body_img.size[1]
        px = np.array(body_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]

        # Orange fur mask (r > b + 0.14) — leaves crisp white belly, cheek fluff & nose untouched!
        orange_m = np.clip(((r - b) - 0.14) / 0.18, 0.0, 1.0) * np.clip((0.80 - b) / 0.25, 0.0, 1.0)
        lum = np.clip(0.45 * r + 0.45 * g + 0.10 * b, 0.0, 1.0)
        t = np.clip((lum - 0.18) / 0.65, 0.0, 1.0) ** 0.78

        # Luminous Super Tails bright golden-sunbeam yellow!
        sr = 0.90 + (1.00 - 0.90) * t
        sg = 0.72 + (0.94 - 0.72) * t
        sb = 0.14 + (0.42 - 0.14) * t

        px[:, :, 0] = r * (1.0 - orange_m) + sr * orange_m
        px[:, :, 1] = g * (1.0 - orange_m) + sg * orange_m
        px[:, :, 2] = b * (1.0 - orange_m) + sb * orange_m
        body_img.pixels.foreach_set(px.ravel())
        body_img.pack()

    om_retarget.fix_broken_smd_pbr(default_rough=0.48, rough_overrides={"Eyes.001": 0.12, "Clothes.001": 0.36})

    # Make TailWhite crisp gleaming snow-white (removes dark black border UV band on tails1.smd!)
    tw_mat = bpy.data.materials.get("TailWhite")
    if tw_mat and tw_mat.use_nodes:
        nt = tw_mat.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial')
        bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        bsdf.inputs['Base Color'].default_value = (0.98, 0.98, 1.00, 1.0)
        bsdf.inputs['Roughness'].default_value = 0.50
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])


def remove_cannon_mount_disc(acc_obj):
    """Remove the 46 right-arm cannon-mount disc vertices from acc.smd before posing."""
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(acc_obj.data)
    mw = acc_obj.matrix_world
    del_verts = [v for v in bm.verts if (mw @ v.co).x < -0.15 and (mw @ v.co).z > 0.22]
    if del_verts:
        bmesh.ops.delete(bm, geom=del_verts, context='VERTS')
    bm.to_mesh(acc_obj.data)
    bm.free()
    acc_obj.data.update()


def mirror_posed_left_glove_to_right(acc_obj):
    """
    AFTER posing & baking the clean Left Glove + Cuff into final A-pose,
    duplicate ONLY the posed Left Glove verts (identified by L-arm/hand vertex groups, never cutting cuff!)
    and mirror cleanly across X = 0 onto the posed Right Arm with 100% RightHand weights!
    """
    import bmesh
    rglove = acc_obj.copy()
    rglove.data = acc_obj.data.copy()
    rglove.name = "rglove_mirrored.smd"
    bpy.context.collection.objects.link(rglove)

    vg_names = {g.index: g.name for g in rglove.vertex_groups}
    keep_indices = set()
    for v in rglove.data.vertices:
        # Left glove & wrist cuff live strictly on LArm*/LHand/LM*/LI*/LP*/LT* (or above shoe height z > 0.16 on +X side)
        bnames = [vg_names.get(g.group, "") for g in v.groups if g.weight > 0.05]
        is_lglove_vg = any(
            bn.startswith(("LArm", "LHand", "LM", "LI", "LP", "LR", "LT"))
            for bn in bnames
        )
        if is_lglove_vg or (v.co.x > 0.04 and v.co.z > 0.15):
            keep_indices.add(v.index)

    bm = bmesh.new()
    bm.from_mesh(rglove.data)
    bm.verts.ensure_lookup_table()
    non_lglove = [v for v in bm.verts if v.index not in keep_indices]
    if non_lglove:
        bmesh.ops.delete(bm, geom=non_lglove, context='VERTS')
    for v in bm.verts:
        v.co.x = -v.co.x
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(rglove.data)
    bm.free()
    rglove.data.update()

    # Assign clean Right-arm/hand source bone group so remap_vertex_groups_to_r15 maps it 100% to RightHand!
    rglove.vertex_groups.clear()
    vg = rglove.vertex_groups.new(name="RHand")
    vg.add(list(range(len(rglove.data.vertices))), 1.0, 'REPLACE')
    return rglove


def twin_tail_flight_pose(arm_obj):
    """Energetic Super Tails twin-tail aerial hover pose (tails fanned high, arms forward-wide!)."""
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
        pb_root.location = Vector((0.0, 0.0, 0.42))
    rot("LowerTorso", -18, 0, 0)
    rot("UpperTorso", -10, 8, 0)
    rot("Head", 22, -8, 4)

    rot("LeftUpperArm", -34, 0, -38)
    rot("LeftLowerArm", -28, 0, 10)
    rot("RightUpperArm", -38, 0, 38)
    rot("RightLowerArm", -24, 0, -10)

    rot("LeftUpperLeg", 18, 0, -6)
    rot("LeftLowerLeg", 44, 0, 0)
    rot("LeftFoot", 28, 0, 0)
    rot("RightUpperLeg", -12, 0, 6)
    rot("RightLowerLeg", 54, 0, 0)
    rot("RightFoot", 26, 0, 0)

    # Spread twin tails upward into flight rotor silhouette!
    rot("TailL", 32, 0, 22)
    rot("TailR", 32, 0, -22)
    bpy.ops.object.mode_set(mode='OBJECT')


def main():
    # Skip canon.smd & closed/emote eye meshes!
    arm_src, meshes = om_retarget.load_om_scene(
        OM_TAILS_BLEND,
        keep_meshes=["tails.smd", "tails1.smd", "acc.smd", "eyeopenl.smd", "eyeopenr.smd", "eyewhite.smd"],
    )
    acc_obj = next((m for m in meshes if m.name == "acc.smd"), None)
    if acc_obj is not None:
        remove_cannon_mount_disc(acc_obj)
    regrade_super_tails()

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Relaxed heroic R15 A-pose arms (note: RArm5 acts as RHand on Tails.blend!)
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  18.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -6.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))

    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -18.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  6.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))

    # Clean separated stance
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
    p_rhand  = om_retarget.get_posed_bone_world(arm_src, "RArm5")

    joints_raw = {
        "root":        Vector((0.0, p_pelvis.y, p_lhip.z + 0.02)),
        "pelvis":      Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist":       Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest":       Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck":        Vector((0.0, p_neck.y,   p_neck.z)),
        "head_top":    Vector((0.0, p_neck.y,   p_neck.z + 0.40)),

        "tail_l_base": om_retarget.get_posed_bone_world(arm_src, "LTail1"),
        "tail_l_tip":  om_retarget.get_posed_bone_world(arm_src, "LTail2", use_tail=True),
        "tail_r_base": om_retarget.get_posed_bone_world(arm_src, "RTail1"),
        "tail_r_tip":  om_retarget.get_posed_bone_world(arm_src, "RTail2", use_tail=True),

        "l_shoulder":  om_retarget.get_posed_bone_world(arm_src, "LArm1"),
        "l_elbow":     om_retarget.get_posed_bone_world(arm_src, "LArm3"),
        "l_wrist":     p_lhand,
        "l_hand_end":  p_lhand + Vector((0.04, -0.02, -0.08)),

        "r_shoulder":  om_retarget.get_posed_bone_world(arm_src, "RArm1"),
        "r_elbow":     om_retarget.get_posed_bone_world(arm_src, "RArm3"),
        "r_wrist":     p_rhand,
        "r_hand_end":  p_rhand + Vector((-0.04, -0.02, -0.08)),

        "l_hip":       p_lhip,
        "l_knee":      om_retarget.get_posed_bone_world(arm_src, "LLeg3"),
        "l_ankle":     om_retarget.get_posed_bone_world(arm_src, "LFoot"),
        "l_toe":       om_retarget.get_posed_bone_world(arm_src, "LFoot") + Vector((0.0, -0.16, -0.07)),

        "r_hip":       p_rhip,
        "r_knee":      om_retarget.get_posed_bone_world(arm_src, "RLeg3"),
        "r_ankle":     om_retarget.get_posed_bone_world(arm_src, "RFoot"),
        "r_toe":       om_retarget.get_posed_bone_world(arm_src, "RFoot") + Vector((0.0, -0.16, -0.07)),
    }

    bpy.ops.object.mode_set(mode='OBJECT')
    om_retarget.bake_pose_into_meshes(arm_src, meshes)
    bpy.data.objects.remove(arm_src, do_unlink=True)

    # Mirror the cleanly posed Left Glove -> Right Arm AFTER baking so symmetry is 100% exact!
    if acc_obj is not None:
        rglove = mirror_posed_left_glove_to_right(acc_obj)
        meshes.append(rglove)

    # Mirror Right wrist & hand_end cleanly from Left wrist/hand_end!
    joints_raw["r_wrist"]    = Vector((-joints_raw["l_wrist"].x,    joints_raw["l_wrist"].y,    joints_raw["l_wrist"].z))
    joints_raw["r_hand_end"] = Vector((-joints_raw["l_hand_end"].x, joints_raw["l_hand_end"].y, joints_raw["l_hand_end"].z))

    # Agile compact TwinTail height (4.15 studs)
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.15)

    # Remap weights cleanly (rglove already has RHand -> RightHand!)
    mesh_obj = core.join_objects(meshes, "TwinTail_Super_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, TAILS_BONE_MAP, joints, default_bone="UpperTorso")

    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=14200)
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_TwinTail_Super", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_TwinTail_Super", tex_size=1024, ao_mix=0.18)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_TwinTail_Super")

    check_png = os.path.join(RENDER_DIR, "check_v5_TwinTail_Super.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=twin_tail_flight_pose, height_center=2.05)
    print("DONE TwinTail_Super:", info)


if __name__ == "__main__":
    main()
