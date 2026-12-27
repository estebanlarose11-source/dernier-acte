"""Où sont le haut, le bas, la peau et les cheveux sur l'image de chaque personnage, pour pouvoir les recolorer en jeu.
python3 -W ignore tools/art/masques_couleurs.py  ->  godot/assets/persos/zones/<modèle>.png et godot/data/zones.json"""
import json, struct, io, os, sys, glob
import numpy as np
from multiprocessing import Pool
from PIL import Image, ImageFilter
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot'); W, H = 768, 384
NUS = {'Female_Adult_13', 'Female_Adult_08', 'Female_Adult_01'}   # manches courtes : les bras restent de la peau
T = {5121: 'u1', 5123: '<u2', 5125: '<u4', 5126: '<f4'}; N = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}
def lire(f):
    b = open(f, 'rb').read(); k = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + k]); bn = b[28 + k:]
    def acc(i):
        a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); n = N[a['type']]; t = np.dtype(T[a['componentType']]); s = v.get('byteStride', 0) or n * t.itemsize
        if s == n * t.itemsize: return np.frombuffer(bn, t, a['count'] * n, o).reshape(-1, n)
        return np.stack([np.frombuffer(bn, t, n, o + q * s) for q in range(a['count'])])
    return j, acc
def zone(m):
    j, acc = lire(f'{R}/assets/persos/{m}.glb'); p = j['meshes'][0]['primitives'][0]; A = p['attributes']; P = acc(A['POSITION']); U = acc(A['TEXCOORD_0']); J = acc(A['JOINTS_0']); Wt = acc(A['WEIGHTS_0']); I = acc(p['indices']).reshape(-1, 3)
    os_ = [j['nodes'][n]['name'] for n in j['skins'][0]['joints']]; dom = J[np.arange(len(J)), Wt.argmax(1)]
    def cl(n, y):
        if any(q in n for q in ('Head', 'Jaw', 'Eye', 'Lip', 'Brow', 'Cheek', 'Tongue', 'Mouth', 'Nose', 'MMouth')): return 1
        if 'Hand' in n or 'Finger' in n: return 2
        if 'Foot' in n or 'Toe' in n: return 5
        if 'Thigh' in n or 'Calf' in n: return 4
        if 'Pelvis' in n: return 4 if y < 1.0 else 3
        return 6 if 'arm' in n.lower() and 'Upper' not in n else 3
    C = np.array([cl(os_[d], P[i][1]) for i, d in enumerate(dom)]); teteh = P[:, 1].max(); cu = (P[:, 1] > teteh - 0.085) | (P[:, 2] < -0.005) & (P[:, 1] > teteh - 0.22)
    im = np.asarray(Image.open(f'{R}/assets/persos/{m}_{m}_c.webp').convert('RGB').resize((W, H), Image.BOX)).astype(float) / 255
    # une pièce de tissu garde une seule réponse : haut ou bas
    par = np.arange(len(P))
    def rac(a):
        while par[a] != a: par[a] = par[par[a]]; a = par[a]
        return a
    for t in I: a, b, c = rac(t[0]), rac(t[1]), rac(t[2]); par[b] = a; par[rac(c)] = a
    ile = np.array([rac(a) for a in range(len(P))])
    for q in np.unique(ile):
        M = ile == q; h = M & np.isin(C, (3, 6)); g = M & (C == 4)
        if h.sum() and g.sum():
            r_ = g.sum() / (h.sum() + g.sum())
            if r_ < .6: C[g] = 3
            elif r_ > .7: C[h] = 4
    Z = np.zeros((H, W), int); S = np.zeros((H, W), bool); K = S.copy(); col = (P[:, 1] > teteh - .47) & (np.abs(P[:, 0]) < .12) & (P[:, 2] > 0); UV = (U % 1.0) * [W, H]
    for t in I:
        q = UV[t]; x0, y0 = np.floor(q.min(0)).astype(int); x1, y1 = np.ceil(q.max(0)).astype(int) + 1; x0 = max(0, x0 - 1); y0 = max(0, y0 - 1); x1 = min(W, x1 + 1); y1 = min(H, y1 + 1)
        if (x1 - x0) * (y1 - y0) > 60000 or x1 <= x0 or y1 <= y0: continue
        X, Y = np.meshgrid(np.arange(x0, x1) + .5, np.arange(y0, y1) + .5); a, b, c = q; d = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
        if abs(d) < 1e-6: continue
        u = ((X - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (Y - a[1])) / d; v = ((b[0] - a[0]) * (Y - a[1]) - (X - a[0]) * (b[1] - a[1])) / d; e = -1.2 / max(1, np.sqrt(abs(d))); M = (u >= e) & (v >= e) & (u + v <= 1 - e)
        k = np.bincount(C[t]).argmax(); Z[y0:y1, x0:x1][M] = k; S[y0:y1, x0:x1][M] = cu[t].sum() >= 2; K[y0:y1, x0:x1][M] = col[t].sum() >= 2
    x = np.arange(W)[None, :] / W; y = np.arange(H)[:, None] / H; tete = (x > .5) & (x < .752); meche = np.broadcast_to(x >= .752, (H, W)) & (Z > 0); creux = tete & (x < .605) & (y > .29)
    L = im @ [.3, .59, .11]; ch = im / (im.sum(2, keepdims=True) + 1e-3)
    vis = tete & (x > .59) & (x < .66) & (y > .13) & (y < .21); f = np.median(im[vis], 0) if vis.any() else np.array([.8, .6, .5]); fc = f / f.sum(); fl = f @ [.3, .59, .11]
    dc = np.abs(ch - fc).sum(2); proche = (dc < .13) & (L > fl * .42) & (L < fl * 1.9)
    cheveux = tete & (Z > 0) & ~creux & ((S & ~((dc < .05) & (L > fl * .75))) | (L < fl * .42)) | meche
    corps = np.broadcast_to(x < .5, (H, W)); main = corps & (Z == 2); femme = 'Female' in m
    peau = tete & (Z > 0) & ~creux & ~cheveux | main & (dc < .25) | corps & np.isin(Z, (6, 3, 4) if femme else (6,)) & proche & (dc < .10)
    if femme:   # une manche longue ou un pantalon n'est jamais de la peau, même brun ou rose
        ab = corps & (Z == 6); nu = m in NUS or (peau & ab).sum() > .3 * ab.sum(); jb = corps & (Z == 4); jn = (peau & jb).sum() > .25 * jb.sum()
        peau &= ~(corps & (((Z == 6) & (not nu)) | (Z == 3) & ~K & (not nu) | (Z == 4) & (not jn)))
    med = lambda M, k: np.asarray(Image.fromarray(np.uint8(M * 255)).filter(ImageFilter.MedianFilter(k))) > 127; tor = corps & (Z == 3)
    if m not in NUS and (peau & tor).sum() > .10 * tor.sum(): peau = peau & ~np.isin(Z, (3, 6)) | main & (dc < .25)
    peau = med(peau, 9 if femme else 5); cheveux = med(cheveux, 9) & ~meche & ~peau | cheveux & meche; haut = corps & np.isin(Z, (3, 6)) & ~peau; bas = corps & (Z == 4) & ~peau; r = {}; ims = []
    for n, M in (('haut', haut), ('bas', bas), ('peau', peau), ('cheveux', cheveux)):
        g = Image.fromarray(np.uint8(M * 255)).filter(ImageFilter.MedianFilter(5)); M2 = np.asarray(g) > 127; lin = im ** 2.2; r[n] = [round(float(q), 4) for q in (lin[M2].mean(0) if M2.sum() > 60 else [.2, .2, .2])]; ims.append(g.filter(ImageFilter.GaussianBlur(.8)))
    ims = [q.point(lambda v: v // 36 * 36 if v < 252 else 255) for q in ims]; Image.merge('RGBA', ims[:3] + [ims[3].point(lambda v: 255 - v)]).save(f'{R}/assets/persos/zones/{m}.png', optimize=True); return m, r
if __name__ == '__main__':
    os.makedirs(R + '/assets/persos/zones', exist_ok=True); L = sys.argv[1:] or sorted(os.path.basename(f)[:-4] for f in glob.glob(R + '/assets/persos/*.glb'))
    with Pool(4) as p: D = dict(p.map(zone, L, 1))
    f = R + '/data/zones.json'; A = json.load(open(f)) if os.path.exists(f) else {}; A.update(D); json.dump(A, open(f, 'w'), sort_keys=True); print(len(D), 'personnages')
