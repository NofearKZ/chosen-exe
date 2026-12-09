"""
Build Batch 1 Model 1: CHOSEN_v5_ClassicX (Classic.EXE — 1:1 matched to Ref 2.4)
Uses authentic Steve outcome.blend from Outcome Memories archive:
  - Exact gritty retro Classic Sonic.EXE face, glowing red-white eyes, blood tears & smirk
  - Fixes SMD Metallic/Roughness links -> clean matte retro horror PBR
  - Poses T-pose -> relaxed Roblox R15 A-pose & remaps all 44 artist weights -> 16-bone Roblox R15
  - Decimates 21.7k -> ~14.0k tris preserving UVs, Dual-UV bakes 1024x1024 unified PBR
"""

import math
import os
import sys
import bpy
from mathutils import Vector, Euler

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import core
import om_retarget


OM_CLASSIC_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Steve outcome.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

STEVE_BONE_MAP = {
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
    "RHand": "RightHand",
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


def classic_exe_pose(arm_obj):
    """Sinister Classic Sonic.EXE sprint-point pose (inspired by Ref 2.4!)."""
    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode='POSE')

    def rot(bname, rx, ry, rz):
        pb = arm_obj.pose.bones.get(bname)
        if pb:
            pb.rotation_mode = 'XYZ'
            pb.rotation_euler = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), 'XYZ')

    rot("LowerTorso", -8, 12, 4)
    rot("UpperTorso", -10, -14, -5)
    rot("Head", 14, 6, -6)

    rot("LeftUpperArm", -54, 10, -24)
    rot("LeftLowerArm", -22, 0, 8)
    rot("RightUpperArm", 24, 0, 28)
    rot("RightLowerArm", -54, 0, -16)

    rot("LeftUpperLeg", -20, 0, -6)
    rot("LeftLowerLeg", 28, 0, 0)
    rot("RightUpperLeg", 14, 0, 6)
    rot("RightLowerLeg", 18, 0, 0)

    bpy.ops.object.mode_set(mode='OBJECT')


def style_chosen_classic_x(mesh_src, joints: dict):
    """
    Distinct CHOSEN.EXE ClassicX visual identity (moves clearly away from raw Steve Outcome):
      - Deeper, richer royal-midnight classic Sega EXE blue (instead of pale dusty pastel blue!)
      - Crisp stylized horror shading & deeper crimson shoes with clean bold white strap
      - Sleek subtle 3D cheek & shoulder fur tufts + piercing glowing crimson-white pupils
    """
    import numpy as np
    for img_name in ("body", "skin", "acc"):
        img = bpy.data.images.get(img_name)
        if not img:
            continue
        w, h = img.size[0], img.size[1]
        px = np.array(img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        # Shift pale pastel blue -> deep rich classic Sonic.EXE royal cobalt blue (Ref 2.4!)
        blue_m = np.clip(((b - np.maximum(r, g * 0.90)) - 0.02) / 0.10, 0.0, 1.0)
        px[:, :, 0] = r * (1.0 - blue_m) + np.clip(r * 0.34, 0.0, 1.0) * blue_m
        px[:, :, 1] = g * (1.0 - blue_m) + np.clip(g * 0.42, 0.0, 1.0) * blue_m
        px[:, :, 2] = b * (1.0 - blue_m) + np.clip(b * 0.96 + 0.04, 0.0, 1.0) * blue_m
        # Crisp bright white gloves & straps + rich crimson shoes
        if img_name == "acc":
            red_m = np.clip(((r - np.maximum(g, b)) - 0.14) / 0.18, 0.0, 1.0)
            px[:, :, 0] = px[:, :, 0] * (1.0 - red_m) + np.clip(r * 1.15, 0.0, 1.0) * red_m
            px[:, :, 1] = px[:, :, 1] * (1.0 - red_m) + (g * 0.65) * red_m
            px[:, :, 2] = px[:, :, 2] * (1.0 - red_m) + (b * 0.65) * red_m
        img.pixels.foreach_set(px.ravel())
        img.pack()

    # Rich deep classic Sonic.EXE royal cobalt blue via ShaderNodeHueSaturation on Body material!
    body_mat = bpy.data.materials.get("Body")
    if body_mat and body_mat.use_nodes:
        nt = body_mat.node_tree
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if bsdf and bsdf.inputs['Base Color'].is_linked:
            src_s = bsdf.inputs['Base Color'].links[0].from_socket
            hsv = nt.nodes.new('ShaderNodeHueSaturation')
            hsv.inputs['Hue'].default_value = 0.515
            hsv.inputs['Saturation'].default_value = 1.48
            hsv.inputs['Value'].default_value = 0.46
            nt.links.new(src_s, hsv.inputs['Color'])
            nt.links.new(hsv.outputs['Color'], bsdf.inputs['Base Color'])

    mat_tuft = core.make_ao_shader_material(
        "CX_FurTuft",
        base_rgb=(0.055, 0.11, 0.50),
        ao_rgb=(0.014, 0.025, 0.16),
        roughness=0.56,
        ao_dist=0.28,
    )
    neck = joints["neck"]
    tufts = []
    for sx, tag in ((1.0, "L"), (-1.0, "R")):
        tufts.append(core.make_fur_tuft_cluster(
            f"CX_CheekTuft_{tag}",
            anchor_pos=(sx * 0.62, -0.24, neck.z + 0.42),
            out_dir=(sx * 0.90, -0.15, -0.18),
            bone_name="Head",
            count=2, length=0.20, radius=0.046, spread_deg=22.0, mat=mat_tuft,
        ))
    return tufts


def add_classic_exe_glowing_pupils(mesh_obj):
    """
    Place two crisp glowing crimson iris + hot white core pupil domes cleanly right on
    the front of ClassicX's pitch-black eye hollows (exact Ref 2.4 glowing eyes!).
    """
    eye_mat_idx = next((i for i, m in enumerate(mesh_obj.data.materials) if m and m.name == "Eyes"), -1)
    if eye_mat_idx < 0:
        return []
    verts = mesh_obj.data.vertices
    l_pts, r_pts = [], []
    for p in mesh_obj.data.polygons:
        if p.material_index == eye_mat_idx:
            for vi in p.vertices:
                co = verts[vi].co
                if co.x >= 0:
                    l_pts.append(co.copy())
                else:
                    r_pts.append(co.copy())
    if not l_pts or not r_pts:
        return []

    # Make eye socket void pure pitch-black
    eye_mat = mesh_obj.data.materials[eye_mat_idx]
    eye_mat.use_nodes = True
    nt = eye_mat.node_tree; nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    bsdf.inputs['Base Color'].default_value = (0.008, 0.006, 0.012, 1.0)
    bsdf.inputs['Roughness'].default_value = 0.14
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    mat_red = core.make_ao_shader_material("CX_PupilRed", base_rgb=(1.0, 0.05, 0.07), ao_rgb=(0.95, 0.03, 0.05), roughness=0.06)
    mat_core = core.make_ao_shader_material("CX_PupilCore", base_rgb=(1.0, 0.96, 0.96), ao_rgb=(1.0, 0.94, 0.94), roughness=0.04)

    pupils = []
    for pts, tag in ((l_pts, "L"), (r_pts, "R")):
        cx = sum(p.x for p in pts) / len(pts)
        cz = sum(p.z for p in pts) / len(pts) - 0.03
        # Exact front-most surface Y of this eye socket near center!
        front_ys = [p.y for p in pts if abs(p.x - cx) < 0.12 and abs(p.z - cz) < 0.14]
        fy = min(front_ys) if front_ys else min(p.y for p in pts)
        # Outer vivid crimson glow ring
        p_red = core.make_ellipsoid(f"CX_Red_{tag}", (cx, fy - 0.008, cz), (0.082, 0.035, 0.095), 14, 10, mat=mat_red)
        # Bright piercing white pinpoint center
        p_wht = core.make_ellipsoid(f"CX_Core_{tag}", (cx, fy - 0.038, cz), (0.042, 0.022, 0.050), 10, 8, mat=mat_core)
        for obj in (p_red, p_wht):
            vg = obj.vertex_groups.new(name="Head")
            vg.add(list(range(len(obj.data.vertices))), 1.0, 'REPLACE')
            pupils.append(obj)
    return pupils


def main():
    arm_src, meshes = om_retarget.load_om_scene(OM_CLASSIC_BLEND)
    om_retarget.fix_broken_smd_pbr(
        default_rough=0.56,
        rough_overrides={"Acc": 0.44, "Nose": 0.16, "Skin": 0.58},
    )

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Relax T-pose arms smoothly into Roblox R15 downward A-pose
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

    # Natural stance separating both shoes cleanly
    om_retarget.pose_bone_world(arm_src, "LLeg1", rot_world_deg=(0.0,  2.5, 0.0))
    om_retarget.pose_bone_world(arm_src, "LLeg3", rot_world_deg=(0.0, -2.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "LFoot", rot_world_deg=(0.0,  0.0,  6.0))
    om_retarget.pose_bone_world(arm_src, "RLeg1", rot_world_deg=(0.0, -2.5, 0.0))
    om_retarget.pose_bone_world(arm_src, "RLeg3", rot_world_deg=(0.0,  2.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "RFoot", rot_world_deg=(0.0,  0.0, -6.0))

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
        "_eye_l":     om_retarget.get_posed_bone_world(arm_src, "LEye"),
        "_eye_r":     om_retarget.get_posed_bone_world(arm_src, "REye"),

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

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.48)
    joints.pop("_eye_l", None)
    joints.pop("_eye_r", None)
    mesh_src = core.join_objects(meshes, "ClassicX_Src")
    om_retarget.remap_vertex_groups_to_r15(mesh_src, STEVE_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_src, target_tris=13200)
    tufts = style_chosen_classic_x(mesh_src, joints)
    pupils = add_classic_exe_glowing_pupils(mesh_src)
    mesh_obj = core.join_objects([mesh_src] + tufts + pupils, "ClassicX_Mesh")
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_ClassicX", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_ClassicX", tex_size=1024, ao_mix=0.16)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_ClassicX")

    check_png = os.path.join(RENDER_DIR, "check_v5_ClassicX.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=classic_exe_pose, height_center=2.15)
    print("DONE ClassicX v5.3:", info)


if __name__ == "__main__":
    main()
