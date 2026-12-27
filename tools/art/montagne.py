#!/usr/bin/env python3
"""Les montagnes autour de Valmère : agrandit la campagne (campagne.py, joué d'abord) et ajoute le massif du nord (col, sommet), la corniche du sud-ouest, leurs routes,
leurs forêts de sapins et leurs rochers. Écrit campagne.json, campagne_h.bin, campagne_sapins.bin, campagne_rochers.bin et campagne_sol.webp. Usage : python3 -W ignore tools/art/montagne.py"""
import numpy as np, json, runpy, os
from scipy.ndimage import gaussian_filter, zoom
from scipy.spatial import cKDTree
from PIL import Image
G = runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'campagne.py')); st = G['st']; P = 8.0; oH = G['H']
W0, N0, S0 = 128, 160, 96; NX, NZ = 641 + W0, 481 + N0 + S0; X0, Z0 = -2560. - W0 * P, -1920. - N0 * P   # ce qu'on ajoute à l'ouest, au nord, au sud
g = np.random.default_rng(12); x = X0 + np.arange(NX) * P; z = Z0 + np.arange(NZ) * P; X, Z = np.meshgrid(x, z)
def bruit(ech, oct=5, crete=False):
    s = np.zeros((NZ, NX)); a = 1; t = 0
    for o in range(oct):
        n = max(3, int(NX * P / ech * 2 ** o)); m = max(3, int(NZ * P / ech * 2 ** o)); q = zoom(g.normal(size=(m + 3, n + 3)), ((NZ + 8) / m, (NX + 8) / n), order=3)[4:4 + NZ, 4:4 + NX]; q /= q.std()
        s += a * ((1 - 1.5 * abs(q)) if crete else q); t += a; a *= .5
    return s / t
H = np.pad(oH, ((N0, S0), (W0, 0)), mode='edge')
bn = bruit(420, 4); H = np.where(abs(Z - 93) < 150, H + (np.maximum(H, 5 + bn * 2) - H) * st(-2380, -2520, X), H)   # le fleuve sort d'un vallon, à l'ouest
H = np.where(Z < -1700, H + (np.minimum(H, -9) - H) * st(2060, 2190, X + bn * 60), H)
# ───── les routes : des lignes brisées aux coins arrondis, et la hauteur voulue à chaque coin
def trace(L):   # [x, z, rayon, hauteur ou None]
    o = []; hs = []
    for i, (a, b, r, h) in enumerate(L):
        p = np.array((a, b), float)
        if i in (0, len(L) - 1): o.append(p); hs.append((len(o) - 1, h)); continue
        u = np.array(L[i - 1][:2], float) - p; v = np.array(L[i + 1][:2], float) - p; lu, lv = np.linalg.norm(u), np.linalg.norm(v); u /= lu; v /= lv; an = np.arccos(np.clip(u @ v, -1, 1)); t = min(r / np.tan(an / 2), lu * .495, lv * .495); r = t * np.tan(an / 2); m = (u + v) / np.linalg.norm(u + v); c = p + m * r / np.sin(an / 2); a0 = p + u * t - c; a1 = p + v * t - c; te = np.arccos(np.clip(a0 @ a1 / r / r, -1, 1)); s = np.sign(a0[0] * a1[1] - a0[1] * a1[0]); n = max(2, int(te * r / 3))
        d = len(o)
        for k in range(n + 1): q = s * te * k / n; o.append(c + np.array((a0[0] * np.cos(q) - a0[1] * np.sin(q), a0[0] * np.sin(q) + a0[1] * np.cos(q))))
        if h is not None: hs.append((d + n // 2, h))
    o = np.array(o); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(o, axis=0), axis=1))]; n = int(s[-1] / 5.5); q = np.linspace(0, s[-1], n + 1); p = np.column_stack([np.interp(q, s, o[:, k]) for k in (0, 1)])
    e = p.copy(); e[1:-1] = (p[:-2] + 2 * p[1:-1] + p[2:]) / 4; y = np.interp(q, [s[i] for i, _ in hs], [h for _, h in hs]); y = gaussian_filter(np.pad(y, 40, mode='edge'), 10)[40:-40]; k = st(0, 34, np.arange(n + 1)); y = hs[0][1] * (1 - k) + y * k; k = k[::-1]; y = hs[-1][1] * (1 - k) + y * k; return e, y, q[-1]
def sur(n, a, b): p = np.array(G['routes'][n]['p']); i = np.argmin(np.hypot(p[:, 0] - a, p[:, 2] - b)); return p[i, 0], p[i, 2], p[i, 1]
A = sur('nord', 900, -1070); B = sur('nord', -930, -1105); E1, E2 = 1190, 760; C = sur('ceinture_o', -1520, 700); D_ = sur('ceinture_o', -820, 1185); R = 24
lac = [A[:2] + (0, A[2]), (915, -1190, 60, None), (1040, -1330, 90, None)]
DX = [(1190, 700), (1240, 750), (1150, 690), (1215, 770), (1165, 720), (1225, 700)]; z_ = -1376
for i in range(5):   # les lacets : jamais deux bouts droits pareils
    e, f = DX[i] if i % 2 == 0 else DX[i][::-1]; u = np.sign(f - e); lac += [(e, z_, R, None), (e - u * 6, z_ - 53, R, None), (e + u * 150, z_ - 60 - 7 * (i % 3), 120, None), (e + u * 290, z_ - 52 + 5 * (i % 2), 120, None)]; z_ -= 59
lac += [(640, -1745, 120, 192), (380, -1810, 130, None), (170, -1735, 90, 222), (20, -1680, 60, 228), (-62, -1658, 110, 228), (-150, -1685, 60, 228), (-300, -1745, 110, 235), (-470, -1900, 90, 238), (-700, -1880, 90, None), (-1000, -1830, 25, 205), (-1000, -1776, 25, None), (-640, -1755, 25, None), (-640, -1701, 25, None), (-1010, -1680, 25, None), (-1010, -1626, 25, None), (-660, -1600, 25, None), (-660, -1546, 25, None), (-900, -1500, 80, None), (-1090, -1420, 70, None), (-1040, -1290, 70, None), (-900, -1230, 60, None), B[:2] + (0, B[2])]
RT = dict(col=lac)
k = trace(lac)[0]; i = np.argmin(np.hypot(k[:, 0] + 440, k[:, 1] + 1870)); k0 = trace(lac); S_ = (*k0[0][i], k0[1][i])
RT['sommet'] = [(S_[0], S_[1], 0, S_[2]), (-400, -2000, 60, None), (-180, -2070, 70, None), (60, -2040, 60, None), (240, -2110, 24, None), (240, -2164, 24, None), (-60, -2180, 60, None), (-280, -2230, 24, None), (-280, -2286, 24, None), (0, -2290, 80, None), (170, -2370, 60, None), (130, -2470, 0, 352)]
RT['corniche'] = [C[:2] + (0, C[2]), (-1640, 730, 60, None), (-1800, 660, 70, None), (-1960, 760, 60, None), (-1930, 880, 24, None), (-1870, 905, 24, None), (-1880, 1010, 50, None), (-2060, 1060, 24, None), (-2070, 1115, 24, None), (-1900, 1180, 70, 118), (-1960, 1330, 90, None), (-2080, 1480, 90, 150), (-1950, 1650, 90, None), (-1740, 1700, 100, 146), (-1560, 1620, 90, None), (-1450, 1690, 60, None), (-1290, 1600, 24, None), (-1240, 1560, 24, None), (-1330, 1470, 24, None), (-1290, 1420, 24, None), (-1130, 1440, 70, None), (-980, 1330, 70, None), D_[:2] + (0, D_[2])]
routes = G['routes']; T = []
for n, L in RT.items():
    p, y, l = trace(L); routes[n] = dict(p=[[round(float(a), 2), round(float(c), 2), round(float(b), 2)] for (a, b), c in zip(p, y)], pont=[]); T += [(*q, h) for q, h in zip(p, y)]; print(n, round(l), 'm, pente max %.3f' % np.max(abs(np.diff(y)) / np.linalg.norm(np.diff(p, axis=0), axis=1)), 'de', y.min(), 'à', y.max())
T = np.array(T)
# ───── les montagnes : crêtes, puis le sol rejoint les routes en douceur
def seg(a, b, l, h, e=1.5):   # une chaîne : d'un point à l'autre, large de l, haute de h
    a, b = np.array(a, float), np.array(b, float); u = b - a; t = np.clip(((X - a[0]) * u[0] + (Z - a[1]) * u[1]) / (u @ u), 0, 1); d = np.hypot(X - a[0] - u[0] * t, Z - a[1] - u[1] * t) / l; return h * np.exp(-d ** e)
bas = np.maximum.reduce([seg((-1100, -1950), (900, -1950), 330, 235, 2.2), seg((-700, -2520), (760, -2560), 380, 540, 1.6), seg((-3300, -2400), (-900, -2700), 560, 560, 1.5), seg((700, -2700), (1900, -2350), 500, 430, 1.6), seg((-3150, -2200), (-3150, 200), 480, 430, 1.6), seg((-3000, 200), (-2900, 1500), 460, 400, 1.6), seg((-2350, 1500), (-1500, 1820), 360, 190, 1.9), seg((-2800, 1700), (-900, 2400), 480, 420, 1.6), seg((-700, 2450), (1500, 2380), 340, 300, 1.7), seg((-2030, 1120), (-1900, 1000), 230, 110, 2)])
cr = bruit(900, 6, True); fin = bruit(260, 5); M = bas * (.80 + .34 * cr) + np.minimum(1, bas / 120) * fin * 9; M = np.maximum(0, M - 6) * st(2250, 1750, X)
sites = G['SITES'].values(); ds = np.min([np.hypot(X - a, (Z - b) * (1 if r != 330 else 2.6)) - r for a, b, r, _ in sites], 0); M *= st(10, 260, ds)
va = cKDTree(np.array([q for n in ('ouest', 'est', 'sud', 'ceinture_o', 'ceinture_e', 'nord', 'cote') for q in np.array(routes[n]['p'])[:, [0, 2]]])); dva = va.query(np.column_stack([X.ravel(), Z.ravel()]), workers=-1)[0].reshape(X.shape); M *= st(12, 230, dva)
bord = np.minimum.reduce([X - X0, Z - Z0, Z0 + (NZ - 1) * P - Z]); H = H + M; dv = np.pad(G['dv'], ((N0, S0), (W0, 0)), mode='edge')
q = np.column_stack([X.ravel(), Z.ravel()]); K = cKDTree(T[:, :2]); d, i = K.query(q, k=56, workers=-1); w = 1 / (d * d + .5) ** 2.2; hr = ((T[i, 2] * w).sum(1) / w.sum(1)).reshape(X.shape); d = d[:, 0].reshape(X.shape); hr = np.where(d < 13, T[i[:, 0], 2].reshape(X.shape), hr)
H = np.where((dva < 12) & (d > 6), H, (hr - .22) + (H - (hr - .22)) * st(16, 90, d) ** .85)
PLATS = dict(belvedere=[-62, 228.0, -1642, 24], sommet=[130, 352.0, -2478, 30])   # deux terre-pleins : le belvédère, le parking du sommet
for a, h_, b, r_ in PLATS.values(): e = np.hypot(X - a, Z - b); H = np.where(d > 8, h_ - .12 + (H - h_ + .12) * st(r_ + 3, r_ + 46, e), H)
sm = gaussian_filter(H, .8); H = np.where((d > 16) & (np.min([np.hypot(X - a, Z - b) - r_ for a, _, b, r_ in PLATS.values()], 0) > 8) & (dva > 40) & (M > 4), sm, H)
open('godot/data/campagne_h.bin', 'wb').write(H.astype('<f4').tobytes())
# ───── la couleur du sol
w, h = (NX - 1) * 4, (NZ - 1) * 4; ox, oz = W0 * 4, N0 * 4; co = np.asarray(Image.open('godot/assets/ville/tex/campagne_sol.webp').convert('RGB')).astype(float) / 255; co = np.pad(co, ((oz, S0 * 4), (ox, 0), (0, 0)), mode='edge')
px = X0 + (np.arange(w) + .5) * 2; pz = Z0 + (np.arange(h) + .5) * 2; PX, PZ = np.meshgrid(px, pz); ech = lambda A_, a, b: (lambda u, v: (lambda i, j, f, k_: (A_[j, i] * (1 - f) + A_[j, i + 1] * f) * (1 - k_) + (A_[j + 1, i] * (1 - f) + A_[j + 1, i + 1] * f) * k_)(u.astype(int), v.astype(int), u % 1, v % 1))(np.clip((a - X0) / P, 0, NX - 1.001), np.clip((b - Z0) / P, 0, NZ - 1.001))
hh = ech(H, PX, PZ); gz, gx = np.gradient(H, P); pe = ech(np.hypot(gx, gz), PX, PZ); mm = ech(np.maximum(st(3, 16, M), st(-60, 60, np.maximum.reduce([-2420 - X, -1780 - Z, Z - 1770]) + bn * 70)), PX, PZ); dr = np.minimum(ech(np.minimum(d, 200), PX, PZ), np.min([np.hypot(PX - a, PZ - b) - r_ + 6 for a, _, b, r_ in PLATS.values()], 0)); lisse = lambda e: (lambda q: q / q.std())(zoom(gaussian_filter(g.normal(size=(h // 8, w // 8)), e), 8, order=1)); t1, t2 = lisse(7), lisse(2.5)
fo = st(-.35, .25, t1 + .35 * t2 - st(170, 285, hh) * 2.6 - st(.75, 1.1, pe) * 2) * st(9, 20, dr) * mm
alp = np.array([.36, .42, .19]) * (1 + .10 * t2[..., None]); alp = alp + (np.array([.44, .42, .25]) - alp) * st(200, 330, hh)[..., None]; m = alp + (np.array([.20, .235, .115]) - alp) * fo[..., None]; m = m + (np.array([.42, .40, .33]) - m) * (st(12, 7, dr) * .8)[..., None]; col = co * (1 - mm[..., None]) + m * mm[..., None]
Image.fromarray((col.clip(0, 1) * 255).astype('u1')).save('godot/assets/ville/tex/campagne_sol.webp', quality=92)
# ───── les sapins et les rochers
B_ = np.fromfile('godot/data/campagne_arbres.bin', '<f4').reshape(-1, 4); y = ech(H, B_[:, 0], B_[:, 2]); mo = ech(M, B_[:, 0], B_[:, 2]); dd = ech(np.minimum(d, 200), B_[:, 0], B_[:, 2]); B_[:, 1] = y - .1; B_ = B_[(mo < 10) & (dd > 9)]; open('godot/data/campagne_arbres.bin', 'wb').write(B_.astype('<f4').tobytes())
c = g.uniform([X0 + 60, Z0 + 60], [2050, Z0 + NZ * P - 60], (360000, 2)); i = ((c[:, 0] - X0) / 2).astype(int); j = ((c[:, 1] - Z0) / 2).astype(int); pres = 1 - .72 * st(260, 900, dr_ := K.query(c)[0]); ok = (g.random(len(c)) < fo[j, i] * .62 * pres) & (dr_ > 8.5) & (ech(dva, c[:, 0], c[:, 1]) > 11) & (ech(ds, c[:, 0], c[:, 1]) > 8); c = c[ok]
n = np.array(routes['col']['p'] + routes['corniche']['p'] + routes['sommet']['p'][:120])[:, [0, 2]]; c = np.vstack([c, *[n[::3] + g.normal(0, 1, (len(n[::3]), 2)) * 3 + s * 13 * np.column_stack([-np.gradient(n[:, 1]), np.gradient(n[:, 0])])[::3] / 5.5 for s in (-1, 1)]]); hp = lambda c: np.min([np.hypot(c[:, 0] - a, c[:, 1] - b) - r_ for a, _, b, r_ in PLATS.values()], 0); c = c[(K.query(c)[0] > 8.2) & (hp(c) > 2)]; c = c[(ech(H, c[:, 0], c[:, 1]) < 285) & (ech(dva, c[:, 0], c[:, 1]) > 11)]
open('godot/data/campagne_sapins.bin', 'wb').write(np.column_stack([c[:, 0], ech(H, c[:, 0], c[:, 1]) - .25, c[:, 1], g.uniform(.62, 1.28, len(c))]).astype('<f4').tobytes()); ns = len(c)
c = g.uniform([X0 + 60, Z0 + 60], [2050, Z0 + NZ * P - 60], (60000, 2)); i = ((c[:, 0] - X0) / 2).astype(int); j = ((c[:, 1] - Z0) / 2).astype(int); dr_ = K.query(c)[0]; ok = (g.random(len(c)) < mm[j, i] * (.09 + .5 * st(.45, .9, pe[j, i]) + .3 * st(200, 300, hh[j, i]))) & (dr_ > 9) & (dr_ < 700) & (mm[j, i] > .8) & (ech(dva, c[:, 0], c[:, 1]) > 14) & (hp(c) > 2); c = c[ok]; s = g.uniform(.35, 1.0, len(c)) * (1 + 2.2 * g.random(len(c)) ** 5) * np.minimum(1, dr_[ok] / 14)
open('godot/data/campagne_rochers.bin', 'wb').write(np.column_stack([c[:, 0], ech(H, c[:, 0], c[:, 1]) - .2 * s, c[:, 1], s]).astype('<f4').tobytes())
J = json.load(open('godot/data/campagne.json')); J.update(nx=NX, nz=NZ, x0=X0, z0=Z0, routes=routes, plats=PLATS, arbres=len(B_)); json.dump(J, open('godot/data/campagne.json', 'w'), separators=(',', ':'))
print('hauteur max', H.max(), 'arbres', len(B_), 'sapins', ns, 'rochers', len(c), 'grille', NX, NZ, X0, Z0)
if os.environ.get('VUE'):
    n = np.dstack([-gx, -gz, np.ones_like(H)]); n /= np.linalg.norm(n, axis=2)[..., None]; o = np.clip(n @ np.array((-.5, -.5, .7)), .1, 1); v = np.asarray(Image.fromarray((col.clip(0, 1) * 255).astype('u1')).resize((NX, NZ))) * o[..., None]; v[hh[::4, ::4][:NZ - 1, :NX - 1].shape[0]:] *= 1; v[H > 290] = 235 * o[H > 290][:, None]; v[H < -2.6] = (30, 60, 90)
    for r in routes.values():
        for q in r['p']: v[int((q[2] - Z0) / P), int((q[0] - X0) / P)] = (255, 230, 80)
    Image.fromarray(v.astype('u1')).resize((NX * 2, NZ * 2)).save(os.environ['VUE'])
