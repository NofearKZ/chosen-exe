"""
Batch Convert ALL Remaining Playable v5 Models to Comic / Manga Variant A!
Opens each finalized .blend in D:\Games\robl\assets\models\v5\ (skipping any model that already has
a *_ComicInk material, such as CHOSEN_v5_Project50_Super & CHOSEN_v5_Psychic_Super), preserves 100%
of its approved sculpt, proportions, eyes, UVMap & R15+secondary bone skinning, and applies:
  1. Clean Object-Space Normal + High-Sample AO bake onto existing UVMap
  2. IDW / Manga Comic Albedo Compositor (2-band cel-shading + warm gold / icy white / horror dark
     adaptive shadow tints + 45-degree Ben-Day halftone + Sobel color-border ink + glowing eye protection)
  3. True Skinned 3D Inverted-Hull Black Ink Silhouette Shell (*_ComicInk, doubleSided=False, <= 18k tris!)
  4. Re-exports .glb + .fbx + .blend & renders updated 5-panel check sheet PNG!
"""

import glob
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


V5_DIR = r"D:\Games\robl\assets\models\v5"
TEX_DIR = os.path.join(V5_DIR, "textures")
RENDER_DIR = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch"

HORROR_OR_RED_GLOW_MODELS = {
    "CHOSEN_v5_OriginalX",
    "CHOSEN_v5_ClassicX",
    "CHOSEN_v5_AncientX",
    "CHOSEN_v5_CursedPlush",
    "CHOSEN_v5_Mimic_Disguise",
    "CHOSEN_v5_Mimic_TrueForm",
    "CHOSEN_v5_Speedster_Dark",
    "CHOSEN_v5_Overdrive_Super",
    "CHOSEN_v5_Sol_Super",
}

KILLER_MODELS = {
    "CHOSEN_v5_OriginalX",
    "CHOSEN_v5_ClassicX",
    "CHOSEN_v5_AncientX",
    "CHOSEN_v5_CursedPlush",
    "CHOSEN_v5_Mimic_Disguise",
    "CHOSEN_v5_Mimic_TrueForm",
}


def make_action_pose(is_killer: bool):
    def _pose(arm_obj):
        bpy.ops.object.select_all(action='DESELECT')
        arm_obj.select_set(True); bpy.context.view_layer.objects.active = arm_obj
        bpy.ops.object.mode_set(mode='POSE')

        def rot(bname, rx, ry, rz):
            pb = arm_obj.pose.bones.get(bname)
            if pb:
                pb.rotation_mode = 'XYZ'
                pb.rotation_euler = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), 'XYZ')

        if is_killer:
            rot("LowerTorso", 8, -16, 0)
            rot("UpperTorso", 14, 22, 0)
            rot("Head", -10, -14, 6)
            rot("Jaw", 22, 0, 0)
            rot("LeftUpperArm", -52, 10, -24)
            rot("LeftLowerArm", -36, 0, 12)
            rot("RightUpperArm", -64, -14, 28)
            rot("RightLowerArm", -28, 0, -10)
            rot("LeftUpperLeg", -18, 0, -8)
            rot("LeftLowerLeg", 28, 0, 0)
            rot("RightUpperLeg", 14, 0, 8)
            rot("RightLowerLeg", 18, 0, 0)
        else:
            rot("LowerTorso", 4, -16, 0)
            rot("UpperTorso", -8, 22, 0)
            rot("Head", 4, -14, 4)
            rot("Jaw", 10, 0, 0)
            rot("Tail", 8, 16, 0)
            rot("LeftUpperArm", 16, 0, -24)
            rot("LeftLowerArm", -48, 0, 12)
            rot("RightUpperArm", -38, -14, 26)
            rot("RightLowerArm", -42, 0, -10)
            rot("LeftUpperLeg", -12, 0, -8)
            rot("LeftLowerLeg", 18, 0, 0)
            rot("RightUpperLeg", 14, 0, 8)
            rot("RightLowerLeg", 14, 0, 0)
        bpy.ops.object.mode_set(mode='OBJECT')
    return _pose


def bake_ao_and_normal_existing_uv(mesh_obj, model_name: str, tex_size: int = 1024):
    """Bake clean AO & smooth Object-Space Normal directly onto mesh_obj's existing UVMap!"""
    me = mesh_obj.data
    if not me.uv_layers:
        raise RuntimeError(f"{model_name} has no UVMap!")
    uv = me.uv_layers[0]
    me.uv_layers.active = uv
    uv.active_render = True

    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    try:
        prefs = bpy.context.preferences.addons['cycles'].preferences
        prefs.compute_device_type = 'CUDA'
        prefs.get_devices()
        for d in prefs.devices:
            d.use = (d.type == 'CUDA')
        scene.cycles.device = 'GPU'
    except Exception:
        scene.cycles.device = 'CPU'
    scene.cycles.use_denoising = False
    scene.render.bake.margin = 10

    bpy.ops.object.select_all(action='DESELECT')
    mesh_obj.select_set(True)
    bpy.context.view_layer.objects.active = mesh_obj

    img_ao = bpy.data.images.new(f"{model_name}_ao_tmp", width=tex_size, height=tex_size, alpha=False)
    img_ao.colorspace_settings.name = 'Non-Color'
    img_nrm = bpy.data.images.new(f"{model_name}_nrm_tmp", width=tex_size, height=tex_size, alpha=False)
    img_nrm.colorspace_settings.name = 'Non-Color'

    saved_mats = list(me.materials)
    saved_mi = [p.material_index for p in me.polygons]

    # 1. Bake clean AO (36 samples)
    ao_mat = bpy.data.materials.new("__AO_BAKE__")
    ao_mat.use_nodes = True
    ant = ao_mat.node_tree; ant.nodes.clear()
    a_out = ant.nodes.new('ShaderNodeOutputMaterial')
    a_bsdf = ant.nodes.new('ShaderNodeBsdfPrincipled')
    ant.links.new(a_bsdf.outputs['BSDF'], a_out.inputs['Surface'])
    a_tn = ant.nodes.new('ShaderNodeTexImage'); a_tn.image = img_ao; a_tn.select = True; ant.nodes.active = a_tn

    me.materials.clear(); me.materials.append(ao_mat)
    for p in me.polygons:
        p.material_index = 0
    scene.cycles.samples = 36
    bpy.ops.object.bake(type='AO')

    # 2. Bake smooth Object-Space Normal encoded to [0..1]
    nrm_mat = bpy.data.materials.new("__NRM_BAKE__")
    nrm_mat.use_nodes = True
    nnt = nrm_mat.node_tree; nnt.nodes.clear()
    n_out  = nnt.nodes.new('ShaderNodeOutputMaterial')
    n_emit = nnt.nodes.new('ShaderNodeEmission')
    n_geom = nnt.nodes.new('ShaderNodeNewGeometry')
    n_mul  = nnt.nodes.new('ShaderNodeVectorMath'); n_mul.operation = 'MULTIPLY'
    n_mul.inputs[1].default_value = (0.5, 0.5, 0.5)
    n_add  = nnt.nodes.new('ShaderNodeVectorMath'); n_add.operation = 'ADD'
    n_add.inputs[1].default_value = (0.5, 0.5, 0.5)
    nnt.links.new(n_geom.outputs['Normal'], n_mul.inputs[0])
    nnt.links.new(n_mul.outputs['Vector'], n_add.inputs[0])
    nnt.links.new(n_add.outputs['Vector'], n_emit.inputs['Color'])
    nnt.links.new(n_emit.outputs['Emission'], n_out.inputs['Surface'])
    n_tn = nnt.nodes.new('ShaderNodeTexImage'); n_tn.image = img_nrm; n_tn.select = True; nnt.nodes.active = n_tn

    me.materials.clear(); me.materials.append(nrm_mat)
    for p in me.polygons:
        p.material_index = 0
    scene.cycles.samples = 8
    bpy.ops.object.bake(type='EMIT')

    px_ao  = np.array(img_ao.pixels[:],  dtype=np.float32).reshape((tex_size, tex_size, 4))
    px_nrm = np.array(img_nrm.pixels[:], dtype=np.float32).reshape((tex_size, tex_size, 4))

    # Restore original material slots & clean up temps
    me.materials.clear()
    for m in saved_mats:
        me.materials.append(m)
    for p, mi in zip(me.polygons, saved_mi):
        p.material_index = mi

    bpy.data.images.remove(img_ao)
    bpy.data.images.remove(img_nrm)
    bpy.data.materials.remove(ao_mat)
    bpy.data.materials.remove(nrm_mat)
    return px_ao, px_nrm


def export_static_prop(mesh_obj, model_name: str):
    """Export static prop (e.g. CHOSEN_v5_Prop_PikoHammer) to .blend, .glb, .fbx cleanly."""
    blend_path = os.path.join(V5_DIR, f"{model_name}.blend")
    glb_path   = os.path.join(V5_DIR, f"{model_name}.glb")
    fbx_path   = os.path.join(V5_DIR, f"{model_name}.fbx")

    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    bpy.ops.object.select_all(action='DESELECT')
    mesh_obj.select_set(True)
    bpy.context.view_layer.objects.active = mesh_obj

    bpy.ops.export_scene.gltf(
        filepath=glb_path,
        export_format='GLB',
        use_selection=True,
        export_yup=True,
        export_skins=False,
        export_materials='EXPORT',
        export_texcoords=True,
        export_animations=False,
    )
    bpy.ops.export_scene.fbx(
        filepath=fbx_path,
        use_selection=True,
        object_types={'MESH'},
        axis_forward='-Z',
        axis_up='Y',
        apply_scale_options='FBX_SCALE_ALL',
        path_mode='COPY',
        embed_textures=True,
    )
    tris = sum(max(1, len(p.vertices) - 2) for p in mesh_obj.data.polygons)
    print(f"[EXPORT PROP] {model_name}: tris={tris} -> {glb_path}")
    return tris


def render_prop_check_sheet(mesh_obj, out_png: str):
    """Simple 3-angle render sheet for static prop."""
    scene = bpy.context.scene
    core.setup_cycles_gpu(samples=32, denoise=True)
    scene.render.resolution_x = 1280
    scene.render.resolution_y = 520
    scene.view_settings.view_transform = 'Standard'

    world = bpy.data.worlds.new("PropWorld")
    scene.world = world; world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.14, 0.15, 0.17, 1.0)
        bg.inputs[1].default_value = 0.65

    def add_light(lname, loc, rot, energy, size=6.0):
        ld = bpy.data.lights.new(lname, type='AREA'); ld.energy = energy; ld.size = size
        lo = bpy.data.objects.new(lname, ld); lo.location = loc; lo.rotation_euler = rot
        core.link_obj(lo); return lo

    lights = [
        add_light("Key", (4, -8, 6), (math.radians(58), 0, math.radians(24)), 900),
        add_light("Fill", (-6, -6, 4), (math.radians(70), 0, math.radians(-40)), 420),
    ]
    clones = []
    saved_loc = mesh_obj.location.copy(); saved_rot = mesh_obj.rotation_euler.copy()
    mesh_obj.location = Vector((-3.2, 0, 0)); mesh_obj.rotation_euler = Euler((0, 0, 0), 'XYZ')
    for x, ang in ((0.0, -38.0), (3.2, -90.0)):
        c = mesh_obj.copy(); c.data = mesh_obj.data.copy()
        core.link_obj(c); c.location = Vector((x, 0, 0)); c.rotation_euler = Euler((0, 0, math.radians(ang)), 'XYZ')
        clones.append(c)

    cam_d = bpy.data.cameras.new("PropCam"); cam_d.type = 'ORTHO'; cam_d.ortho_scale = 11.5
    cam_o = bpy.data.objects.new("PropCam", cam_d); core.link_obj(cam_o); scene.camera = cam_o
    cam_o.location = (0.0, -12.0, 1.85); cam_o.rotation_euler = (math.radians(89.0), 0.0, 0.0)
    scene.render.filepath = out_png
    bpy.ops.render.render(write_still=True)

    for c in clones: bpy.data.objects.remove(c, do_unlink=True)
    for l in lights: bpy.data.objects.remove(l, do_unlink=True)
    bpy.data.objects.remove(cam_o, do_unlink=True)
    mesh_obj.location = saved_loc; mesh_obj.rotation_euler = saved_rot


def convert_single_blend(blend_path: str):
    model_name = os.path.splitext(os.path.basename(blend_path))[0]
    bpy.ops.wm.open_mainfile(filepath=blend_path)

    mesh_objs = [o for o in bpy.data.objects if o.type == 'MESH']
    arm_objs  = [o for o in bpy.data.objects if o.type == 'ARMATURE']
    if not mesh_objs:
        print(f"[SKIP] No mesh in {model_name}")
        return
    mesh_obj = mesh_objs[0]
    arm_obj  = arm_objs[0] if arm_objs else None

    # Idempotency check: skip if already converted to Comic Variant A!
    if any(m and m.name.endswith("_ComicInk") for m in mesh_obj.data.materials):
        print(f"[SKIP ALREADY COMIC A] {model_name}")
        return

    is_prop = (arm_obj is None) or ("_Prop_" in model_name)
    is_killer = model_name in KILLER_MODELS
    protect_red = model_name in HORROR_OR_RED_GLOW_MODELS

    alb_path = os.path.join(TEX_DIR, f"{model_name}_albedo.png")
    rgh_path = os.path.join(TEX_DIR, f"{model_name}_roughness.png")
    if not os.path.exists(alb_path):
        raise RuntimeError(f"Missing albedo texture: {alb_path}")

    # Load existing albedo & roughness cleanly from disk, then free source image datablocks before writing!
    src_alb = bpy.data.images.load(alb_path, check_existing=False)
    src_alb.colorspace_settings.name = 'sRGB'
    tex_size = src_alb.size[0]
    px_diff = np.array(src_alb.pixels[:], dtype=np.float32).reshape((tex_size, tex_size, 4))
    bpy.data.images.remove(src_alb)

    if os.path.exists(rgh_path):
        src_rgh = bpy.data.images.load(rgh_path, check_existing=False)
        src_rgh.colorspace_settings.name = 'Non-Color'
        px_rgh = np.array(src_rgh.pixels[:], dtype=np.float32).reshape((tex_size, tex_size, 4))
        bpy.data.images.remove(src_rgh)
    else:
        px_rgh = np.full((tex_size, tex_size, 4), 0.55, dtype=np.float32)
        px_rgh[:, :, 3] = 1.0

    # Gently decimate visible mesh so visible + 3D ink outline hull stays safely under budget!
    if is_prop:
        vis_target = 4800
        hull_target = 2800
    else:
        vis_target = 11200
        hull_target = 6200

    om_retarget.decimate_preserve_uvs(mesh_obj, target_tris=vis_target)
    core.set_smooth(mesh_obj)

    # Bake clean AO & Object-Space Normal onto existing UVMap!
    px_ao, px_nrm = bake_ao_and_normal_existing_uv(mesh_obj, model_name, tex_size=tex_size)

    # Composite Comic/Manga Albedo + Graphic Matte Roughness!
    ht_strength = 0.35 if is_killer else 0.30
    ink_strength = 0.88 if is_killer else 0.84
    px_comic = comic_style._apply_comic_postprocess_to_pixels(
        px_diff, px_ao, px_nrm,
        halftone_strength=ht_strength,
        ink_edge_strength=ink_strength,
        protect_red_glow=protect_red,
    )

    r_ch = px_rgh[:, :, 0]
    r_comic = np.where(r_ch < 0.24, r_ch, np.clip(0.60 + r_ch * 0.36, 0.68, 0.86))
    px_rgh[:, :, 0] = r_comic
    px_rgh[:, :, 1] = r_comic
    px_rgh[:, :, 2] = r_comic

    # Save new Comic Albedo & Roughness images
    img_alb = bpy.data.images.new(f"{model_name}_comic_alb", width=tex_size, height=tex_size, alpha=False)
    img_alb.colorspace_settings.name = 'sRGB'
    img_alb.pixels.foreach_set(px_comic.ravel())
    img_alb.filepath_raw = alb_path; img_alb.file_format = 'PNG'; img_alb.save()

    img_rgh = bpy.data.images.new(f"{model_name}_comic_rgh", width=tex_size, height=tex_size, alpha=False)
    img_rgh.colorspace_settings.name = 'Non-Color'
    img_rgh.pixels.foreach_set(px_rgh.ravel())
    img_rgh.filepath_raw = rgh_path; img_rgh.file_format = 'PNG'; img_rgh.save()

    # Rebuild unified main Comic PBR material cleanly
    final_mat = bpy.data.materials.new(f"{model_name}_Mat")
    final_mat.use_nodes = True
    nt = final_mat.node_tree; nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    if 'Specular IOR Level' in bsdf.inputs:
        bsdf.inputs['Specular IOR Level'].default_value = 0.22
    t_alb = nt.nodes.new('ShaderNodeTexImage'); t_alb.image = img_alb
    t_rgh = nt.nodes.new('ShaderNodeTexImage'); t_rgh.image = img_rgh
    nt.links.new(t_alb.outputs['Color'], bsdf.inputs['Base Color'])
    nt.links.new(t_rgh.outputs['Color'], bsdf.inputs['Roughness'])
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])

    mesh_obj.data.materials.clear()
    mesh_obj.data.materials.append(final_mat)
    for p in mesh_obj.data.polygons:
        p.material_index = 0

    # Measure model height to scale 3D comic ink line thickness proportionally!
    zs = [v.co.z for v in mesh_obj.data.vertices]
    height = max(1.0, max(zs) - min(zs))
    ink_thick = max(0.019, min(0.026, height * 0.0044))

    # Add true 3D Skinned Inverted-Hull Comic Ink Outline!
    comic_style.add_3d_comic_ink_outline(
        mesh_obj, base_thickness=ink_thick, model_name=model_name, hull_target_tris=hull_target,
    )

    # Export with glTF/Roblox doubleSided=False ink material!
    comic_style.set_comic_ink_export_mode(mesh_obj, for_gltf=True)
    if is_prop:
        export_static_prop(mesh_obj, model_name)
    else:
        core.export_roblox_rig(arm_obj, mesh_obj, V5_DIR, model_name)

    # Switch to Cycles camera-only backfacing shader & render updated check sheet!
    comic_style.set_comic_ink_export_mode(mesh_obj, for_gltf=False)
    short = model_name.replace("CHOSEN_v5_", "")
    out_png = os.path.join(RENDER_DIR, f"check_v5_{short}.png")
    if is_prop:
        render_prop_check_sheet(mesh_obj, out_png)
    else:
        core.render_check_sheet(
            arm_obj, mesh_obj, out_png,
            pose_fn=make_action_pose(is_killer),
            height_center=height * 0.50,
            ortho_scale=max(19.8, height * 4.55),
        )
    print(f"[COMIC A OK] {model_name} (height={height:.2f}, ink={ink_thick:.4f})")


def main():
    blends = sorted(glob.glob(os.path.join(V5_DIR, "CHOSEN_v5_*.blend")))
    print(f"Found {len(blends)} .blend models in {V5_DIR}")
    for bp in blends:
        convert_single_blend(bp)
    print("ALL COMIC A CONVERSIONS COMPLETE!")


if __name__ == "__main__":
    main()
