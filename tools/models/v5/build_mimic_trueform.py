"""
Build Batch 1 Model 4: CHOSEN_v5_Mimic_TrueForm (Beast / Black Sun Form 2 — matched to Mimic Ref 2)
Uses lanky tall Outcome Memories 2017x.blend (2017x.smd, hiding bright cartoon eyeballs so
the deep sculpted eye hollows remain pitch-black voids!) completely restyled to Mimic Ref 2:
  - Towering lanky nightmare (~6.35 studs tall — ~1.45x Mimic_Disguise!)
  - Deep dark cobalt-blue fur fading to pitch-black tips on drooping quills
  - Pitch-black hollow eye sockets + jagged black crack scar on forehead
  - Pale stone-gray snout & open hinged Jaw lined with stark razor-white fangs
  - Shattered cracked gray-and-black void chest (Voronoi void cracks across front torso!)
  - Long bony dark-blue limbs transitioning to pale stone-gray clawed hands (no white cuffs!)
  - Elongated dark crimson-red shoes with gray ankle collars (no white stripe!)
  - 17-bone Roblox Skinned R15 + Jaw Armature, ~15k tris, 1024x1024 unified PBR
"""

import math
import os
import sys
import bpy
from mathutils import Vector, Euler

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import core
import om_retarget


OM_2017X_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\2017x.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

X2017_BONE_MAP = {
    "Torso":      "LowerTorso",
    "Torso2":     "UpperTorso",

    "Head":       "Head",
    "LEar":       "Head", "REar": "Head",
    "LBrow":      "Head", "RBrow": "Head",
    "Mouth":      "Head", "RCheek": "Head", "LCheek": "Head", "Nose": "Head",
    "UpperTeeth": "Head", "REye": "Head", "LEye": "Head",
    "Jaw":        "Jaw",
    "LowerTeeth": "Jaw",

    "LeftArm":    "LeftUpperArm",
    "LeftElbow":  "LeftLowerArm",
    "LeftHand":   "LeftHand",
    "LeftM1": "LeftHand", "LeftM2": "LeftHand", "LeftM3": "LeftHand",
    "LeftI1": "LeftHand", "LeftI2": "LeftHand", "LeftI3": "LeftHand",
    "LeftR1": "LeftHand", "LeftR2": "LeftHand", "LeftR3": "LeftHand",
    "LeftP1": "LeftHand", "LeftP2": "LeftHand", "LeftP3": "LeftHand",
    "LeftT1": "LeftHand", "LeftT2": "LeftHand",

    "RightArm":   "RightUpperArm",
    "RightElbow": "RightLowerArm",
    "RightHand":  "RightHand",
    "RightM1": "RightHand", "RightM2": "RightHand", "RightM3": "RightHand",
    "RightI1": "RightHand", "RightI2": "RightHand", "RightI3": "RightHand",
    "RightR1": "RightHand", "RightR2": "RightHand", "RightR3": "RightHand",
    "RightP1": "RightHand", "RightP2": "RightHand", "RightP3": "RightHand",
    "RightT1": "RightHand", "RightT2": "RightHand",

    "LeftThigh":  "LeftUpperLeg",
    "LeftCalf":   "LeftLowerLeg",
    "LeftFoot":   "LeftFoot",
    "LeftToe":    "LeftFoot",

    "RightThigh": "RightUpperLeg",
    "RightCalf":  "RightLowerLeg",
    "RightFoot":  "RightFoot",
    "RightToe":   "RightFoot",
}
# Map procedural quill chain Bone.007 .. Bone.018 cleanly to Head!
for _i in range(7, 19):
    X2017_BONE_MAP[f"Bone.{_i:03d}"] = "Head"


def make_cracked_beast_torso_shader(mat, chest_z_lo: float, chest_z_hi: float):
    """Deep dark royal-blue torso with Mimic Ref 2's iconic shattered gray-and-black cracked chest!"""
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    bsdf.inputs['Metallic'].default_value = 0.0
    bsdf.inputs['Roughness'].default_value = 0.62
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    geom = nt.nodes.new('ShaderNodeNewGeometry')
    sep = nt.nodes.new('ShaderNodeSeparateXYZ')
    nt.links.new(geom.outputs['Position'], sep.inputs['Vector'])

    # Front chest patch mask: Y < -0.10, |X| < 0.44, Z in [chest_z_lo .. chest_z_hi]
    abs_x = nt.nodes.new('ShaderNodeMath'); abs_x.operation = 'ABSOLUTE'
    nt.links.new(sep.outputs['X'], abs_x.inputs[0])

    mx = nt.nodes.new('ShaderNodeMapRange'); mx.clamp = True
    mx.inputs['From Min'].default_value = 0.30; mx.inputs['From Max'].default_value = 0.48
    mx.inputs['To Min'].default_value = 1.0; mx.inputs['To Max'].default_value = 0.0
    nt.links.new(abs_x.outputs['Value'], mx.inputs['Value'])

    my = nt.nodes.new('ShaderNodeMapRange'); my.clamp = True
    my.inputs['From Min'].default_value = -0.16; my.inputs['From Max'].default_value = 0.04
    my.inputs['To Min'].default_value = 1.0; my.inputs['To Max'].default_value = 0.0
    nt.links.new(sep.outputs['Y'], my.inputs['Value'])

    mz_lo = nt.nodes.new('ShaderNodeMapRange'); mz_lo.clamp = True
    mz_lo.inputs['From Min'].default_value = chest_z_lo; mz_lo.inputs['From Max'].default_value = chest_z_lo + 0.25
    nt.links.new(sep.outputs['Z'], mz_lo.inputs['Value'])

    mz_hi = nt.nodes.new('ShaderNodeMapRange'); mz_hi.clamp = True
    mz_hi.inputs['From Min'].default_value = chest_z_hi - 0.12; mz_hi.inputs['From Max'].default_value = chest_z_hi + 0.10
    mz_hi.inputs['To Min'].default_value = 1.0; mz_hi.inputs['To Max'].default_value = 0.0
    nt.links.new(sep.outputs['Z'], mz_hi.inputs['Value'])

    m1 = nt.nodes.new('ShaderNodeMath'); m1.operation = 'MULTIPLY'
    nt.links.new(mx.outputs['Result'], m1.inputs[0]); nt.links.new(my.outputs['Result'], m1.inputs[1])
    m2 = nt.nodes.new('ShaderNodeMath'); m2.operation = 'MULTIPLY'
    nt.links.new(mz_lo.outputs['Result'], m2.inputs[0]); nt.links.new(mz_hi.outputs['Result'], m2.inputs[1])
    chest_mask = nt.nodes.new('ShaderNodeMath'); chest_mask.operation = 'MULTIPLY'
    nt.links.new(m1.outputs['Value'], chest_mask.inputs[0]); nt.links.new(m2.outputs['Value'], chest_mask.inputs[1])

    # Voronoi DISTANCE_TO_EDGE creates dramatic angular shattered void cracks across the gray chest!
    mp = nt.nodes.new('ShaderNodeMapping')
    mp.inputs['Scale'].default_value = (4.8, 4.8, 3.2)
    nt.links.new(geom.outputs['Position'], mp.inputs['Vector'])

    vor = nt.nodes.new('ShaderNodeTexVoronoi')
    vor.feature = 'DISTANCE_TO_EDGE'
    vor.inputs['Scale'].default_value = 1.5
    nt.links.new(mp.outputs['Vector'], vor.inputs['Vector'])

    # Thick pitch-black cracks over stone-gray chest plates (stronger black void near top neck!)
    crack_ramp = nt.nodes.new('ShaderNodeValToRGB')
    crack_ramp.color_ramp.elements[0].position = 0.12
    crack_ramp.color_ramp.elements[0].color = (0.015, 0.015, 0.022, 1.0)
    crack_ramp.color_ramp.elements[1].position = 0.28
    crack_ramp.color_ramp.elements[1].color = (0.50, 0.51, 0.54, 1.0)
    nt.links.new(vor.outputs['Distance'], crack_ramp.inputs['Fac'])

    # Dark void collar spreading down from neck into upper chest cracks (exact Ref 2!)
    neck_void = nt.nodes.new('ShaderNodeMapRange'); neck_void.clamp = True
    neck_void.inputs['From Min'].default_value = chest_z_hi - 0.45
    neck_void.inputs['From Max'].default_value = chest_z_hi - 0.05
    nt.links.new(sep.outputs['Z'], neck_void.inputs['Value'])

    mix_neck = nt.nodes.new('ShaderNodeMix')
    mix_neck.data_type = 'RGBA'; mix_neck.blend_type = 'MIX'
    nt.links.new(neck_void.outputs['Result'], mix_neck.inputs['Factor'])
    nt.links.new(crack_ramp.outputs['Color'], mix_neck.inputs['A'])
    mix_neck.inputs['B'].default_value = (0.012, 0.012, 0.018, 1.0)

    # Dark cobalt blue fur with subtle fur grime
    fur_noise = nt.nodes.new('ShaderNodeTexNoise')
    fur_noise.inputs['Scale'].default_value = 12.0; fur_noise.inputs['Detail'].default_value = 6.0
    nt.links.new(geom.outputs['Position'], fur_noise.inputs['Vector'])
    fur_ramp = nt.nodes.new('ShaderNodeValToRGB')
    fur_ramp.color_ramp.elements[0].position = 0.25
    fur_ramp.color_ramp.elements[0].color = (0.02, 0.03, 0.20, 1.0)
    fur_ramp.color_ramp.elements[1].position = 0.80
    fur_ramp.color_ramp.elements[1].color = (0.075, 0.10, 0.48, 1.0)
    nt.links.new(fur_noise.outputs['Fac'], fur_ramp.inputs['Fac'])

    mix_final = nt.nodes.new('ShaderNodeMix')
    mix_final.data_type = 'RGBA'; mix_final.blend_type = 'MIX'
    nt.links.new(chest_mask.outputs['Value'], mix_final.inputs['Factor'])
    nt.links.new(fur_ramp.outputs['Color'], mix_final.inputs['A'])
    nt.links.new(mix_neck.outputs['Result'], mix_final.inputs['B'])
    nt.links.new(mix_final.outputs['Result'], bsdf.inputs['Base Color'])


def style_mimic_trueform_materials(joints: dict):
    """Restyle all 16 clean material slots of 2017x.blend -> Mimic Ref 2 (Beast / Black Sun)!"""
    def set_solid_ao(mat_name, base_rgb, ao_rgb, rough=0.58, noise=0.22):
        mat = bpy.data.materials.get(mat_name)
        if not mat:
            return
        nt = mat.node_tree
        nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial')
        bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        bsdf.inputs['Metallic'].default_value = 0.0
        bsdf.inputs['Roughness'].default_value = rough
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

        ao = nt.nodes.new('ShaderNodeAmbientOcclusion')
        ao.samples = 24; ao.inputs['Distance'].default_value = 0.36
        ramp = nt.nodes.new('ShaderNodeValToRGB')
        ramp.color_ramp.elements[0].position = 0.18
        ramp.color_ramp.elements[0].color = (*ao_rgb, 1.0)
        ramp.color_ramp.elements[1].position = 0.90
        ramp.color_ramp.elements[1].color = (*base_rgb, 1.0)
        nt.links.new(ao.outputs['AO'], ramp.inputs['Fac'])
        col_out = ramp.outputs['Color']

        if noise > 0.01:
            geom = nt.nodes.new('ShaderNodeNewGeometry')
            ns = nt.nodes.new('ShaderNodeTexNoise')
            ns.inputs['Scale'].default_value = 12.0; ns.inputs['Detail'].default_value = 6.0
            nt.links.new(geom.outputs['Position'], ns.inputs['Vector'])
            nr = nt.nodes.new('ShaderNodeValToRGB')
            nr.color_ramp.elements[0].position = 0.25; nr.color_ramp.elements[0].color = (0.64, 0.64, 0.68, 1.0)
            nr.color_ramp.elements[1].position = 0.78; nr.color_ramp.elements[1].color = (1.08, 1.08, 1.10, 1.0)
            nt.links.new(ns.outputs['Fac'], nr.inputs['Fac'])
            mx = nt.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'; mx.blend_type = 'MULTIPLY'
            mx.inputs['Factor'].default_value = noise
            nt.links.new(col_out, mx.inputs['A']); nt.links.new(nr.outputs['Color'], mx.inputs['B'])
            col_out = mx.outputs['Result']

        nt.links.new(col_out, bsdf.inputs['Base Color'])

    # Hide smooth cylinder cuff rings by blending Sleeves into bare stone-gray transition + ragged fur tufts!
    set_solid_ao("Sleeves", base_rgb=(0.055, 0.075, 0.36), ao_rgb=(0.010, 0.014, 0.10), rough=0.62, noise=0.25)
    # Deep dark royal blue fur (Head, Ears, Arms, Legs, Tail)
    for mn in ("Head", "Ears", "Arms", "Legs", "Tail"):
        set_solid_ao(mn, base_rgb=(0.075, 0.10, 0.50), ao_rgb=(0.014, 0.018, 0.14), rough=0.58, noise=0.26)

    # Quills: deep cobalt blue fading smoothly down to PITCH BLACK only near the lower drooping tips!
    q_mat = bpy.data.materials.get("Quills")
    if q_mat:
        nt = q_mat.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial')
        bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        bsdf.inputs['Metallic'].default_value = 0.0; bsdf.inputs['Roughness'].default_value = 0.58
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])
        geom = nt.nodes.new('ShaderNodeNewGeometry')
        sep = nt.nodes.new('ShaderNodeSeparateXYZ')
        nt.links.new(geom.outputs['Position'], sep.inputs['Vector'])
        mr = nt.nodes.new('ShaderNodeMapRange'); mr.clamp = True
        mr.inputs['From Min'].default_value = joints["pelvis"].z - 0.10
        mr.inputs['From Max'].default_value = joints["neck"].z + 0.55
        nt.links.new(sep.outputs['Z'], mr.inputs['Value'])
        qr = nt.nodes.new('ShaderNodeValToRGB')
        qr.color_ramp.elements[0].position = 0.12; qr.color_ramp.elements[0].color = (0.008, 0.008, 0.014, 1.0)
        qr.color_ramp.elements[1].position = 0.78; qr.color_ramp.elements[1].color = (0.075, 0.10, 0.50, 1.0)
        nt.links.new(mr.outputs['Result'], qr.inputs['Fac'])
        nt.links.new(qr.outputs['Color'], bsdf.inputs['Base Color'])

    # Head: deep cobalt blue + dark black forehead crack scar above left eye (Mimic Ref 2!)
    h_mat = bpy.data.materials.get("Head")
    if h_mat:
        nt = h_mat.node_tree
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if bsdf and bsdf.inputs['Base Color'].is_linked:
            base_sock = bsdf.inputs['Base Color'].links[0].from_socket
            geom = nt.nodes.new('ShaderNodeNewGeometry')
            d_scar = nt.nodes.new('ShaderNodeVectorMath'); d_scar.operation = 'DISTANCE'
            nt.links.new(geom.outputs['Position'], d_scar.inputs[0])
            # Forehead scar right above viewer-right (character Left) eye socket
            d_scar.inputs[1].default_value = (0.20, -0.58, joints["neck"].z + 1.18)
            ns = nt.nodes.new('ShaderNodeTexNoise')
            ns.inputs['Scale'].default_value = 9.0; ns.inputs['Detail'].default_value = 8.0
            nt.links.new(geom.outputs['Position'], ns.inputs['Vector'])
            add_n = nt.nodes.new('ShaderNodeMath'); add_n.operation = 'ADD'
            nt.links.new(d_scar.outputs['Value'], add_n.inputs[0])
            mul_n = nt.nodes.new('ShaderNodeMath'); mul_n.operation = 'MULTIPLY'
            nt.links.new(ns.outputs['Fac'], mul_n.inputs[0]); mul_n.inputs[1].default_value = 0.28
            nt.links.new(mul_n.outputs['Value'], add_n.inputs[1])
            sr = nt.nodes.new('ShaderNodeValToRGB')
            sr.color_ramp.elements[0].position = 0.26; sr.color_ramp.elements[0].color = (1.0, 1.0, 1.0, 1.0)
            sr.color_ramp.elements[1].position = 0.36; sr.color_ramp.elements[1].color = (0.0, 0.0, 0.0, 1.0)
            nt.links.new(add_n.outputs['Value'], sr.inputs['Fac'])
            mx = nt.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'; mx.blend_type = 'MIX'
            nt.links.new(sr.outputs['Color'], mx.inputs['Factor'])
            nt.links.new(base_sock, mx.inputs['A'])
            mx.inputs['B'].default_value = (0.006, 0.006, 0.010, 1.0)
            nt.links.new(mx.outputs['Result'], bsdf.inputs['Base Color'])

    # Shattered cracked gray-and-black void chest on Torso!
    t_mat = bpy.data.materials.get("Torso")
    if t_mat:
        make_cracked_beast_torso_shader(t_mat, joints["pelvis"].z + 0.10, joints["neck"].z + 0.05)

    # Pitch-black hollow eye voids (Ref 2!)
    set_solid_ao("Eyes",   base_rgb=(0.006, 0.006, 0.010), ao_rgb=(0.003, 0.003, 0.006), rough=0.18, noise=0.0)
    set_solid_ao("Pupils", base_rgb=(0.006, 0.006, 0.010), ao_rgb=(0.003, 0.003, 0.006), rough=0.18, noise=0.0)

    # Stone-gray snout/muzzle, dark void gums, STARK RAZOR-WHITE FANGS!
    set_solid_ao("Mouth",  base_rgb=(0.56, 0.58, 0.62), ao_rgb=(0.20, 0.21, 0.24), rough=0.60, noise=0.22)
    set_solid_ao("Gums",   base_rgb=(0.04, 0.01, 0.015), ao_rgb=(0.01, 0.005, 0.008), rough=0.35, noise=0.0)
    set_solid_ao("Teeth",  base_rgb=(0.97, 0.97, 0.99), ao_rgb=(0.62, 0.63, 0.68), rough=0.24, noise=0.05)

    # Pale stone-gray clawed monster hands (NO white gloves!)
    for mn in ("Hands", "Fingers", "Thumb"):
        set_solid_ao(mn, base_rgb=(0.58, 0.60, 0.64), ao_rgb=(0.22, 0.23, 0.27), rough=0.58, noise=0.22)

    # Dark crimson elongated boots (NO white stripe, dark soles!)
    set_solid_ao("Feet",   base_rgb=(0.54, 0.030, 0.040), ao_rgb=(0.14, 0.008, 0.012), rough=0.48, noise=0.22)


def beast_roar_pounce_pose(arm_obj):
    """Terrifying Black Sun Beast pounce & roar pose (wide gaping Jaw + towering clawed arms!)."""
    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode='POSE')

    def rot(bname, rx, ry, rz):
        pb = arm_obj.pose.bones.get(bname)
        if pb:
            pb.rotation_mode = 'XYZ'
            pb.rotation_euler = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), 'XYZ')

    rot("LowerTorso", -16, 0, 0)
    rot("UpperTorso", -14, 12, 0)
    rot("Head", 22, -10, -5)
    # Roaring fanged jaw wide open!
    rot("Jaw", 22, 0, 0)

    rot("LeftUpperArm", -56, 12, -28)
    rot("LeftLowerArm", -38, 0, 0)
    rot("RightUpperArm", -48, -12, 28)
    rot("RightLowerArm", -42, 0, 0)

    rot("LeftUpperLeg", -22, 0, -8)
    rot("LeftLowerLeg", 36, 0, 0)
    rot("RightUpperLeg", 14, 0, 8)
    rot("RightLowerLeg", 22, 0, 0)

    bpy.ops.object.mode_set(mode='OBJECT')


def build_mimic_beast_fur_tufts(joints: dict):
    """
    Signature Mimic Ref 2 ragged fur tufts (клочки шерсти) transitioning sharply from
    dark-blue fur into bare pale stone-gray clawed hands, bare gray ankles & jagged shoulders!
    """
    mat_tuft = core.make_ao_shader_material(
        "MT_FurTuft",
        base_rgb=(0.065, 0.09, 0.46),
        ao_rgb=(0.008, 0.010, 0.08),
        roughness=0.60,
        noise_strength=0.22,
        ao_dist=0.30,
    )
    tufts = []
    for sx, tag in ((1.0, "L"), (-1.0, "R")):
        sh = joints["l_shoulder" if sx > 0 else "r_shoulder"]
        wr = joints["l_wrist"    if sx > 0 else "r_wrist"]
        ak = joints["l_ankle"    if sx > 0 else "r_ankle"]
        sh_b = "LeftUpperArm" if sx > 0 else "RightUpperArm"
        wr_b = "LeftLowerArm" if sx > 0 else "RightLowerArm"
        ak_b = "LeftLowerLeg" if sx > 0 else "RightLowerLeg"

        # Jagged hunched shoulder fur spikes (Ref 2!)
        tufts.append(core.make_fur_tuft_cluster(
            f"MT_ShoulderTuft_{tag}",
            anchor_pos=sh + Vector((sx * 0.06, 0.02, 0.14)),
            out_dir=(sx * 0.78, 0.15, 0.62),
            bone_name=sh_b,
            count=3, length=0.34, radius=0.068, spread_deg=34.0, mat=mat_tuft,
        ))
        # Ragged wrist fur ruff flaring down over bare stone-gray monster hands (Ref 2!)
        for angle_deg, sub in ((0, "F"), (120, "O"), (240, "B")):
            rad = math.radians(angle_deg)
            tufts.append(core.make_fur_tuft_cluster(
                f"MT_WristTuft_{tag}_{sub}",
                anchor_pos=wr + Vector((math.cos(rad) * 0.09, math.sin(rad) * 0.09, 0.16)),
                out_dir=(math.cos(rad) * 0.55, math.sin(rad) * 0.55, -0.82),
                bone_name=wr_b,
                count=2, length=0.26, radius=0.048, spread_deg=24.0, mat=mat_tuft,
            ))
        # Ragged ankle fur ruff flaring down over bare stone-gray ankles (Ref 2!)
        for angle_deg, sub in ((20, "F"), (140, "O"), (260, "B")):
            rad = math.radians(angle_deg)
            tufts.append(core.make_fur_tuft_cluster(
                f"MT_AnkleTuft_{tag}_{sub}",
                anchor_pos=ak + Vector((math.cos(rad) * 0.11, math.sin(rad) * 0.11, 0.22)),
                out_dir=(math.cos(rad) * 0.52, math.sin(rad) * 0.52, -0.85),
                bone_name=ak_b,
                count=2, length=0.28, radius=0.052, spread_deg=24.0, mat=mat_tuft,
            ))
    return tufts


def main():
    # Keep 2017x.smd + eyes.smd (shaded PITCH-BLACK VOIDS -> exact hollow black eye sockets of Mimic Ref 2!)
    arm_src, meshes = om_retarget.load_om_scene(
        OM_2017X_BLEND,
        keep_meshes=["2017x.smd", "eyes.smd"],
    )

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # 2017x arms already hang down; angle slightly outward for clean A-pose clearance & open Jaw slightly!
    om_retarget.pose_bone_world(arm_src, "LeftArm",    rot_world_deg=(0.0, -10.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "RightArm",   rot_world_deg=(0.0,  10.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "Jaw",        rot_world_deg=(14.0,  0.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "LeftFoot",   rot_world_deg=(0.0,   0.0,  8.0))
    om_retarget.pose_bone_world(arm_src, "RightFoot",  rot_world_deg=(0.0,   0.0, -8.0))

    p_pelvis = om_retarget.get_posed_bone_world(arm_src, "Torso")
    p_waist  = om_retarget.get_posed_bone_world(arm_src, "Torso2")
    p_neck   = om_retarget.get_posed_bone_world(arm_src, "Head")
    p_jaw    = om_retarget.get_posed_bone_world(arm_src, "Jaw")

    joints_raw = {
        "root":       Vector((0.0, p_pelvis.y, p_pelvis.z + 0.02)),
        "pelvis":     Vector((0.0, p_pelvis.y, p_pelvis.z)),
        "waist":      Vector((0.0, p_waist.y,  p_waist.z)),
        "chest":      Vector((0.0, p_waist.y,  (p_waist.z + p_neck.z) * 0.55)),
        "neck":       Vector((0.0, p_neck.y,   p_neck.z)),
        "head_top":   Vector((0.0, p_neck.y,   p_neck.z + 0.36)),
        "jaw_base":   Vector((0.0, p_jaw.y + 0.04, p_jaw.z)),
        "jaw_tip":    Vector((0.0, p_jaw.y - 0.14, p_jaw.z - 0.04)),

        "l_shoulder": om_retarget.get_posed_bone_world(arm_src, "LeftArm"),
        "l_elbow":    om_retarget.get_posed_bone_world(arm_src, "LeftElbow"),
        "l_wrist":    om_retarget.get_posed_bone_world(arm_src, "LeftHand"),
        "l_hand_end": om_retarget.get_posed_bone_world(arm_src, "LeftM3"),

        "r_shoulder": om_retarget.get_posed_bone_world(arm_src, "RightArm"),
        "r_elbow":    om_retarget.get_posed_bone_world(arm_src, "RightElbow"),
        "r_wrist":    om_retarget.get_posed_bone_world(arm_src, "RightHand"),
        "r_hand_end": om_retarget.get_posed_bone_world(arm_src, "RightM3"),

        "l_hip":      om_retarget.get_posed_bone_world(arm_src, "LeftThigh"),
        "l_knee":     om_retarget.get_posed_bone_world(arm_src, "LeftCalf"),
        "l_ankle":    om_retarget.get_posed_bone_world(arm_src, "LeftFoot"),
        "l_toe":      om_retarget.get_posed_bone_world(arm_src, "LeftToe"),

        "r_hip":      om_retarget.get_posed_bone_world(arm_src, "RightThigh"),
        "r_knee":     om_retarget.get_posed_bone_world(arm_src, "RightCalf"),
        "r_ankle":    om_retarget.get_posed_bone_world(arm_src, "RightFoot"),
        "r_toe":      om_retarget.get_posed_bone_world(arm_src, "RightToe"),
    }

    bpy.ops.object.mode_set(mode='OBJECT')
    om_retarget.bake_pose_into_meshes(arm_src, meshes)
    bpy.data.objects.remove(arm_src, do_unlink=True)

    # Towering nightmare Beast form (~6.35 studs tall — ~1.45x Mimic_Disguise!)
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=6.35)
    style_mimic_trueform_materials(joints)

    mesh_src = core.join_objects(meshes, "Mimic_TrueForm_Src")
    om_retarget.remap_vertex_groups_to_r15(mesh_src, X2017_BONE_MAP, joints, default_bone="Head")
    om_retarget.decimate_preserve_uvs(mesh_src, target_tris=13600)
    tufts = build_mimic_beast_fur_tufts(joints)
    mesh_obj = core.join_objects([mesh_src] + tufts, "Mimic_TrueForm_Mesh")
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Mimic_TrueForm", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_Mimic_TrueForm", tex_size=1024, ao_mix=0.28)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Mimic_TrueForm")

    check_png = os.path.join(RENDER_DIR, "check_v5_Mimic_TrueForm.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=beast_roar_pounce_pose, height_center=3.15, ortho_scale=27.5)
    print("DONE Mimic_TrueForm v5.3:", info)


if __name__ == "__main__":
    main()
