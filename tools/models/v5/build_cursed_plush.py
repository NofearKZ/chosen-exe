"""
Build Batch 1 Model 2: CHOSEN_v5_CursedPlush (Tails Doll — 1:1 matched to Ref 2.3)
Uses authentic Tripwire.blend (tripwire.smd + claws.smd) from Outcome Memories archive:
  - Weathered stitched orange plush fabric, hollow bleeding dark eyes, red crystal antenna,
    twin stitched tails, stitched red/white shoes & long bloody claws!
  - Fixes SMD Metallic/Roughness links -> true fuzzy plush + glossy crystal + bloody claws PBR
  - Poses T-pose -> eerie drooping haunted plush A-pose & remaps all 43 artist weights ->
    19-bone Roblox Skinned R15 Armature (all 16 R15 + live TailL, TailR & Antenna bones!)
  - Already super crisp at 9,072 tris -> Dual-UV bakes ONE unified 1024x1024 PBR material!
"""

import math
import os
import sys
import bpy
from mathutils import Vector, Euler

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import core
import om_retarget


OM_TRIPWIRE_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Tripwire.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

TRIPWIRE_BONE_MAP = {
    "Torso":      "__SPLIT_TORSO__",
    "ZipperBase": "UpperTorso",
    "Zipper":     "UpperTorso",

    "Head":       "Head",
    "Hair":       "Head",
    "RPupil":     "Head",
    "LPupil":     "Head",
    "RopeThing":  "Antenna",
    "Diamond":    "Antenna",

    "LTail":      "TailL",
    "RTail":      "TailR",

    "LArm1": "LeftUpperArm", "LArm2": "LeftUpperArm",
    "LArm3": "LeftLowerArm", "LArm4": "LeftLowerArm", "LArm5": "LeftLowerArm",
    "LHand": "LeftHand",
    "LM": "LeftHand", "LI": "LeftHand", "LP": "LeftHand", "LT": "LeftHand",

    "RArm1": "RightUpperArm", "RArm2": "RightUpperArm",
    "RArm3": "RightLowerArm", "RArm4": "RightLowerArm", "RArm5": "RightLowerArm",
    "RHand": "RightHand",
    "RM": "RightHand", "RI": "RightHand", "RP": "RightHand", "RT": "RightHand",

    "LLeg1": "LeftUpperLeg", "LLeg2": "LeftUpperLeg",
    "LLeg3": "LeftLowerLeg", "LLeg4": "LeftLowerLeg", "LLeg5": "LeftLowerLeg",
    "LFoot": "LeftFoot",

    "RLeg1": "RightUpperLeg", "RLeg2": "RightUpperLeg",
    "RLeg3": "RightLowerLeg", "RLeg4": "RightLowerLeg", "RLeg5": "RightLowerLeg",
    "RFoot": "RightFoot",
}


def haunted_glide_pose(arm_obj):
    """Eerie weightless Tails Doll floating pose (tilted head, limp clawed arms, dangling feet!)."""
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
        pb_root.location = Vector((0.0, 0.0, 0.40))
    rot("LowerTorso", -12, 0, 5)
    rot("UpperTorso", -8, 6, -4)
    # Iconic eerie doll head tilt!
    rot("Head", 10, -8, 18)
    rot("Antenna", 10, 0, -14)

    # Limp menacing clawed arms hanging forward
    rot("LeftUpperArm", -22, 0, -16)
    rot("LeftLowerArm", -24, 0, 0)
    rot("RightUpperArm", -18, 0, 16)
    rot("RightLowerArm", -26, 0, 0)

    # Dangling pointed plush shoes (Ref 2.3!)
    rot("LeftUpperLeg", 14, 0, -5)
    rot("LeftLowerLeg", 22, 0, 0)
    rot("LeftFoot", 38, 0, 0)
    rot("RightUpperLeg", 6, 0, 5)
    rot("RightLowerLeg", 28, 0, 0)
    rot("RightFoot", 42, 0, 0)

    rot("TailL", -12, 0, 12)
    rot("TailR", -12, 0, -12)

    bpy.ops.object.mode_set(mode='OBJECT')


def style_chosen_cursed_plush():
    """
    Distinct CHOSEN.EXE CursedPlush visual identity (warmer burnt-ochre aged patchwork plush,
    brighter glowing faceted ruby crystal & vivid crimson-stained needle claws).
    """
    import numpy as np
    for img_name in ("head", "torso", "arms", "legs", "tails", "hair"):
        img = bpy.data.images.get(img_name)
        if not img:
            continue
        w, h = img.size[0], img.size[1]
        px = np.array(img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        # Enrich dull tan plush -> warmer deep burnt-amber patchwork felt with slightly richer contrast!
        orange_m = np.clip(((r - b) - 0.08) / 0.18, 0.0, 1.0)
        px[:, :, 0] = r * (1.0 - orange_m) + np.clip(r * 1.12, 0.0, 1.0) * orange_m
        px[:, :, 1] = g * (1.0 - orange_m) + np.clip(g * 0.90, 0.0, 1.0) * orange_m
        px[:, :, 2] = b * (1.0 - orange_m) + np.clip(b * 0.68, 0.0, 1.0) * orange_m
        img.pixels.foreach_set(px.ravel())
        img.pack()

    # Make ruby antenna crystal pop vividly glowing red!
    d_mat = bpy.data.materials.get("Diamond")
    if d_mat and d_mat.use_nodes:
        nt = d_mat.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial')
        bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        bsdf.inputs['Base Color'].default_value = (1.0, 0.04, 0.10, 1.0)
        bsdf.inputs['Roughness'].default_value = 0.08
        bsdf.inputs['Metallic'].default_value = 0.15
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])


def shorten_claws(claws_obj, arm_src, length_scale: float = 0.46):
    """
    Shorten every needle claw in claws.smd cleanly along its own finger-to-tip axis
    while keeping the claw base 100% anchored inside the glove fingertips!
    """
    vgs = {g.index: g.name for g in claws_obj.vertex_groups}
    groups = {}
    for v in claws_obj.data.vertices:
        dom = max(v.groups, key=lambda g: g.weight).group if v.groups else -1
        bn = vgs.get(dom, "")
        if bn:
            groups.setdefault(bn, []).append(v)

    inv_mw = claws_obj.matrix_world.inverted()
    for bn, verts in groups.items():
        hand_name = "LHand" if bn.startswith("L") else "RHand"
        hand_bone = arm_src.data.bones.get(hand_name)
        if hand_bone is None or len(verts) < 4:
            continue
        hand_local = inv_mw @ (arm_src.matrix_world @ hand_bone.head_local)

        # Base of this claw = average of vertices closest to wrist/glove fingertip
        by_dist = sorted(verts, key=lambda v: (v.co - hand_local).length)
        base_n = min(6, max(2, len(verts) // 5))
        root_p = sum((v.co for v in by_dist[:base_n]), Vector((0.0, 0.0, 0.0))) / float(base_n)

        # Tip = vertex farthest from root_p
        tip_v = max(verts, key=lambda v: (v.co - root_p).length)
        axis = tip_v.co - root_p
        max_len = axis.length
        if max_len < 1e-5:
            continue
        axis.normalize()

        for v in verts:
            d = v.co - root_p
            along = d.dot(axis)
            perp = d - axis * along
            if along > 0.0:
                t = min(1.0, along / max_len)
                # Keep base airtight (width 1.0), taper subtly toward tip (0.86)
                w_scale = 1.0 - 0.14 * t
                v.co = root_p + axis * (along * length_scale) + perp * w_scale

    claws_obj.data.update()


def add_crimson_eye_tears(mesh_obj):
    """
    Replace the muddy black tear streaks beneath Tails Doll's eyes with vivid,
    organic crimson blood tears streaming down from both lower eye rims onto
    the white muzzle and orange plush cheeks (baked cleanly into Albedo + Roughness!).
    """
    eye_mi = next((i for i, m in enumerate(mesh_obj.data.materials) if m and m.name == "Eyes.002"), None)
    if eye_mi is None:
        return

    l_pts, r_pts = [], []
    for p in mesh_obj.data.polygons:
        if p.material_index == eye_mi:
            for vi in p.vertices:
                co = mesh_obj.data.vertices[vi].co
                if co.x >= 0.0:
                    l_pts.append(co)
                else:
                    r_pts.append(co)
    if not l_pts or not r_pts:
        return

    eye_boxes = []
    for pts in (l_pts, r_pts):
        cx = (min(p.x for p in pts) + max(p.x for p in pts)) * 0.5
        rx = max(0.12, (max(p.x for p in pts) - min(p.x for p in pts)) * 0.5)
        cy = min(p.y for p in pts)
        z_bot = min(p.z for p in pts)
        z_top = max(p.z for p in pts)
        eye_boxes.append((cx, rx, cy, z_bot, z_top))

    def build_tear_mask(nt, pos_out):
        sep = nt.nodes.new('ShaderNodeSeparateXYZ')
        nt.links.new(pos_out, sep.inputs['Vector'])

        # Vertical stretched noise for natural irregular dripping edges
        map_n = nt.nodes.new('ShaderNodeMapping')
        map_n.inputs['Scale'].default_value = (13.0, 13.0, 2.4)
        nt.links.new(pos_out, map_n.inputs['Vector'])

        noise = nt.nodes.new('ShaderNodeTexNoise')
        noise.inputs['Scale'].default_value = 1.65
        noise.inputs['Detail'].default_value = 6.0
        noise.inputs['Roughness'].default_value = 0.55
        nt.links.new(map_n.outputs['Vector'], noise.inputs['Vector'])

        # Perturb X subtly for organic tear wiggle
        n_shift = nt.nodes.new('ShaderNodeMath')
        n_shift.operation = 'SUBTRACT'
        n_shift.inputs[1].default_value = 0.5
        nt.links.new(noise.outputs['Fac'], n_shift.inputs[0])

        n_amp = nt.nodes.new('ShaderNodeMath')
        n_amp.operation = 'MULTIPLY'
        n_amp.inputs[1].default_value = 0.042
        nt.links.new(n_shift.outputs['Value'], n_amp.inputs[0])

        x_wig = nt.nodes.new('ShaderNodeMath')
        x_wig.operation = 'ADD'
        nt.links.new(sep.outputs['X'], x_wig.inputs[0])
        nt.links.new(n_amp.outputs['Value'], x_wig.inputs[1])

        def clamp01(sock):
            m = nt.nodes.new('ShaderNodeClamp')
            nt.links.new(sock, m.inputs['Value'])
            return m.outputs['Result']

        def smooth_band(val_sock, lo, hi, falloff):
            # Returns ~1 inside [lo, hi], smooth 0 outside
            a = nt.nodes.new('ShaderNodeMapRange')
            a.inputs['From Min'].default_value = lo - falloff
            a.inputs['From Max'].default_value = lo
            a.clamp = True
            nt.links.new(val_sock, a.inputs['Value'])

            b = nt.nodes.new('ShaderNodeMapRange')
            b.inputs['From Min'].default_value = hi
            b.inputs['From Max'].default_value = hi + falloff
            b.inputs['To Min'].default_value = 1.0
            b.inputs['To Max'].default_value = 0.0
            b.clamp = True
            nt.links.new(val_sock, b.inputs['Value'])

            mul = nt.nodes.new('ShaderNodeMath')
            mul.operation = 'MULTIPLY'
            nt.links.new(a.outputs['Result'], mul.inputs[0])
            nt.links.new(b.outputs['Result'], mul.inputs[1])
            return mul.outputs['Value']

        tear_sum = None
        under_eye_sum = None

        for cx, rx, cy, z_bot, z_top in eye_boxes:
            # Front-of-face gate (only front muzzle/cheeks, never back of head)
            front_gate = nt.nodes.new('ShaderNodeMapRange')
            front_gate.inputs['From Min'].default_value = cy + 0.42
            front_gate.inputs['From Max'].default_value = cy + 0.18
            front_gate.clamp = True
            nt.links.new(sep.outputs['Y'], front_gate.inputs['Value'])

            # Narrow under-eye dark-smudge replacement ONLY right against the lower eyelid rim
            # (keeps the white plush muzzle clean white while turning black smudges -> crimson!)
            ux = smooth_band(sep.outputs['X'], cx - rx * 0.85, cx + rx * 0.85, 0.04)
            uz = smooth_band(sep.outputs['Z'], z_bot - 0.16, z_bot + 0.05, 0.04)
            u_eye = nt.nodes.new('ShaderNodeMath')
            u_eye.operation = 'MULTIPLY'
            nt.links.new(ux, u_eye.inputs[0])
            nt.links.new(uz, u_eye.inputs[1])
            u_front = nt.nodes.new('ShaderNodeMath')
            u_front.operation = 'MULTIPLY'
            nt.links.new(u_eye.outputs['Value'], u_front.inputs[0])
            nt.links.new(front_gate.outputs['Result'], u_front.inputs[1])
            if under_eye_sum is None:
                under_eye_sum = u_front.outputs['Value']
            else:
                add_u = nt.nodes.new('ShaderNodeMath')
                add_u.operation = 'MAXIMUM'
                nt.links.new(under_eye_sum, add_u.inputs[0])
                nt.links.new(u_front.outputs['Value'], add_u.inputs[1])
                under_eye_sum = add_u.outputs['Value']

            # 2-3 crisp, NARROW vertical crimson tear streaks dripping from each eye (not blotchy!)
            sign = 1.0 if cx > 0 else -1.0
            trails = [
                # (x_offset_frac, half_width, drop_len)
                (-0.18 * sign, 0.020, 0.30),  # thin inner blood tear along snout side
                ( 0.24 * sign, 0.028, 0.44),  # main crisp central blood tear streak
                ( 0.68 * sign, 0.022, 0.40),  # outer cheek blood drip
            ]
            for ox_f, w_half, drop_len in trails:
                tx = cx + ox_f * rx
                bx = smooth_band(x_wig.outputs['Value'], tx - w_half, tx + w_half, 0.012)
                bz = smooth_band(sep.outputs['Z'], z_bot - drop_len, z_bot + 0.03, 0.035)
                b_mul = nt.nodes.new('ShaderNodeMath')
                b_mul.operation = 'MULTIPLY'
                nt.links.new(bx, b_mul.inputs[0])
                nt.links.new(bz, b_mul.inputs[1])

                b_fr = nt.nodes.new('ShaderNodeMath')
                b_fr.operation = 'MULTIPLY'
                nt.links.new(b_mul.outputs['Value'], b_fr.inputs[0])
                nt.links.new(front_gate.outputs['Result'], b_fr.inputs[1])

                if tear_sum is None:
                    tear_sum = b_fr.outputs['Value']
                else:
                    mx = nt.nodes.new('ShaderNodeMath')
                    mx.operation = 'MAXIMUM'
                    nt.links.new(tear_sum, mx.inputs[0])
                    nt.links.new(b_fr.outputs['Value'], mx.inputs[1])
                    tear_sum = mx.outputs['Value']

            # Very thin crimson weeping line hugging ONLY the immediate lower eye rim
            rim_x = smooth_band(x_wig.outputs['Value'], cx - rx * 0.78, cx + rx * 0.78, 0.025)
            rim_z = smooth_band(sep.outputs['Z'], z_bot - 0.035, z_bot + 0.025, 0.018)
            rim_m = nt.nodes.new('ShaderNodeMath')
            rim_m.operation = 'MULTIPLY'
            nt.links.new(rim_x, rim_m.inputs[0])
            nt.links.new(rim_z, rim_m.inputs[1])
            rim_fr = nt.nodes.new('ShaderNodeMath')
            rim_fr.operation = 'MULTIPLY'
            nt.links.new(rim_m.outputs['Value'], rim_fr.inputs[0])
            nt.links.new(front_gate.outputs['Result'], rim_fr.inputs[1])
            mx_rim = nt.nodes.new('ShaderNodeMath')
            mx_rim.operation = 'MAXIMUM'
            nt.links.new(tear_sum, mx_rim.inputs[0])
            nt.links.new(rim_fr.outputs['Value'], mx_rim.inputs[1])
            tear_sum = mx_rim.outputs['Value']

        return clamp01(tear_sum), clamp01(under_eye_sum), noise.outputs['Fac']

    for mat_name in ("Head", "HeadFabricTears"):
        mat = bpy.data.materials.get(mat_name)
        if not mat or not mat.use_nodes:
            continue
        nt = mat.node_tree
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if not bsdf:
            continue

        geom = nt.nodes.new('ShaderNodeNewGeometry')
        tear_mask, under_eye_mask, noise_fac = build_tear_mask(nt, geom.outputs['Position'])

        bc_in = bsdf.inputs['Base Color']
        orig_sock = bc_in.links[0].from_socket if bc_in.is_linked else None

        # Step 1: Convert any existing dark black grime inside the under-eye region into deep crimson!
        if orig_sock is not None:
            rgb2bw = nt.nodes.new('ShaderNodeRGBToBW')
            nt.links.new(orig_sock, rgb2bw.inputs['Color'])

            dark_m = nt.nodes.new('ShaderNodeMapRange')
            dark_m.inputs['From Min'].default_value = 0.24
            dark_m.inputs['From Max'].default_value = 0.06
            dark_m.clamp = True
            nt.links.new(rgb2bw.outputs['Val'], dark_m.inputs['Value'])

            black_tear_m = nt.nodes.new('ShaderNodeMath')
            black_tear_m.operation = 'MULTIPLY'
            nt.links.new(dark_m.outputs['Result'], black_tear_m.inputs[0])
            nt.links.new(under_eye_mask, black_tear_m.inputs[1])

            total_blood = nt.nodes.new('ShaderNodeMath')
            total_blood.operation = 'MAXIMUM'
            nt.links.new(tear_mask, total_blood.inputs[0])
            nt.links.new(black_tear_m.outputs['Value'], total_blood.inputs[1])
            blood_fac = total_blood.outputs['Value']
        else:
            blood_fac = tear_mask

        # Rich organic crimson blood gradient (dried dark crimson edges -> wet vivid crimson core)
        blood_col = nt.nodes.new('ShaderNodeMix')
        blood_col.data_type = 'RGBA'
        blood_col.inputs['A'].default_value = (0.28, 0.006, 0.010, 1.0)
        blood_col.inputs['B'].default_value = (0.64, 0.016, 0.022, 1.0)
        nt.links.new(noise_fac, blood_col.inputs['Factor'])

        mix_bc = nt.nodes.new('ShaderNodeMix')
        mix_bc.data_type = 'RGBA'
        nt.links.new(blood_fac, mix_bc.inputs['Factor'])
        if orig_sock is not None:
            nt.links.new(orig_sock, mix_bc.inputs['A'])
        else:
            mix_bc.inputs['A'].default_value = bc_in.default_value
        nt.links.new(blood_col.outputs['Result'], mix_bc.inputs['B'])
        nt.links.new(mix_bc.outputs['Result'], bc_in)

        # Lower roughness on wet blood tears (glossy 0.16 vs matte plush 0.82)
        mix_rgh = nt.nodes.new('ShaderNodeMix')
        mix_rgh.data_type = 'FLOAT'
        mix_rgh.inputs['A'].default_value = bsdf.inputs['Roughness'].default_value
        mix_rgh.inputs['B'].default_value = 0.16
        nt.links.new(blood_fac, mix_rgh.inputs['Factor'])
        nt.links.new(mix_rgh.outputs['Result'], bsdf.inputs['Roughness'])


def main():
    arm_src, meshes = om_retarget.load_om_scene(OM_TRIPWIRE_BLEND)
    style_chosen_cursed_plush()

    # Shorten Tails Doll's claws to ~46% length (sharp menacing plush claws, not giant spears!)
    claws_obj = next((m for m in meshes if "claw" in m.name.lower()), None)
    if claws_obj is not None:
        shorten_claws(claws_obj, arm_src, length_scale=0.46)

    om_retarget.fix_broken_smd_pbr(
        default_rough=0.82,  # fuzzy weathered plush fabric!
        rough_overrides={
            "Diamond": 0.14,
            "Claws":   0.32,
            "Eyes.002":0.22,
            "Pupils":  0.16,
            "Rope":    0.55,
            "Shoes":   0.62,
        },
    )

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Drop T-pose arms & bloody claws downward into haunted plush A-pose (matching Ref 2.3!)
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  34.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  22.0, -2.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  16.0, -4.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   6.0, -3.0))

    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -34.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -22.0,  2.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -16.0,  4.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -6.0,  3.0))

    # Slight clean shoe separation
    om_retarget.pose_bone_world(arm_src, "LLeg1", rot_world_deg=(0.0,  2.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "LLeg3", rot_world_deg=(0.0, -1.5, 0.0))
    om_retarget.pose_bone_world(arm_src, "LFoot", rot_world_deg=(0.0,  0.0,  7.0))
    om_retarget.pose_bone_world(arm_src, "RLeg1", rot_world_deg=(0.0, -2.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "RLeg3", rot_world_deg=(0.0,  1.5, 0.0))
    om_retarget.pose_bone_world(arm_src, "RFoot", rot_world_deg=(0.0,  0.0, -7.0))

    p_pelvis = om_retarget.get_posed_bone_world(arm_src, "Torso")
    p_neck   = om_retarget.get_posed_bone_world(arm_src, "Head")
    p_lhip   = om_retarget.get_posed_bone_world(arm_src, "LLeg1")
    p_rhip   = om_retarget.get_posed_bone_world(arm_src, "RLeg1")

    joints_raw = {
        "root":        Vector((0.0, p_pelvis.y, p_lhip.z + 0.03)),
        "pelvis":      Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist":       Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest":       Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck":        Vector((0.0, p_neck.y,   p_neck.z)),
        "head_top":    Vector((0.0, p_neck.y,   p_neck.z + 0.44)),

        "antenna_base": om_retarget.get_posed_bone_world(arm_src, "RopeThing"),
        "antenna_tip":  om_retarget.get_posed_bone_world(arm_src, "Diamond", use_tail=True),
        "tail_l_base":  om_retarget.get_posed_bone_world(arm_src, "LTail"),
        "tail_l_tip":   om_retarget.get_posed_bone_world(arm_src, "LTail", use_tail=True),
        "tail_r_base":  om_retarget.get_posed_bone_world(arm_src, "RTail"),
        "tail_r_tip":   om_retarget.get_posed_bone_world(arm_src, "RTail", use_tail=True),

        "l_shoulder":  om_retarget.get_posed_bone_world(arm_src, "LArm1"),
        "l_elbow":     om_retarget.get_posed_bone_world(arm_src, "LArm3"),
        "l_wrist":     om_retarget.get_posed_bone_world(arm_src, "LHand"),
        "l_hand_end":  om_retarget.get_posed_bone_world(arm_src, "LM", use_tail=True),

        "r_shoulder":  om_retarget.get_posed_bone_world(arm_src, "RArm1"),
        "r_elbow":     om_retarget.get_posed_bone_world(arm_src, "RArm3"),
        "r_wrist":     om_retarget.get_posed_bone_world(arm_src, "RHand"),
        "r_hand_end":  om_retarget.get_posed_bone_world(arm_src, "RM", use_tail=True),

        "l_hip":       p_lhip,
        "l_knee":      om_retarget.get_posed_bone_world(arm_src, "LLeg3"),
        "l_ankle":     om_retarget.get_posed_bone_world(arm_src, "LFoot"),
        "l_toe":       om_retarget.get_posed_bone_world(arm_src, "LFoot") + Vector((0.0, -0.22, -0.09)),

        "r_hip":       p_rhip,
        "r_knee":      om_retarget.get_posed_bone_world(arm_src, "RLeg3"),
        "r_ankle":     om_retarget.get_posed_bone_world(arm_src, "RFoot"),
        "r_toe":       om_retarget.get_posed_bone_world(arm_src, "RFoot") + Vector((0.0, -0.22, -0.09)),
    }

    bpy.ops.object.mode_set(mode='OBJECT')
    om_retarget.bake_pose_into_meshes(arm_src, meshes)
    bpy.data.objects.remove(arm_src, do_unlink=True)

    # Compact creepy doll height ~4.30 studs (including crystal antenna ~4.55)
    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.55)

    mesh_obj = core.join_objects(meshes, "CursedPlush_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, TRIPWIRE_BONE_MAP, joints, default_bone="UpperTorso")
    # Replace black eye streaks with vivid crimson blood tears!
    add_crimson_eye_tears(mesh_obj)
    # Already ultra-clean at ~9,072 tris — no decimation needed!

    arm_obj = core.build_r15_armature("CHOSEN_v5_CursedPlush", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_CursedPlush", tex_size=1024, ao_mix=0.18)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_CursedPlush")

    check_png = os.path.join(RENDER_DIR, "check_v5_CursedPlush.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=haunted_glide_pose, height_center=2.20)
    print("DONE CursedPlush v5.3:", info)


if __name__ == "__main__":
    main()
