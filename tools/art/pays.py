#!/usr/bin/env python3
"""Le pays autour de la ville, refait d'après sa silhouette (Ville.PLAN, pli.py) : le sol monte jusqu'aux rues du bord, champs et bois dans les creux, routes de montagne en plus,
chemins de terre et endroits à trouver (fermes, cultures et dépôts cachés, coins de chasse). Part toujours de tools/art/pays_base.npz (le pays d'avant) : on peut le relancer.
Usage : python3 -W ignore tools/art/pays.py [image.png], puis python3 tools/art/plan_campagne.py (le fond de la carte) et un --import."""
import numpy as np, json, re, io, os, sys, struct
from scipy.ndimage import gaussian_filter, zoom, distance_transform_edt as edt
from scipy.spatial import cKDTree
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra
from PIL import Image
R = os.path.dirname(os.path.abspath(__file__)); G = R + '/../../godot/'; B = R + '/pays_base.npz'; SOL = G + 'assets/ville/tex/campagne_sol.webp'
D = G + 'data/campagne'
if not os.path.exists(B):
    np.savez_compressed(B, h=np.fromfile(D + '_h.bin', '<f4'), arbres=np.fromfile(D + '_arbres.bin', '<f4'), sapins=np.fromfile(D + '_sapins.bin', '<f4'), rochers=np.fromfile(D + '_rochers.bin', '<f4'), j=np.frombuffer(open(D + '.json', 'rb').read(), 'u1'), sol=np.frombuffer(open(SOL, 'rb').read(), 'u1'))
Z_ = np.load(B); J = json.loads(Z_['j'].tobytes()); NX, NZ, X0, Z0, P = J['nx'], J['nz'], J['x0'], J['z0'], J['pas']; H0 = Z_['h'].reshape(NZ, NX).astype(float)
g = np.random.default_rng(31); st = lambda a, b, v: (lambda k: k * k * (3 - 2 * k))(np.clip((v - a) / (b - a), 0, 1))
X, Z = np.meshgrid(X0 + np.arange(NX) * P, Z0 + np.arange(NZ) * P)
def ech(A, x, z):
    u = np.clip((x - X0) / P, 0, NX - 1.001); v = np.clip((z - Z0) / P, 0, NZ - 1.001); i = u.astype(int); j = v.astype(int); f = u - i; k = v - j
    return (A[j, i] * (1 - f) + A[j, i + 1] * f) * (1 - k) + (A[j + 1, i] * (1 - f) + A[j + 1, i + 1] * f) * k
def bruit(ech_, oct=3, n=(NZ, NX), pas=P):
    s = np.zeros(n); a = 1
    for o in range(oct):
        s += a * (lambda b: b / b.std())(gaussian_filter(g.normal(size=n), ech_ / pas / 2 ** o / 3)); a *= .5
    return s / 1.32
# ───── la silhouette, dans le monde : 4 m par case
PLAN = re.findall(r'"([A-Z~.]{26})"', open(G + 'scripts/ville.gd').read()); assert len(PLAN) == 20
OX, OZ, PX, PZ, U0, V0 = -1092., -558., 84., 62., -1260., -726.
f = open(G + 'data/pli.bin', 'rb'); nu, nv, nx, nr = struct.unpack('<4i', f.read(16)); DX, DZ, IX, IZ = [np.frombuffer(f.read(nu * nv * 4), '<f4').reshape(nu, nv) for _ in range(4)]
def lire(A, x, z):
    u = (np.asarray(x, float) - U0) / 4; v = (np.asarray(z, float) - V0) / 4; ok = (u >= 0) & (v >= 0) & (u < nu - 1.001) & (v < nv - 1.001); u = np.clip(u, 0, nu - 1.01); v = np.clip(v, 0, nv - 1.01); i = u.astype(int); j = v.astype(int); a = u - i; b = v - j
    return ((A[i, j] * (1 - b) + A[i, j + 1] * b) * (1 - a) + (A[i + 1, j] * (1 - b) + A[i + 1, j + 1] * b) * a) * ok
def monde(x, z): return np.array([x + lire(DX, x, z), z + lire(DZ, x, z)])
wx, wz = np.meshgrid(np.arange(-1500, 1501, 4.), np.arange(-1000, 1101, 4.)); fx = wx + lire(IX, wx, wz); fz = wz + lire(IZ, wx, wz); c = np.floor((fx - OX) / PX).astype(int); r = np.floor((fz - OZ) / PZ).astype(int)
pl = np.array([[k != '.' for k in l] for l in PLAN]); dans = (c >= 0) & (r >= 0) & (c < 26) & (r < 20); dans[dans] = pl[r[dans], c[dans]]; dans |= (abs(fx) < 1092 + 35) & (r >= 9) & (r <= 11)
dehors_ = edt(~dans) * 4; dedans_ = edt(dans) * 4
def marge(x, z):      # mètres jusqu'à la ville ; négatif : dedans
    i = np.rint((np.asarray(x) + 1500) / 4).astype(int); j = np.rint((np.asarray(z) + 1000) / 4).astype(int); ok = (i >= 0) & (j >= 0) & (i < wx.shape[1]) & (j < wx.shape[0]); i = np.clip(i, 0, wx.shape[1] - 1); j = np.clip(j, 0, wx.shape[0] - 1)
    return np.where(ok, dehors_[j, i] - dedans_[j, i], 400.)
m = marge(X, Z); vieux = np.hypot(np.maximum(0, abs(X) - 1136), np.maximum(0, np.maximum(-598 - Z, Z - 722))); golf = (X > -652) & (X < 612) & (Z > -1092) & (Z < -628); eau = abs(Z - 93) < 62
# ───── le sol : l'ancien grand rectangle redevient de la campagne
trou = vieux < 70; ix = edt(trou, return_distances=False, return_indices=True); H = np.where(trou, gaussian_filter(H0[ix[0], ix[1]], 7), H0); H = np.where(trou, np.maximum(H, 0) + (bruit(260) * 3.2 + 4.5) * st(0, 90, 70 - vieux), H)
H = H * st(12, 130, m) - .08 * (1 - st(12, 30, m)); H = np.where(eau & ~((abs(X) < 1136) & (m > 0)), H0, H); H = np.where(golf, H0, H); H = np.where(m < -6, np.where(eau, H0, -3.), H)
# ───── les routes
RT = {n: q for n, q in J['routes'].items()}
def noeud(i, j): return monde(OX + i * PX, OZ + j * PZ)
def cat(L):
    L = np.array(L, float); Q = np.vstack([2 * L[0] - L[1], L, 2 * L[-1] - L[-2]]); o = []
    for i in range(1, len(Q) - 2):
        a, b, c_, d = Q[i - 1:i + 3]; n = max(2, int(np.linalg.norm(c_ - b) / 6))
        for t in np.arange(n) / n: o.append(.5 * ((2 * b) + (-a + c_) * t + (2 * a - 5 * b + 4 * c_ - d) * t * t + (-a + 3 * b - 3 * c_ + d) * t ** 3))
    return np.array(o + [L[-1]])
def pente(y, s, k):      # jamais plus raide que k, extrémités tenues
    y = y.copy()
    for _ in range(400):
        d = np.diff(y); e = np.sign(d) * np.maximum(0, abs(d) - k * s) * .5; a = y[0], y[-1]; y[:-1] += e; y[1:] -= e; y[0], y[-1] = a
        if abs(e).max() < .005: break
    return y
def poser(n, p, ya, yb, k=.095, li=9):
    p = np.asarray(p); s = np.r_[0, np.cumsum(np.hypot(*np.diff(p, axis=0).T))]; q = np.linspace(0, s[-1], max(3, int(s[-1] / 5.5) + 1)); p = np.column_stack([np.interp(q, s, p[:, i]) for i in (0, 1)]); y = ech(H, p[:, 0], p[:, 1]); y = np.where(marge(p[:, 0], p[:, 1]) < 14, .02, np.maximum(y, .1)); y[0] = ya if ya is not None else y[0]; y[-1] = yb if yb is not None else y[-1]
    y = gaussian_filter(np.pad(y, 40, mode='edge'), li)[40:-40]; w = np.clip(1 - np.arange(len(y)) / 24, 0, 1) ** 2; y0, y1 = (ya if ya is not None else y[0]), (yb if yb is not None else y[-1]); y = y + (y0 - y[0]) * w; y = y + (y1 - y[-1]) * w[::-1]; y = pente(y, q[1], k)
    RT[n] = dict(p=[[round(float(a), 2), round(float(c_), 2), round(float(b), 2)] for (a, b), c_ in zip(p, y)], pont=[]); print('%-10s %5.0f m, pente %.3f, de %.0f à %.0f m' % (n, q[-1], abs(np.diff(y)).max() / q[1], y.min(), y.max())); neuves.append(n)
def sur(n, a, b): p = np.array(RT[n]['p']); i = np.argmin(np.hypot(p[:, 0] - a, p[:, 2] - b)); return p[i]
neuves = []
# les anciennes portes de la ville rejoignent la nouvelle rue du bord
for n, k, i0, u in (('ouest', (0, 8), 16, (-40, 0)), ('est', (26, 8), 16, (40, 0)), ('sud', (14, 17), 22, (6, 60))):
    q = np.array(RT[n]['p']); a = noeud(*k); d = q[i0:, [0, 2]]; pont = RT[n]['pont']; p = np.vstack([cat([a, a + np.array(u), d[0], d[4]])[:-8], d[4:]]); y = q[i0 + 4:, 1]; poser(n, p, .02, float(y[-1])); RT[n]['pont'] = pont; assert not pont
def rejoint(n, k, via, route, ab): e = sur(route, *ab); poser(n, cat([noeud(*k), *via, (e[0], e[2])]), .02, float(e[1]))
rejoint('acacias', (21, 0), [(690, -640), (700, -800), (742, -960)], 'nord', (790, -1080)); rejoint('peupliers', (4, 1), [(-790, -560), (-800, -740), (-735, -930)], 'nord', (-700, -1108))
rejoint('forges', (6, 20), [(-585, 760), (-640, 900), (-600, 1050)], 'ceinture_o', (-560, 1230)); rejoint('jardins', (21, 19), [(690, 690), (760, 820), (740, 960)], 'ceinture_e', (780, 1118))
# ───── les endroits à trouver : [x, z, rayon du terre-plein] ; chacun se pose au plus plat des environs
LIEUX = dict(bergerie=[-2620, -420, 44], val=[420, 1960, 46], mas=[-2380, 640, 44], herbe1=[-2330, -1180, 26], herbe2=[1420, 1960, 26], depot1=[-2900, 430, 34], depot2=[-760, 2010, 34], epave=[-2860, -960, 24], chasse=[-1500, 1960, 30], labo=[880, 2330, 24])
pe = np.hypot(*np.gradient(gaussian_filter(H, 2), P)); plat = gaussian_filter(pe, 4)
for n, q in LIEUX.items():
    d = np.hypot(X - q[0], Z - q[1]); v = np.where(d < 190, plat + d * 1e-4, 9); j, i = np.unravel_index(v.argmin(), v.shape); x, z = X[j, i], Z[j, i]; h = float(gaussian_filter(H, 3)[j, i]); LIEUX[n] = [float(x), h, float(z), q[2]]; d = np.hypot(X - x, Z - z); H = h + (H - h) * st(q[2] + 4, q[2] + 90, d)
    print('%-9s %6.0f %6.0f  %3.0f m' % (n, x, z, h))
# ───── un tracé qui cherche son chemin tout seul dans la montagne : le moins raide possible
K = 3; HB = gaussian_filter(H, 1.2)[::K, ::K]; ny, nx_ = HB.shape; XB, ZB = X[::K, ::K], Z[::K, ::K]; idx = np.arange(ny * nx_).reshape(ny, nx_)
def chemin(n, a, b, k=.075, via=(), ya=None, yb=None, terre=False):
    cout = np.ones_like(HB) + 60 * (marge(XB, ZB) < 60) + 60 * ((XB > -700) & (XB < 660) & (ZB > -1140) & (ZB < -580)) + 80 * (abs(ZB - 93) < 60) * (XB > -2560) + 40 * (HB < .3)
    t = np.array([[q[0], q[2]] for m_, r_ in RT.items() if not m_.startswith('aero') for q in r_['p'][::3]]); dr = cKDTree(t).query(np.column_stack([XB.ravel(), ZB.ravel()]))[0].reshape(XB.shape); cout += 14 * np.exp(-(dr / 45) ** 2)
    for q in list(LIEUX.values()) + [[s[0], s[1], s[2], s[3]] for s in J['sites'].values()]: dq = np.hypot(XB - q[0], ZB - q[2]); cout += 12 * (dq < q[3] + 10) * (np.hypot(b[0] - q[0], b[1] - q[2]) > 5) * (np.hypot(a[0] - q[0], a[1] - q[2]) > 5)
    I, Jj, C = [], [], []
    for dx in range(-3, 4):
        for dz in range(0, 4):
            if (dz == 0 and dx <= 0) or np.gcd(dx, dz) != 1: continue
            A = idx[0:ny - dz, max(0, -dx):nx_ - max(0, dx)]; Bb = idx[dz:, max(0, dx):nx_ - max(0, -dx)]; l = np.hypot(dx, dz) * P * K; s = abs(HB.ravel()[A] - HB.ravel()[Bb]) / l; co = l * (1 + (s / k) ** 2 * 1.6 + 30 * np.maximum(0, s - .16)) * (cout.ravel()[A] + cout.ravel()[Bb]) / 2; I.append(A.ravel()); Jj.append(Bb.ravel()); C.append(co.ravel())
    M = coo_matrix((np.concatenate(C), (np.concatenate(I), np.concatenate(Jj))), shape=(ny * nx_,) * 2).tocsr(); pts = [a, *via, b]; L = []
    for u, v in zip(pts, pts[1:]):
        o = lambda w: int(idx[int(round((w[1] - Z0) / P / K)), int(round((w[0] - X0) / P / K))]); _, pr = dijkstra(M, False, o(u), return_predecessors=True); t = [o(v)]
        while t[-1] != o(u): t.append(pr[t[-1]])
        L += [(XB.ravel()[w], ZB.ravel()[w]) for w in t[::-1]][(1 if L else 0):]
    L = np.array(L); L[0] = a; L[-1] = b; s = np.r_[0, np.cumsum(np.hypot(*np.diff(L, axis=0).T))]; q = np.linspace(0, s[-1], int(s[-1] / 6)); p = np.column_stack([np.interp(q, s, L[:, i]) for i in (0, 1)]); sg = 5.5 if not terre else 4.0
    pp = np.pad(p, ((40, 40), (0, 0)), mode='reflect', reflect_type='odd'); p2 = gaussian_filter(pp, (sg, 0))[40:-40]; p2[0] = a; p2[-1] = b; poser(n, p2, ya, yb, .125 if terre else .105, 7)
def au(n, a, b): e = sur(n, a, b); return (e[0], e[2]), float(e[1])
def site(n): q = LIEUX[n]; return (q[0], q[2]), q[1]
a, ya = au('nord', -1790, -830); b, yb = au('corniche', -2065, 1090); chemin('cretes', a, b, via=[(-2790, 90)], ya=ya, yb=yb)
a, ya = au('corniche', -1100, 1560); b, yb = au('ceinture_e', 1330, 1010); chemin('vignes', a, b, via=[(-420, 1960), (200, 2060), (1000, 1900), (1480, 1560)], ya=ya, yb=yb)
for n, l, ro in (('ch_bergerie', 'bergerie', 'cretes'), ('ch_mas', 'mas', 'cretes'), ('ch_val', 'val', 'vignes'), ('ch_herbe1', 'herbe1', 'cretes'), ('ch_epave', 'epave', 'ch_herbe1'), ('ch_depot1', 'depot1', 'cretes'), ('ch_depot2', 'depot2', 'vignes'), ('ch_herbe2', 'herbe2', 'vignes'), ('ch_labo', 'labo', 'vignes'), ('ch_chasse', 'chasse', 'vignes')):
    (x, z), y = site(l); r_ = LIEUX[l][3]; e = sur(ro, x, z); u = np.array([e[0] - x, e[2] - z]); u = u / np.linalg.norm(u) * r_ * .7; chemin(n, (e[0], e[2]), (x + u[0], z + u[1]), .09, ya=float(e[1]), yb=y, terre=True)
# ───── aux carrefours, la petite route prend la hauteur de la grande tant qu'elle la longe : sinon une marche, et la voiture décolle
def raccord(n):
    p = np.array(RT[n]['p']); L = [np.array(r_['p']) for m_, r_ in RT.items() if m_ != n and not m_.startswith('aero') and list(RT).index(m_) < list(RT).index(n)]; q = np.vstack([np.vstack([a_ + (b_ - a_) * t for a_, b_ in zip(l[:-1], l[1:]) for t in (0, .25, .5, .75)]) for l in L]); d, i = cKDTree(q[:, [0, 2]]).query(p[:, [0, 2]])
    y = p[:, 1].copy(); e = np.zeros(len(p))
    for S_ in (np.arange(len(p)), np.arange(len(p))[::-1]):
        if d[S_[0]] > 6: continue
        k_ = 0
        while k_ < 30 and d[S_[k_]] < 15: e[S_[k_]] = q[i[S_[k_]], 1] - y[S_[k_]]; k_ += 1
        for z in range(k_, min(k_ + 34, len(p) - 1)): t = (z - k_ + 1) / 35; e[S_[z]] += e[S_[k_ - 1]] * (1 - t * t * (3 - 2 * t))
    p[:, 1] = np.round(y + e, 2); RT[n]['p'] = p.tolist()
for n in neuves:
    if n in ('cretes', 'vignes') or n.startswith('ch_'): raccord(n)
# ───── le sol rejoint les routes
T = np.array([[q[0], q[2], q[1], n.startswith('ch_')] for n in neuves for q in RT[n]['p']]); k = cKDTree(T[:, :2]); d, i = k.query(np.column_stack([X.ravel(), Z.ravel()]), k=24, workers=-1); w = 1 / (d * d + .5) ** 2.2; hr = ((T[i, 2] * w).sum(1) / w.sum(1)).reshape(X.shape); d = d[:, 0].reshape(X.shape)
VR = np.array([[q[0], q[2]] for n, r_ in RT.items() if n not in neuves for q in r_['p']]); dv = cKDTree(VR).query(np.column_stack([X.ravel(), Z.ravel()]), workers=-1)[0].reshape(X.shape); haut = np.clip(abs(H - hr) * 2.2 + 26, 30, 95)
H1 = (hr - .16) + (H - (hr - .16)) * st(0, 1, (d - 11) / haut) ** .85; libre = (dv > 12) | (d < 6); H = np.where((d < 110) & libre & (m > 12) & ~(golf & (d > 12)), H1, H)
for q in LIEUX.values(): e = np.hypot(X - q[0], Z - q[2]); H = np.where(d > 9, q[1] - .02 + (H - q[1] + .02) * st(q[3] + 2, q[3] + 40, e), H)
H = np.where((m > -6) & (m <= 13), np.minimum(H, -.06), H); 
# aucune bosse d'herbe à travers la chaussée : le sol, coupé en triangles comme dans le jeu, reste sous la route
def tri(A, x, z):
    u = np.clip((x - X0) / P, 0, NX - 1.001); v = np.clip((z - Z0) / P, 0, NZ - 1.001); i = u.astype(int); j = v.astype(int); f = u - i; k = v - j; b = f + k < 1
    I = np.where(b, j * NX + i, (j + 1) * NX + i + 1), j * NX + i + 1, (j + 1) * NX + i; W = np.where(b, 1 - f - k, f + k - 1), np.where(b, f, 1 - k), np.where(b, k, 1 - f)
    return I, W
C = []
for n in [q for q in RT if not q.startswith('aero')]:
    p = np.array(RT[n]['p'])
    p = p[(marge(p[:, 0], p[:, 2]) > 16)]
    if len(p) < 3: continue
    d = np.diff(p, axis=0); l = np.hypot(d[:, 0], d[:, 2]); d = d[l < 9]; a = p[:-1][l < 9]; u = d[:, [0, 2]] / np.hypot(d[:, 0], d[:, 2])[:, None]; la = 2.6 if n.startswith('ch_') else 4.6
    for t in (0, .33, .67):
        for s_ in np.linspace(-la, la, 7): C.append(np.column_stack([a[:, 0] + d[:, 0] * t + u[:, 1] * s_, a[:, 2] + d[:, 2] * t - u[:, 0] * s_, a[:, 1] + d[:, 1] * t]))
C = np.vstack(C); hf = H.ravel().copy(); I, W = tri(H, C[:, 0], C[:, 1])
for _ in range(60):
    e = sum(hf[i] * w for i, w in zip(I, W)) - (C[:, 2] - .05); o = e > 0
    if not o.any(): break
    for i, w in zip(I, W): b = np.zeros_like(hf); np.maximum.at(b, i[o], np.where(w[o] > .12, e[o], 0)); hf -= b * .6
print('herbe sur la chaussée : %d points après %d tours, au plus %.2f m abaissé' % (o.sum(), _, (H.ravel() - hf).max())); H = hf.reshape(H.shape)
H.astype('<f4').tofile(D + '_h.bin')
# ───── la couleur du sol
co = np.asarray(Image.open(io.BytesIO(Z_['sol'].tobytes())).convert('RGB')).astype(float) / 255; h_, w_ = co.shape[:2]; px, pz = np.meshgrid(X0 + (np.arange(w_) + .5) * 2, Z0 + (np.arange(h_) + .5) * 2)
j0, j1, i0, i1 = int((-840 - Z0) / 2), int((960 - Z0) / 2), int((-1400 - X0) / 2), int((1400 - X0) / 2); s = np.s_[j0:j1, i0:i1]; A, B_ = px[s], pz[s]; mm = marge(A, B_)
gr = g.uniform([-1420, -860], [1420, 980], (270, 2)); an = .32; ro = np.array([[np.cos(an), -np.sin(an)], [np.sin(an), np.cos(an)]]); Me = np.array([1, 1.7]); dd, ii = cKDTree(gr @ ro * Me).query(np.column_stack([A.ravel(), B_.ravel()]) @ ro * Me, k=2, workers=-1); i1_ = ii[:, 0].reshape(A.shape); bord = (dd[:, 1] - dd[:, 0]).reshape(A.shape)
PAL = np.array([[.62, .53, .28], [.70, .60, .33], [.40, .47, .20], [.33, .43, .18], [.45, .34, .23], [.38, .46, .22], [.52, .55, .27], [.47, .40, .58], [.36, .45, .20]]); ki = g.integers(0, len(PAL), len(gr)); c_ = PAL[ki][i1_]; rg = .5 + .5 * np.sin((A * np.cos(i1_ * 1.7) + B_ * np.sin(i1_ * 1.7)) * 2 * np.pi / 6); c_ = c_ * (1 - .22 * (rg * np.isin(ki[i1_], [2, 4, 7]))[..., None])
pre = np.array([.36, .44, .20]); mix = lambda c0, c1, k_: c0 + (np.asarray(c1) - c0) * k_[..., None]; c_ = mix(c_, pre * .8, 1 - st(1.5, 6, bord)); fo = bruit(150, 3, A.shape, 2.); mf = st(.75, 1., fo) * st(18, 40, mm); c_ = mix(c_, [.24, .26, .13], mf); c_ = mix(c_, pre, 1 - st(14, 30, mm)); c_ *= (.92 + .14 * np.clip(bruit(9, 1, A.shape, 2.), -1, 1))[..., None]
gf_ = (A > -660) & (A < 620) & (B_ < -620); vr = np.hypot(np.maximum(0, abs(A) - 1136), np.maximum(0, np.maximum(-598 - B_, B_ - 722))); an_ = (vr > 80) & ~gf_; c_ *= np.median(co[s][an_].mean(1)) / np.median(c_[an_].mean(1)); gf = (A > -650) & (A < 610) & (B_ < -630); cel = vr.ravel()[cKDTree(np.column_stack([A.ravel(), B_.ravel()])[::7]).query(gr)[1] * 7]; co[s] = mix(co[s], c_, gaussian_filter(((cel[i1_] < 125) | (vr < 42)).astype(float), .8) * ~gf)      # champ par champ : aucun bord droit
dr = k.query(np.column_stack([px.ravel(), pz.ravel()]), distance_upper_bound=40, workers=-1); te = np.r_[T[:, 3], 0][dr[1]].reshape(px.shape); dr = np.minimum(dr[0], 40).reshape(px.shape)
co = mix(co, [.42, .44, .25], (1 - st(7, 15, dr)) * .8); co = mix(co, [.44, .38, .29], 1 - st(4.5, 8, dr))
for n, q in LIEUX.items(): e = np.hypot(px - q[0], pz - q[2]); co = mix(co, [.40, .42, .22], (1 - st(q[3] - 4, q[3] + 22, e)) * .75)
Image.fromarray((co.clip(0, 1) * 255).astype('u1')).save(SOL, quality=92)
# ───── arbres, sapins, rochers
def garde(q, r_): a_, b_ = q[:, 0], q[:, 2]; ok = (k.query(q[:, [0, 2]])[0] > r_) & (marge(a_, b_) > 16); return q[ok & np.all([np.hypot(a_ - s_[0], b_ - s_[2]) > s_[3] + 3 for s_ in LIEUX.values()], 0)]
A = garde(Z_['arbres'].reshape(-1, 4), 8.5); n = g.uniform([-1290, -750], [1290, 870], (26000, 2)); i = ((n[:, 0] + 1400) / 2).astype(int).clip(0, mf.shape[1] - 1); j = ((n[:, 1] + 840) / 2).astype(int).clip(0, mf.shape[0] - 1); mn = marge(n[:, 0], n[:, 1]); vn = np.hypot(np.maximum(0, abs(n[:, 0]) - 1136), np.maximum(0, np.maximum(-598 - n[:, 1], n[:, 1] - 722)))
ok = (vn < 60) & (mn > 22) & (abs(n[:, 1] - 93) > 62) & ~((n[:, 0] > -652) & (n[:, 0] < 612) & (n[:, 1] < -628)) & ((g.random(len(n)) < mf[j, i] * .5) | (bord[j, i] < 3.2) & (g.random(len(n)) < .30)); n = n[ok]
for v in neuves:      # une rangée d'arbres, par bouts, le long des routes de plaine
    p = np.array(RT[v]['p']); q = p[:, [0, 2]]; t = np.gradient(q, axis=0); t /= np.linalg.norm(t, axis=1)[:, None] + 1e-6
    for s_ in (-1, 1): e = (q + np.column_stack([-t[:, 1], t[:, 0]]) * s_ * 9)[::3]; y = p[::3, 1]; n = np.vstack([n, e[(np.sin(np.arange(len(e)) * .11 + s_) > .1) & (y < 45) & (marge(e[:, 0], e[:, 1]) > 20)]])
n = garde(np.column_stack([n[:, 0], n[:, 0] * 0, n[:, 1], g.uniform(.75, 1.35, len(n))]), 7.5); A = np.vstack([A, n]); A[:, 1] = ech(H, A[:, 0], A[:, 2]) - .1; A.astype('<f4').tofile(D + '_arbres.bin'); na = len(A)
S = garde(Z_['sapins'].reshape(-1, 4), 8.0); S[:, 1] = ech(H, S[:, 0], S[:, 2]) - .25; S.astype('<f4').tofile(D + '_sapins.bin'); Q = garde(Z_['rochers'].reshape(-1, 4), 8.5); Q[:, 1] = ech(H, Q[:, 0], Q[:, 2]) - .2 * Q[:, 3]; Q.astype('<f4').tofile(D + '_rochers.bin')
J['routes'] = RT; J['sites'].update(LIEUX); J['arbres'] = na; json.dump(J, open(D + '.json', 'w'), separators=(',', ':')); print('arbres', na, 'sapins', len(S), 'rochers', len(Q), 'hauteurs', H.min(), H.max())
if len(sys.argv) > 1:
    gz, gx = np.gradient(H, P); n = np.dstack([-gx, -gz, np.ones_like(H)]); n /= np.linalg.norm(n, axis=2)[..., None]; o = np.clip(n @ np.array((-.5, -.5, .7)), .1, 1); v = np.asarray(Image.fromarray((co.clip(0, 1) * 255).astype('u1')).resize((NX, NZ))) * o[..., None] * 1.3; v[H < -2.6] = (40, 80, 120); v[m < 0] = (190, 120, 100)
    for a, r_ in RT.items():
        for q in r_['p']:
            if q[0] < X0 + NX * P: v[int((q[2] - Z0) / P), int((q[0] - X0) / P)] = (255, 230, 80) if a not in neuves else ((255, 120, 60) if a.startswith('ch_') else (255, 255, 255))
    from PIL import ImageDraw
    im = Image.fromarray(v.clip(0, 255).astype('u1')).resize((NX * 2, NZ * 2)); dw = ImageDraw.Draw(im)
    for a, q in J['sites'].items(): dw.text(((q[0] - X0) / P * 2, (q[2] - Z0) / P * 2), a, fill=(255, 60, 60))
    im.save(sys.argv[1])
