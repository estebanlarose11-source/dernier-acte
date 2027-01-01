"""Cheveux, cils et habits des personnages : « découpés » (MASK) au lieu de « à moitié transparents » (BLEND).
Sans la passe de profondeur (project.godot, depth_prepass), une matière BLEND n'écrit pas la profondeur : on verrait la bouche et les yeux à travers le visage.
À relancer après tout nouveau personnage : python3 tools/art/opaques.py, puis --import."""
import glob, json, os, struct
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../godot/assets/')
n = 0
for f in sorted(glob.glob(R + 'persos/*.glb') + glob.glob(R + 'habits/*.glb')):
    b = open(f, 'rb').read(); l = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + l]); k = [m for m in j.get('materials', []) if m.get('alphaMode') == 'BLEND']
    if not k: continue
    for m in k: m['alphaMode'] = 'MASK'; m['alphaCutoff'] = 0.4
    t = json.dumps(j, separators=(',', ':'), ensure_ascii=False).encode(); t += b' ' * (-len(t) % 4); q = struct.pack('<II', len(t), 0x4E4F534A) + t + b[20 + l:]
    open(f, 'wb').write(b[:8] + struct.pack('<I', 12 + len(q)) + q); n += 1
print(n, 'personnages repris')
