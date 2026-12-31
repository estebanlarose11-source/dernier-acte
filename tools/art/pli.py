#!/usr/bin/env python3
"""La forme de la ville : le plan carré (Ville.PLAN) est plié. Rues qui tournent, collines, place faite aux ronds-points.
Écrit godot/data/pli.bin (lu par scripts/pli.gd) et une image de contrôle. Rien n'est tiré au sort au lancement : tous les joueurs ont la même ville.
Usage : python3 tools/art/pli.py [image.png]"""
import sys, re, json, struct
import numpy as np
from scipy.ndimage import gaussian_filter, zoom
from scipy.interpolate import RegularGridInterpolator
R = __file__.rsplit('/tools/', 1)[0]; G = open(R + '/godot/scripts/ville.gd').read()
PLAN = re.findall(r'"([A-Z~.]{26})"', G); NX, NZ, PX, PZ, OX, OZ = 26, 20, 84.0, 62.0, -1092.0, -558.0; RIV = 10; assert len(PLAN) == NZ
PAS = 4.0; MG = 168.0; NU, NV = int((NX * PX + 2 * MG) / PAS) + 1, int((NZ * PZ + 2 * MG) / PAS) + 1      # MG : la grille dépasse, pour que le bord de la ville se courbe aussi
SERV = [(16, 6), (10, 5), (17, 8)]; PLAT = set('PTCKMGI~')
RONDS = [(9, 3), (13, 5), (6, 7), (20, 3), (16, 8), (22, 8), (11, 13), (14, 16), (20, 15), (24, 17), (3, 4)]      # carrefours (colonne, rangée) avec un rond-point
AGR = 6.2                    # ce que la rue s'écarte autour
rng = np.random.default_rng(26)
def mou(x): x = np.clip(x, 0, 1); return x * x * (3 - 2 * x)
def plat(c, r): return PLAN[r][c] in PLAT or (c, r) in SERV
# ───── les courbes : un bruit doux sur les carrefours, nul au bord, au fleuve et au port
u = np.arange(NU) * PAS - MG; v = np.arange(NV) * PAS - MG; U, V = np.meshgrid(u, v, indexing='ij')
def bruit(l, a):      # l : longueur d'onde en mètres
    b = gaussian_filter(rng.standard_normal((NU, NV)), l / PAS / 2.6, mode='reflect'); return b / b.std() * a
zr = (RIV + .5) * PZ
# de grands tourbillons : chaque quartier est tourné dans son sens, les boulevards passent de l'un à l'autre en courbe.
# [centre x, z, angle au milieu, demi-largeur, demi-hauteur] : réglés par recherche pour tourner le plus possible sans écraser les pâtés de maisons (étirement 0,7 à 1,4)
TOURS = [(254, 254, 17, 188, 132), (773, 333, -20, 190, 130), (1383, 317, 19, 200, 125), (1860, 258, -20, 150, 138), (424, 976, 15, 184, 191), (1109, 1007, -18, 151, 137), (1512, 946, 14, 154, 152), (1904, 929, -13.5, 165, 140)]
E = mou((np.minimum(U, NX * PX - U) + MG - 8) / 175) * mou((np.minimum(V, NZ * PZ - V) + MG - 8) / 175) * mou((np.abs(V - zr) - 40) / 98)
E *= 1 - (1 - mou((U - 8.3 * PX) / 170)) * mou((V - (RIV + .5) * PZ) / 30) * (1 - mou((V - 12.3 * PZ) / 140))      # le port
DX = bruit(300, 4) + bruit(620, 2); DZ = bruit(300, 4) + bruit(700, 2)
for cu, cv, an, su, sv in TOURS:
    x, z = U - cu, V - cv; g = np.exp(-(x / su) ** 2 / 2 - (z / sv) ** 2 / 2) * np.tan(np.radians(an)); DX -= z * g; DZ += x * g
DX *= E; DZ *= E
# les ronds-points écartent la rue
for c, r in RONDS:
    x, z = U - c * PX, V - r * PZ; d = np.hypot(x, z) + 1e-6; f = np.where(d < 9, d / 9, 1 - mou((d - 9) / 40)); DX += x / d * AGR * f; DZ += z / d * AGR * f
# ───── les collines : la hauteur de chaque carrefour ; entre deux, une pente douce, à plat au croisement
h = np.zeros((NX + 1, NZ + 1)); I, J = np.meshgrid(np.arange(NX + 1), np.arange(NZ + 1), indexing='ij')
def butte(c, r, a, lx, lz): return a * np.exp(-((I - c) / lx) ** 2 - ((J - r) / lz) ** 2)
h += butte(22.5, 3.2, 30, 5, 3.4) + butte(11, 3, 17, 4, 2.6) + butte(3, 3.5, 13, 3, 3) + butte(16.5, 6.5, 9, 3, 2) + butte(14, 16, 24, 5, 2.6) + butte(23, 16, 17, 3, 2.4) + butte(9.5, 7, 7, 2, 1.6)
h += gaussian_filter(rng.standard_normal(h.shape), 1.1) * 7.0
def dist_eau(j): return max(0, min(abs(j - RIV), abs(j - RIV - 1)) if not RIV <= j <= RIV + 1 else 0)
ancre = np.zeros_like(h, bool); ancre[0, :] = ancre[-1, :] = ancre[:, 0] = ancre[:, -1] = True; ancre[:, RIV:RIV + 2] = True; ancre[:9, RIV:] |= I[:9, RIV:] <= 8
for r in range(NZ):
    for c in range(NX):
        if PLAN[r][c] == '.': ancre[c:c + 2, r:r + 2] = True      # la campagne commence à plat
par = {}
def tete(a):
    while par.get(a, a) != a: a = par[a]
    return a
for r in range(NZ):
    for c in range(NX):
        if plat(c, r) and PLAN[r][c] != '~':
            for q in ((c + 1, r), (c, r + 1), (c + 1, r + 1)): par[tete(q)] = tete((c, r))
gr = {}
for i in range(NX + 1):
    for j in range(NZ + 1): gr.setdefault(tete((i, j)), []).append((i, j))
PM = 0.072      # pente moyenne la plus forte d'un carrefour à l'autre
h[ancre] = 0; h = np.maximum(h, 0)
for t in range(1500):
    for L in gr.values():
        if len(L) > 1:
            m = 0 if any(ancre[p] for p in L) else np.mean([h[p] for p in L])
            for p in L: h[p] = m
    h[ancre] = 0; mv = 0
    for ax, d in ((0, PX), (1, PZ)):
        e = np.diff(h, axis=ax); ex = np.sign(e) * np.maximum(0, np.abs(e) - PM * d) * .25; mv = max(mv, np.abs(ex).max())
        a = [slice(None)] * 2; b = [slice(None)] * 2; a[ax] = slice(0, -1); b[ax] = slice(1, None); h[tuple(a)] += ex; h[tuple(b)] -= ex
    if mv < 0.01: break
def haut(x, z):
    a = np.clip(x / PX, 0, NX - 1e-6); b = np.clip(z / PZ, 0, NZ - 1e-6); i = a.astype(int); j = b.astype(int); s = mou(a - i); w = mou(b - j)
    return (h[i, j] * (1 - s) + h[i + 1, j] * s) * (1 - w) + (h[i, j + 1] * (1 - s) + h[i + 1, j + 1] * s) * w
# ───── contrôle, puis le chemin inverse (du monde vers le plan)
Jxx = 1 + np.gradient(DX, PAS, axis=0); Jxz = np.gradient(DX, PAS, axis=1); Jzx = np.gradient(DZ, PAS, axis=0); Jzz = 1 + np.gradient(DZ, PAS, axis=1)
lu, lv = np.hypot(Jxx, Jzx), np.hypot(Jxz, Jzz); cis = np.degrees(np.arcsin(np.clip((Jxx * Jxz + Jzx * Jzz) / lu / lv, -1, 1)))
print('déplacement max %.0f m ; étirement %.2f à %.2f / %.2f à %.2f ; angle des rues %.0f à %.0f ; de travers %.0f à %.0f degrés' % (np.hypot(DX, DZ).max(), lu.min(), lu.max(), lv.min(), lv.max(), np.degrees(np.arctan2(Jzx, Jxx)).min(), np.degrees(np.arctan2(Jzx, Jxx)).max(), cis.min(), cis.max()))
print('le plus haut %.1f m ; pente la plus forte %.1f %%' % (h.max(), 100 * max(np.abs(np.diff(h, axis=0)).max() / PX, np.abs(np.diff(h, axis=1)).max() / PZ) * 1.5))
fx = RegularGridInterpolator((u, v), DX, bounds_error=False, fill_value=0); fz = RegularGridInterpolator((u, v), DZ, bounds_error=False, fill_value=0)
IX, IZ = U.copy(), V.copy()
for t in range(60):
    P = np.stack([IX, IZ], -1); IX += .7 * (U - IX - fx(P)); IZ += .7 * (V - IZ - fz(P))
P = np.stack([IX, IZ], -1); er = np.hypot(IX + fx(P) - U, IZ + fz(P) - V); print('inverse : écart %.3f m' % er.max()); assert er.max() < .1
with open(R + '/godot/data/pli.bin', 'wb') as f:
    f.write(struct.pack('<4i', NU, NV, NX + 1, len(RONDS)))
    for a in (DX, DZ, IX - U, IZ - V, h): f.write(a.astype('<f4').tobytes())
    for c, r in RONDS: f.write(struct.pack('<2f', c, r))
if len(sys.argv) > 1:
    from PIL import Image, ImageDraw
    im = Image.new('RGB', (1500, 930), (44, 50, 56)); d = ImageDraw.Draw(im); S = 1380 / (NX * PX)
    def w(x, z): p = np.array([[x, z]]); return ((x + fx(p)[0]) * S + 60, (z + fz(p)[0]) * S + 60)
    for r in range(NZ):
        for c in range(NX):
            if PLAN[r][c] == '.': continue
            C = ((c + .5) * PX, (r + .5) * PZ); L = []
            for k, (a, b) in enumerate([((-1, -1), (1, -1)), ((1, -1), (1, 1)), ((1, 1), (-1, 1)), ((-1, 1), (-1, -1))]):
                for s in np.linspace(0, 1, 9)[:-1]: L.append(w(C[0] + 36.5 * (a[0] + (b[0] - a[0]) * s), C[1] + 25.5 * (a[1] + (b[1] - a[1]) * s)))
            e = haut(np.array([C[0]]), np.array([C[1]]))[0] / max(1, h.max()); d.polygon(L, fill=(60, 110, 150) if PLAN[r][c] == '~' else (int(110 + 130 * e), int(135 + 70 * e), int(95 - 40 * e)))
    for c, r in RONDS: x, z = w(c * PX, r * PZ); d.ellipse([x - 6.5 * S, z - 6.5 * S, x + 6.5 * S, z + 6.5 * S], fill=(90, 220, 110))
    im.save(sys.argv[1])
