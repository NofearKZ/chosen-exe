"""
Validate exported Roblox Skinned R15 .glb models in assets/models/v5/.
Checks: triangle count, R15 bone names, skin bindings, embedded textures, and bounding box.
"""

import glob
import json
import os
import struct

REQUIRED_R15_BONES = {
    "HumanoidRootPart",
    "LowerTorso",
    "UpperTorso",
    "Head",
    "LeftUpperArm",
    "LeftLowerArm",
    "LeftHand",
    "RightUpperArm",
    "RightLowerArm",
    "RightHand",
    "LeftUpperLeg",
    "LeftLowerLeg",
    "LeftFoot",
    "RightUpperLeg",
    "RightLowerLeg",
    "RightFoot",
}


def inspect_glb(path: str):
    with open(path, "rb") as f:
        magic, ver, length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Not a GLB: {path}"
        clen, ctype = struct.unpack("<II", f.read(8))
        j = json.loads(f.read(clen))

    nodes = j.get("nodes", [])
    node_names = {n.get("name", "") for n in nodes}
    skins = j.get("skins", [])
    skin_joints = set()
    for s in skins:
        for jidx in s.get("joints", []):
            skin_joints.add(nodes[jidx].get("name", ""))

    missing_bones = sorted(REQUIRED_R15_BONES - node_names)
    extra_bones = sorted(skin_joints - REQUIRED_R15_BONES)

    tris = 0
    mins = [1e9, 1e9, 1e9]
    maxs = [-1e9, -1e9, -1e9]
    for m in j.get("meshes", []):
        for pr in m.get("primitives", []):
            if "indices" in pr:
                tris += j["accessors"][pr["indices"]]["count"] // 3
            pos_idx = pr.get("attributes", {}).get("POSITION")
            if pos_idx is not None:
                acc = j["accessors"][pos_idx]
                for i in range(3):
                    mins[i] = min(mins[i], acc["min"][i])
                    maxs[i] = max(maxs[i], acc["max"][i])

    imgs = len(j.get("images", []))
    mats = [m.get("name", "") for m in j.get("materials", [])]
    size_kb = os.path.getsize(path) / 1024.0
    dims = [round(maxs[i] - mins[i], 2) for i in range(3)]

    is_prop = "_Prop_" in os.path.basename(path)
    if is_prop:
        ok = (imgs >= 1 and tris <= 8000)
        status = "PASS" if ok else "WARN"
        print(f"[{status}] {os.path.basename(path)} ({size_kb:.1f} KB) [STATIC PROP]")
        print(f"       tris={tris}, images={imgs}, mats={mats}, dims(X,Y,Z)={dims}, minY={mins[1]:.3f}")
        return ok

    ok = (len(missing_bones) == 0 and len(skins) >= 1 and imgs >= 1 and tris <= 18000)
    status = "PASS" if ok else "WARN"
    print(f"[{status}] {os.path.basename(path)} ({size_kb:.1f} KB)")
    print(f"       tris={tris}, skins={len(skins)}, skin_joints={len(skin_joints)}, images={imgs}, mats={mats}")
    print(f"       dims(X,Y,Z)={dims}, minY={mins[1]:.3f}, extra_bones={extra_bones}")
    if missing_bones:
        print(f"       MISSING R15 BONES: {missing_bones}")
    return ok


def main():
    files = sorted(glob.glob(r"D:\Games\robl\assets\models\v5\*.glb"))
    if not files:
        print("No .glb files found in assets/models/v5/")
        return
    all_ok = True
    for p in files:
        all_ok = inspect_glb(p) and all_ok
    print("ALL VALID:" if all_ok else "SOME WARNINGS FOUND")


if __name__ == "__main__":
    main()
