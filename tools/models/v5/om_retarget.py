"""
Outcome Memories (.blend) -> CHOSEN.EXE v5 Roblox Skinned R15 Retargeting Pipeline
Preserves authentic studio-grade Outcome Memories anatomy, flush faces, and
hand-painted vertex weights while converting cleanly into:
  - Relaxed Roblox R15 A-pose rest posture
  - Standardized 16-18 bone Roblox R15 Skinned Armature (HumanoidRootPart .. RightFoot + Jaw/Tail)
  - Max 4 bone influences per vertex (Roblox GPU skinning limit)
  - Single unified 1024x1024 Cycles-baked PBR material (via Dual-UV transfer from original UVs)
  - Roblox-ready GLB & FBX facing -Z forward (+Y up), standing flat on Y = 0
"""

import math
import os
import sys
import numpy as np
import bpy
from mathutils import Vector, Matrix, Euler

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import core


def load_om_scene(blend_path: str, keep_meshes=None, skip_substrings=None):
    """Open an Outcome Memories .blend and keep only the main armature + desired meshes."""
    bpy.ops.wm.open_mainfile(filepath=blend_path)
    scene = bpy.context.scene
    scene.unit_settings.system = 'METRIC'
    scene.unit_settings.scale_length = 1.0

    # Force clean OBJECT mode in case the .blend was saved in POSE/EDIT/WEIGHT_PAINT mode!
    if bpy.context.active_object is not None and bpy.context.active_object.mode != 'OBJECT':
        try:
            bpy.ops.object.mode_set(mode='OBJECT')
        except Exception:
            pass

    # Unhide all collections & objects so ops work cleanly
    for col in bpy.data.collections:
        col.hide_viewport = False
        col.hide_render = False

    arm = None
    meshes = []
    to_delete = []
    skip_substrings = [s.lower() for s in (skip_substrings or [])]
    keep_set = set(keep_meshes) if keep_meshes is not None else None

    for obj in list(bpy.data.objects):
        obj.hide_viewport = False
        obj.hide_render = False
        obj.hide_set(False)
        if obj.type == 'ARMATURE' and arm is None:
            arm = obj
        elif obj.type == 'MESH':
            lname = obj.name.lower()
            if keep_set is not None and obj.name not in keep_set:
                to_delete.append(obj)
            elif any(s in lname for s in skip_substrings):
                to_delete.append(obj)
            else:
                meshes.append(obj)
        else:
            to_delete.append(obj)

    for obj in to_delete:
        bpy.data.objects.remove(obj, do_unlink=True)

    # Clear any existing pose transforms or animation actions on armature (safe from OBJECT mode!)
    if arm:
        arm.animation_data_clear()
        for pb in arm.pose.bones:
            pb.location = (0, 0, 0)
            pb.rotation_mode = 'QUATERNION'
            pb.rotation_quaternion = (1, 0, 0, 0)
            pb.scale = (1, 1, 1)

    bpy.context.view_layer.update()
    return arm, meshes


def pose_bone_world(arm_obj, bone_name: str, rot_world_deg=(0, 0, 0), scale=None, loc_world=None):
    """
    Rotate/scale a pose bone by a WORLD-space Euler angle (degrees) cleanly,
    regardless of the bone's arbitrary SMD roll/local axes!
    """
    pb = arm_obj.pose.bones.get(bone_name)
    if pb is None:
        return False
    bpy.context.view_layer.update()
    # Current bone world matrix (4x4)
    mw = arm_obj.matrix_world @ pb.matrix
    pos = mw.to_translation()
    rot_m = Euler([math.radians(a) for a in rot_world_deg], 'XYZ').to_matrix().to_4x4()
    new_mw = Matrix.Translation(pos) @ rot_m @ Matrix.Translation(-pos) @ mw
    if loc_world is not None:
        new_mw = Matrix.Translation(Vector(loc_world)) @ new_mw
    # Convert back to armature space
    pb.matrix = arm_obj.matrix_world.inverted() @ new_mw
    if scale is not None:
        if isinstance(scale, (int, float)):
            pb.scale = Vector((scale, scale, scale))
        else:
            pb.scale = Vector(scale)
    bpy.context.view_layer.update()
    return True


def get_posed_bone_world(arm_obj, bone_name: str, use_tail: bool = False) -> Vector:
    pb = arm_obj.pose.bones.get(bone_name)
    if pb is None:
        return Vector((0, 0, 0))
    pt = pb.tail if use_tail else pb.head
    return arm_obj.matrix_world @ pt


def bake_pose_into_meshes(arm_obj, meshes):
    """
    Apply the Armature modifier on every mesh (baking our posed A-pose & quill edits
    permanently into vertex coordinates!) while preserving all vertex groups & UVs!
    """
    bpy.context.view_layer.update()
    for m in meshes:
        bpy.ops.object.select_all(action='DESELECT')
        m.select_set(True)
        bpy.context.view_layer.objects.active = m
        # Make single-user mesh data so modifier apply never fails
        if m.data.users > 1:
            m.data = m.data.copy()
        for mod in list(m.modifiers):
            if mod.type == 'ARMATURE':
                bpy.ops.object.modifier_apply(modifier=mod.name)
        # Unparent keeping world transform, then apply world transform
        mw = m.matrix_world.copy()
        m.parent = None
        m.matrix_world = mw
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.context.view_layer.update()


def normalize_meshes_and_joints(meshes, joints: dict, target_height: float):
    """
    Uniformly scale & translate all meshes and joint coordinates so the character:
      - stands flat on Z = 0
      - is centered on X = 0
      - has total Z height == target_height (Roblox studs)
    """
    all_pts = [Vector(v.co) for m in meshes for v in m.data.vertices]
    min_x = min(p.x for p in all_pts)
    max_x = max(p.x for p in all_pts)
    min_z = min(p.z for p in all_pts)
    max_z = max(p.z for p in all_pts)

    cx = (min_x + max_x) * 0.5
    h = max(0.001, max_z - min_z)
    scale = target_height / h

    xform = Matrix.Diagonal((scale, scale, scale, 1.0)) @ Matrix.Translation(Vector((-cx, 0.0, -min_z)))
    for m in meshes:
        m.data.transform(xform)
        m.data.update()

    new_joints = {}
    for k, v in joints.items():
        new_joints[k] = xform @ Vector(v)

    # Also center Y around pelvis/root Y = 0
    cy = new_joints["root"].y
    y_shift = Matrix.Translation(Vector((0.0, -cy, 0.0)))
    for m in meshes:
        m.data.transform(y_shift)
        m.data.update()
    for k in new_joints:
        new_joints[k] = y_shift @ new_joints[k]

    return new_joints, scale


def remap_vertex_groups_to_r15(mesh_obj, bone_map: dict, joints: dict, default_bone: str = "UpperTorso"):
    """
    Remap artist-painted vertex groups from an Outcome Memories rig cleanly onto our
    standardized Roblox Skinned R15 Bone names!
    Special value "__SPLIT_TORSO__" smoothly splits a single Torso bone across LowerTorso/UpperTorso by Z.
    Enforces Roblox's max 4 bone influences per vertex and normalizes weights to 1.0.
    """
    idx_to_old_name = {vg.index: vg.name for vg in mesh_obj.vertex_groups}

    z_lo = joints["pelvis"].z + (joints["waist"].z - joints["pelvis"].z) * 0.25
    z_hi = joints["waist"].z + (joints["neck"].z - joints["waist"].z) * 0.35

    def smoothstep(a, b, x):
        if abs(b - a) < 1e-6:
            return 1.0 if x >= b else 0.0
        t = max(0.0, min(1.0, (x - a) / (b - a)))
        return t * t * (3.0 - 2.0 * t)

    # Compute new per-vertex weight dict before wiping old groups
    new_weights = []
    used_bones = set()
    for v in mesh_obj.data.vertices:
        acc = {}
        for g in v.groups:
            if g.weight <= 1e-5:
                continue
            old_name = idx_to_old_name.get(g.group, "")
            target = bone_map.get(old_name)
            if target is None:
                continue
            if target == "__SPLIT_TORSO__":
                w_up = smoothstep(z_lo, z_hi, v.co.z)
                acc["UpperTorso"] = acc.get("UpperTorso", 0.0) + g.weight * w_up
                acc["LowerTorso"] = acc.get("LowerTorso", 0.0) + g.weight * (1.0 - w_up)
            else:
                acc[target] = acc.get(target, 0.0) + g.weight

        if not acc:
            acc[default_bone] = 1.0

        # Keep top 4 weights (Roblox GPU skinning limit!) and normalize
        top4 = sorted(acc.items(), key=lambda kv: kv[1], reverse=True)[:4]
        tot = sum(w for _, w in top4)
        if tot <= 1e-6:
            top4 = [(default_bone, 1.0)]
            tot = 1.0
        norm = [(bn, w / tot) for bn, w in top4 if w / tot > 1e-4]
        new_weights.append((v.index, norm))
        for bn, _ in norm:
            used_bones.add(bn)

    mesh_obj.vertex_groups.clear()
    new_vgs = {bn: mesh_obj.vertex_groups.new(name=bn) for bn in sorted(used_bones)}
    for vidx, pairs in new_weights:
        for bn, w in pairs:
            new_vgs[bn].add([vidx], w, 'REPLACE')


def recolor_blue_fur_to_super_yellow(img, target_rgb=(0.98, 0.94, 0.30), shadow_rgb=(0.76, 0.67, 0.14)):
    """
    Precisely recolor ONLY blue fur pixels in a Classic Sonic texture into luminous
    pastel-lemon Classic Super Sonic yellow (matching user Refs 1.1 & 1.3),
    leaving warm peach skin/muzzle/belly/arms/inner-ears 100% untouched!
    """
    w, h = img.size[0], img.size[1]
    px = np.array(img.pixels[:], dtype=np.float32).reshape((h, w, 4))
    r, g, b, a = px[:, :, 0], px[:, :, 1], px[:, :, 2], px[:, :, 3]

    # Blue dominance mask: fur pixels have b significantly higher than r (whereas peach has r > b!)
    blue_excess = b - np.maximum(r, g * 0.92)
    mask = np.clip((blue_excess - 0.02) / 0.10, 0.0, 1.0)
    # Also catch very dark navy fur creases where b > r + 0.015
    dark_blue = np.clip(((b - r) - 0.015) / 0.06, 0.0, 1.0) * np.clip((0.35 - r) / 0.25, 0.0, 1.0)
    mask = np.maximum(mask, dark_blue)

    # Preserve original shading luminance so every crease/AO shadow stays natural!
    lum = np.clip(0.18 * r + 0.42 * g + 0.85 * b, 0.0, 1.0)
    # Remap luminance cleanly between soft golden shadow & bright pastel lemon
    lum_t = np.clip((lum - 0.10) / 0.68, 0.0, 1.0) ** 0.78

    new_r = shadow_rgb[0] + (target_rgb[0] - shadow_rgb[0]) * lum_t
    new_g = shadow_rgb[1] + (target_rgb[1] - shadow_rgb[1]) * lum_t
    new_b = shadow_rgb[2] + (target_rgb[2] - shadow_rgb[2]) * lum_t

    px[:, :, 0] = r * (1.0 - mask) + new_r * mask
    px[:, :, 1] = g * (1.0 - mask) + new_g * mask
    px[:, :, 2] = b * (1.0 - mask) + new_b * mask
    img.pixels.foreach_set(px.ravel())
    img.pack()
    return img


def fix_broken_smd_pbr(default_rough: float = 0.58, rough_overrides: dict = None, metallic_keep: set = None):
    """
    Many Source/SMD-imported Outcome Memories blends wire a gloss/ORM map into Metallic
    and invert Roughness, causing chrome/copper glitches in Cycles. Clean them cleanly.
    """
    rough_overrides = rough_overrides or {}
    metallic_keep = metallic_keep or set()
    for m in bpy.data.materials:
        if m is None or not m.use_nodes:
            continue
        nt = m.node_tree
        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if bsdf is None:
            continue
        if m.name not in metallic_keep:
            for lk in list(bsdf.inputs['Metallic'].links):
                nt.links.remove(lk)
            bsdf.inputs['Metallic'].default_value = 0.0
        for lk in list(bsdf.inputs['Roughness'].links):
            nt.links.remove(lk)
        bsdf.inputs['Roughness'].default_value = rough_overrides.get(m.name, default_rough)
        if 'Specular IOR Level' in bsdf.inputs:
            bsdf.inputs['Specular IOR Level'].default_value = 0.28


def decimate_preserve_uvs(mesh_obj, target_tris: int):
    cur_tris = sum(max(1, len(p.vertices) - 2) for p in mesh_obj.data.polygons)
    if cur_tris <= target_tris:
        return cur_tris
    bpy.ops.object.select_all(action='DESELECT')
    mesh_obj.select_set(True)
    bpy.context.view_layer.objects.active = mesh_obj
    mod = mesh_obj.modifiers.new("RobloxDecimate", 'DECIMATE')
    mod.decimate_type = 'COLLAPSE'
    mod.ratio = max(0.08, target_tris / float(cur_tris))
    mod.delimit = {'MATERIAL', 'UV'}
    bpy.ops.object.modifier_apply(modifier=mod.name)
    core.set_smooth(mesh_obj)
    return sum(max(1, len(p.vertices) - 2) for p in mesh_obj.data.polygons)


def dual_uv_bake_unified_pbr(mesh_obj, tex_dir: str, prefix: str, tex_size: int = 1024, ao_mix: float = 0.28):
    """
    AAA Dual-UV Bake:
      - Keeps every original artist UV coordinate & source texture intact on 'UVMap_Src'
      - Creates a brand-new packed unified UV atlas 'UVMap' via Smart UV Project
      - Wires every material's image nodes explicitly to 'UVMap_Src' and blends subtle Cycles AO
      - Bakes ONE crisp 1024x1024 Albedo+AO PNG + ONE 1024x1024 Roughness PNG onto 'UVMap'
      - Removes 'UVMap_Src' and replaces all materials with ONE clean Roblox-ready PBR material!
    """
    os.makedirs(tex_dir, exist_ok=True)
    bpy.ops.object.select_all(action='DESELECT')
    mesh_obj.select_set(True)
    bpy.context.view_layer.objects.active = mesh_obj

    uv_layers = mesh_obj.data.uv_layers
    if len(uv_layers) == 0:
        uv_layers.new(name="UVMap_Src")
    src_uv_name = uv_layers[0].name
    if src_uv_name == "UVMap_Unified":
        uv_layers[0].name = "UVMap_Src"
        src_uv_name = "UVMap_Src"

    # Wire every TEX_IMAGE node in every material explicitly to src_uv_name!
    for mat in mesh_obj.data.materials:
        if mat is None or not mat.use_nodes:
            continue
        nt = mat.node_tree
        uv_node = nt.nodes.new('ShaderNodeUVMap')
        uv_node.uv_map = src_uv_name
        for n in nt.nodes:
            if n.type == 'TEX_IMAGE' and not n.inputs['Vector'].is_linked:
                nt.links.new(uv_node.outputs['UV'], n.inputs['Vector'])

    # Create target unified UV layer and pack cleanly
    dst_uv = uv_layers.new(name="UVMap_Unified")
    uv_layers.active = dst_uv
    dst_uv.active_render = True

    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(60.0), island_margin=0.008, area_weight=0.25)
    bpy.ops.object.mode_set(mode='OBJECT')

    core.setup_cycles_gpu(samples=48, denoise=True)
    scene = bpy.context.scene
    scene.render.bake.margin = 10
    scene.render.bake.use_clear = True

    albedo_path = os.path.join(tex_dir, f"{prefix}_albedo.png")
    rough_path = os.path.join(tex_dir, f"{prefix}_roughness.png")

    img_albedo = bpy.data.images.new(f"{prefix}_albedo", width=tex_size, height=tex_size, alpha=False)
    img_albedo.colorspace_settings.name = 'sRGB'
    img_rough = bpy.data.images.new(f"{prefix}_roughness", width=tex_size, height=tex_size, alpha=False)
    img_rough.colorspace_settings.name = 'Non-Color'

    saved_links = []
    temp_img_nodes = []

    for mat in mesh_obj.data.materials:
        if mat is None or not mat.use_nodes:
            continue
        nt = mat.node_tree
        img_node = nt.nodes.new('ShaderNodeTexImage')
        img_node.image = img_albedo
        nt.nodes.active = img_node
        temp_img_nodes.append((nt, img_node))

        bsdf = next((n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        out = next((n for n in nt.nodes if n.type == 'OUTPUT_MATERIAL'), None)
        if bsdf and out:
            saved_links.append((nt, out, bsdf))
            em = nt.nodes.new('ShaderNodeEmission')
            bc_in = bsdf.inputs['Base Color']

            if ao_mix > 0.001:
                ao = nt.nodes.new('ShaderNodeAmbientOcclusion')
                ao.samples = 24
                ao.inputs['Distance'].default_value = 0.28
                mix_ao = nt.nodes.new('ShaderNodeMix')
                mix_ao.data_type = 'RGBA'
                mix_ao.blend_type = 'MULTIPLY'
                mix_ao.inputs['Factor'].default_value = ao_mix
                if bc_in.is_linked:
                    nt.links.new(bc_in.links[0].from_socket, mix_ao.inputs['A'])
                else:
                    mix_ao.inputs['A'].default_value = bc_in.default_value
                nt.links.new(ao.outputs['AO'], mix_ao.inputs['B'])
                nt.links.new(mix_ao.outputs['Result'], em.inputs['Color'])
            else:
                if bc_in.is_linked:
                    nt.links.new(bc_in.links[0].from_socket, em.inputs['Color'])
                else:
                    em.inputs['Color'].default_value = bc_in.default_value
            nt.links.new(em.outputs['Emission'], out.inputs['Surface'])

    # Bake Albedo+AO
    bpy.ops.object.bake(type='EMIT')
    img_albedo.filepath_raw = albedo_path
    img_albedo.file_format = 'PNG'
    img_albedo.save()

    # Restore BSDF for Roughness bake
    for nt, out, bsdf in saved_links:
        nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])
    for nt, img_node in temp_img_nodes:
        img_node.image = img_rough
        nt.nodes.active = img_node

    bpy.ops.object.bake(type='ROUGHNESS')
    img_rough.filepath_raw = rough_path
    img_rough.file_format = 'PNG'
    img_rough.save()

    # Remove old source UV layers, rename unified UV to clean 'UVMap'
    for uvl in list(mesh_obj.data.uv_layers):
        if uvl.name != "UVMap_Unified":
            mesh_obj.data.uv_layers.remove(uvl)
    mesh_obj.data.uv_layers[0].name = "UVMap"

    # Assign ONE clean unified PBR material
    final_mat = bpy.data.materials.new(f"{prefix}_Mat")
    final_mat.use_nodes = True
    nt = final_mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    t_alb = nt.nodes.new('ShaderNodeTexImage')
    t_alb.image = img_albedo
    t_alb.image.pack()
    nt.links.new(t_alb.outputs['Color'], bsdf.inputs['Base Color'])

    t_rgh = nt.nodes.new('ShaderNodeTexImage')
    t_rgh.image = img_rough
    t_rgh.image.pack()
    nt.links.new(t_rgh.outputs['Color'], bsdf.inputs['Roughness'])

    mesh_obj.data.materials.clear()
    mesh_obj.data.materials.append(final_mat)
    return final_mat, albedo_path, rough_path
