#!/usr/bin/env python3
"""Le bord des routes de campagne : la carte des distances à la chaussée (assets/ville/tex/routes.png, lue par l'herbe et le sol) et ce qu'on y pose
(data/campagne_bords.bin : x, y, z, taille, sorte, cap ; sortes 0 et 1 buisson, 2 pierre, 3 balise blanche, 4 poteau électrique). Après raccords.py."""
import json, numpy as np
from PIL import Image
from scipy.spatial import cKDTree
D = 'godot/data/campagne'; J = json.load(open(D + '.json')); NX, NZ, P, X0, Z0 = J['nx'], J['nz'], J['pas'], J['x0'], J['z0']; H = np.fromfile(D + '_h.bin', '<f4').astype(float); g = np.random.default_rng(31)
lg = lambda n: 7.6 if n.startswith('ceinture') else 2.5 if n.startswith('ch_') else 3.9
def dense(p, n=6): return np.vstack([p[:-1] + (p[1:] - p[:-1]) * t for t in np.arange(n) / n] + [p[-1:]])
V = {n: np.array(r['p'], float) for n, r in J['routes'].items() if not n.startswith('aero')}; K = [(n, cKDTree(dense(p)[:, [0, 2]]), lg(n)) for n, p in V.items()]
ecart = lambda q, sauf=None: np.min([k.query(q, workers=-1)[0] - l for n, k, l in K if n != sauf], 0)
w, h = 1536, 1472; px, pz = np.meshgrid(X0 + (np.arange(w) + .5) * 4, Z0 + (np.arange(h) + .5) * 4); e = ecart(np.column_stack([px.ravel(), pz.ravel()])).reshape(h, w); Image.fromarray(((e.clip(-8, 24) + 8) / 32 * 255).round().astype('u1')).save('godot/assets/ville/tex/routes.png', optimize=True)
def sol(x, z):
    u = np.clip((x - X0) / P, 0, NX - 1.001); v = np.clip((z - Z0) / P, 0, NZ - 1.001); i = u.astype(int); j = v.astype(int); f = u - i; k = v - j; b = f + k < 1; a = j * NX + i
    return np.where(b, H[a] + f * (H[a + 1] - H[a]) + k * (H[a + NX] - H[a]), H[a + NX + 1] + (1 - f) * (H[a + NX] - H[a + NX + 1]) + (1 - k) * (H[a + 1] - H[a + NX + 1]))
A = np.fromfile(D + '_arbres.bin', '<f4').reshape(-1, 4); o = np.ones(len(A), bool)      # aucun arbre dans les cours où l'on travaille
for n in ('station', 'casse', 'port', 'usine', 'prison'): s = J['sites'][n]; o &= np.hypot(A[:, 0] - s[0], A[:, 2] - s[2]) > s[3] - 4
print('arbres retirés des cours', (~o).sum()); A = A[o]; A.tofile(D + '_arbres.bin'); J['arbres'] = len(A); json.dump(J, open(D + '.json', 'w'), separators=(',', ':'))
tr = cKDTree(np.vstack([A[:, [0, 2]], np.fromfile(D + '_sapins.bin', '<f4').reshape(-1, 4)[:, [0, 2]]])); L = []
S = [(s[0], s[2], s[3]) for n, s in J['sites'].items()] + [(s[0], s[2], s[3]) for s in J['plats'].values()]
def libre(x, z, y, sauf, m):
    q = np.column_stack([x, z]); return (np.min([np.hypot(x - a, z - b) - r for a, b, r in S], 0) > -3) & ~((abs(x) < 1165) & (z > -632) & (z < 756)) & ~((x > -640) & (x < 600) & (z > -1090) & (z < -640)) & (y > .3) & (ecart(q, sauf) > m) & (x < 2700)
for n, p in V.items():
    s = np.r_[0, np.cumsum(np.hypot(np.diff(p[:, 0]), np.diff(p[:, 2])))]; l = lg(n); ch = n.startswith('ch_')
    def le(t, c):      # le point à t mètres du départ et à c mètres du bord (signé : le côté)
        q = np.column_stack([np.interp(t, s, p[:, k]) for k in range(3)]); a = np.column_stack([np.interp(t + 1, s, p[:, k]) - np.interp(t - 1, s, p[:, k]) for k in (0, 2)]); a /= np.maximum(.01, np.hypot(*a.T))[:, None]; f = np.sign(c) * (l + abs(c)); return q[:, 0] + a[:, 1] * f, q[:, 2] - a[:, 0] * f, q[:, 1], np.arctan2(a[:, 0], a[:, 1])
    m = int(s[-1] / (5 if ch else 4)); t = g.uniform(0, s[-1], m); c = g.choice([-1, 1], m) * g.uniform(1.0 if ch else 2.2, 5 if ch else 9, m); par = np.sin(t * .021 + len(n)) + np.sin(t * .0073 + 2) > -.5      # par paquets, jamais une haie régulière
    x, z, _, r = le(t, c); y = sol(x, z); so = np.where(g.random(m) < (.22 if l < 7 else .1) + (y > 60) * .25, 2, g.integers(0, 2, m)); o = libre(x, z, y, n, 2) & par & (y < 285) & (ecart(np.column_stack([x, z])) > .7); e = np.where(so == 2, g.uniform(.25, .9, m), g.uniform(.45, 1.35, m) * (.75 if ch else 1)); L.append(np.column_stack([x, y, z, e, so, g.uniform(0, 6.28, m)])[o])
    if not ch:
        t = np.arange(30, s[-1] - 20, 46.); t = np.r_[t, t]; c = np.where(np.arange(len(t)) < len(t) / 2, .75, -.75); x, z, y0, r = le(t, c); y = sol(x, z); x2, z2, _, _ = le(t, c * 12); o = libre(x, z, y, n, 9) & (y0 - y < .7) & (sol(x2, z2) > y0 - 2.0); L.append(np.column_stack([x, y, z, c * 0 + 1, c * 0 + 3, r + (c < 0) * np.pi])[o])
    if n in ('nord', 'ouest', 'sud', 'cote', 'est', 'jardins', 'peupliers', 'vignes'):
        cote = 1 if len(n) % 2 else -1; t = np.arange(40, s[-1] - 40, 44.)
        for k in range(4): x, z, y0, r = le(t, np.full(len(t), cote * 10.5)); pris = tr.query(np.column_stack([x, z]))[0] < 2.2; t = t + pris * 4.0
        y = sol(x, z); o = libre(x, z, y, n, 4) & ~pris; L.append(np.column_stack([x, y, z, t * 0 + 1, t * 0 + 4, r])[o])
L = np.vstack(L); L.astype('<f4').tofile(D + '_bords.bin'); print({int(k): int((L[:, 4] == k).sum()) for k in range(5)})
