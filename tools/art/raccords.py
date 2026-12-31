#!/usr/bin/env python3
"""Retouche les routes de campagne déjà faites (pays.py) : les lacets repliés sur eux-mêmes sont coupés, chaque route arrive à la hauteur de celle qu'elle rejoint,
le sol suit, les arbres et les rochers aussi (et plus aucun sur la chaussée). On peut le relancer : s'il n'y a rien à reprendre, rien ne change. Ensuite : bords.py."""
import json, io, numpy as np
from PIL import Image
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter
D = 'godot/data/campagne'; J = json.load(open(D + '.json')); R = J['routes']; NX, NZ, P, X0, Z0 = J['nx'], J['nz'], J['pas'], J['x0'], J['z0']; H = np.fromfile(D + '_h.bin', '<f4').reshape(NZ, NX).astype(float); H0 = H.copy(); V = {n: np.array(r['p'], float) for n, r in R.items()}; V0 = {n: p.copy() for n, p in V.items()}
lg = lambda n: 7.6 if n.startswith('ceinture') or n == 'aeroport' else 2.5 if n.startswith('ch_') else 3.9
noms = [n for n in V if not n.startswith('aero')]; st = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def replis(p, l):
    s = np.r_[0, np.cumsum(np.hypot(np.diff(p[:, 0]), np.diff(p[:, 2])))]; g = []
    for i in range(len(p)):
        d = np.hypot(p[i + 4:, 0] - p[i, 0], p[i + 4:, 2] - p[i, 2]); L = s[i + 4:] - s[i]; j = np.where((d < l * 2 + 2.7) & (L > 2.2 * d) & (L > 16))[0]
        if len(j):
            b = i + 4 + j.max()
            if g and i <= g[-1][1] + 3: g[-1][1] = max(g[-1][1], b)
            else: g.append([i, b])
    return g
def lisser(p, i, w=16):      # adoucit le tracé et la pente autour du point i, sans bouger les bouts
    a, b = max(0, i - 34), min(len(p), i + 35); q = p[a:b].copy(); s = np.r_[0, np.cumsum(np.hypot(np.diff(q[:, 0]), np.diff(q[:, 2])))]; n = max(4, int(s[-1] / 6)); t = np.linspace(0, s[-1], n); q = np.column_stack([np.interp(t, s, q[:, k]) for k in range(3)])
    k = np.arange(n); c = np.interp(i - a, np.arange(len(s)), s) / s[-1] * n; f = np.exp(-((k - c) / w) ** 2)[:, None]; z = np.column_stack([gaussian_filter(np.pad(q[:, m], 40, mode='reflect', reflect_type='odd'), g)[40:-40] for m, g in ((0, 5), (1, 11), (2, 5))]); q = q + (z - q) * f; s = np.r_[0, np.cumsum(np.hypot(np.diff(q[:, 0]), np.diff(q[:, 2])))]; n = int(s[-1] / 5.5) + 1; t = np.linspace(0, s[-1], n); q = np.column_stack([np.interp(t, s, q[:, k]) for k in range(3)]); y = q[:, 1]
    for _ in range(3000):    # jamais plus raide que 10 %
        d = np.diff(y); e = np.sign(d) * np.maximum(0, abs(d) - .10 * t[1]) * .5; u = y[0], y[-1]; y[:-1] += e; y[1:] -= e; y[0], y[-1] = u
    return np.vstack([p[:a], q, p[b:]])
for n in ('cretes', 'vignes'):
    for a, b in replis(V[n], 3.9)[::-1]:
        p = V[n]; print(n, 'replié', a, b, p[a].round(), '%.1f m de haut' % np.ptp(p[a:b + 1, 1])); bras = p[a:b + 1].copy()
        for m in noms:       # un chemin partait du bout coupé : il reprend l'ancien tracé jusqu'à la route
            if m != n:
                d = np.hypot(bras[:, 0] - V[m][0, 0], bras[:, 2] - V[m][0, 2])
                if d.min() < 3: print('   ', m, 'repart de la route'); V[m] = np.vstack([bras[1:max(2, d.argmin())], V[m]])
        V[n] = lisser(np.vstack([p[:max(1, a - 1)], p[b + 2:]]), a - 1)
# les épingles : jamais d'angle vif, le chemin tourne en arrondi
def angles(p): d = np.diff(p[:, [0, 2]], axis=0); l = np.hypot(*d.T); a = np.arctan2(d[:, 0], d[:, 1]); return np.abs((np.diff(a) + np.pi) % (2 * np.pi) - np.pi), l
def retailler(p): s = np.r_[0, np.cumsum(np.hypot(np.diff(p[:, 0]), np.diff(p[:, 2])))]; t = np.linspace(0, s[-1], max(3, int(round(s[-1] / 4.5)) + 1)); return np.column_stack([np.interp(t, s, p[:, k]) for k in range(3)])
for n in noms:
    if n in ('golf', 'phare', 'est'): continue
    p = V[n].copy(); w = lg(n) * 1.45; t, l = angles(p); r = (l[:-1] + l[1:]) / 2 / np.maximum(t, 1e-6)
    for i in np.where(r < lg(n) * 1.2)[0]:        # un crochet tout au bout : le dernier bout de route s'enlève
        if i < 4: p = np.vstack([p[:1], p[i + 3:]])
        elif i > len(r) - 5: p = np.vstack([p[:i - 1], p[-1:]])
    k = 1
    while k < len(p) - 1:                         # un aller-retour sur soi-même : coupé
        t, l = angles(p)
        if k - 1 < len(t) and t[k - 1] > 2.75:
            q = 1
            while k - q > 1 and k + q < len(p) - 2 and np.hypot(p[k - q, 0] - p[k + q, 0], p[k - q, 2] - p[k + q, 2]) < 3.2: q += 1
            if q > 1: p = np.vstack([p[:k - q + 1], p[k + q:]]); k = max(1, k - q); continue
        k += 1
    t, l = angles(p); r = (l[:-1] + l[1:]) / 2 / np.maximum(t, 1e-6)
    if (r < lg(n) * 1.2).any() or len(p) != len(V[n]):
        p = retailler(p)
        for tour in range(400):
            t, l = angles(p); r = (l[:-1] + l[1:]) / 2 / np.maximum(t, 1e-6); b = np.where(r < w)[0] + 1
            if not len(b): break
            f = np.zeros(len(p))
            for i in b: f[max(1, i - 4):i + 5] = 1
            f[0] = f[-1] = 0; m = p.copy(); m[1:-1] = p[1:-1] + ((p[:-2] + p[2:]) / 2 - p[1:-1]) * .5; p = p + (m - p) * f[:, None]
            if tour % 25 == 24: p = retailler(p)
        p = retailler(p); y = p[:, 1]
        for _ in range(3000): d = np.diff(y); e = np.sign(d) * np.maximum(0, abs(d) - (.17 if n.startswith('ch_') else .11) * 4.5) * .5; u = y[0], y[-1]; y[:-1] += e; y[1:] -= e; y[0], y[-1] = u
        print(n, 'arrondi : %d angles, plus petit rayon %.1f m' % (len(b), r.min())); V[n] = p
def dense(p): return np.vstack([p[:-1] + (p[1:] - p[:-1]) * t for t in (0, .25, .5, .75)] + [p[-1:]])
for n in noms:               # aux carrefours, celle qui s'arrête prend la hauteur de celle qui passe
    for bout in (0, 1):
        p = V[n][::-1] if bout else V[n]; best = None
        for m in noms:
            if m == n: continue
            d = np.hypot(V[m][:, 0] - p[0, 0], V[m][:, 2] - p[0, 2]); j = d.argmin()
            if d[j] < 14 and 2 < j < len(d) - 3 and (best is None or d[j] < best[0]): best = (d[j], m)
        if not best: continue
        q = dense(V[best[1]]); d, i = cKDTree(q[:, [0, 2]]).query(p[:, [0, 2]]); y = p[:, 1].copy(); e = np.zeros(len(p)); k = 0; r = lg(best[1]) + lg(n) + 2
        if d[0] > .5: p = np.vstack([q[i[0]], p]); d = np.r_[0, d]; i = np.r_[i[0], i]; y = p[:, 1].copy(); e = np.zeros(len(p))
        while k < 30 and d[k] < r: e[k] = q[i[k], 1] - y[k]; k += 1
        if abs(e).max() < .06 and len(p) == len(V[n]): continue
        print('%s rejoint %s : %.2f m' % (n, best[1], abs(e).max())); f = 34 + int(abs(e[k - 1]) * 4)
        for z in range(k, min(k + f, len(p) - 1)): t = (z - k + 1) / (f + 1); e[z] = e[k - 1] * (1 - t * t * (3 - 2 * t))
        p = p.copy(); p[:, 1] = y + e; V[n] = p[::-1] if bout else p
# ───── le sol suit, seulement là où une route a bougé
B = [];
for n in noms:
    d, i = cKDTree(V0[n][:, [0, 2]]).query(V[n][:, [0, 2]]); o = (d > .4) & (d < 1e9) | (abs(V[n][:, 1] - V0[n][i, 1]) > .06); B += V[n][o].tolist(); d, i = cKDTree(V[n][:, [0, 2]]).query(V0[n][:, [0, 2]]); B += V0[n][d > 4].tolist()
ZF, XF = np.mgrid[0:NZ, 0:NX] * P; fl = (abs(ZF + Z0 - 93) < 25) & (abs(XF + X0) < 1300); H = H.copy(); print('lit du fleuve creusé : %d' % (fl & (H > -7.4)).sum()); H[fl] = np.minimum(H[fl], -7.5); H.astype('<f4').tofile(D + '_h.bin')      # jamais d'herbe au-dessus de l'eau
B = np.array(B); print(len(B), 'points de route retouchés')
if not len(B): raise SystemExit
X, Z = np.meshgrid(X0 + np.arange(NX) * P, Z0 + np.arange(NZ) * P); XZ = np.column_stack([X.ravel(), Z.ravel()]); pres = cKDTree(B[:, [0, 2]]).query(XZ, workers=-1)[0].reshape(X.shape)
T = np.vstack([dense(V[n]) for n in noms]); k = cKDTree(T[:, [0, 2]]); d, i = k.query(XZ, k=24, workers=-1); w = 1 / (d * d + .5) ** 2.2; hr = ((T[i, 1] * w).sum(1) / w.sum(1)).reshape(X.shape); d = d[:, 0].reshape(X.shape); haut = np.clip(abs(H - hr) * 2.2 + 26, 30, 95); N = (hr - .16) + (H - (hr - .16)) * st(11, 11 + haut, d)
lieu = np.min([np.hypot(X - s[0], Z - s[2]) - s[3] for s in J['sites'].values()], 0); ville = (abs(X) < 1150) & (Z > -616) & (Z < 740); eau = (abs(Z - 93) < 50); f = (1 - st(45, 100, pres)) * st(-2, 14, lieu) * ~ville * ~eau; f = np.maximum(f, (d < 12) * (pres < 60) * ~ville * ~eau); H = H + (N - H) * f
def tri(x, z):
    u = np.clip((x - X0) / P, 0, NX - 1.001); v = np.clip((z - Z0) / P, 0, NZ - 1.001); i = u.astype(int); j = v.astype(int); f = u - i; k = v - j; b = f + k < 1
    return (np.where(b, j * NX + i, (j + 1) * NX + i + 1), j * NX + i + 1, (j + 1) * NX + i), (np.where(b, 1 - f - k, f + k - 1), np.where(b, f, 1 - k), np.where(b, k, 1 - f))
C = []; kb = cKDTree(B[:, [0, 2]])
for n in noms:
    p = V[n]; e = np.diff(p, axis=0); u = e[:, [0, 2]] / np.maximum(.01, np.hypot(e[:, 0], e[:, 2]))[:, None]; o = kb.query(p[:-1][:, [0, 2]])[0] < 120
    for t in (0, .33, .67):
        for s in np.linspace(-lg(n) - .5, lg(n) + .5, 9): C.append(np.column_stack([p[:-1, 0] + e[:, 0] * t + u[:, 1] * s, p[:-1, 2] + e[:, 2] * t - u[:, 0] * s, p[:-1, 1] + e[:, 1] * t])[o])
C = np.vstack(C); hf = H.ravel().copy(); I, W = tri(C[:, 0], C[:, 1])
for _ in range(80):
    e = sum(hf[i] * w for i, w in zip(I, W)) - (C[:, 2] - .05); o = e > .001
    if not o.any(): break
    for i, w in zip(I, W): b = np.zeros_like(hf); np.maximum.at(b, i[o], np.where(w[o] > .12, e[o], 0)); hf -= b * .6
print('herbe sur la chaussée : %d' % o.sum()); H = hf.reshape(H.shape); H.astype('<f4').tofile(D + '_h.bin')
def sol(x, z): I, W = tri(x, z); a = H.ravel(); b = H0.ravel(); return sum(a[i] * w for i, w in zip(I, W)), sum(b[i] * w for i, w in zip(I, W))
Rd = [(cKDTree(dense(V[n])[:, [0, 2]]), lg(n)) for n in noms]
for q in ('arbres', 'sapins', 'rochers'):
    A = np.fromfile('%s_%s.bin' % (D, q), '<f4').reshape(-1, 4); dm = np.array([k_.query(A[:, [0, 2]])[0] - l for k_, l in Rd]); e = dm.min(0)
    if q == 'arbres':       # trop près de la chaussée : il recule d'un pas ; en plein dessus, il disparaît
        w = dm.argmin(0); z = np.where((e > 0) & (e < 1.3))[0]
        for t in z: k_, l = Rd[w[t]]; c = k_.data[k_.query(A[t, [0, 2]])[1]]; v = A[t, [0, 2]] - c; A[t, [0, 2]] = c + v / np.hypot(*v) * (l + 2.2)
        I_, W_ = tri(A[z, 0], A[z, 2]); A[z, 1] = sum(H0.ravel()[i] * w_ for i, w_ in zip(I_, W_)) - .1; e = np.min([k_.query(A[:, [0, 2]])[0] - l for k_, l in Rd], 0)
    a, b = sol(A[:, 0], A[:, 2]); A[:, 1] += a - b; g = e > (1.3 if q != 'rochers' else 1.0 + 0 * e); print(q, len(A), 'retirés', (~g).sum()); A[g].astype('<f4').tofile('%s_%s.bin' % (D, q)); J['arbres'] = int(g.sum()) if q == 'arbres' else J['arbres']
SOL = 'godot/assets/ville/tex/campagne_sol.webp'; co = np.asarray(Image.open(SOL).convert('RGB')).astype(float) / 255; h, w = co.shape[:2]; px, pz = np.meshgrid(X0 + (np.arange(w) + .5) * 2, Z0 + (np.arange(h) + .5) * 2); d = k.query(np.column_stack([px.ravel(), pz.ravel()]), distance_upper_bound=20, workers=-1)[0].reshape(px.shape); pr = kb.query(np.column_stack([px.ravel(), pz.ravel()]), distance_upper_bound=30, workers=-1)[0].reshape(px.shape)
o = (pr < 30); mix = lambda c0, c1, k_: c0 + (np.asarray(c1) - c0) * k_[..., None]; co = mix(co, [.38, .43, .22], o * (1 - st(12, 28, pr)) * .8); co = mix(co, [.44, .38, .29], o * (1 - st(4.5, 8, d))); Image.fromarray((co.clip(0, 1) * 255).astype('u1')).save(SOL, quality=92)
for n in noms: R[n]['p'] = np.round(V[n], 2).tolist(); p = V[n]; print('%-12s %4d pente %.3f' % (n, len(p), (abs(np.diff(p[:, 1])) / np.maximum(1, np.hypot(np.diff(p[:, 0]), np.diff(p[:, 2])))).max()), end=' ')
json.dump(J, open(D + '.json', 'w'), separators=(',', ':'))
