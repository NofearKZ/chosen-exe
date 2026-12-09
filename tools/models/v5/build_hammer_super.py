"""
Build Batch 3 Model 2 + Standalone Weapon Prop:
  1. CHOSEN_v5_Hammer_Super (Super Amy — glowing pale rose-champagne gold fur, vibrant ruby/gold
     dress & headband, gleaming gold wrist rings, bright emerald-gold Super eyes, 16-bone R15!)
  2. CHOSEN_v5_Prop_PikoHammer (Standalone 3D Piko Hammer weapon prop from hammer.smd,
     grip-centered at (0,0,0), aligned +Y up, 3.60 studs tall, 1024x1024 baked PBR, GLB + FBX!)
"""

import math
import os
import sys
import numpy as np
import bpy
from mathutils import Vector, Matrix, Euler

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import core
import om_retarget


OM_AMY_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Amy.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

AMY_BONE_MAP = {
    "MainTorso": "__SPLIT_TORSO__",
    "Head":      "Head",
    "REye":      "Head",
    "LEye":      "Head",

    "LArm1": "LeftUpperArm", "LArm2": "LeftUpperArm",
    "LArm3": "LeftLowerArm", "LArm4": "LeftLowerArm", "LArm5": "LeftLowerArm",
    "LHand": "LeftHand",
    "LM1": "LeftHand", "LM2": "LeftHand",
    "LI1": "LeftHand", "LI2": "LeftHand",
    "LP1": "LeftHand", "LP2": "LeftHand",
    "LT1": "LeftHand", "LT2": "LeftHand",

    "RArm1": "RightUpperArm", "RArm2": "RightUpperArm",
    "RArm3": "RightLowerArm", "RArm4": "RightLowerArm", "RArm5": "RightLowerArm",
    "RHand": "RightHand", "Hammer": "RightHand", "AxeHandle": "RightHand",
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


def regrade_super_amy():
    """Transform base pink Amy -> radiant luminous rose-champagne-gold Super Amy!"""
    fur_img = bpy.data.images.get("fur")
    if fur_img:
        w, h = fur_img.size[0], fur_img.size[1]
        px = np.array(fur_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]

        # Pink fur pixels have r > g and b > g (rose/magenta tint), whereas warm peach muzzle/arms have g > b!
        pink_m = np.clip(((r - g) - 0.06) / 0.14, 0.0, 1.0) * np.clip(((b - g * 0.85) - 0.01) / 0.10, 0.0, 1.0)
        lum = np.clip(0.45 * r + 0.35 * g + 0.20 * b, 0.0, 1.0)
        t = np.clip((lum - 0.20) / 0.65, 0.0, 1.0) ** 0.78

        # Radiant pale strawberry-champagne Super Amy gold!
        sr = 0.90 + (1.00 - 0.90) * t
        sg = 0.66 + (0.90 - 0.66) * t
        sb = 0.56 + (0.76 - 0.56) * t

        px[:, :, 0] = r * (1.0 - pink_m) + sr * pink_m
        px[:, :, 1] = g * (1.0 - pink_m) + sg * pink_m
        px[:, :, 2] = b * (1.0 - pink_m) + sb * pink_m
        fur_img.pixels.foreach_set(px.ravel())
        fur_img.pack()

    om_retarget.fix_broken_smd_pbr(default_rough=0.46, rough_overrides={"Eyes": 0.12, "Band": 0.24, "Clothes": 0.40})

    # Make Band (headband & gold accents) gleaming ruby-gold Super finish!
    band_mat = bpy.data.materials.get("Band")
    if band_mat and band_mat.use_nodes:
        bsdf = next((n for n in band_mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if bsdf:
            bsdf.inputs['Metallic'].default_value = 0.28


def hammer_smash_pose(arm_obj):
    """Energetic Super Amy Piko Hammer overhead swing-ready stance!"""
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
        pb_root.location = Vector((0.0, 0.0, 0.22))
    rot("LowerTorso", 8, -14, 4)
    rot("UpperTorso", -8, 22, -4)
    rot("Head", -4, -14, 4)

    rot("RightUpperArm", -110, -18, 22)
    rot("RightLowerArm", -34, 0, 0)
    rot("LeftUpperArm", -38, 24, -26)
    rot("LeftLowerArm", -48, 0, 12)

    rot("LeftUpperLeg", -26, 0, -6)
    rot("LeftLowerLeg", 44, 0, 0)
    rot("LeftFoot", 24, 0, 0)
    rot("RightUpperLeg", 14, 0, 6)
    rot("RightLowerLeg", 30, 0, 0)
    rot("RightFoot", 22, 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')


def build_hammer_super():
    arm_src, meshes = om_retarget.load_om_scene(
        OM_AMY_BLEND,
        keep_meshes=["amy.smd", "head.smd", "normaloutfit.smd", "quills.smd", "shoes.smd", "glovesleeve.smd"],
    )
    regrade_super_amy()

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Clean relaxed heroic R15 A-pose arms
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  18.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -6.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    for fb in ("LM1", "LI1", "LP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 18.0, -14.0))
    for fb in ("LM2", "LI2", "LP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 22.0, -12.0))

    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -18.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  6.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
    for fb in ("RM1", "RI1", "RP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -18.0, 14.0))
    for fb in ("RM2", "RI2", "RP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -22.0, 12.0))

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

    joints_raw = {
        "root":       Vector((0.0, p_pelvis.y, p_lhip.z + 0.03)),
        "pelvis":     Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist":      Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest":      Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck":       Vector((0.0, p_neck.y,   p_neck.z)),
        "head_top":   Vector((0.0, p_neck.y,   p_neck.z + 0.48)),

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

    # Classic agile Hammer height (4.42 studs)
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.42)

    joined_src = core.join_objects(meshes, "Hammer_Super_Mesh")
    om_retarget.remap_vertex_groups_to_r15(joined_src, AMY_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(joined_src, target_tris=14200)
    core.set_smooth(joined_src)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Hammer_Super", joints)
    joined_src.parent = arm_obj
    mod = joined_src.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(joined_src, TEX_DIR, "CHOSEN_v5_Hammer_Super", tex_size=1024, ao_mix=0.20)
    info = core.export_roblox_rig(arm_obj, joined_src, OUT_DIR, "CHOSEN_v5_Hammer_Super")

    check_png = os.path.join(RENDER_DIR, "check_v5_Hammer_Super.png")
    core.render_check_sheet(arm_obj, joined_src, check_png, pose_fn=hammer_smash_pose, height_center=2.18)
    print("DONE Hammer_Super:", info)


def build_piko_hammer_prop():
    """
    Export standalone high-detail 3D Piko Hammer weapon prop (CHOSEN_v5_Prop_PikoHammer.glb/.fbx)
    upright along +Z (Blender) -> +Y (Roblox), bottom grip at Z = 0, height = 3.60 studs!
    """
    arm_src, meshes = om_retarget.load_om_scene(OM_AMY_BLEND, keep_meshes=["hammer.smd"])
    om_retarget.fix_broken_smd_pbr(default_rough=0.30)

    # Remove armature & unparent keeping transform
    hm = meshes[0]
    for mod in list(hm.modifiers):
        if mod.type == 'ARMATURE':
            hm.modifiers.remove(mod)
    mw = hm.matrix_world.copy()
    hm.parent = None
    hm.matrix_world = mw
    bpy.ops.object.select_all(action='DESELECT')
    hm.select_set(True)
    bpy.context.view_layer.objects.active = hm
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    if arm_src:
        bpy.data.objects.remove(arm_src, do_unlink=True)

    # Orient hammer upright along +Z (in Amy.blend hammer handle lies along Y: y=[-0.74, 0.32], head at -Y!)
    pts = [v.co.copy() for v in hm.data.vertices]
    cx = (min(p.x for p in pts) + max(p.x for p in pts)) * 0.5
    cy = (min(p.y for p in pts) + max(p.y for p in pts)) * 0.5
    cz = (min(p.z for p in pts) + max(p.z for p in pts)) * 0.5
    # Center then rotate +90 deg around X so -Y (hammer head) points straight UP (+Z)!
    hm.data.transform(Matrix.Translation(Vector((-cx, -cy, -cz))))
    hm.data.transform(Euler((math.radians(-90.0), 0.0, 0.0), 'XYZ').to_matrix().to_4x4())
    # Verify heavy mallet head is at TOP (+Z); if widest X spread is at bottom, flip 180 deg!
    pts2 = [v.co for v in hm.data.vertices]
    z_mid = (min(p.z for p in pts2) + max(p.z for p in pts2)) * 0.5
    top_w = max(p.x for p in pts2 if p.z >= z_mid) - min(p.x for p in pts2 if p.z >= z_mid)
    bot_w = max(p.x for p in pts2 if p.z < z_mid) - min(p.x for p in pts2 if p.z < z_mid)
    if bot_w > top_w:
        hm.data.transform(Euler((math.radians(180.0), 0.0, 0.0), 'XYZ').to_matrix().to_4x4())

    # Normalize to exact Roblox weapon height 3.60 studs standing on Z = 0, centered on X=Y=0
    pts3 = [v.co for v in hm.data.vertices]
    min_z, max_z = min(p.z for p in pts3), max(p.z for p in pts3)
    cx3 = (min(p.x for p in pts3) + max(p.x for p in pts3)) * 0.5
    cy3 = (min(p.y for p in pts3) + max(p.y for p in pts3)) * 0.5
    sc = 3.60 / max(1e-4, max_z - min_z)
    hm.data.transform(Matrix.Diagonal((sc, sc, sc, 1.0)) @ Matrix.Translation(Vector((-cx3, -cy3, -min_z))))
    hm.data.update()

    # Clear leftover Amy vertex groups & keep barrel razor-smooth (minimal decimation!)
    hm.vertex_groups.clear()
    om_retarget.decimate_preserve_uvs(hm, target_tris=7800)
    core.set_smooth(hm)
    hm.name = "CHOSEN_v5_Prop_PikoHammer"

    # Boost golden/crimson Super Piko Hammer sheen
    h_img = bpy.data.images.get("hammer")
    if h_img:
        w, h = h_img.size[0], h_img.size[1]
        px = np.array(h_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        px[:, :, :3] = np.clip(px[:, :, :3] * 1.12, 0.0, 1.0)
        h_img.pixels.foreach_set(px.ravel())
        h_img.pack()

    om_retarget.dual_uv_bake_unified_pbr(hm, TEX_DIR, "CHOSEN_v5_Prop_PikoHammer", tex_size=1024, ao_mix=0.22)

    # Export clean standalone static GLB + FBX + Blend (facing -Z forward, +Y up in Roblox!)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT_DIR, "CHOSEN_v5_Prop_PikoHammer.blend"))
    bpy.ops.object.select_all(action='DESELECT')
    hm.select_set(True)
    bpy.context.view_layer.objects.active = hm
    glb_p = os.path.join(OUT_DIR, "CHOSEN_v5_Prop_PikoHammer.glb")
    fbx_p = os.path.join(OUT_DIR, "CHOSEN_v5_Prop_PikoHammer.fbx")
    bpy.ops.export_scene.gltf(filepath=glb_p, export_format='GLB', use_selection=True, export_yup=True)
    bpy.ops.export_scene.fbx(filepath=fbx_p, use_selection=True, axis_forward='-Z', axis_up='Y', path_mode='COPY', embed_textures=True)
    tris = sum(max(1, len(p.vertices) - 2) for p in hm.data.polygons)
    print(f"DONE Prop_PikoHammer: tris={tris} -> {glb_p}")

    # Quick studio 3-angle check render for Prop_PikoHammer
    core.setup_cycles_gpu(samples=32, denoise=True)
    scene = bpy.context.scene
    scene.render.resolution_x = 1200
    scene.render.resolution_y = 480
    scene.render.filepath = os.path.join(RENDER_DIR, "check_v5_Prop_PikoHammer.png")
    # Dark studio world + lights + floor
    if scene.world is None:
        scene.world = bpy.data.worlds.new("PropWorld")
    scene.world.use_nodes = True
    bg = scene.world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.14, 0.15, 0.18, 1.0)
        bg.inputs[1].default_value = 0.75
    bpy.ops.mesh.primitive_plane_add(size=40.0, location=(0.0, 0.0, 0.0))
    fl = bpy.context.active_object
    fl_mat = bpy.data.materials.new("PropFloor"); fl_mat.use_nodes = True
    fl_mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.18, 0.19, 0.22, 1.0)
    fl_mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.65
    fl.data.materials.append(fl_mat)
    for lname, loc, energy, sz in [("Key", (5, -7, 7), 420, 4.0), ("Fill", (-6, -5, 4), 220, 5.0), ("Rim", (0, 6, 6), 280, 4.0)]:
        ld = bpy.data.lights.new(lname, 'AREA'); ld.energy = energy; ld.size = sz
        lo = bpy.data.objects.new(lname, ld); bpy.context.collection.objects.link(lo)
        lo.location = Vector(loc)
        lo.rotation_euler = (Vector((0, 0, 1.8)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    # 3 turntable copies: Front | 3/4 | Side
    hm.location = Vector((-3.2, 0.0, 0.0))
    for xoff, zrot in ((0.0, 40.0), (3.2, 90.0)):
        dup = hm.copy(); dup.data = hm.data.copy()
        bpy.context.collection.objects.link(dup)
        dup.location = Vector((xoff, 0.0, 0.0))
        dup.rotation_euler = Euler((0.0, 0.0, math.radians(zrot)), 'XYZ')
    cam_d = bpy.data.cameras.new("PropCam"); cam_d.type = 'ORTHO'; cam_d.ortho_scale = 11.2
    cam_o = bpy.data.objects.new("PropCam", cam_d); bpy.context.collection.objects.link(cam_o)
    cam_o.location = Vector((0.0, -14.0, 2.0))
    cam_o.rotation_euler = (Vector((0.0, 0.0, 1.80)) - cam_o.location).to_track_quat('-Z', 'Y').to_euler()
    scene.camera = cam_o
    bpy.ops.render.render(write_still=True)
    print("DONE Prop_PikoHammer render ->", scene.render.filepath)


def main():
    build_hammer_super()
    build_piko_hammer_prop()


if __name__ == "__main__":
    main()
