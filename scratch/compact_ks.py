import re

txt = open(r"D:\Games\robl\scratch\build_ks_horiz.luau", encoding="utf-8").read()
out_lines = [
    'local vs = game.ReplicatedStorage.VictoryScenes.OriginalX',
    'local old = vs:FindFirstChild("OriginalX_Victory_Mocap")',
    'if old then old:Destroy() end',
    'local ks = Instance.new("KeyframeSequence")',
    'ks.Name = "OriginalX_Victory_Mocap"; ks.Priority = Enum.AnimationPriority.Action4; ks.Loop = false',
    'local function mk(kf, data)',
    '  local ps = {}',
    '  for _, d in data do',
    '    local p = Instance.new("Pose"); p.Name = d[1]; p.Weight = 1',
    '    p.CFrame = CFrame.new(d[3],d[4],d[5],d[6],d[7],d[8],d[9],d[10],d[11],d[12],d[13],d[14])',
    '    ps[d[1]] = p',
    '  end',
    '  for _, d in data do ps[d[1]].Parent = if d[2] == "" then kf else ps[d[2]] end',
    'end',
]
blocks = txt.split('do local kf = ')
for b in blocks[1:]:
    m_t = re.search(r'kf\.Time = ([0-9.]+)', b)
    t = m_t.group(1)
    poses = {}
    for m in re.finditer(r'poses\["([^"]+)"\] = Instance\.new\("Pose"\).*?CFrame\.new\(([^)]+)\)', b):
        poses[m.group(1)] = [round(float(x), 4) for x in m.group(2).split(',')]
    parents = {}
    for m in re.finditer(r'poses\["([^"]+)"\]\.Parent = (?:poses\["([^"]+)"\]|kf)', b):
        parents[m.group(1)] = m.group(2) or ''
    keep = set()
    for name, vals in poses.items():
        is_id = (
            abs(vals[0]) < 1e-3 and abs(vals[1]) < 1e-3 and abs(vals[2]) < 1e-3
            and abs(vals[3] - 1) < 1e-3 and abs(vals[7] - 1) < 1e-3 and abs(vals[11] - 1) < 1e-3
            and abs(vals[4]) < 1e-3 and abs(vals[5]) < 1e-3 and abs(vals[6]) < 1e-3
            and abs(vals[8]) < 1e-3 and abs(vals[9]) < 1e-3 and abs(vals[10]) < 1e-3
        )
        if not is_id or name in ('HumanoidRootPart', 'LowerTorso', 'UpperTorso', 'Head', 'Jaw'):
            cur = name
            while cur:
                keep.add(cur)
                cur = parents.get(cur, '')
    items = []
    for name in poses:
        if name not in keep:
            continue
        vals = poses[name]
        pr = parents.get(name, '')
        if pr not in keep:
            pr = ''
        items.append('{"' + name + '","' + pr + '",' + ','.join(str(v) for v in vals) + '}')
    out_lines.append(f'do local kf=Instance.new("Keyframe");kf.Time={t};mk(kf,{{{",".join(items)}}});kf.Parent=ks end')

# Split into 4 chunks under 40KB each so we can read & execute cleanly
hdr = '\n'.join(out_lines[:14])
kf_lines = out_lines[14:]
n = len(kf_lines)
step = (n + 5) // 6
for i in range(6):
    sub = kf_lines[i*step:(i+1)*step]
    if i == 0:
        c = hdr + '\n' + '\n'.join(sub) + '\nks.Parent = vs\nreturn "chunk1 ok"'
    else:
        c = '\n'.join(out_lines[5:14]) + '\nlocal ks = game.ReplicatedStorage.VictoryScenes.OriginalX.OriginalX_Victory_Mocap\n' + '\n'.join(sub)
        if i == 5:
            c += '\nreturn "OK kfs=" .. #ks:GetKeyframes()'
        else:
            c += f'\nreturn "chunk{i+1} ok"'
    open(rf'D:\Games\robl\scratch\ks_c{i+1}.luau', 'w', encoding='utf-8').write(c)
print([len(open(rf'D:\Games\robl\scratch\ks_c{i+1}.luau').read()) for i in range(4)])
