"""
Build Batch 1 Model 5: CHOSEN_v5_AncientX (Lord X / Sovereign of the Ruined Signal)
Built per user's exact design specification:
  - Enlarged, heavier, broader evolution of ClassicX (~5.50 studs tall — ~1.23x larger than ClassicX!)
  - Bold sculpted 3D carved X-cross scar across the aged weathered chest belly (with dried blood & grime)
  - Heavily weathered, aged, faded slate-indigo fur & worn dusty sallow-tan skin, scuffed gloves & dark worn boots
  - 3D sculpted ragged fur tufts (клочки шерсти) on cheeks, shoulders, neck ruff, elbows, legs & quills!
  - Deep sunken black eye voids with piercing crimson-purple glowing pupils
  - 16-bone Roblox Skinned R15 Armature, ~15.5k tris, 1024x1024 unified PBR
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
from build_classic_x import STEVE_BONE_MAP


OM_CLASSIC_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Steve outcome.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"


def weather_ancient_x_materials(chest_center: Vector):
    """
    Transform base materials into heavily aged, weathered, dusty Lord X / AncientX look:
      - Desaturated aged slate-navy fur with dusty scuffs & dark mottled wear patches
      - Aged sallow-tan worn skin with dry grime, scuffing & dark dried blood halo around chest X
      - Stained weathered gray-white gloves/cuffs & scuffed dark-maroon/charcoal boots
    """
    # 1. Pre-age source textures with NumPy so base hues immediately shift to AncientX palette
    for img_name in ("body", "skin", "acc"):
        img = bpy.data.images.get(img_name)
        if not img:
            continue
        w, h = img.size[0], img.size[1]
        px = np.array(img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]

        # Blue fur pixels -> dark, weathered, dusty desaturated slate-indigo!
        blue_m = np.clip(((b - np.maximum(r, g * 0.90)) - 0.02) / 0.12, 0.0, 1.0)
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        px[:, :, 0] = r * (1.0 - blue_m) + (r * 0.36 + lum * 0.16) * blue_m
        px[:, :, 1] = g * (1.0 - blue_m) + (g * 0.38 + lum * 0.18) * blue_m
        px[:, :, 2] = b * (1.0 - blue_m) + (b * 0.48 + lum * 0.14) * blue_m

        # Peach skin pixels -> aged sallow dusty tan-beige (weathered older skin!)
        peach_m = np.clip(((r - b) - 0.08) / 0.16, 0.0, 1.0) * np.clip((g - 0.20) / 0.25, 0.0, 1.0)
        px[:, :, 0] = px[:, :, 0] * (1.0 - peach_m) + (r * 0.72 + 0.04) * peach_m
        px[:, :, 1] = px[:, :, 1] * (1.0 - peach_m) + (g * 0.66 + 0.03) * peach_m
        px[:, :, 2] = px[:, :, 2] * (1.0 - peach_m) + (b * 0.62 + 0.02) * peach_m

        # White gloves/socks/straps -> dusty stained off-gray-tan
        sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
        white_m = np.clip((lum - 0.42) / 0.25, 0.0, 1.0) * np.clip((0.16 - sat) / 0.10, 0.0, 1.0)
        px[:, :, 0] = px[:, :, 0] * (1.0 - white_m) + (lum * 0.66) * white_m
        px[:, :, 1] = px[:, :, 1] * (1.0 - white_m) + (lum * 0.64) * white_m
        px[:, :, 2] = px[:, :, 2] * (1.0 - white_m) + (lum * 0.60) * white_m

        # Red boots -> weathered dark worn burgundy-maroon
        red_m = np.clip(((r - np.maximum(g, b)) - 0.16) / 0.18, 0.0, 1.0) * np.clip((0.28 - g) / 0.20, 0.0, 1.0)
        px[:, :, 0] = px[:, :, 0] * (1.0 - red_m) + (r * 0.52) * red_m
        px[:, :, 1] = px[:, :, 1] * (1.0 - red_m) + (g * 0.42) * red_m
        px[:, :, 2] = px[:, :, 2] * (1.0 - red_m) + (b * 0.44) * red_m

        img.pixels.foreach_set(px.ravel())
        img.pack()

    om_retarget.fix_broken_smd_pbr(
        default_rough=0.76,  # dry aged weathered fur & worn skin!
        rough_overrides={"Acc": 0.68, "Nose": 0.26, "Skin": 0.72},
    )

    # 2. Layer procedural multi-scale scuffs, dusty wear patches & dark X-scar bleed onto Body, Skin & Acc!
    for mname in ("Body", "Skin", "Acc"):
        mat = bpy.data.materials.get(mname)
        if not mat or not mat.use_nodes:
            continue
        nt = mat.node_tree
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if not bsdf or not bsdf.inputs['Base Color'].is_linked:
            continue
        src = bsdf.inputs['Base Color'].links[0].from_socket
        geom = nt.nodes.new('ShaderNodeNewGeometry')

        # Coarse patchy mottling + fine scratched scuffs (потертости!)
        n_coarse = nt.nodes.new('ShaderNodeTexNoise')
        n_coarse.inputs['Scale'].default_value = 5.5
        n_coarse.inputs['Detail'].default_value = 8.0
        n_coarse.inputs['Roughness'].default_value = 0.72
        nt.links.new(geom.outputs['Position'], n_coarse.inputs['Vector'])

        n_scuff = nt.nodes.new('ShaderNodeTexNoise')
        n_scuff.inputs['Scale'].default_value = 22.0
        n_scuff.inputs['Detail'].default_value = 10.0
        n_scuff.inputs['Roughness'].default_value = 0.78
        nt.links.new(geom.outputs['Position'], n_scuff.inputs['Vector'])

        # Dusty worn light-scuff highlights + dark grime patches
        r_grime = nt.nodes.new('ShaderNodeValToRGB')
        r_grime.color_ramp.elements[0].position = 0.28
        r_grime.color_ramp.elements[0].color = (0.42, 0.38, 0.36, 1.0)
        r_grime.color_ramp.elements[1].position = 0.78
        r_grime.color_ramp.elements[1].color = (1.14, 1.10, 1.04, 1.0)
        nt.links.new(n_coarse.outputs['Fac'], r_grime.inputs['Fac'])

        mix_grime = nt.nodes.new('ShaderNodeMix')
        mix_grime.data_type = 'RGBA'; mix_grime.blend_type = 'MULTIPLY'
        mix_grime.inputs['Factor'].default_value = 0.48
        nt.links.new(src, mix_grime.inputs['A'])
        nt.links.new(r_grime.outputs['Color'], mix_grime.inputs['B'])

        # Dusty dry scuff overlay on edges/patches
        r_dust = nt.nodes.new('ShaderNodeValToRGB')
        r_dust.color_ramp.elements[0].position = 0.62
        r_dust.color_ramp.elements[0].color = (0.0, 0.0, 0.0, 1.0)
        r_dust.color_ramp.elements[1].position = 0.84
        r_dust.color_ramp.elements[1].color = (0.28, 0.28, 0.28, 1.0)
        nt.links.new(n_scuff.outputs['Fac'], r_dust.inputs['Fac'])

        mix_dust = nt.nodes.new('ShaderNodeMix')
        mix_dust.data_type = 'RGBA'; mix_dust.blend_type = 'MIX'
        nt.links.new(r_dust.outputs['Color'], mix_dust.inputs['Factor'])
        nt.links.new(mix_grime.outputs['Result'], mix_dust.inputs['A'])
        mix_dust.inputs['B'].default_value = (0.36, 0.33, 0.31, 1.0)
        out_col = mix_dust.outputs['Result']

        # Dark crimson-black dried wound stain halo right around the chest X-scar!
        if mname in ("Skin", "Body"):
            d_x = nt.nodes.new('ShaderNodeVectorMath'); d_x.operation = 'DISTANCE'
            nt.links.new(geom.outputs['Position'], d_x.inputs[0])
            d_x.inputs[1].default_value = tuple(chest_center)
            halo = nt.nodes.new('ShaderNodeMapRange'); halo.clamp = True
            halo.inputs['From Min'].default_value = 0.22
            halo.inputs['From Max'].default_value = 0.58
            halo.inputs['To Min'].default_value = 0.45
            halo.inputs['To Max'].default_value = 0.0
            nt.links.new(d_x.outputs['Value'], halo.inputs['Value'])

            mul_h = nt.nodes.new('ShaderNodeMath'); mul_h.operation = 'MULTIPLY'
            nt.links.new(halo.outputs['Result'], mul_h.inputs[0])
            nt.links.new(n_coarse.outputs['Fac'], mul_h.inputs[1])

            mix_scar = nt.nodes.new('ShaderNodeMix')
            mix_scar.data_type = 'RGBA'; mix_scar.blend_type = 'MIX'
            nt.links.new(mul_h.outputs['Value'], mix_scar.inputs['Factor'])
            nt.links.new(out_col, mix_scar.inputs['A'])
            mix_scar.inputs['B'].default_value = (0.16, 0.018, 0.024, 1.0)
            out_col = mix_scar.outputs['Result']

        nt.links.new(out_col, bsdf.inputs['Base Color'])


def add_ancient_x_pupils(mesh_obj):
    """Deep pitch-black eye hollows with piercing ancient crimson-violet glowing pupils."""
    eye_mat_idx = next((i for i, m in enumerate(mesh_obj.data.materials) if m and m.name == "Eyes"), -1)
    if eye_mat_idx < 0:
        return []
    verts = mesh_obj.data.vertices
    l_pts, r_pts = [], []
    for p in mesh_obj.data.polygons:
        if p.material_index == eye_mat_idx:
            for vi in p.vertices:
                co = verts[vi].co
                (l_pts if co.x >= 0 else r_pts).append(co.copy())
    if not l_pts or not r_pts:
        return []

    eye_mat = mesh_obj.data.materials[eye_mat_idx]
    eye_mat.use_nodes = True
    nt = eye_mat.node_tree; nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    bsdf.inputs['Base Color'].default_value = (0.005, 0.004, 0.008, 1.0)
    bsdf.inputs['Roughness'].default_value = 0.14
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    mat_red = core.make_ao_shader_material("AX_PupilCrimson", base_rgb=(0.98, 0.04, 0.14), ao_rgb=(0.82, 0.02, 0.10), roughness=0.06)
    mat_core = core.make_ao_shader_material("AX_PupilCore", base_rgb=(1.0, 0.90, 0.94), ao_rgb=(1.0, 0.88, 0.92), roughness=0.04)

    pupils = []
    for pts, tag in ((l_pts, "L"), (r_pts, "R")):
        cx = sum(p.x for p in pts) / len(pts)
        cz = sum(p.z for p in pts) / len(pts) - 0.03
        front_ys = [p.y for p in pts if abs(p.x - cx) < 0.15 and abs(p.z - cz) < 0.18]
        fy = min(front_ys) if front_ys else min(p.y for p in pts)
        p_red = core.make_ellipsoid(f"AX_Red_{tag}", (cx, fy - 0.010, cz), (0.092, 0.040, 0.105), 14, 10, mat=mat_red)
        p_wht = core.make_ellipsoid(f"AX_Core_{tag}", (cx, fy - 0.044, cz), (0.044, 0.024, 0.052), 10, 8, mat=mat_core)
        for obj in (p_red, p_wht):
            vg = obj.vertex_groups.new(name="Head")
            vg.add(list(range(len(obj.data.vertices))), 1.0, 'REPLACE')
            pupils.append(obj)
    return pupils


def build_ancient_x_additions(mesh_src, joints: dict):
    """
    Build ALL signature user-requested AncientX additions:
      1. Bold 3D carved X-cross scar seated flush across the weathered chest belly!
      2. 3D sculpted ragged fur tufts (клочки шерсти) on cheeks, shoulders, neck ruff,
         elbows, calves & back quills!
    """
    mat_tuft = core.make_ao_shader_material(
        "AX_FurTuft",
        base_rgb=(0.14, 0.18, 0.34),
        ao_rgb=(0.04, 0.05, 0.12),
        roughness=0.76,
        noise_strength=0.38,
        noise_scale=12.0,
        ao_dist=0.32,
    )
    mat_scar = core.make_ao_shader_material(
        "AX_ChestXScar",
        base_rgb=(0.24, 0.018, 0.024),
        ao_rgb=(0.05, 0.005, 0.008),
        roughness=0.44,
        noise_strength=0.25,
        noise_scale=16.0,
        ao_dist=0.22,
    )

    # Locate EXACT center of the peach oval belly (not throat!) so the X cross sits 100% flush!
    z_chest = joints["pelvis"].z * 0.42 + joints["neck"].z * 0.58
    chest_verts = [
        v.co for v in mesh_src.data.vertices
        if abs(v.co.x) < 0.22 and abs(v.co.z - z_chest) < 0.18 and v.co.y < 0.0
    ]
    front_y = min(p.y for p in chest_verts) if chest_verts else -0.56
    chest_center = Vector((0.0, front_y + 0.012, z_chest))

    additions = []

    # 1. Bold carved X-cross scar seated 100% FLUSH on center of belly (крест на груди!)
    additions.append(core.make_chest_x_scar(
        "AX_ChestCrossX",
        center_pos=chest_center,
        width=0.56,
        height=0.62,
        depth=0.036,
        bone_name="UpperTorso",
        mat=mat_scar,
    ))

    # 2. Bold expressive 3D ragged fur tufts (клочки шерсти) on cheeks, shoulders, elbows, calves & back!
    neck = joints["neck"]
    l_sh, r_sh = joints["l_shoulder"], joints["r_shoulder"]
    l_el, r_el = joints["l_elbow"], joints["r_elbow"]
    l_kn, r_kn = joints["l_knee"], joints["r_knee"]

    for sx, tag in ((1.0, "L"), (-1.0, "R")):
        additions.append(core.make_fur_tuft_cluster(
            f"AX_Tuft_Cheek_{tag}",
            anchor_pos=(sx * 0.78, -0.28, neck.z + 0.50),
            out_dir=(sx * 0.94, -0.14, -0.20),
            bone_name="Head",
            count=3, length=0.46, radius=0.095, spread_deg=28.0, mat=mat_tuft,
        ))
        additions.append(core.make_fur_tuft_cluster(
            f"AX_Tuft_Quill_{tag}",
            anchor_pos=(sx * 0.68, 0.50, neck.z + 1.34),
            out_dir=(sx * 0.78, 0.48, 0.36),
            bone_name="Head",
            count=3, length=0.46, radius=0.095, spread_deg=26.0, mat=mat_tuft,
        ))
        sh = l_sh if sx > 0 else r_sh
        sh_bone = "LeftUpperArm" if sx > 0 else "RightUpperArm"
        additions.append(core.make_fur_tuft_cluster(
            f"AX_Tuft_Shoulder_{tag}",
            anchor_pos=sh + Vector((sx * 0.06, 0.04, 0.10)),
            out_dir=(sx * 0.88, 0.20, 0.38),
            bone_name=sh_bone,
            count=3, length=0.40, radius=0.085, spread_deg=32.0, mat=mat_tuft,
        ))
        el = l_el if sx > 0 else r_el
        additions.append(core.make_fur_tuft_cluster(
            f"AX_Tuft_Elbow_{tag}",
            anchor_pos=el + Vector((sx * 0.05, 0.05, 0.02)),
            out_dir=(sx * 0.80, 0.42, -0.22),
            bone_name=sh_bone,
            count=3, length=0.30, radius=0.065, spread_deg=26.0, mat=mat_tuft,
        ))
        kn = l_kn if sx > 0 else r_kn
        leg_bone = "LeftLowerLeg" if sx > 0 else "RightLowerLeg"
        additions.append(core.make_fur_tuft_cluster(
            f"AX_Tuft_Knee_{tag}",
            anchor_pos=kn + Vector((sx * 0.05, 0.08, -0.04)),
            out_dir=(sx * 0.45, 0.84, -0.24),
            bone_name=leg_bone,
            count=3, length=0.32, radius=0.066, spread_deg=24.0, mat=mat_tuft,
        ))

    additions.append(core.make_fur_tuft_cluster(
        "AX_Tuft_NeckRuff",
        anchor_pos=(0.0, 0.44, neck.z - 0.12),
        out_dir=(0.0, 0.90, 0.32),
        bone_name="UpperTorso",
        count=3, length=0.42, radius=0.090, spread_deg=36.0, mat=mat_tuft,
    ))

    return additions, chest_center


def lord_x_sovereign_pose(arm_obj):
    """Imposing Lord X / AncientX Void Shockwave pose (heavy hunched elder sovereign!)."""
    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode='POSE')

    def rot(bname, rx, ry, rz):
        pb = arm_obj.pose.bones.get(bname)
        if pb:
            pb.rotation_mode = 'XYZ'
            pb.rotation_euler = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), 'XYZ')

    rot("LowerTorso", -8, -8, 0)
    rot("UpperTorso", -12, -12, 3)
    rot("Head", 18, 16, -6)

    # Heavy sovereign wide open intimidation stance showing off the carved chest X-scar clearly!
    rot("LeftUpperArm", 16, 0, -34)
    rot("LeftLowerArm", -48, 0, 14)
    rot("RightUpperArm", 22, 0, 36)
    rot("RightLowerArm", -52, 0, -14)

    rot("LeftUpperLeg", -16, 0, -8)
    rot("LeftLowerLeg", 22, 0, 0)
    rot("RightUpperLeg", 14, 0, 8)
    rot("RightLowerLeg", 18, 0, 0)

    bpy.ops.object.mode_set(mode='OBJECT')


def main():
    # Built from enlarged ClassicX lineage (NOT Kolossos!) per user spec!
    arm_src, meshes = om_retarget.load_om_scene(OM_CLASSIC_BLEND)

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Heavier, wider elder Lord X posture (broader shoulders & slightly heavier relaxed arms)
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  26.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  18.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -7.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    for fb in ("LM1", "LI1", "LP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 22.0, -14.0))
    for fb in ("LM2", "LI2", "LP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 26.0, -12.0))

    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -26.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -18.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  7.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
    for fb in ("RM1", "RI1", "RP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -22.0, 14.0))
    for fb in ("RM2", "RI2", "RP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -26.0, 12.0))

    # Heavier wider stance
    om_retarget.pose_bone_world(arm_src, "LLeg1", rot_world_deg=(0.0,  4.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "LLeg3", rot_world_deg=(0.0, -3.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "LFoot", rot_world_deg=(0.0,  0.0,  8.0))
    om_retarget.pose_bone_world(arm_src, "RLeg1", rot_world_deg=(0.0, -4.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "RLeg3", rot_world_deg=(0.0,  3.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "RFoot", rot_world_deg=(0.0,  0.0, -8.0))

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

    # Enlarged imposing AncientX height (~5.50 studs — ~1.23x larger than ClassicX!)
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=5.50)

    # Subtle broader heavy Juggernaut X/Y bulk (+7% wider torso/shoulders!)
    bulk = Matrix.Diagonal((1.07, 1.05, 1.00, 1.0))
    for m in meshes:
        m.data.transform(bulk)
        m.data.update()
    for k in joints:
        joints[k] = bulk @ joints[k]

    mesh_src = core.join_objects(meshes, "AncientX_Src")
    om_retarget.remap_vertex_groups_to_r15(mesh_src, STEVE_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_src, target_tris=12600)

    # Add sculpted 3D chest X-cross scar + 3D ragged fur tufts + glowing crimson-violet pupils!
    additions, chest_center = build_ancient_x_additions(mesh_src, joints)
    pupils = add_ancient_x_pupils(mesh_src)
    weather_ancient_x_materials(chest_center)

    mesh_obj = core.join_objects([mesh_src] + additions + pupils, "AncientX_Mesh")
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_AncientX", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_AncientX", tex_size=1024, ao_mix=0.26)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_AncientX")

    check_png = os.path.join(RENDER_DIR, "check_v5_AncientX.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=lord_x_sovereign_pose, height_center=2.70, ortho_scale=25.0)
    print("DONE AncientX v5.4 (Enlarged ClassicX + Chest X + Wear + Fur Tufts):", info)


if __name__ == "__main__":
    main()
