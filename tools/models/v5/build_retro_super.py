"""
Build Pilot Model 1: CHOSEN_v5_RetroSuper (Classic Super Sonic — v5.3 Outcome Memories Retarget)
Uses authentic Outcome Memories Classic Sonic anatomy/flush face/hands/boots from Sonic.blend:
  - Sweeps TopQuill / MiddleQuill / MiddleQuills / BottomQuills cleanly UP & BACK into Classic Super Sonic silhouette
  - Recolors ONLY blue fur pixels -> luminous pastel-lemon Super Sonic yellow (leaving peach skin untouched)
  - Adds crisp 3D gold rectangular side buckles on both red/white shoes
  - Poses T-pose -> relaxed Roblox R15 downward A-pose and remaps all 53 artist vertex weights -> 17-bone Roblox R15 Armature
  - Decimates cleanly (~13.5k tris) and Dual-UV bakes ONE unified 1024x1024 PBR material
"""

import math
import os
import sys
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import core
import om_retarget


OM_SONIC_BLEND = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models\Sonic.blend"
OUT_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(OUT_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

# Complete 53-bone -> Roblox Skinned R15 vertex group mapping for Sonic.blend
SONIC_BONE_MAP = {
    "MainTorso":    "__SPLIT_TORSO__",
    "LSpineQuill":  "UpperTorso",
    "RSpineQuill":  "UpperTorso",
    "Tail":         "Tail",

    "Head":         "Head",
    "REye":         "Head",
    "LEye":         "Head",
    "TopQuill":     "Head",
    "MiddleQuill":  "Head",
    "MiddleQuills": "Head",
    "BottomQuills": "Head",
    "LEar":         "Head",
    "REar":         "Head",

    # Left Arm (5-segment rubber-hose noodle -> smooth UpperArm + LowerArm + Hand!)
    "LArm1": "LeftUpperArm",
    "LArm2": "LeftUpperArm",
    "LArm3": "LeftLowerArm",
    "LArm4": "LeftLowerArm",
    "LArm5": "LeftLowerArm",
    "LHand": "LeftHand",
    "LM1": "LeftHand", "LM2": "LeftHand",
    "LI1": "LeftHand", "LI2": "LeftHand",
    "LP1": "LeftHand", "LP2": "LeftHand",
    "LT1": "LeftHand", "LT2": "LeftHand",

    # Right Arm
    "RArm1": "RightUpperArm",
    "RArm2": "RightUpperArm",
    "RArm3": "RightLowerArm",
    "RArm4": "RightLowerArm",
    "RArm5": "RightLowerArm",
    "RHand": "RightHand",
    "RM1": "RightHand", "RM2": "RightHand",
    "RI1": "RightHand", "RI2": "RightHand",
    "RP1": "RightHand", "RP2": "RightHand",
    "RT1": "RightHand", "RT2": "RightHand",

    # Left Leg
    "LLeg1": "LeftUpperLeg",
    "LLeg2": "LeftUpperLeg",
    "LLeg3": "LeftLowerLeg",
    "LLeg4": "LeftLowerLeg",
    "LLeg5": "LeftLowerLeg",
    "LFoot": "LeftFoot",

    # Right Leg
    "RLeg1": "RightUpperLeg",
    "RLeg2": "RightUpperLeg",
    "RLeg3": "RightLowerLeg",
    "RLeg4": "RightLowerLeg",
    "RLeg5": "RightLowerLeg",
    "RFoot": "RightFoot",
}


def add_gold_shoe_buckles(boots_mesh, joints):
    """Add crisp 3D gold rectangular buckles seated snugly on the outer white strap of both shoes."""
    mat_buckle = core.make_ao_shader_material(
        "RS_GoldBuckle",
        base_rgb=(0.98, 0.84, 0.14),
        ao_rgb=(0.68, 0.50, 0.04),
        roughness=0.25,
        metallic=0.35,
    )
    # Use ONLY the boots mesh so fingertip X never pollutes shoe bounds!
    boot_pts = [Vector(v.co) for v in boots_mesh.data.vertices if v.co.z < 0.55]
    max_x = max(p.x for p in boot_pts)
    min_y = min(p.y for p in boot_pts)
    max_y = max(p.y for p in boot_pts)
    # White midfoot strap sits right around 48% back from toe
    mid_y = min_y * 0.45 + max_y * 0.55

    buckles = []
    for sx, bone_name, tag in ((1.0, "LeftFoot", "L"), (-1.0, "RightFoot", "R")):
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.18, segments=2, affect='EDGES')
        bx = sx * (max_x - 0.03)
        bz = 0.24
        m_scale = Matrix.Diagonal((0.08, 0.22, 0.19, 1.0))
        m_rot = Euler((0.0, math.radians(-12 * sx), math.radians(-8 * sx)), 'XYZ').to_matrix().to_4x4()
        m_loc = Matrix.Translation(Vector((bx, mid_y, bz)))
        bmesh.ops.transform(bm, matrix=m_loc @ m_rot @ m_scale, verts=bm.verts)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        mesh_b = bpy.data.meshes.new(f"RS_Buckle_{tag}")
        bm.to_mesh(mesh_b)
        bm.free()
        obj_b = bpy.data.objects.new(f"RS_Buckle_{tag}", mesh_b)
        core.link_obj(obj_b)
        core.set_smooth(obj_b)
        core.assign_material(obj_b, mat_buckle)
        vg = obj_b.vertex_groups.new(name=bone_name)
        vg.add(list(range(len(obj_b.data.vertices))), 1.0, 'REPLACE')
        buckles.append(obj_b)
    return buckles


def heroic_hover_pose(arm_obj):
    """Confident Classic Super Sonic floating hover pose (testing smooth artist R15 weights!)."""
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
        pb_root.location = Vector((0.0, 0.0, 0.28))
    rot("LowerTorso", 8, 0, -5)
    rot("UpperTorso", -8, 12, 5)
    rot("Head", -4, -10, 4)

    # Classic open heroic floating stance (arms wide & confident, zero belly overlap!)
    rot("LeftUpperArm", 12, 0, -28)
    rot("LeftLowerArm", -48, 0, 12)
    rot("RightUpperArm", 24, 0, 26)
    rot("RightLowerArm", -62, 0, -14)

    # Classic bent floating Sonic knees!
    rot("LeftUpperLeg", -34, 0, -6)
    rot("LeftLowerLeg", 58, 0, 0)
    rot("LeftFoot", 26, 0, 0)
    rot("RightUpperLeg", 14, 0, 6)
    rot("RightLowerLeg", 40, 0, 0)
    rot("RightFoot", 24, 0, 0)

    bpy.ops.object.mode_set(mode='OBJECT')


def main():
    # 1. Load clean Classic Sonic base (no Pace Halloween hat/cape/boots, no back spinequills)
    arm_src, meshes = om_retarget.load_om_scene(
        OM_SONIC_BLEND,
        keep_meshes=["sonic.smd", "boots.smd"],
    )

    # 2. Pose Classic Sonic -> Super Sonic swept-up quills + relaxed downward Roblox R15 A-pose!
    bpy.ops.object.select_all(action='DESELECT')
    arm_src.select_set(True)
    bpy.context.view_layer.objects.active = arm_src
    bpy.ops.object.mode_set(mode='POSE')

    # Sweep all head quills cleanly UP & BACK (slightly sleeker CHOSEN.EXE silhouette matching 3 side/top refs!)
    om_retarget.pose_bone_world(arm_src, "TopQuill",     rot_world_deg=(18.0, 0.0, 0.0), scale=(0.96, 1.12, 1.12))
    om_retarget.pose_bone_world(arm_src, "MiddleQuill",  rot_world_deg=(32.0, 0.0, 0.0), scale=(0.96, 1.14, 1.12))
    om_retarget.pose_bone_world(arm_src, "MiddleQuills", rot_world_deg=(34.0, 0.0, 0.0), scale=(0.96, 1.12, 1.12))
    om_retarget.pose_bone_world(arm_src, "BottomQuills", rot_world_deg=(28.0, 0.0, 0.0), scale=(0.96, 1.10, 1.08))

    # Relax T-pose arms smoothly down ~64 deg into clean Roblox R15 downward A-pose!
    # Left arm (+X): +Y rotation lowers arm downward toward -Z
    om_retarget.pose_bone_world(arm_src, "LArm1", rot_world_deg=(0.0,  28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "LArm2", rot_world_deg=(0.0,  18.0, -3.0))
    om_retarget.pose_bone_world(arm_src, "LArm3", rot_world_deg=(0.0,  14.0, -6.0))
    om_retarget.pose_bone_world(arm_src, "LArm4", rot_world_deg=(0.0,   4.0, -4.0))
    # Gently curl fingers into natural relaxed open hand
    for fb in ("LM1", "LI1", "LP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 18.0, -14.0))
    for fb in ("LM2", "LI2", "LP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, 22.0, -12.0))

    # Right arm (-X): -Y rotation lowers arm downward toward -Z
    om_retarget.pose_bone_world(arm_src, "RArm1", rot_world_deg=(0.0, -28.0,  0.0))
    om_retarget.pose_bone_world(arm_src, "RArm2", rot_world_deg=(0.0, -18.0,  3.0))
    om_retarget.pose_bone_world(arm_src, "RArm3", rot_world_deg=(0.0, -14.0,  6.0))
    om_retarget.pose_bone_world(arm_src, "RArm4", rot_world_deg=(0.0,  -4.0,  4.0))
    for fb in ("RM1", "RI1", "RP1"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -18.0, 14.0))
    for fb in ("RM2", "RI2", "RP2"):
        om_retarget.pose_bone_world(arm_src, fb, rot_world_deg=(0.0, -22.0, 12.0))

    # Clean natural stance so both pointed red/white shoes sit cleanly side-by-side
    om_retarget.pose_bone_world(arm_src, "LLeg1", rot_world_deg=(0.0,  2.5, 0.0))
    om_retarget.pose_bone_world(arm_src, "LLeg3", rot_world_deg=(0.0, -2.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "LFoot", rot_world_deg=(0.0,  0.0,  6.0))
    om_retarget.pose_bone_world(arm_src, "RLeg1", rot_world_deg=(0.0, -2.5, 0.0))
    om_retarget.pose_bone_world(arm_src, "RLeg3", rot_world_deg=(0.0,  2.0, 0.0))
    om_retarget.pose_bone_world(arm_src, "RFoot", rot_world_deg=(0.0,  0.0, -6.0))

    # Record EXACT posed joint positions from the source armature before removing it!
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

    # 3. Bake posed geometry permanently into meshes, remove old 53-bone armature
    om_retarget.bake_pose_into_meshes(arm_src, meshes)
    bpy.data.objects.remove(arm_src, do_unlink=True)

    # 4. Clean CHOSEN.EXE radiant Classic Super Sonic palette (removes raw OM fur blotches & red dots on white shoe straps!)
    fur_img = bpy.data.images.get("fur")
    if fur_img:
        om_retarget.recolor_blue_fur_to_super_yellow(
            fur_img,
            target_rgb=(0.99, 0.95, 0.34),
            shadow_rgb=(0.82, 0.74, 0.18),
        )
    # Clean crisp pure-white shoe straps & gloves (remove OM's stray specks on Accessories!)
    acc_img = bpy.data.images.get("acc")
    if acc_img:
        import numpy as np
        w, h = acc_img.size[0], acc_img.size[1]
        px = np.array(acc_img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        r, g, b = px[:, :, 0], px[:, :, 1], px[:, :, 2]
        # Remove stray red specks on white strap & gloves, boost vivid classic red on shoes!
        sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        # Clean bright red shoe zones vs clean snow-white zones
        red_m = np.clip(((r - np.maximum(g, b)) - 0.18) / 0.16, 0.0, 1.0) * np.clip((0.55 - g) / 0.20, 0.0, 1.0)
        px[:, :, 0] = r * (1.0 - red_m) + np.clip(r * 1.18 + 0.06, 0.0, 1.0) * red_m
        px[:, :, 1] = g * (1.0 - red_m) + (g * 0.48) * red_m
        px[:, :, 2] = b * (1.0 - red_m) + (b * 0.48) * red_m
        # Crisp bright clean snow-white on gloves, cuffs & shoe straps (zero stray pink/red smudges!)
        wht_m = np.clip((lum - 0.48) / 0.18, 0.0, 1.0) * (1.0 - red_m)
        px[:, :, 0] = px[:, :, 0] * (1.0 - wht_m) + np.clip(lum * 1.08 + 0.04, 0.0, 1.0) * wht_m
        px[:, :, 1] = px[:, :, 1] * (1.0 - wht_m) + np.clip(lum * 1.08 + 0.04, 0.0, 1.0) * wht_m
        px[:, :, 2] = px[:, :, 2] * (1.0 - wht_m) + np.clip(lum * 1.10 + 0.04, 0.0, 1.0) * wht_m
        acc_img.pixels.foreach_set(px.ravel())
        acc_img.pack()

    # Make shoe & glove materials crisp satin-matte
    for m in bpy.data.materials:
        if not m.use_nodes:
            continue
        bsdf = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if bsdf:
            bsdf.inputs['Metallic'].default_value = 0.0
            if m.name == "Eyes":
                bsdf.inputs['Roughness'].default_value = 0.18
            elif m.name == "Accessories":
                bsdf.inputs['Roughness'].default_value = 0.42
            else:
                bsdf.inputs['Roughness'].default_value = 0.52

    # 5. Normalize to exact Roblox Classic Super Sonic height (4.40 studs) standing flat on Z = 0!
    joints, scale = om_retarget.normalize_meshes_and_joints(meshes, joints_raw, target_height=4.40)

    # 6. Add crisp 3D gold buckles seated snugly on outer sides of boots.smd (exact Ref 3.1 & 3.3!)
    boots_mesh = next((m for m in meshes if "boots" in m.name.lower()), meshes[0])
    buckles = add_gold_shoe_buckles(boots_mesh, joints)

    # Remap artist vertex weights on source meshes before joining with buckles
    joined_src = core.join_objects(meshes, "RetroSuper_Src")
    om_retarget.remap_vertex_groups_to_r15(joined_src, SONIC_BONE_MAP, joints, default_bone="UpperTorso")

    # Clean decimation to ~13,500 tris preserving UVs & materials
    om_retarget.decimate_preserve_uvs(joined_src, target_tris=13500)

    # Join gold buckles (already weighted to LeftFoot / RightFoot)
    mesh_obj = core.join_objects([joined_src] + buckles, "RetroSuper_Mesh")
    core.set_smooth(mesh_obj)

    # 7. Build clean 17-bone Roblox Skinned R15 Armature & bind!
    arm_obj = core.build_r15_armature("CHOSEN_v5_RetroSuper", joints)
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm_obj
    mod.use_vertex_groups = True

    # 8. Dual-UV Bake -> ONE clean unified 1024x1024 PBR material (with soft AO!)
    om_retarget.dual_uv_bake_unified_pbr(mesh_obj, TEX_DIR, "CHOSEN_v5_RetroSuper", tex_size=1024, ao_mix=0.22)

    # 9. Export Roblox-ready GLB + FBX + Blend
    info = core.export_roblox_rig(arm_obj, mesh_obj, OUT_DIR, "CHOSEN_v5_RetroSuper")

    # 10. Render 5-panel studio check sheet (Front | 3/4 | Side | Back | Heroic Hover Pose)
    check_png = os.path.join(RENDER_DIR, "check_v5_RetroSuper.png")
    core.render_check_sheet(arm_obj, mesh_obj, check_png, pose_fn=heroic_hover_pose, height_center=2.15)
    print("DONE RetroSuper v5.3:", info)


if __name__ == "__main__":
    main()
