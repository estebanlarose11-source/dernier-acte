#!/usr/bin/env python3
"""Petites réparations des immeubles. Les lettres « BANQUE… » en relief étaient posées sur chaque immeuble de pierre (bdx1) : retirées, l'enseigne du lieu suffit. La maison à colombages (tro2) avait un pignon à moitié fini, les poutres s'arrêtant net : le mur continue jusqu'au bout. Modifie assets/ville/batiments.glb (une seule fois, sans effet ensuite)."""
import json, struct, numpy as np
F = 'godot/assets/ville/batiments.glb'; f = open(F, 'rb').read(); n = struct.unpack('<I', f[12:16])[0]; j = json.loads(f[20:20 + n]); b = bytearray(f[28 + n:])
m = [m for m in j['meshes'] if m['name'] == 'tro2'][0]; p = m['primitives'][0]; fait = m.get('extras', {}).get('fini')
def lire(i): a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); t, c = ('<f4', {'VEC3': 3, 'VEC2': 2}[a['type']]) if a['componentType'] == 5126 else ('<u4', 1); return np.frombuffer(bytes(b), t, a['count'] * c, o).reshape(-1, c).copy()
def ecrire(i, d, t):
    while len(b) % 4: b.append(0)
    d = np.ascontiguousarray(d.astype(t)); j['bufferViews'].append({'buffer': 0, 'byteOffset': len(b), 'byteLength': d.nbytes}); a = j['accessors'][i]; a['bufferView'] = len(j['bufferViews']) - 1; a.pop('byteOffset', None); a['count'] = d.size if t == '<u4' else len(d); b.extend(d.tobytes())
if not fait:
    A = p['attributes']; P, N, U, I = lire(A['POSITION']), lire(A['NORMAL']), lire(A['TEXCOORD_0']), lire(p['indices']).reshape(-1, 3)
    z = P[I]; plat = np.ptp(z[..., 0], axis=1) < .02; mur = plat & (abs(z[:, 0, 0] - 2.21) < .02) & (z[..., 2].max(1) < -9.6) & (z[..., 1].max(1) > 9) & (z[..., 1].max(1) - z[..., 1].min(1) > 5); print(mur.sum(), 'triangles nus'); I = I[~mur]
    def pan(y0, y1, z0, z1, v0, v1, u0=.008, u1=.998):      # un pan de mur, vu de côté (+x)
        global P, N, U, I
        k = len(P); P = np.vstack([P, [[2.21, y0, z0], [2.21, y0, z1], [2.21, y1, z1], [2.21, y1, z0]]]); N = np.vstack([N, [[1, 0, 0]] * 4]); U = np.vstack([U, [[u0, v0], [u1, v0], [u1, v1], [u0, v1]]]); I = np.vstack([I, [[k, k + 2, k + 1], [k, k + 3, k + 2]]])
    pan(5.57, 9.36, -14.35, -9.68, .605, .817); pan(2.88, 5.57, -14.35, -9.68, .605, .750); pan(5.57, 9.36, -16.75, -14.35, .605, .817, .49, .998); pan(2.88, 5.57, -16.75, -14.35, .605, .750, .49, .998); pan(0, 2.88, -16.75, -14.35, .523, .546, .534, .61)
    ecrire(A['POSITION'], P, '<f4'); ecrire(A['NORMAL'], N, '<f4'); ecrire(A['TEXCOORD_0'], U, '<f4'); ecrire(p['indices'], I.ravel(), '<u4'); a = j['accessors'][A['POSITION']]; a['min'] = P.min(0).tolist(); a['max'] = P.max(0).tolist(); m['extras'] = {'fini': 1}
for p in [p for m in j['meshes'] if m['name'] in ('bdx1', 'bdx2') for p in m['primitives']]:
    A = p['attributes']; P, U, I = lire(A['POSITION']), lire(A['TEXCOORD_0']), lire(p['indices']).reshape(-1, 3); y = P[I][..., 1]; u = U[I]; l = (y.min(1) > 3.95) & (y.max(1) < 4.36) & (u[..., 0].min(1) > .80) & (u[..., 0].max(1) < .84) & (u[..., 1].max(1) < .13) & (u[..., 1].min(1) > .10); print(l.sum(), 'triangles de lettres retirés')
    if l.any(): ecrire(p['indices'], I[~l].ravel(), '<u4')
while len(b) % 4: b.append(0)
j['buffers'][0]['byteLength'] = len(b); s = json.dumps(j, separators=(',', ':')).encode(); s += b' ' * (-len(s) % 4); open(F, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(s) + len(b)) + struct.pack('<I4s', len(s), b'JSON') + s + struct.pack('<I4s', len(b), b'BIN\0') + bytes(b))
