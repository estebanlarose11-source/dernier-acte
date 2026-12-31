#!/usr/bin/env python3
"""La vie sur les murs et la chaussée : tags, fresques peintes, affiches déchirées, traces de pneus. Tout est dessiné ici (rien ne vient d'ailleurs) → assets/ville/usure/*.webp, posés par scripts/usure.gd."""
import os, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy.ndimage import gaussian_filter, zoom, map_coordinates
O = os.path.dirname(os.path.abspath(__file__)) + '/../../godot/assets/ville/usure/'; os.makedirs(O, exist_ok=True); g = np.random.default_rng(12)
F = '/usr/share/fonts/'; GRAS = F + 'opentype/inter/InterDisplay-BoldItalic.otf'; DR = F + 'opentype/inter/Inter-ExtraBold.otf'; SER = F + 'truetype/dejavu/DejaVuSerif-Bold.ttf'; IT = F + 'truetype/liberation/LiberationSerif-Italic.ttf'; ET = F + 'truetype/crosextra/Carlito-Bold.ttf'
def bruit(h, w, s): a = gaussian_filter(g.normal(size=(h // 4 + 1, w // 4 + 1)), s / 4, mode='wrap'); a = zoom(a, 4, order=1)[:h, :w]; return (a - a.mean()) / a.std()
def sortie(n, rgb, a): im = np.dstack([np.clip(rgb, 0, 255), np.clip(a, 0, 1) * 255]).astype('u1'); Image.fromarray(im, 'RGBA').save(O + n + '.webp', quality=88); print(n, im.shape[:2], end=' ')
def masque(w, h, f): im = Image.new('L', (w, h), 0); f(ImageDraw.Draw(im)); return np.asarray(im).astype(float) / 255
def onde(m, k, s): h, w = m.shape; y, x = np.mgrid[0:h, 0:w].astype(float); return map_coordinates(m, [y + bruit(h, w, s) * k + np.sin(x / w * 5 + g.uniform(0, 6)) * k * 1.6, x + bruit(h, w, s) * k], order=1)
def coulures(m, n):      # la peinture qui a coulé sous les lettres
    h, w = m.shape; r = np.zeros_like(m); xs = np.where(m.max(0) > .6)[0]
    for x in g.choice(xs, min(n, len(xs)), replace=False):
        y = np.where(m[:, x] > .6)[0].max(); l = int(g.uniform(10, 75)); e = g.uniform(1.0, 2.6)
        for i in range(l):
            if y + i < h: r[y + i, max(0, int(x - e * (1 - .5 * i / l))):int(x + e * (1 - .5 * i / l)) + 1] = 1
    return np.maximum(m, gaussian_filter(r, .6))
# ───── les tags : à la bombe, d'un trait, ou en grosses lettres remplies
W, H = 768, 384
MOTS = ['NOX', 'KRAM', 'ZOÉ+SAM', 'VALMÈRE', 'FUITE', 'SOKO', 'LIBRE', 'REK 26', 'MISTRAL', 'TITOU', 'OZ', 'LA RUE', 'BREAK', 'DEMAIN']
CO = [(25, 25, 28), (170, 25, 30), (30, 70, 150), (225, 225, 220), (20, 110, 75), (215, 120, 20), (120, 40, 130), (25, 25, 28)]
for i, t in enumerate(MOTS):
    fo = GRAS if i % 3 else ET; s = 260
    while ImageFont.truetype(fo, s).getlength(t) > W * .84: s -= 6
    fn = ImageFont.truetype(fo, s); f = lambda d, e=0: d.text((W / 2, H / 2 - 12), t, font=fn, anchor='mm', fill=255, stroke_width=e, stroke_fill=255)
    if i % 2 == 0:       # à la bombe : le contour seul, un peu flou, qui coule
        a = masque(W, H, lambda d: f(d, 7)); b = masque(W, H, lambda d: f(d, 0)); m = np.clip(a - b * (1 if i % 4 else .0), 0, 1); st = g.bit_generator.state; m = onde(m, 3.2, 60); y = int(H * .80); x = np.arange(int(W * .15), int(W * .86)); tr = np.zeros((H, W)); yy = (y + np.sin(x / 60) * 6 - (x - x[0]) * .05).astype(int)
        for q in range(-4, 5): tr[np.clip(yy + q, 0, H - 1), x] = 1
        m = np.maximum(m, tr if i % 4 == 0 else 0); m = coulures(m, 9); m = gaussian_filter(m, 1.3); br = np.clip(gaussian_filter(m, 9) * .5, 0, 1) * (g.random((H, W)) < .10); a = np.clip(m * 1.15 + br, 0, 1) * np.clip(.93 + bruit(H, W, 24) * .06, .6, 1); c = np.array(CO[(i // 2) % len(CO)])[None, None] * np.ones((H, W, 1)); sortie('tag%d' % i, c, a * .92)
    else:                # en grosses lettres : remplissage dégradé, contour sombre, filet clair
        st = g.bit_generator.state; L = []
        for e in (30, 16, 0): g.bit_generator.state = st; L.append(gaussian_filter(onde(masque(W, H, lambda d: f(d, e)), 5, 70), 1.0))
        c1, c2 = np.array(CO[(i * 3) % 7 + (1 if i % 7 == 0 else 0)]), np.array(CO[(i * 5 + 2) % 7]); y = np.linspace(0, 1, H)[:, None, None]; rem = c1 * (1 - y) + c2 * y + bruit(H, W, 10)[..., None] * 6; ombre = np.roll(np.roll(L[1], 10, 0), -10, 1); c = np.ones((H, W, 3)) * np.array([232, 230, 222]); c = c + (np.array([22, 22, 26]) - c) * np.maximum(L[1], ombre * .95)[..., None]; c = c + (rem - c) * L[2][..., None]
        re = np.clip(L[2] - np.roll(np.roll(L[2], 5, 0), 4, 1), 0, 1) * .6; c = c + (250 - c) * re[..., None]; sortie('tag%d' % i, c, coulures(np.maximum(L[0], ombre), 6) * np.clip(.95 + bruit(H, W, 30) * .05, .7, 1) * .95)
# ───── les fresques : vieilles réclames peintes à même le pignon, à moitié effacées
W, H = 1024, 768
R = [('SAVON DU PHARE', 'blanchit tout', (30, 70, 120), (225, 210, 170)), ('GARAGE DU CANAL', 'mécanique · tôlerie', (150, 45, 30), (235, 215, 160)), ('LIMONADE VALMÈRE', 'fraîche et pétillante', (35, 95, 70), (240, 220, 150)), ('CAFÉ DES HALLES', 'torréfié chaque matin', (70, 40, 25), (230, 195, 120)), ('VINS & CIDRES', 'maison Lormeau', (95, 25, 45), (230, 215, 185)), ('MEUBLES DELORME', 'du solide', (45, 45, 50), (220, 160, 60))]
for i, (t, u, fd, en) in enumerate(R):
    im = Image.new('RGB', (W, H), fd); d = ImageDraw.Draw(im); d.rectangle((26, 26, W - 27, H - 27), outline=en, width=10); d.rectangle((46, 46, W - 47, H - 47), outline=en, width=3)
    a_, b_ = t.rsplit(' ', 1) if '&' not in t else t.split(' & '); L = [a_, b_]
    for q, l in enumerate(L):
        s = 250; fo = SER if i % 2 else DR
        while ImageFont.truetype(fo, s).getlength(l) > W * .82: s -= 5
        fn = ImageFont.truetype(fo, min(s, 210)); y = H * (.30 + .28 * q); d.text((W / 2 + 6, y + 7), l, font=fn, anchor='mm', fill=tuple(int(v * .5) for v in fd)); d.text((W / 2, y), l, font=fn, anchor='mm', fill=en)
    d.text((W / 2, H * .84), u, font=ImageFont.truetype(IT, 78), anchor='mm', fill=en); d.line((W * .28, H * .745, W * .72, H * .745), fill=en, width=5)
    c = np.asarray(im).astype(float); us = bruit(H, W, 90) * .55 + bruit(H, W, 22) * .5 + bruit(H, W, 7) * .35; a = np.clip(1.05 - np.clip(us - .35, 0, 1) * 1.2, .05, 1); br = np.abs(((np.arange(H) / 21) % 1) - .5) > .44; a *= 1 - br[:, None] * .22; co_ = zoom(gaussian_filter(g.normal(size=(1, W // 6 + 1)), (0, 1.2)), (1, 6), order=1)[:, :W]; co_ = co_ / co_.std(); a *= 1 - np.clip(co_ - .6, 0, 1) * np.linspace(.0, .8, H)[:, None]; b = np.ones(H); a[:6] = a[-6:] = 0; a[:, :6] = a[:, -6:] = 0; gr = c.mean(2, keepdims=True); sortie('fresque%d' % i, (c * .72 + gr * .28) * (1 + bruit(H, W, 40)[..., None] * .05), a * .80)
# ───── les affiches collées et déchirées
W = H = 512
T = [('CIRQUE', 'MORENO', (190, 40, 35), (245, 215, 90)), ('CONCERT', 'LES DOCKS', (25, 25, 30), (230, 60, 120)), ('BAL', 'DU PORT', (30, 90, 140), (245, 240, 220)), ('VOTEZ', 'DELMAS', (235, 235, 230), (30, 60, 140)), ('BOXE', 'LA FOSSE', (215, 165, 30), (25, 20, 20)), ('PERDU', 'CHAT GRIS', (238, 236, 225), (20, 20, 20)), ('FOIRE', 'DE VALMÈRE', (30, 110, 70), (245, 235, 200))]
for i in range(6):
    c = np.zeros((H, W, 3)); a = np.zeros((H, W)); y, x = np.mgrid[0:H, 0:W]
    for k in range(5):
        t = T[(i * 2 + k) % len(T)]; w, h = 170, 236; im = Image.new('RGB', (w, h), t[2]); d = ImageDraw.Draw(im); s = 90
        for q, l in enumerate(t[:2]):
            s = 80
            while ImageFont.truetype(DR, s).getlength(l) > w * .86: s -= 2
            d.text((w / 2, 48 + q * 62), l, font=ImageFont.truetype(DR, s), anchor='mm', fill=t[3])
        if k % 2: d.ellipse((50, 132, 120, 202), fill=t[3]); d.ellipse((66, 148, 104, 186), fill=t[2])
        else: d.rectangle((24, 146, w - 24, 196), fill=t[3])
        d.text((w / 2, h - 18), 'samedi 21 h' if k % 2 else 'entrée libre', font=ImageFont.truetype(ET, 20), anchor='mm', fill=t[3]); p = np.asarray(im).astype(float); n = np.clip(bruit(h, w, 30) * .5 + bruit(h, w, 6) * .22 + (.85 if k > 2 else 1.6), 0, 1); m = (n > .35).astype(float); li = ((n > .18) & (n <= .35)).astype(float); p = p * (.86 + .06 * bruit(h, w, 16)[..., None]) * (1 - li[..., None]) + li[..., None] * 226
        ro = Image.fromarray(np.dstack([p.clip(0, 255), np.maximum(m, li) * 255]).astype('u1'), 'RGBA').rotate(g.uniform(-4, 4), expand=True, resample=Image.BICUBIC); ox, oy = int([14, 172, 326, 90, 250][k]), int([20, 34, 16, 238, 252][k]); q = np.asarray(ro).astype(float); hh, ww = q.shape[:2]; hh = min(hh, H - oy); ww = min(ww, W - ox); z = q[:hh, :ww]; al = z[..., 3:] / 255; s_ = np.s_[oy:oy + hh, ox:ox + ww]; c[s_] = c[s_] * (1 - al) + z[..., :3] * al; a[s_] = np.maximum(a[s_], al[..., 0])
    sortie('affiche%d' % i, c, gaussian_filter(a, .5))
# ───── les traces de pneus : freinage droit, dérapage en courbe, rond de parking
W, H = 512, 1024
for i in range(3):
    y, x = np.mgrid[0:H, 0:W].astype(float); cx = W / 2 + (0 if i == 0 else 95 * np.sin((y / H) * (2.2 if i == 1 else 4.4) + .4)); m = np.zeros((H, W))
    for s in (-78, 78): e = np.abs(x - cx - s); z = np.clip(1 - e / 17, 0, 1) ** .35 * (e < 17); z *= .72 + .28 * (np.abs(((x - cx - s) / 7.5) % 1 - .5) > .16); m = np.maximum(m, z)
    v = np.sin(np.pi * np.linspace(0, 1, H)) ** .55; m *= v[:, None] * np.clip(.72 + bruit(H, W, 40) * .22 + bruit(H, W, 5) * .12, 0, 1); sortie('pneu%d' % i, np.ones((H, W, 3)) * 14, gaussian_filter(m, .9) * .74)
# ───── les images des bâtiments où traînait de l'anglais
B = O + '../tex/'
def peindre(n, boite, fond, txts, retour=True):   # les images sont tête en bas
    im = Image.open(B + n + '.webp'); m = im.convert('RGBA'); x0, y0, x1, y1 = [int(v) for v in np.array(boite) * np.array([m.width, m.height] * 2)]; w, h = x1 - x0, y1 - y0; e = 4; p = Image.new('RGB', (w * e, h * e), fond); d = ImageDraw.Draw(p)
    for t, fx, fy, s, c in txts:
        q = int(s * h * e)
        while q > 6 and ImageFont.truetype(DR, q).getlength(t) > w * e * .88: q -= 1
        d.text((w * e * fx, h * e * fy), t, font=ImageFont.truetype(DR, q), anchor='mm', fill=c)
    p = p.resize((w, h), Image.LANCZOS); old = np.asarray(m)[y0:y1, x0:x1]; p = np.asarray(p.transpose(Image.FLIP_TOP_BOTTOM) if retour else p).astype(float) * (1 + bruit(h + 4, w + 4, 6)[:h, :w, None] * .05); a = np.asarray(m).copy(); a[y0:y1, x0:x1, :3] = p.clip(0, 255); Image.fromarray(a if im.mode == 'RGBA' else a[..., :3]).save(B + n + '.webp', quality=92, exact=True); print('repeint', n)
if '--batiments' in os.sys.argv:
    peindre('usine_0', (.846, .080, .952, .248), (222, 219, 210), [('MINOTERIE', .5, .22, .22, (135, 52, 48)), ('DE', .5, .5, .13, (135, 52, 48)), ('VALMÈRE', .5, .78, .24, (135, 52, 48))])
    peindre('gui1_0', (.492, .918, .655, .998), (20, 20, 22), [('À L’ARDOISE', .5, .2, .2, (225, 225, 215)), ('soupe du jour', .5, .5, .17, (225, 225, 215)), ('verre de cidre', .5, .78, .17, (225, 225, 215))])
    peindre('tro7_0', (0, .4515, 1, .4685), (14, 12, 12), [('PÂTISSERIE DES HALLES', .5, .5, .62, (226, 190, 96))])
