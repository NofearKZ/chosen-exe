"""
Build Model: CHOSEN_v5_Psychic_Super (Tall Modern Comic Variant A Super Silver!)
Built from Silver.blend (silver.smd + head.smd + blank glow rings — skipping facemask.smd)
and restyled for CHOSEN.EXE into tall Modern IDW/Manga Comic Super Silver (5.18 studs):
  - Tall slender Modern Sonic 06 / IDW proportions (long legs, compact gleaming gold cuffs & navy/cyan boots)
  - Luminous pale champagne-gold / ivory-gold fur (leaving warm peach muzzle & snow-white gloves crisp!)
  - Lifted 5-quill fanned telekinetic forehead crown + golden-amber Super Silver eyes
  - Blazing luminous PSYCHIC CYAN-AQUA energy rings on glove palms, cuffs & hover boots
  - Comic/Manga Variant A: 2-band directional cel-shading + 45-deg Manga Ben-Day halftone +
    Sobel color-border ink + true 3D Inverted-Hull Black Ink Silhouette (doubleSided=False, <= 18k tris!)
  - 16-bone Roblox Skinned R15 rig!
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


OM_SILVER_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Silver.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

SILVER_BONE_MAP = {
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
    "LLeg3": "LeftLowerLeg",
    "LFoot": "LeftFoot",

    "RLeg1": "RightUpperLeg", "RLeg2": "RightUpperLeg",
    "RLeg3": "RightLowerLeg",
    "RFoot": "RightFoot",
}


def lift_telekinetic_crown(head_mesh):
    """Subtly lift & flare Silver's iconic 5-quill forehead fan upward (+10%) for Super Silver!"""
    for v in head_mesh.data.vertices:
        p = v.co
        if p.z > 0.90:
            t = min(1.0, (p.z - 0.90) / 0.50)
            p.z += 0.08 * (t ** 1.15)
            p.x *= (1.0 + 0.06 * t)
    head_mesh.data.update()


def regrade_super_silver_comic_materials():
    """
    Recolor neutral silver-white fur -> radiant pale Super Silver champagne-gold,
    brighten muted cuff bronze -> gleaming comic gold, boost cyan trims & golden-amber Super eyes!
    """
    body_img = bpy.data.images.get("body")
    if body_img and body_img.size[0] > 0:
        w, h = body_img.size[0], body_img.size[1]
        px = np.array(body_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]

        warmth = r - b
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        fur_m = np.clip((0.085 - warmth) / 0.055, 0.0, 1.0) * np.clip((lum - 0.16) / 0.18, 0.0, 1.0)
        lum_t = np.clip((lum - 0.18) / 0.72, 0.0, 1.0) ** 0.78

        gold_r = 0.84 + (1.00 - 0.84) * lum_t
        gold_g = 0.74 + (0.96 - 0.74) * lum_t
        gold_b = 0.30 + (0.64 - 0.30) * lum_t

        px[:, :, 0] = r * (1.0 - fur_m) + gold_r * fur_m
        px[:, :, 1] = g * (1.0 - fur_m) + gold_g * fur_m
        px[:, :, 2] = b * (1.0 - fur_m) + gold_b * fur_m
        body_img.pixels.foreach_set(px.ravel())
        body_img.update()

    acc_img = bpy.data.images.get("acc")
    if acc_img and acc_img.size[0] > 0:
        w, h = acc_img.size[0], acc_img.size[1]
        px = np.array(acc_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        is_gold = (r > b * 1.45) & (g > b * 1.18) & (r > 0.14)
        px[:, :, 0] = np.where(is_gold, np.clip(r * 1.75 + 0.20, 0.0, 1.0), r)
        px[:, :, 1] = np.where(is_gold, np.clip(g * 1.65 + 0.12, 0.0, 0.92), g)
        px[:, :, 2] = np.where(is_gold, np.clip(b * 0.70, 0.0, 0.24), b)
        is_cyan = (b > r * 1.35) & (g > r * 1.25) & (b > 0.25)
        px[:, :, 1] = np.where(is_cyan, np.clip(g * 1.25 + 0.08, 0.0, 1.0), px[:, :, 1])
        px[:, :, 2] = np.where(is_cyan, np.clip(b * 1.25 + 0.10, 0.0, 1.0), px[:, :, 2])
        acc_img.pixels.foreach_set(px.ravel())
        acc_img.update()

    om_retarget.fix_broken_smd_pbr(
        default_rough=0.48,
        rough_overrides={"Eyes": 0.10, "Glow": 0.06, "Accessories": 0.34},
    )

    glow_mat = bpy.data.materials.get("Glow")
    if glow_mat and glow_mat.use_nodes:
        nt = glow_mat.node_tree; nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial')
        bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
        bsdf.inputs['Base Color'].default_value = (0.04, 0.96, 1.00, 1.0)
        bsdf.inputs['Roughness'].default_value = 0.06
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    e_img = bpy.data.images.get("eyes")
    if e_img and e_img.size[0] > 0:
        w, h = e_img.size[0], e_img.size[1]
        px = np.array(e_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
        iris_m = np.clip((sat - 0.12) / 0.18, 0.0, 1.0) * np.clip((lum - 0.12) / 0.16, 0.0, 1.0)
        px[:, :, 0] = r * (1.0 - iris_m) + np.clip(0.98 + 0.02 * lum, 0.0, 1.0) * iris_m
        px[:, :, 1] = g * (1.0 - iris_m) + np.clip(0.72 * lum + 0.18, 0.0, 1.0) * iris_m
        px[:, :, 2] = b * (1.0 - iris_m) + (0.08 * lum) * iris_m
        e_img.pixels.foreach_set(px.ravel())
        e_img.update()


def psychokinesis_levitate_pose(arm_obj):
    """Iconic Super Silver floating telekinesis pose (palms raised forward channeling psychic energy!)."""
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
    rot("LowerTorso", 10, 0, -4)
    rot("UpperTorso", -8, 10, 4)
    rot("Head", -4, -10, 0)

    rot("LeftUpperArm", -54, 18, -26)
    rot("LeftLowerArm", -28, 0, 8)
    rot("RightUpperArm", -62, -16, 28)
    rot("RightLowerArm", -22, 0, -8)

    rot("LeftUpperLeg", -22, 0, -8)
    rot("LeftLowerLeg", 42, 0, 0)
    rot("LeftFoot", 32, 0, 0)
    rot("RightUpperLeg", 14, 0, 8)
    rot("RightLowerLeg", 30, 0, 0)
    rot("RightFoot", 28, 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')


def main():
    arm_src, meshes = om_retarget.load_om_scene(
        OM_SILVER_BLEND,
        keep_meshes=["silver.smd", "head.smd", "blank"],
    )

    head_m = next((m for m in meshes if m.name == "head.smd"), None)
    if head_m:
        lift_telekinetic_crown(head_m)
    regrade_super_silver_comic_materials()

    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  32.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  20.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -5.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    for fb in ("LM1", "LI1", "LP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 14.0, -10.0))
    for fb in ("LM2", "LI2", "LP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 18.0, -8.0))

    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -32.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -20.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  5.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
    for fb in ("RM1", "RI1", "RP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -14.0, 10.0))
    for fb in ("RM2", "RI2", "RP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -18.0, 8.0))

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
        "root":       Vector((0.0, p_pelvis.y, p_lhip.z + 0.03)),
        "pelvis":     Vector((0.0, p_pelvis.y, p_lhip.z)),
        "waist":      Vector((0.0, p_pelvis.y, (p_lhip.z + p_neck.z) * 0.50)),
        "chest":      Vector((0.0, p_pelvis.y, p_lhip.z * 0.25 + p_neck.z * 0.75)),
        "neck":       Vector((0.0, p_neck.y,   p_neck.z)),
        "head_top":   Vector((0.0, p_neck.y,   p_neck.z + 0.62)),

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

    # Tall sleek Modern Silver proportions (exact approved pilot dimensions!)
    comic_style.apply_modern_hedgehog_proportions(
        meshes, joints_raw,
        leg_stretch=1.66, arm_stretch=1.30, torso_xy=0.86, torso_z=1.22, head_scale=0.82,
        leg_cuff_t=0.24, leg_cuff_z_scale=0.72,
        arm_cuff_t=0.55, arm_cuff_scale=0.78,
        leg_rad=1.16, arm_rad=1.08,
        shoe_xy=0.88, shoe_len=1.06, shoe_z=0.86,
    )

    joints, _ = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=5.18)

    mesh_obj = core.join_objects(meshes, "Psychic_Super_Mesh")
    om_retarget.remap_vertex_groups_to_r15(mesh_obj, SILVER_BONE_MAP, joints, default_bone="UpperTorso")
    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=11400)

    # Restore snow-white gloves on LeftHand / RightHand polygons (which shared 'Body' mat in Silver.blend!)
    mat_gloves = bpy.data.materials.new("PSY_WhiteGloves")
    mat_gloves.use_nodes = True
    gnt = mat_gloves.node_tree; gnt.nodes.clear()
    g_out = gnt.nodes.new('ShaderNodeOutputMaterial')
    g_bsdf = gnt.nodes.new('ShaderNodeBsdfPrincipled')
    g_bsdf.inputs['Base Color'].default_value = (0.97, 0.98, 1.00, 1.0)
    g_bsdf.inputs['Roughness'].default_value = 0.42
    gnt.links.new(g_bsdf.outputs['BSDF'], g_out.inputs['Surface'])

    mesh_obj.data.materials.append(mat_gloves)
    gl_idx = len(mesh_obj.data.materials) - 1
    body_idx = next((i for i, m in enumerate(mesh_obj.data.materials) if m and m.name == "Body"), -1)
    vg_names = {g.index: g.name for g in mesh_obj.vertex_groups}
    for p in mesh_obj.data.polygons:
        if p.material_index == body_idx:
            hand_verts = 0
            for vi in p.vertices:
                v = mesh_obj.data.vertices[vi]
                if v.groups:
                    dom = vg_names.get(max(v.groups, key=lambda g: g.weight).group, "")
                    if dom in ("LeftHand", "RightHand"):
                        hand_verts += 1
            if hand_verts >= len(p.vertices) * 0.5:
                p.material_index = gl_idx

    core.set_smooth(mesh_obj)

    arm_obj = core.build_r15_armature("CHOSEN_v5_Psychic_Super", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    # Bake Comic/Manga Cel + Halftone + Sobel Ink + attach 3D Inverted-Hull Black Ink Outline (Variant A!)
    comic_style.dual_uv_bake_comic_pbr(
        mesh_obj, TEX_DIR, "CHOSEN_v5_Psychic_Super",
        tex_size=1024, halftone_strength=0.32, ink_edge_strength=0.88,
    )
    comic_style.add_3d_comic_ink_outline(
        mesh_obj, base_thickness=0.022, model_name="CHOSEN_v5_Psychic_Super", hull_target_tris=6200,
    )

    comic_style.set_comic_ink_export_mode(mesh_obj, for_gltf=True)
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_Psychic_Super")

    comic_style.set_comic_ink_export_mode(mesh_obj, for_gltf=False)
    check_png = os.path.join(RENDER_DIR, "check_v5_Psychic_Super.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=psychokinesis_levitate_pose, height_center=2.58, ortho_scale=23.8)
    print("DONE Psychic_Super (Comic Variant A):", info)


if __name__ == "__main__":
    main()
