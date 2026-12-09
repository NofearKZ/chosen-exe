"""
Build Pilot Model 2: CHOSEN_v5_OriginalX (2011X — v5.5 CHOSEN.EXE Signature Redesign)
Starts from clean base topology in 2011x.blend, then heavily restyles silhouette,
proportions, posture, materials & details into an unmistakable CHOSEN.EXE 2011X
(faithful to Ref 2.2 while clearly distinct from raw Outcome Memories):
  - Sculpted sleeker, sharper swept-back predator quills with smoked indigo tips
  - Taller, sharper pointed ears + 3D sculpted fur tufts (cheeks, temples, shoulders, elbows, calves)
  - Fixed wide predatory stance (cleanly separated pointed boots, no colliding feet!)
  - Rescaled menacing clawed gloves (0.88x) with individually fanned/curled predator fingers & bloody tips
  - Upgraded obsidian-black boots with sharpened crisp white stripe + 3D weathered silver buckles
  - Deep midnight-cobalt procedural weathered fur, bold crimson chest blood, crimson under-eye blood tears,
    razor-bright glowing scarlet pupils & sharp ivory-fang / dark-cavity grin contrast
  - Clean 17-bone Roblox Skinned R15 + Jaw Armature, Dual-UV Cycles baked into ONE 1024x1024 PBR!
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


OM_2011X_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\2011x.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

X2011_BONE_MAP = {
    "Torso":       "LowerTorso",
    "UpperTorso":  "UpperTorso",
    "LeftCollar":  "UpperTorso",
    "RightCollar": "UpperTorso",

    "Head":       "Head",
    "Quill1":     "Head",
    "Quill2":     "Head",
    "Quill3":     "Head",
    "RightEye":   "Head",
    "LeftEye":    "Head",
    "UpperJaw":   "Head",
    "RightJaw":   "Head",
    "LeftJaw":    "Head",
    "LowerJaw":   "Jaw",

    "LeftArm":     "LeftUpperArm",
    "LeftForearm": "LeftLowerArm",
    "LeftHand":    "LeftHand",
    "LeftIndex1":  "LeftHand", "LeftIndex2":  "LeftHand", "LeftIndex3":  "LeftHand",
    "LeftMiddle1": "LeftHand", "LeftMiddle2": "LeftHand", "LeftMiddle3": "LeftHand",
    "LeftRing1":   "LeftHand", "LeftRing2":   "LeftHand", "LeftRing3":   "LeftHand",
    "LeftPinkie1": "LeftHand", "LeftPinkie2": "LeftHand", "LeftPinkie3": "LeftHand",
    "LeftThumb1":  "LeftHand", "LeftThumb2":  "LeftHand", "LeftThumb3":  "LeftHand",

    "RightArm":     "RightUpperArm",
    "RightForearm": "RightLowerArm",
    "RightHand":    "RightHand",
    "RightIndex1":  "RightHand", "RightIndex2":  "RightHand", "RightIndex3":  "RightHand",
    "RightMiddle1": "RightHand", "RightMiddle2": "RightHand", "RightMiddle3": "RightHand",
    "RightRing1":   "RightHand", "RightRing2":   "RightHand", "RightRing3":   "RightHand",
    "RightPinkie1": "RightHand", "RightPinkie2": "RightHand", "RightPinkie3": "RightHand",
    "RightThumb1":  "RightHand", "RightThumb2":  "RightHand", "RightThumb3":  "RightHand",

    "LeftThigh":  "LeftUpperLeg",
    "LeftCalf":   "LeftLowerLeg",
    "LeftFoot":   "LeftFoot",
    "LeftToe":    "LeftFoot",

    "RightThigh": "RightUpperLeg",
    "RightCalf":  "RightLowerLeg",
    "RightFoot":  "RightFoot",
    "RightToe":   "RightFoot",
}


def sculpt_chosen_silhouette_pre_pose(meshes):
    """
    Visibly reshape quills & ears BEFORE posing/baking so OriginalX has a sharper,
    fiercer CHOSEN.EXE silhouette instead of round Outcome Memories proportions!
    """
    for m in meshes:
        mat0 = m.data.materials[0].name if m.data.materials and m.data.materials[0] else ""
        if mat0 == "Quills":
            # Elongate & sharpen rear swept quills (+16% rear reach, sharper silhouette!)
            for v in m.data.vertices:
                p = v.co
                if p.y > 0.16:
                    t = min(1.0, (p.y - 0.16) / 0.44)
                    p.y += 0.105 * (t ** 1.15)
                    # Subtle upward aggressive flare on top/mid quills
                    if p.z > 1.25:
                        p.z += 0.045 * (t ** 1.2)
                    # Slightly sleeker width taper toward quill tips
                    p.x *= (1.0 - 0.08 * t)
            m.data.update()
        elif mat0 == "Ears":
            # Elongate & sharpen ear tips (+12% taller, slightly pointed outward!)
            z_base = 1.44
            for v in m.data.vertices:
                p = v.co
                if p.z > z_base:
                    t = min(1.0, (p.z - z_base) / 0.27)
                    sign = 1.0 if p.x >= 0.0 else -1.0
                    p.z += 0.040 * (t ** 1.25)
                    p.x += sign * 0.016 * (t ** 1.2)
                    p.y += 0.012 * (t ** 1.3)
            m.data.update()


def fix_and_regrade_2011x_materials():
    """
    Clean broken SMD metallic/roughness links and regrade source textures into
    CHOSEN.EXE's richer horror palette (deeper midnight-cobalt fur, bolder crimson
    chest blood, crisp obsidian boots with sharp white stripe, high-contrast fangs).
    """
    rough_by_mat = {
        "Eyes":   0.08,
        "Nose":   0.18,
        "Teeth":  0.32,
        "Gums":   0.26,
        "Head":   0.58,
        "Quills": 0.56,
        "Ears":   0.58,
        "Mouth":  0.56,
        "Torso":  0.58,
        "Arms":   0.58,
        "Gloves": 0.62,
        "Feet":   0.54,
    }
    for m in bpy.data.materials:
        if not m.use_nodes:
            continue
        nt = m.node_tree
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if bsdf is None:
            continue
        for link in list(bsdf.inputs['Metallic'].links):
            nt.links.remove(link)
        bsdf.inputs['Metallic'].default_value = 0.0

        for link in list(bsdf.inputs['Roughness'].links):
            nt.links.remove(link)
        bsdf.inputs['Roughness'].default_value = rough_by_mat.get(m.name, 0.58)

        if 'Specular IOR Level' in bsdf.inputs:
            bsdf.inputs['Specular IOR Level'].default_value = 0.26

    # 1. Regrade blue fur textures into rich deeper midnight-indigo + subtle worn contrast
    for img_name in ("head", "quill", "ear", "torso", "arm"):
        img = bpy.data.images.get(img_name)
        if not img:
            continue
        w, h = img.size[0], img.size[1]
        px = np.array(img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]

        blue_m = np.clip(((b - np.maximum(r, g * 0.90)) - 0.02) / 0.11, 0.0, 1.0)
        # Deeper rich nocturnal cobalt-indigo horror fur (visibly distinct from OM bright royal blue!)
        px[:, :, 0] = r * (1.0 - blue_m) + np.clip(r * 0.44, 0.0, 1.0) * blue_m
        px[:, :, 1] = g * (1.0 - blue_m) + np.clip(g * 0.50, 0.0, 1.0) * blue_m
        px[:, :, 2] = b * (1.0 - blue_m) + np.clip(b * 0.80 + 0.01, 0.0, 1.0) * blue_m

        # On torso & mouth: enrich existing crimson blood splashes so they read bold & visceral (Ref 2.2!)
        if img_name in ("torso", "mouth", "head"):
            red_blood = np.clip(((r - g * 1.18) - 0.06) / 0.16, 0.0, 1.0) * np.clip((0.55 - b) / 0.25, 0.0, 1.0)
            px[:, :, 0] = px[:, :, 0] * (1.0 - red_blood) + np.clip(r * 1.08, 0.0, 1.0) * red_blood
            px[:, :, 1] = px[:, :, 1] * (1.0 - red_blood) + (g * 0.28) * red_blood
            px[:, :, 2] = px[:, :, 2] * (1.0 - red_blood) + (b * 0.25) * red_blood

        img.pixels.foreach_set(px.ravel())
        img.pack()

    # 2. Sharpen Feet texture: deeper matte obsidian black boot body + cleaner bright chalk-white stripe!
    img_feet = bpy.data.images.get("feet")
    if img_feet:
        w, h = img_feet.size[0], img_feet.size[1]
        px = np.array(img_feet.pixels[:], dtype=np.float32).reshape((h, w, 4))
        lum = 0.299 * px[:, :, 0] + 0.587 * px[:, :, 1] + 0.114 * px[:, :, 2]
        # Crisp S-curve threshold: dark pixels -> obsidian black, stripe pixels -> crisp clean white!
        stripe = np.clip((lum - 0.34) / 0.16, 0.0, 1.0)
        stripe = stripe * stripe * (3.0 - 2.0 * stripe)
        px[:, :, 0] = 0.032 + stripe * 0.86
        px[:, :, 1] = 0.034 + stripe * 0.86
        px[:, :, 2] = 0.042 + stripe * 0.87
        img_feet.pixels.foreach_set(px.ravel())
        img_feet.pack()

    # 3. Deepen gums slightly for sharper fang contrast!
    img_gum = bpy.data.images.get("gum")
    if img_gum:
        w, h = img_gum.size[0], img_gum.size[1]
        px = np.array(img_gum.pixels[:], dtype=np.float32).reshape((h, w, 4))
        px[:, :, 0] *= 0.62
        px[:, :, 1] *= 0.42
        px[:, :, 2] *= 0.45
        img_gum.pixels.foreach_set(px.ravel())
        img_gum.pack()

    # 4. Crisp vivid glowing scarlet pupils on pitch-black eye voids!
    eye_mat = bpy.data.materials.get("Eyes")
    if eye_mat and eye_mat.use_nodes:
        nt = eye_mat.node_tree
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if bsdf and bsdf.inputs['Base Color'].is_linked:
            src_sock = bsdf.inputs['Base Color'].links[0].from_socket
            boost = nt.nodes.new('ShaderNodeHueSaturation')
            boost.inputs['Saturation'].default_value = 1.40
            boost.inputs['Value'].default_value = 1.85
            nt.links.new(src_sock, boost.inputs['Color'])
            nt.links.new(boost.outputs['Color'], bsdf.inputs['Base Color'])


def apply_3d_procedural_horror_detail(mesh_obj, joints: dict):
    """
    Add signature CHOSEN.EXE 3D-space baked shading directly onto the normalized mesh:
      - Smoked black-indigo gradient toward the tips of the swept quills (Quills)
      - Subtle organic weathered fur grain across Head/Quills/Torso
      - Crimson blood tear smudges directly beneath both eye sockets (Head/Mouth)
      - Crimson blood-stained fingertips on the splayed white gloves (Gloves)
    """
    # 1. Smoked dark tips + subtle weathered fur texture on Quills & Head
    for mat_name, tip_darken in (("Quills", True), ("Head", False), ("Torso", False)):
        mat = bpy.data.materials.get(mat_name)
        if not mat or not mat.use_nodes:
            continue
        nt = mat.node_tree
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if not bsdf or not bsdf.inputs['Base Color'].is_linked:
            continue
        orig = bsdf.inputs['Base Color'].links[0].from_socket

        geom = nt.nodes.new('ShaderNodeNewGeometry')
        noise = nt.nodes.new('ShaderNodeTexNoise')
        noise.inputs['Scale'].default_value = 11.0
        noise.inputs['Detail'].default_value = 6.0
        noise.inputs['Roughness'].default_value = 0.60
        nt.links.new(geom.outputs['Position'], noise.inputs['Vector'])

        # Subtle worn fur grain modulation (0.86 .. 1.06)
        grain = nt.nodes.new('ShaderNodeMapRange')
        grain.inputs['From Min'].default_value = 0.25
        grain.inputs['From Max'].default_value = 0.75
        grain.inputs['To Min'].default_value = 0.84
        grain.inputs['To Max'].default_value = 1.05
        grain.clamp = True
        nt.links.new(noise.outputs['Fac'], grain.inputs['Value'])

        mul_g = nt.nodes.new('ShaderNodeMix')
        mul_g.data_type = 'RGBA'
        mul_g.blend_type = 'MULTIPLY'
        mul_g.inputs['Factor'].default_value = 0.55
        nt.links.new(orig, mul_g.inputs['A'])
        nt.links.new(grain.outputs['Result'], mul_g.inputs['B'])
        cur = mul_g.outputs['Result']

        if tip_darken:
            sep = nt.nodes.new('ShaderNodeSeparateXYZ')
            nt.links.new(geom.outputs['Position'], sep.inputs['Vector'])
            tip_m = nt.nodes.new('ShaderNodeMapRange')
            tip_m.inputs['From Min'].default_value = 0.85
            tip_m.inputs['From Max'].default_value = 2.05
            tip_m.clamp = True
            nt.links.new(sep.outputs['Y'], tip_m.inputs['Value'])

            mix_tip = nt.nodes.new('ShaderNodeMix')
            mix_tip.data_type = 'RGBA'
            mix_tip.inputs['B'].default_value = (0.012, 0.015, 0.055, 1.0)
            nt.links.new(tip_m.outputs['Result'], mix_tip.inputs['Factor'])
            nt.links.new(cur, mix_tip.inputs['A'])
            cur = mix_tip.outputs['Result']

        nt.links.new(cur, bsdf.inputs['Base Color'])

    # 2. Crimson blood-stained glove fingertips (authentic killer claws!)
    gloves_mat = bpy.data.materials.get("Gloves")
    if gloves_mat and gloves_mat.use_nodes:
        nt = gloves_mat.node_tree
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if bsdf and bsdf.inputs['Base Color'].is_linked:
            orig = bsdf.inputs['Base Color'].links[0].from_socket
            # Measure exact glove finger lower Z bounds (above sock cuffs, near hand_end)
            hand_z = min(joints["l_hand_end"].z, joints["r_hand_end"].z)
            wrist_z = min(joints["l_wrist"].z, joints["r_wrist"].z)
            geom = nt.nodes.new('ShaderNodeNewGeometry')
            sep = nt.nodes.new('ShaderNodeSeparateXYZ')
            nt.links.new(geom.outputs['Position'], sep.inputs['Vector'])

            # Only affect outer hands (|X| > 0.72), never the sock cuffs around the ankles!
            abs_x = nt.nodes.new('ShaderNodeMath')
            abs_x.operation = 'ABSOLUTE'
            nt.links.new(sep.outputs['X'], abs_x.inputs[0])

            arm_gate = nt.nodes.new('ShaderNodeMapRange')
            arm_gate.inputs['From Min'].default_value = 0.62
            arm_gate.inputs['From Max'].default_value = 0.82
            arm_gate.clamp = True
            nt.links.new(abs_x.outputs['Value'], arm_gate.inputs['Value'])

            # Lower fingertip band below mid-palm
            tip_noise = nt.nodes.new('ShaderNodeTexNoise')
            tip_noise.inputs['Scale'].default_value = 14.0
            tip_noise.inputs['Detail'].default_value = 5.0
            nt.links.new(geom.outputs['Position'], tip_noise.inputs['Vector'])

            z_perturb = nt.nodes.new('ShaderNodeMath')
            z_perturb.operation = 'MULTIPLY_ADD'
            z_perturb.inputs[1].default_value = 0.14
            z_perturb.inputs[2].default_value = -0.07
            nt.links.new(tip_noise.outputs['Fac'], z_perturb.inputs[0])

            z_mod = nt.nodes.new('ShaderNodeMath')
            z_mod.operation = 'ADD'
            nt.links.new(sep.outputs['Z'], z_mod.inputs[0])
            nt.links.new(z_perturb.outputs['Value'], z_mod.inputs[1])

            tip_band = nt.nodes.new('ShaderNodeMapRange')
            tip_band.inputs['From Min'].default_value = hand_z + (wrist_z - hand_z) * 0.42
            tip_band.inputs['From Max'].default_value = hand_z + (wrist_z - hand_z) * 0.08
            tip_band.clamp = True
            nt.links.new(z_mod.outputs['Value'], tip_band.inputs['Value'])

            stain_fac = nt.nodes.new('ShaderNodeMath')
            stain_fac.operation = 'MULTIPLY'
            nt.links.new(arm_gate.outputs['Result'], stain_fac.inputs[0])
            nt.links.new(tip_band.outputs['Result'], stain_fac.inputs[1])

            # Slightly weathered blood-stained glove tips (0.82 max mix so glove seam texture shows through)
            stain_cap = nt.nodes.new('ShaderNodeMath')
            stain_cap.operation = 'MULTIPLY'
            stain_cap.inputs[1].default_value = 0.85
            nt.links.new(stain_fac.outputs['Value'], stain_cap.inputs[0])

            mix_gl = nt.nodes.new('ShaderNodeMix')
            mix_gl.data_type = 'RGBA'
            mix_gl.inputs['B'].default_value = (0.36, 0.012, 0.016, 1.0)
            nt.links.new(stain_cap.outputs['Value'], mix_gl.inputs['Factor'])
            nt.links.new(orig, mix_gl.inputs['A'])
            nt.links.new(mix_gl.outputs['Result'], bsdf.inputs['Base Color'])

    # 3. Crisp crimson blood tears streaming right beneath both black eye sockets (Mouth + Head)
    eye_mi = next((i for i, m in enumerate(mesh_obj.data.materials) if m and m.name == "Eyes"), None)
    if eye_mi is not None:
        l_pts = [mesh_obj.data.vertices[vi].co for p in mesh_obj.data.polygons if p.material_index == eye_mi for vi in p.vertices if mesh_obj.data.vertices[vi].co.x >= 0]
        r_pts = [mesh_obj.data.vertices[vi].co for p in mesh_obj.data.polygons if p.material_index == eye_mi for vi in p.vertices if mesh_obj.data.vertices[vi].co.x < 0]
        if l_pts and r_pts:
            eye_centers = [
                (sum(p.x for p in l_pts) / len(l_pts), min(p.y for p in l_pts), min(p.z for p in l_pts)),
                (sum(p.x for p in r_pts) / len(r_pts), min(p.y for p in r_pts), min(p.z for p in r_pts)),
            ]
            for mname in ("Mouth", "Head"):
                mat = bpy.data.materials.get(mname)
                if not mat or not mat.use_nodes:
                    continue
                nt = mat.node_tree
                bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
                if not bsdf or not bsdf.inputs['Base Color'].is_linked:
                    continue
                orig = bsdf.inputs['Base Color'].links[0].from_socket
                geom = nt.nodes.new('ShaderNodeNewGeometry')
                sep = nt.nodes.new('ShaderNodeSeparateXYZ')
                nt.links.new(geom.outputs['Position'], sep.inputs['Vector'])

                noise = nt.nodes.new('ShaderNodeTexNoise')
                noise.inputs['Scale'].default_value = 14.0
                noise.inputs['Detail'].default_value = 5.0
                nt.links.new(geom.outputs['Position'], noise.inputs['Vector'])

                n_off = nt.nodes.new('ShaderNodeMath')
                n_off.operation = 'MULTIPLY_ADD'
                n_off.inputs[1].default_value = 0.08
                n_off.inputs[2].default_value = -0.04
                nt.links.new(noise.outputs['Fac'], n_off.inputs[0])

                xw = nt.nodes.new('ShaderNodeMath')
                xw.operation = 'ADD'
                nt.links.new(sep.outputs['X'], xw.inputs[0])
                nt.links.new(n_off.outputs['Value'], xw.inputs[1])

                tear_acc = None
                for ecx, ecy, ecz in eye_centers:
                    # Front-only gate
                    fr = nt.nodes.new('ShaderNodeMapRange')
                    fr.inputs['From Min'].default_value = ecy + 0.35
                    fr.inputs['From Max'].default_value = ecy + 0.08
                    fr.clamp = True
                    nt.links.new(sep.outputs['Y'], fr.inputs['Value'])

                    # Vertical tear band right beneath lower eye rim down to cheek/grin edge
                    dx = nt.nodes.new('ShaderNodeMath')
                    dx.operation = 'SUBTRACT'
                    dx.inputs[1].default_value = ecx
                    nt.links.new(xw.outputs['Value'], dx.inputs[0])
                    adx = nt.nodes.new('ShaderNodeMath')
                    adx.operation = 'ABSOLUTE'
                    nt.links.new(dx.outputs['Value'], adx.inputs[0])
                    xm = nt.nodes.new('ShaderNodeMapRange')
                    xm.inputs['From Min'].default_value = 0.14
                    xm.inputs['From Max'].default_value = 0.04
                    xm.clamp = True
                    nt.links.new(adx.outputs['Value'], xm.inputs['Value'])

                    za = nt.nodes.new('ShaderNodeMapRange')
                    za.inputs['From Min'].default_value = ecz - 0.42
                    za.inputs['From Max'].default_value = ecz - 0.24
                    za.clamp = True
                    nt.links.new(sep.outputs['Z'], za.inputs['Value'])

                    zb = nt.nodes.new('ShaderNodeMapRange')
                    zb.inputs['From Min'].default_value = ecz - 0.05
                    zb.inputs['From Max'].default_value = ecz + 0.02
                    zb.inputs['To Min'].default_value = 1.0
                    zb.inputs['To Max'].default_value = 0.0
                    zb.clamp = True
                    nt.links.new(sep.outputs['Z'], zb.inputs['Value'])

                    zm = nt.nodes.new('ShaderNodeMath'); zm.operation = 'MULTIPLY'
                    nt.links.new(za.outputs['Result'], zm.inputs[0])
                    nt.links.new(zb.outputs['Result'], zm.inputs[1])

                    xy = nt.nodes.new('ShaderNodeMath'); xy.operation = 'MULTIPLY'
                    nt.links.new(xm.outputs['Result'], xy.inputs[0])
                    nt.links.new(zm.outputs['Value'], xy.inputs[1])

                    xfr = nt.nodes.new('ShaderNodeMath'); xfr.operation = 'MULTIPLY'
                    nt.links.new(xy.outputs['Value'], xfr.inputs[0])
                    nt.links.new(fr.outputs['Result'], xfr.inputs[1])

                    if tear_acc is None:
                        tear_acc = xfr.outputs['Value']
                    else:
                        mx = nt.nodes.new('ShaderNodeMath'); mx.operation = 'MAXIMUM'
                        nt.links.new(tear_acc, mx.inputs[0])
                        nt.links.new(xfr.outputs['Value'], mx.inputs[1])
                        tear_acc = mx.outputs['Value']

                # Subtle dark crimson tears (0.72 strength so cheek shading reads underneath!)
                cap = nt.nodes.new('ShaderNodeMath')
                cap.operation = 'MULTIPLY'
                cap.inputs[1].default_value = 0.72
                nt.links.new(tear_acc, cap.inputs[0])

                mix_t = nt.nodes.new('ShaderNodeMix')
                mix_t.data_type = 'RGBA'
                mix_t.inputs['B'].default_value = (0.34, 0.008, 0.012, 1.0)
                nt.links.new(cap.outputs['Value'], mix_t.inputs['Factor'])
                nt.links.new(orig, mix_t.inputs['A'])
                nt.links.new(mix_t.outputs['Result'], bsdf.inputs['Base Color'])


def add_chosen_original_x_geometry(feet_obj, head_obj, eyes_obj, joints: dict):
    """
    Add signature CHOSEN.EXE 3D details to OriginalX:
      - Glossy solid pitch-black sclera eyeballs filling the sunken sockets cleanly (Ref 2.2!)
      - Crisp centered glowing scarlet + hot white-core pupils seated on the eyeball surface
      - Sculpted 3D jagged fur tufts (cheeks, brow/temples, shoulders, calves)
      - 3D weathered silver/gunmetal boot buckles seated cleanly on the outer side of each black boot!
    """
    mat_tuft = core.make_ao_shader_material(
        "OX_FurTuft",
        base_rgb=(0.032, 0.058, 0.28),
        ao_rgb=(0.008, 0.012, 0.075),
        roughness=0.58,
        noise_strength=0.26,
        ao_dist=0.30,
    )
    mat_buckle = core.make_ao_shader_material(
        "OX_BootBuckle",
        base_rgb=(0.62, 0.64, 0.68),
        ao_rgb=(0.18, 0.20, 0.24),
        roughness=0.26,
        noise_strength=0.18,
        ao_dist=0.18,
    )

    # Glossy pitch-black sclera material (low roughness so eyeballs catch natural studio/Roblox glint!)
    mat_sclera = bpy.data.materials.new("OX_BlackEyeball")
    mat_sclera.use_nodes = True
    nt_s = mat_sclera.node_tree; nt_s.nodes.clear()
    out_s = nt_s.nodes.new('ShaderNodeOutputMaterial')
    bsdf_s = nt_s.nodes.new('ShaderNodeBsdfPrincipled')
    bsdf_s.inputs['Base Color'].default_value = (0.012, 0.012, 0.018, 1.0)
    bsdf_s.inputs['Roughness'].default_value = 0.08
    if 'Specular IOR Level' in bsdf_s.inputs:
        bsdf_s.inputs['Specular IOR Level'].default_value = 0.75
    nt_s.links.new(bsdf_s.outputs['BSDF'], out_s.inputs['Surface'])

    # Radiant glowing crimson iris halo + white-hot pinpoint core!
    mat_iris = bpy.data.materials.new("OX_GlowingIris")
    mat_iris.use_nodes = True
    nt_i = mat_iris.node_tree; nt_i.nodes.clear()
    out_i = nt_i.nodes.new('ShaderNodeOutputMaterial')
    bsdf_i = nt_i.nodes.new('ShaderNodeBsdfPrincipled')
    bsdf_i.inputs['Base Color'].default_value = (1.0, 0.03, 0.03, 1.0)
    bsdf_i.inputs['Roughness'].default_value = 0.06
    nt_i.links.new(bsdf_i.outputs['BSDF'], out_i.inputs['Surface'])

    mat_core = bpy.data.materials.new("OX_GlowingPupilCore")
    mat_core.use_nodes = True
    nt_c = mat_core.node_tree; nt_c.nodes.clear()
    out_c = nt_c.nodes.new('ShaderNodeOutputMaterial')
    bsdf_c = nt_c.nodes.new('ShaderNodeBsdfPrincipled')
    bsdf_c.inputs['Base Color'].default_value = (1.0, 0.90, 0.90, 1.0)
    bsdf_c.inputs['Roughness'].default_value = 0.04
    nt_c.links.new(bsdf_c.outputs['BSDF'], out_c.inputs['Surface'])

    neck = joints["neck"]
    extras = []

    # Fill the deep hollow eye sockets cleanly with glossy convex black eyeballs + glowing red-white pupils!
    if eyes_obj is not None and head_obj is not None:
        epts = [v.co for v in eyes_obj.data.vertices]
        hpts = [v.co for v in head_obj.data.vertices]
        for sx, tag in ((1.0, "L"), (-1.0, "R")):
            side_e = [p for p in epts if (p.x >= 0.0 if sx > 0 else p.x < 0.0)]
            if not side_e:
                continue
            # Reference original pupil center
            pex = sum(p.x for p in side_e) / len(side_e)
            pey = min(p.y for p in side_e)
            pez = sum(p.z for p in side_e) / len(side_e)

            # Find brow/socket rim front Y near this eye so the eyeball sits convexly inside the socket!
            rim = [p for p in hpts if abs(p.x - pex) < 0.24 and pez - 0.16 <= p.z <= pez + 0.56 and p.y < pey + 0.05]
            rim_y = min(p.y for p in rim) if rim else (pey - 0.16)

            # Smooth oval glossy black eyeball filling the entire socket cavity (zero empty hole!)
            eb_center = Vector((pex + sx * 0.028, pey + 0.055, pez + 0.145))
            eb_ry = max(0.16, (eb_center.y - rim_y) * 0.78)
            bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=14, radius=1.0, location=eb_center)
            eb = bpy.context.active_object
            eb.name = f"OX_Eyeball_{tag}"
            eb.scale = (0.205, eb_ry, 0.345)
            eb.rotation_euler = Euler((math.radians(-6.0), 0.0, math.radians(-sx * 16.0)), 'XYZ')
            bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
            eb.data.materials.append(mat_sclera)
            vg = eb.vertex_groups.new(name="Head")
            vg.add(list(range(len(eb.data.vertices))), 1.0, 'REPLACE')
            core.set_smooth(eb)
            extras.append(eb)

            # Exact front surface of eyeball at gaze height (centered menacingly like Ref 2.2!)
            gaze_z = pez + 0.055
            eb_front_y = min(v.co.y + eb.location.y for v in eb.data.vertices if abs((v.co.z + eb.location.z) - gaze_z) < 0.08 and abs((v.co.x + eb.location.x) - (pex + sx * 0.015)) < 0.08)

            # Crimson glowing iris disc seated cleanly on the front surface of the glossy black eyeball
            p_pos = Vector((pex + sx * 0.015, eb_front_y - 0.008, gaze_z))
            bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=10, radius=1.0, location=p_pos)
            iris = bpy.context.active_object
            iris.name = f"OX_Iris_{tag}"
            iris.scale = (0.068, 0.026, 0.072)
            iris.rotation_euler = Euler((0.0, 0.0, math.radians(-sx * 14.0)), 'XYZ')
            bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
            iris.data.materials.append(mat_iris)
            vg_i = iris.vertex_groups.new(name="Head")
            vg_i.add(list(range(len(iris.data.vertices))), 1.0, 'REPLACE')
            core.set_smooth(iris)
            extras.append(iris)

            # Hot white-pink glowing pinpoint core in the dead center of the crimson iris!
            c_pos = Vector((pex + sx * 0.014, eb_front_y - 0.028, gaze_z))
            bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=1.0, location=c_pos)
            pc = bpy.context.active_object
            pc.name = f"OX_PupilCore_{tag}"
            pc.scale = (0.032, 0.016, 0.035)
            pc.rotation_euler = Euler((0.0, 0.0, math.radians(-sx * 14.0)), 'XYZ')
            bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
            pc.data.materials.append(mat_core)
            vg_c = pc.vertex_groups.new(name="Head")
            vg_c.add(list(range(len(pc.data.vertices))), 1.0, 'REPLACE')
            core.set_smooth(pc)
            extras.append(pc)

    for sx, tag in ((1.0, "L"), (-1.0, "R")):
        # Bold jagged cheek fur tufts (3 tufts framing the sinister grin!)
        extras.append(core.make_fur_tuft_cluster(
            f"OX_CheekTuft_{tag}",
            anchor_pos=(sx * 0.68, -0.22, neck.z + 0.44),
            out_dir=(sx * 0.92, -0.10, -0.18),
            bone_name="Head",
            count=3, length=0.30, radius=0.062, spread_deg=26.0, mat=mat_tuft,
        ))
        # Subtle wild temple/brow tufts near ears
        extras.append(core.make_fur_tuft_cluster(
            f"OX_TempleTuft_{tag}",
            anchor_pos=(sx * 0.56, -0.05, neck.z + 1.10),
            out_dir=(sx * 0.78, 0.35, 0.42),
            bone_name="Head",
            count=2, length=0.24, radius=0.050, spread_deg=22.0, mat=mat_tuft,
        ))
        # Shoulder ruff tufts
        sh = joints["l_shoulder" if sx > 0 else "r_shoulder"]
        extras.append(core.make_fur_tuft_cluster(
            f"OX_ShTuft_{tag}",
            anchor_pos=sh + Vector((-sx * 0.06, 0.06, 0.08)),
            out_dir=(sx * 0.68, 0.35, 0.48),
            bone_name="UpperTorso",
            count=3, length=0.28, radius=0.058, spread_deg=28.0, mat=mat_tuft,
        ))
        # Back-of-calf speed tufts
        knee = joints["l_knee" if sx > 0 else "r_knee"]
        ankle = joints["l_ankle" if sx > 0 else "r_ankle"]
        calf_mid = knee.lerp(ankle, 0.40)
        extras.append(core.make_fur_tuft_cluster(
            f"OX_CalfTuft_{tag}",
            anchor_pos=calf_mid + Vector((sx * 0.02, 0.08, 0.02)),
            out_dir=(sx * 0.25, 0.92, -0.28),
            bone_name="LeftLowerLeg" if sx > 0 else "RightLowerLeg",
            count=2, length=0.24, radius=0.048, spread_deg=22.0, mat=mat_tuft,
        ))

    # 3D weathered silver buckles seated flush on the outer side of each pointed black boot!
    if feet_obj is not None:
        for sx, tag, bname in ((1.0, "L", "LeftFoot"), (-1.0, "R", "RightFoot")):
            pts = [v.co for v in feet_obj.data.vertices if (v.co.x >= 0.0 if sx > 0 else v.co.x < 0.0)]
            if not pts:
                continue
            outer_x = max(p.x for p in pts) if sx > 0 else min(p.x for p in pts)
            min_y = min(p.y for p in pts)
            max_y = max(p.y for p in pts)
            min_z = min(p.z for p in pts)
            max_z = max(p.z for p in pts)
            # Seat flush on outer-mid side of the white strap
            by = min_y * 0.45 + max_y * 0.55
            bz = min_z + (max_z - min_z) * 0.46
            # Find actual surface outer X near (by, bz) so buckle NEVER floats!
            near = [p for p in pts if abs(p.y - by) < 0.28 and abs(p.z - bz) < 0.24]
            if near:
                bx = (max(p.x for p in near) if sx > 0 else min(p.x for p in near)) - sx * 0.02
            else:
                bx = outer_x - sx * 0.03

            bpy.ops.mesh.primitive_cube_add(size=1.0, location=(bx, by, bz))
            bk = bpy.context.active_object
            bk.name = f"OX_Buckle_{tag}"
            bk.scale = (0.065, 0.19, 0.16)
            bk.rotation_euler = Euler((math.radians(10.0), 0.0, math.radians(sx * 14.0)), 'XYZ')
            bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)

            # Bevel cleanly into a sleek metallic buckle frame
            bev = bk.modifiers.new("Bevel", 'BEVEL')
            bev.width = 0.022
            bev.segments = 2
            bpy.ops.object.modifier_apply(modifier=bev.name)

            bk.data.materials.append(mat_buckle)
            vg = bk.vertex_groups.new(name=bname)
            vg.add(list(range(len(bk.data.vertices))), 1.0, 'REPLACE')
            core.set_smooth(bk)
            extras.append(bk)

    return extras


def crimson_pursuit_flight_pose(arm_obj):
    """
    Signature Q ability pose (Crimson Pursuit — flying auto-chase with outstretched clawed arm!):
    Right clawed arm outstretched forward-wide (clear of face!), left arm swept back,
    jaw open wide, predatory forward flight lean!
    """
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
        pb_root.location = Vector((0.0, 0.0, 0.36))
    rot("LowerTorso", -22, 0, 0)
    rot("UpperTorso", -12, 16, 0)
    rot("Head", 28, -14, -4)
    rot("Jaw", 18, 0, 0)

    rot("RightUpperArm", -64, -22, 32)
    rot("RightLowerArm", -8, 0, 0)
    rot("LeftUpperArm", 58, 0, -28)
    rot("LeftLowerArm", 14, 0, 0)

    rot("LeftUpperLeg", 22, 0, -8)
    rot("LeftLowerLeg", 42, 0, 0)
    rot("LeftFoot", 30, 0, 0)
    rot("RightUpperLeg", -8, 0, 8)
    rot("RightLowerLeg", 58, 0, 0)
    rot("RightFoot", 26, 0, 0)

    bpy.ops.object.mode_set(mode='OBJECT')


def main():
    arm_src, meshes = om_retarget.load_om_scene(OM_2011X_BLEND)

    # 1. Reshape quills & ears into a fiercer, sharper CHOSEN.EXE silhouette BEFORE posing!
    sculpt_chosen_silhouette_pre_pose(meshes)

    # 2. Clean broken SMD PBR + regrade into rich CHOSEN.EXE horror palette!
    fix_and_regrade_2011x_materials()

    # 3. Pose T-pose -> menacing predatory A-pose (wide stance, sleeker clawed hands, aggressive quills!)
    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Aggressive swept-up predatory quills!
    om_retarget.pose_bone_world(arm_src, "Quill1", rot_world_deg=(-12.0, 0.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "Quill2", rot_world_deg=(-6.0,  0.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "Quill3", rot_world_deg=(-3.0,  0.0, 0.0))

    # Cleaner wider menacing A-pose arms & trimmed predator-splayed claw hands (no rake look!)
    om_retarget.pose_bone_world(arm_src, "LeftArm",     rot_world_deg=(0.0,  46.0, -10.0))
    om_retarget.pose_bone_world(arm_src, "LeftForearm", rot_world_deg=(0.0,  14.0, -20.0))
    om_retarget.pose_bone_world(arm_src, "LeftHand",    rot_world_deg=(8.0,   4.0, -12.0), scale=0.88)
    for grp, rx, a1, a2, a3, rz in [
        ("LeftIndex",   -12, 18, 24, 22, -10),
        ("LeftMiddle",   -3, 24, 30, 26,  -8),
        ("LeftRing",      5, 28, 32, 26,  -6),
        ("LeftPinkie",   14, 24, 28, 22,  -4),
        ("LeftThumb",    12, -32, -18, -14, -18),
    ]:
        om_retarget.pose_bone_world(arm_src, f"{grp}1", rot_world_deg=(rx, a1, rz))
        om_retarget.pose_bone_world(arm_src, f"{grp}2", rot_world_deg=(0,  a2, rz * 0.6))
        om_retarget.pose_bone_world(arm_src, f"{grp}3", rot_world_deg=(0,  a3, rz * 0.4))

    om_retarget.pose_bone_world(arm_src, "RightArm",     rot_world_deg=(0.0, -46.0,  10.0))
    om_retarget.pose_bone_world(arm_src, "RightForearm", rot_world_deg=(0.0, -14.0,  20.0))
    om_retarget.pose_bone_world(arm_src, "RightHand",    rot_world_deg=(8.0,  -4.0,  12.0), scale=0.88)
    for grp, rx, a1, a2, a3, rz in [
        ("RightIndex",  -12, -18, -24, -22, 10),
        ("RightMiddle",  -3, -24, -30, -26,  8),
        ("RightRing",     5, -28, -32, -26,  6),
        ("RightPinkie",  14, -24, -28, -22,  4),
        ("RightThumb",   12,  32,  18,  14, 18),
    ]:
        om_retarget.pose_bone_world(arm_src, f"{grp}1", rot_world_deg=(rx, a1, rz))
        om_retarget.pose_bone_world(arm_src, f"{grp}2", rot_world_deg=(0,  a2, rz * 0.6))
        om_retarget.pose_bone_world(arm_src, f"{grp}3", rot_world_deg=(0,  a3, rz * 0.4))

    # Wide predatory stance: RIGHT-HAND RULE around +Y moves -Z leg OUTWARD (+X) with NEGATIVE angle!
    om_retarget.pose_bone_world(arm_src, "LeftThigh",  rot_world_deg=(0.0, -8.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "LeftCalf",   rot_world_deg=(0.0,  4.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "LeftFoot",   rot_world_deg=(0.0,  4.0, 14.0))

    om_retarget.pose_bone_world(arm_src, "RightThigh", rot_world_deg=(0.0,  8.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "RightCalf",  rot_world_deg=(0.0, -4.5,  0.0))
    om_retarget.pose_bone_world(arm_src, "RightFoot",  rot_world_deg=(0.0, -4.0, -14.0))

    p_pelvis = om_retarget.get_posed_bone_world(arm_src, "Torso")
    p_waist  = om_retarget.get_posed_bone_world(arm_src, "UpperTorso")
    p_neck   = om_retarget.get_posed_bone_world(arm_src, "Head")
    p_ljaw   = om_retarget.get_posed_bone_world(arm_src, "LowerJaw")

    joints_raw = {
        "root":       Vector((0.0, p_pelvis.y, p_pelvis.z + 0.02)),
        "pelvis":     Vector((0.0, p_pelvis.y, p_pelvis.z)),
        "waist":      Vector((0.0, p_waist.y,  p_waist.z)),
        "chest":      Vector((0.0, p_waist.y,  (p_waist.z + p_neck.z) * 0.55)),
        "neck":       Vector((0.0, p_neck.y,   p_neck.z)),
        "head_top":   Vector((0.0, p_neck.y,   p_neck.z + 0.56)),
        "jaw_base":   Vector((0.0, p_ljaw.y + 0.08, p_ljaw.z + 0.04)),
        "jaw_tip":    Vector((0.0, p_ljaw.y - 0.14, p_ljaw.z - 0.02)),

        "l_shoulder": om_retarget.get_posed_bone_world(arm_src, "LeftArm"),
        "l_elbow":    om_retarget.get_posed_bone_world(arm_src, "LeftForearm"),
        "l_wrist":    om_retarget.get_posed_bone_world(arm_src, "LeftHand"),
        "l_hand_end": om_retarget.get_posed_bone_world(arm_src, "LeftMiddle3"),

        "r_shoulder": om_retarget.get_posed_bone_world(arm_src, "RightArm"),
        "r_elbow":    om_retarget.get_posed_bone_world(arm_src, "RightForearm"),
        "r_wrist":    om_retarget.get_posed_bone_world(arm_src, "RightHand"),
        "r_hand_end": om_retarget.get_posed_bone_world(arm_src, "RightMiddle3"),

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

    # Normalize to exact killer height (4.92 studs) standing cleanly on Z = 0
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.92)

    feet_obj = next((m for m in meshes if m.data.materials and m.data.materials[0].name == "Feet"), None)
    head_obj = next((m for m in meshes if m.data.materials and m.data.materials[0].name == "Head"), None)
    eyes_obj = next((m for m in meshes if m.data.materials and m.data.materials[0].name == "Eyes"), None)
    extras = add_chosen_original_x_geometry(feet_obj, head_obj, eyes_obj, joints)

    mesh_src = core.join_objects(meshes, "OriginalX_Src")
    om_retarget.remap_vertex_groups_to_r15(mesh_src, X2011_BONE_MAP, joints, default_bone="Head")
    om_retarget.decimate_preserve_uvs(mesh_src, target_tris=13600)

    apply_3d_procedural_horror_detail(mesh_src, joints)

    mesh_obj = core.join_objects([mesh_src] + extras, "OriginalX_Mesh")
    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_OriginalX", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_OriginalX", tex_size=1024, ao_mix=0.22)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_OriginalX")

    check_png = os.path.join(RENDER_DIR, "check_v5_OriginalX.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=crimson_pursuit_flight_pose, height_center=2.40)
    print("DONE OriginalX v5.5:", info)


if __name__ == "__main__":
    main()
