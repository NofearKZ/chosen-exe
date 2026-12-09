"""
Inspect Outcome Memories .blend files for Batch 0 (Fleetway, Sonic remodel, Sonic, 2011x)
and render a quick preview strip so we see exact geometry, parts, rigs & materials!
"""
import math
import os
import sys
import bpy
from mathutils import Vector, Euler

OM_DIR = r"D:\Games\robl\assets\imports\outcome_memories\Outcome memories models"
TARGETS = ["Fleetway.blend", "Sonic remodel.blend", "Sonic.blend", "2011x.blend"]
OUT_PNG = r"C:\Users\admin\.gemini\antigravity\brain\a1d816df-0e28-469e-86f8-b784abbd6593\scratch\om_preview_batch0.png"


def inspect_one(blend_path):
    bpy.ops.wm.open_mainfile(filepath=blend_path)
    name = os.path.basename(blend_path)
    print(f"\n================ {name} ================")
    meshes = [o for o in bpy.data.objects if o.type == 'MESH']
    arms = [o for o in bpy.data.objects if o.type == 'ARMATURE']
    print(f"Objects total: {len(bpy.data.objects)}, Meshes: {len(meshes)}, Armatures: {len(arms)}, Images: {len(bpy.data.images)}")
    for a in arms:
        bnames = [b.name for b in a.data.bones]
        print(f"  ARM {a.name}: {len(bnames)} bones, scale={tuple(round(x,3) for x in a.scale)}, sample={bnames[:20]}")
    for m in meshes:
        tris = sum(max(1, len(p.vertices)-2) for p in m.data.polygons)
        bb = [m.matrix_world @ Vector(c) for c in m.bound_box]
        mn = [round(min(v[i] for v in bb), 2) for i in range(3)]
        mx = [round(max(v[i] for v in bb), 2) for i in range(3)]
        mats = [mt.name if mt else None for mt in m.data.materials]
        hidden = m.hide_viewport or m.hide_render
        print(f"  MESH {m.name:28s} tris={tris:6d} hid={str(hidden):5s} min={mn} max={mx} mats={mats[:4]}")


def render_strip():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = 16
    scene.cycles.use_denoising = True
    try:
        prefs = bpy.context.preferences.addons['cycles'].preferences
        prefs.compute_device_type = 'CUDA'
        prefs.get_devices()
        for d in prefs.devices:
            d.use = (d.type == 'CUDA')
        scene.cycles.device = 'GPU'
    except Exception:
        scene.cycles.device = 'CPU'

    world = bpy.data.worlds.new("W")
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.16, 0.17, 0.19, 1.0)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.8

    for lname, loc, rot, en in [
        ("K", (6, -12, 9), (math.radians(55), 0, math.radians(22)), 1400),
        ("F", (-8, -10, 5), (math.radians(68), 0, math.radians(-38)), 650),
    ]:
        ld = bpy.data.lights.new(lname, 'AREA')
        ld.energy = en
        ld.size = 8
        lo = bpy.data.objects.new(lname, ld)
        lo.location = loc
        lo.rotation_euler = rot
        scene.collection.objects.link(lo)

    spacing = 5.5
    for idx, fname in enumerate(TARGETS):
        fpath = os.path.join(OM_DIR, fname)
        if not os.path.exists(fpath):
            continue
        with bpy.data.libraries.load(fpath, link=False) as (data_from, data_to):
            data_to.objects = [n for n in data_from.objects]
        root_empty = bpy.data.objects.new(f"Slot_{idx}_{fname}", None)
        scene.collection.objects.link(root_empty)

        imported = [o for o in data_to.objects if o is not None]
        for o in imported:
            if o.type in ('MESH', 'ARMATURE'):
                scene.collection.objects.link(o)
                if o.parent is None:
                    o.parent = root_empty
        bpy.context.view_layer.update()

        # Normalize height to ~4.5 units & stand on Z=0
        vis_meshes = [o for o in imported if o.type == 'MESH' and not o.hide_render and not o.hide_viewport and len(o.data.polygons) > 0]
        if vis_meshes:
            pts = [o.matrix_world @ Vector(c) for o in vis_meshes for c in o.bound_box]
            min_x = min(p.x for p in pts); max_x = max(p.x for p in pts)
            min_y = min(p.y for p in pts); max_y = max(p.y for p in pts)
            min_z = min(p.z for p in pts); max_z = max(p.z for p in pts)
            h = max(0.01, max_z - min_z)
            s = 4.4 / h
            root_empty.scale = (s, s, s)
            cx = (min_x + max_x) * 0.5
            cy = (min_y + max_y) * 0.5
            root_empty.location = Vector(((idx - 1.5) * spacing - cx * s, -cy * s, -min_z * s))

    cam_d = bpy.data.cameras.new("C")
    cam_d.type = 'ORTHO'
    cam_d.ortho_scale = 23.0
    cam_o = bpy.data.objects.new("C", cam_d)
    scene.collection.objects.link(cam_o)
    scene.camera = cam_o
    cam_o.location = (0, -18, 2.3)
    cam_o.rotation_euler = (math.radians(89), 0, 0)

    scene.render.resolution_x = 1600
    scene.render.resolution_y = 480
    scene.render.filepath = OUT_PNG
    bpy.ops.render.render(write_still=True)
    print("RENDERED OM PREVIEW:", OUT_PNG)


def main():
    for fname in TARGETS:
        fpath = os.path.join(OM_DIR, fname)
        if os.path.exists(fpath):
            inspect_one(fpath)
    render_strip()


if __name__ == "__main__":
    main()
