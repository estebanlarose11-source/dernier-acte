#!/usr/bin/env python3
"""Le golf de Montrevel, au nord de la ville : creuse et adoucit le terrain (greens, départs, bunkers, étangs, plate-forme du clubhouse), trace la route d'accès,
range les arbres et écrit la carte des sols. À jouer après montagne.py (il garde le terrain d'origine dans golf_base.npz : on peut le relancer autant qu'on veut).
Écrit campagne_h.bin, campagne_arbres.bin, campagne.json (route « golf »), golf.json, golf_sols.bin et golf_sol.png. Usage : python3 -W ignore tools/art/golf.py [--neuf]"""
import numpy as np, json, os, sys
from scipy.ndimage import gaussian_filter, zoom, map_coordinates
from PIL import Image
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot') + '/'; BASE = os.path.dirname(os.path.abspath(__file__)) + '/golf_base.npz'
NX, NZ, P, X0, Z0 = 769, 737, 8.0, -3584.0, -3200.0
GX, GZ, LX, LZ = -648.0, -1088.0, 1256.0, 456.0          # le domaine : coin et taille
H = np.fromfile(R + 'data/campagne_h.bin', '<f4').reshape(NZ, NX).copy(); A = np.fromfile(R + 'data/campagne_arbres.bin', '<f4').reshape(-1, 4)
i0, j0 = int((GX - X0) / P), int((GZ - Z0) / P); i1, j1 = i0 + int(LX / P) + 1, j0 + int(LZ / P) + 1
if '--neuf' in sys.argv or not os.path.exists(BASE): np.savez_compressed(BASE, h=H[j0:j1, i0:i1], a=A)
B = np.load(BASE); H[j0:j1, i0:i1] = B['h']; A = B['a']; g = np.random.default_rng(18)
CLUB = (-20.0, 8.4, -998.0)                               # milieu du clubhouse, la façade regarde la route (vers -z)
# ───── les neuf trous : départ, coudes, green ; demi-largeur de l'allée ; bunkers [x, z, rayon]
T = [
    dict(par=4, l=[(-100, -938), (-230, -895), (-392, -900)], w=17, b=[(-255, -922, 7), (-360, -884, 6), (-378, -921, 5.5), (-408, -882, 5)]),
    dict(par=3, l=[(-432, -935), (-578, -968)], w=11, b=[(-556, -950, 6), (-566, -986, 6.5), (-598, -965, 5)]),
    dict(par=4, l=[(-606, -925), (-598, -790), (-520, -668)], w=17, b=[(-618, -800, 6.5), (-560, -745, 6), (-508, -686, 6), (-536, -655, 5.5)]),
    dict(par=5, l=[(-478, -662), (-330, -680), (-180, -660), (-20, -690)], w=18, b=[(-300, -700, 7), (-215, -642, 6.5), (-60, -706, 6), (-40, -670, 6), (0, -700, 5)]),
    dict(par=3, l=[(22, -668), (160, -742)], w=9, b=[(140, -762, 6), (178, -728, 6.5), (182, -752, 5)]),
    dict(par=4, l=[(196, -720), (340, -672), (512, -690)], w=17, b=[(330, -650, 7), (365, -695, 6), (494, -708, 6), (530, -676, 5.5)]),
    dict(par=4, l=[(556, -672), (566, -800), (528, -948)], w=16, b=[(588, -806, 6.5), (545, -860, 6), (510, -934, 6), (546, -962, 6)]),
    dict(par=4, l=[(490, -985), (350, -930), (196, -868)], w=17, b=[(362, -955, 6.5), (318, -895, 6), (214, -888, 6), (184, -848, 5.5)]),
    dict(par=4, l=[(218, -812), (90, -838), (-34, -930)], w=16, b=[(110, -862, 6.5), (60, -815, 6), (-10, -936, 6), (-52, -912, 5.5)])]
LACS = [dict(c=(92, -712), r=(44, 27), a=.45), dict(c=(-205, -795), r=(70, 34), a=.12), dict(c=(420, -800), r=(52, 30), a=-.35)]
n = 2; wx = GX + (np.arange(int(LX * n)) + .5) / n; wz = GZ + (np.arange(int(LZ * n)) + .5) / n; XX, ZZ = np.meshgrid(wx, wz)
def bruit(e, X=XX, Z=ZZ, s=0):
    q = np.random.default_rng(100 + s).normal(size=(int(LZ / e) + 6, int(LX / e) + 6)); return map_coordinates(q, [(Z - GZ) / e + 2, (X - GX) / e + 2], order=3, mode='nearest')
def ligne(L, X, Z):   # distance à une ligne brisée, et avancée de 0 à 1
    L = np.array(L, float); s = np.r_[0, np.cumsum(np.hypot(*np.diff(L, axis=0).T))]; d = np.full(X.shape, 9e9); t = np.zeros(X.shape)
    for k in range(len(L) - 1):
        u = L[k + 1] - L[k]; q = np.clip(((X - L[k][0]) * u[0] + (Z - L[k][1]) * u[1]) / (u @ u), 0, 1); e = np.hypot(X - L[k][0] - u[0] * q, Z - L[k][1] - u[1] * q); m = e < d; d[m] = e[m]; t[m] = ((s[k] + q * (s[k + 1] - s[k])) / s[-1])[m]
    return d, t, s[-1]
def courbe(L, k=9):   # adoucit les coudes
    L = np.array(L, float)
    for _ in range(3): L = np.vstack([L[:1], np.column_stack([L[:-1] * .75 + L[1:] * .25, L[:-1] * .25 + L[1:] * .75]).reshape(-1, 2), L[-1:]])
    return L
st = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def ov(c, r, a, X, Z, bo=0.0): x = X - c[0]; z = Z - c[1]; u = x * np.cos(a) + z * np.sin(a); w = -x * np.sin(a) + z * np.cos(a); return (np.hypot(u / r[0], w / r[1]) - 1) * min(r) + bo
b1, b2, b3 = bruit(26, s=1), bruit(9, s=2), bruit(5, s=3)
fair = np.full(XX.shape, 9e9); vert = fair.copy(); sable = fair.copy(); tee = fair.copy(); eau = fair.copy(); foret = fair.copy()
for k, h in enumerate(T):
    L = courbe(h['l']); d, t, lg = ligne(L, XX, ZZ); h['m'] = round(float(lg)); u = L[-1] - L[-4]; h['cap'] = float(np.arctan2(u[0], u[1])); v = L[3] - L[0]; h['dep'] = float(np.arctan2(v[0], v[1])); foret = np.minimum(foret, d)
    a0 = 40 / lg if h['par'] > 3 else 1 - 34 / lg; f = d - h['w'] * (1 + .16 * b1) * st(a0 - .06, a0 + .06, t) + 3 * (t < a0 - .03) * 9; fair = np.minimum(fair, f)
    gr = (11.5 + 1.5 * (k % 3), 9.5 + (k % 2) * 1.6); h['g'] = [float(q) for q in L[-1]]; h['r'] = gr; h['ga'] = float(h['cap'] + .5 * ((k % 3) - 1)); e = ov(L[-1], gr, h['ga'], XX, ZZ) + .9 * b2 * .6; vert = np.minimum(vert, e); fair = np.minimum(fair, e - 3.2 - .8 * b2)
    c, s = np.cos(h['dep']), np.sin(h['dep']); p = L[0]; tee = np.minimum(tee, np.maximum(abs((XX - p[0]) * c - (ZZ - p[1]) * s) - 3.6, abs((XX - p[0]) * s + (ZZ - p[1]) * c) - 5.5))
    for x, z, r in h['b']: sable = np.minimum(sable, ov((x, z), (r * 1.25, r * .85), x * .7, XX, ZZ) + 1.5 * b3 * .55 + .8 * b2 * .5)
for l in LACS: l['d'] = ov(l['c'], l['r'], l['a'], XX, ZZ) + 4.5 * b1 * .8; eau = np.minimum(eau, l['d'])
sable = np.where(vert < .9, np.maximum(sable, .9 - vert), sable); fair = np.maximum(fair, 4.0 - eau)
# ───── les chemins de voiturette : d'un green au départ suivant, le long des allées, et le parking
CH = [[(-40, -975), (-78, -958), (-112, -958)], [(-112, -958), (-240, -936), (-380, -936), (-424, -945)], [(-424, -945), (-440, -960), (-540, -995), (-600, -988), (-624, -940)], [(-624, -940), (-630, -790), (-580, -700), (-545, -640), (-480, -640)], [(-480, -640), (-330, -652), (-180, -634), (-30, -652), (14, -648)],
      [(14, -648), (60, -652), (128, -664), (190, -704)], [(190, -706), (335, -640), (500, -660), (548, -652)], [(548, -652), (598, -720), (600, -830), (566, -950), (500, -1002)], [(500, -1002), (350, -960), (215, -905), (230, -830), (224, -800)], [(224, -800), (95, -795), (30, -850), (10, -935), (0, -975)]]
ch = np.full(XX.shape, 9e9)
for c in CH: ch = np.minimum(ch, ligne(courbe(c), XX, ZZ)[0] - 1.35)
ch = np.where((vert < 2.5) | (sable < 1.0), 9.0, ch); PARK = (-68, -1066, 30, -1020)
rect = lambda a, b, c, d: np.maximum(np.maximum(a - XX, XX - c), np.maximum(b - ZZ, ZZ - d))
par = np.minimum.reduce([rect(*PARK), rect(-25, -1100, -15, -1060), rect(CLUB[0] - 36, -1021, CLUB[0] + 36, -983), rect(-46, -985, 6, -969)]); dur = np.minimum(ch, par)
eau = np.where(dur < 2, np.maximum(eau, 2 - dur), eau)
# ───── le relief (tous les 8 m) : on lit les distances aux coins de la grille
gi, gj = np.meshgrid(np.arange(i1 - i0), np.arange(j1 - j0)); QX, QZ = GX + gi * P, GZ + gj * P
ech = lambda F: map_coordinates(F, [(QZ - GZ) * n - .5, (QX - GX) * n - .5], order=1, mode='nearest')
h0 = H[j0:j1, i0:i1].copy(); bo = np.minimum.reduce([QX - GX, GX + LX - QX, QZ - GZ, GZ + LZ - QZ]); dans = st(8, 60, bo)
dl, _, _ = ligne([(-9e3, -9e3), (-9e3, -9e3 + 1)], QX, QZ); allee = np.full(QX.shape, 9e9)
for h in T: allee = np.minimum(allee, ligne(h['l'], QX, QZ)[0])
bosse = 2.1 * bruit(48, QX, QZ, 5) + 1.0 * bruit(22, QX, QZ, 6); h1 = h0 + dans * (bosse * (.35 + .75 * st(10, 34, allee)))
PL = []
for k, h in enumerate(T):   # greens légèrement relevés et penchés, départs plats
    for c, r, up, pe in ((h['g'], max(h['r']) + 3, .9, .017), (h['l'][0], 7, .7, 0)):
        d = np.hypot(QX - c[0], QZ - c[1]); y = float(gaussian_filter(h1, 1.6)[int(round((c[1] - GZ) / P)), int(round((c[0] - GX) / P))]) + up; a = h['cap']; pl = y + ((QX - c[0]) * np.sin(a + .6 * (k % 3 - 1)) + (QZ - c[1]) * np.cos(a + .6 * (k % 3 - 1))) * pe
        h1 = h1 + (pl - h1) * (1 - st(r, r + 24, d))
h1 = h1 - .75 * (ech(sable) < 1.5)
for l in LACS:
    d = ech(l['d']); m = (d > 1) & (d < 12); y = float(np.percentile(h1[m], 12)) - .35; l['y'] = round(y, 2); b = y - 2.4
    h1 = np.where(d < 14, np.where(d < 0, y - .25 + (b - y) * st(0, -9, d), np.maximum(h1 + (y + .45 - h1) * (1 - st(4, 14, d)), y + .45 * st(0, 4, d))), h1)
e = np.maximum(np.maximum(-72 - QX, QX - 34), np.maximum(-1078 - QZ, QZ + 966)); h1 = CLUB[1] + (h1 - CLUB[1]) * st(3, 40, np.maximum(e, 0)); h1 = np.where(bo <= 8, h0, h1); H[j0:j1, i0:i1] = h1
def haut(x, z): u = (np.asarray(x) - X0) / P; w = (np.asarray(z) - Z0) / P; i = np.floor(u).astype(int); j = np.floor(w).astype(int); f = u - i; q = w - j; return np.where(f + q < 1, H[j, i] + f * (H[j, i + 1] - H[j, i]) + q * (H[j + 1, i] - H[j, i]), H[j + 1, i + 1] + (1 - f) * (H[j + 1, i] - H[j + 1, i + 1]) + (1 - q) * (H[j, i + 1] - H[j + 1, i + 1]))
H.astype('<f4').tofile(R + 'data/campagne_h.bin')
# ───── les arbres : dehors on garde, sur les allées on coupe, entre les trous on plante des bouquets
lit = lambda F, x, z: map_coordinates(F, [(np.asarray(z) - GZ) * n - .5, (np.asarray(x) - GX) * n - .5], order=1, mode='nearest')
ok = lambda x, z: (lit(foret, x, z) > 25) & (lit(fair, x, z) > 5) & (lit(tee, x, z) > 9) & (lit(sable, x, z) > 3.5) & (lit(eau, x, z) > 4) & (lit(dur, x, z) > 2.2) & (lit(vert, x, z) > 13)
d_ = (A[:, 0] > GX) & (A[:, 0] < GX + LX) & (A[:, 2] > GZ) & (A[:, 2] < GZ + LZ); gar = A[~d_ | ok(A[:, 0], A[:, 2])]
c = np.column_stack([g.uniform(GX + 6, GX + LX - 6, 9000), g.uniform(GZ + 14, GZ + LZ - 10, 9000)]); bq = map_coordinates(np.random.default_rng(77).normal(size=(24, 60)), [(c[:, 1] - GZ) / 22 + 1, (c[:, 0] - GX) / 22 + 1], order=1)
bord = np.minimum(c[:, 1] - GZ, GZ + LZ - c[:, 1]) < 26; rg = lit(foret, c[:, 0], c[:, 1]); c = c[ok(c[:, 0], c[:, 1]) & ((bq > .25) | bord | (rg < 33) & (bq > -.6)) & (np.hypot(c[:, 0] - CLUB[0], (c[:, 1] - CLUB[2]) * 1.0) > 62)]; pris = []
for x, z in c:
    if all((x - a) ** 2 + (z - b) ** 2 > 30 for a, b in pris): pris.append((x, z))
pris = np.array(pris); neufs = np.column_stack([pris[:, 0], haut(pris[:, 0], pris[:, 1]) - .15, pris[:, 1], g.uniform(.75, 1.25, len(pris))]); d_ = (gar[:, 0] > GX) & (gar[:, 0] < GX + LX) & (gar[:, 2] > GZ) & (gar[:, 2] < GZ + LZ); gar[d_, 1] = haut(gar[d_, 0], gar[d_, 2]) - .15
A2 = np.vstack([gar, neufs]).astype('<f4'); A2.tofile(R + 'data/campagne_arbres.bin'); print('arbres', len(A), '->', len(A2))
# ───── les sols : l'image du dessin (rouge allée, vert green, bleu sable ; rouge et bleu ensemble : goudron) et la carte des règles, au mètre
af = lambda F, d=.35: np.clip(.5 - F / (2 * d), 0, 1); s_, v_, f_, t_, d2 = af(sable), af(vert, .25), af(fair, .5), af(tee, .2), af(dur, .2); f_ = np.maximum(f_, t_); e_ = af(eau, .5)
r = f_ * (1 - s_); vv = np.maximum(v_, t_ * .55); r = r * (1 - d2) + d2; vv = vv * (1 - s_) * (1 - d2); bb = np.maximum(s_ * (1 - d2), d2)
Image.fromarray((np.dstack([r, vv, bb]) * (1 - e_[..., None]) * 255).astype('u1')).save(R + 'assets/ville/tex/golf_sol.png')
C = np.zeros(XX.shape, 'u1'); C[fair < 0] = 1; C[tee < 0] = 5; C[vert < 0] = 2; C[sable < 0] = 3; C[dur < 0] = 4; C[eau < 0] = 6; C[::n, ::n].tofile(R + 'data/golf_sols.bin')
J = json.load(open(R + 'data/campagne.json')); N = np.array(J['routes']['nord']['p']); i = int(np.argmin(np.hypot(N[:, 0] + 20, N[:, 2] + 1104))); a = N[i]; q = [[round(float(a[0] + (-20 - a[0]) * min(1, k / 3)), 2), round(float(a[1] + (CLUB[1] - a[1]) * float(st(0, 7, k))), 2), round(float(a[2] + (-1050 - a[2]) * k / 9), 2)] for k in range(10)]
J['routes']['golf'] = dict(p=q, pont=[]); J['sites']['golf'] = [CLUB[0], CLUB[1], CLUB[2], 60]; J['arbres'] = len(A2); json.dump(J, open(R + 'data/campagne.json', 'w'), separators=(',', ':'))
for h in T: h['l'] = [list(map(float, q)) for q in h['l']]
json.dump(dict(x=GX, z=GZ, lx=LX, lz=LZ, w=int(LX), club=CLUB, park=PARK, trous=T, lacs=[dict(c=l['c'], r=l['r'], a=l['a'], y=l['y']) for l in LACS], chemins=[courbe(c)[::3].round(1).tolist() for c in CH]), open(R + 'data/golf.json', 'w'), separators=(',', ':'))
print('par', sum(h['par'] for h in T), [h['m'] for h in T], [l['y'] for l in LACS])
im = np.dstack([r, vv, bb]) * 255 * .8; im[e_ > .5] = (40, 90, 160); z = im[::2, ::2].astype('u1').copy()
for x, y, w, s in A2:
    if GX < x < GX + LX and GZ < w < GZ + LZ: z[int(w - GZ), int(x - GX)] = (255, 255, 255)
Image.fromarray(z).save('/tmp/golf_vue.png')
