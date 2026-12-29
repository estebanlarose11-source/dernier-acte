#!/usr/bin/env python3
"""Deux vrais tapis dessinés : persan (médaillon, écoinçons, bordures fleuries) et moderne (grandes formes). Sortie : godot/assets/tex/carpette0.webp, carpette1.webp (3 x 2)."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
R = np.random.default_rng(7); W, H = 1536, 1024
def fleur(d, x, y, r, a, b, c, n=8, t=0.0):
    for i in range(n):
        u = t + i * 2 * np.pi / n; d.ellipse([x + np.cos(u) * r * .62 - r * .36, y + np.sin(u) * r * .62 - r * .36, x + np.cos(u) * r * .62 + r * .36, y + np.sin(u) * r * .62 + r * .36], fill=a)
    d.ellipse([x - r * .42, y - r * .42, x + r * .42, y + r * .42], fill=b); d.ellipse([x - r * .18, y - r * .18, x + r * .18, y + r * .18], fill=c)
def feston(cx, cy, a, b, n, k, t=0.0): return [(cx + a * np.cos(u) * (1 + k * abs(np.cos(n * u / 2 + t))), cy + b * np.sin(u) * (1 + k * abs(np.cos(n * u / 2 + t)))) for u in np.linspace(0, 2 * np.pi, 361)]
def persan():
    ro, bl, iv, oc, br, ve = (112, 24, 26), (22, 32, 62), (206, 188, 152), (166, 118, 60), (58, 28, 20), (74, 84, 58)
    q = Image.new('RGB', (W, H), br); d = ImageDraw.Draw(q)
    for m, c in ((14, iv), (24, bl), (128, iv), (136, oc), (142, ro)): d.rectangle([m, m, W - m, H - m], fill=c)
    # la grande bordure : fleurs et feuilles en alternance
    for ax, L, f in ((0, W, 0), (0, W, 1), (1, H, 0), (1, H, 1)):
        n = round((L - 152) / 76); o = 76 if not f else (H if ax == 0 else W) - 76
        for i in range(n + 1):
            p = 76 + (L - 152) * i / n; x, y = (p, o) if ax == 0 else (o, p)
            if i % 2 == 0: fleur(d, x, y, 34, iv, ro, oc)
            else: fleur(d, x, y, 24, oc, bl, iv, 6)
            if i < n:
                z = p + (L - 152) / n / 2; X, Y = (z, o) if ax == 0 else (o, z)
                for s in (-1, 1): U, V = (X, Y + s * 30) if ax == 0 else (X + s * 30, Y); d.ellipse([U - 9, V - 9, U + 9, V + 9], fill=ve); d.ellipse([U - 4, V - 4, U + 4, V + 4], fill=iv)
    # le champ : un semis régulier et symétrique
    cx, cy = W / 2, H / 2
    for i in range(-9, 10):
        for j in range(-6, 7):
            x, y = cx + i * 64 + (32 if j % 2 else 0), cy + j * 58
            if 170 < x < W - 170 and 170 < y < H - 170: fleur(d, x, y, 15 if (abs(i) + abs(j)) % 2 else 11, (oc, iv, ve, bl)[(abs(i if x >= cx else i + j % 2) + 2 * abs(j)) % 4], ro, iv, 6)
    # les coins
    for sx in (0, 1):
        for sy in (0, 1):
            X, Y = (142, W - 142)[sx], (142, H - 142)[sy]; g = Image.new('L', (W, H), 0); e = ImageDraw.Draw(g); e.polygon(feston(X, Y, 300, 235, 16, .10), fill=255); k = Image.new('L', (W, H), 0); ImageDraw.Draw(k).rectangle([142, 142, W - 142, H - 142], fill=255)
            for c, s in ((iv, 1.0), (bl, .965)):
                g = Image.new('L', (W, H), 0); ImageDraw.Draw(g).polygon(feston(X, Y, 300 * s, 235 * s, 16, .10), fill=255); q.paste(c, (0, 0), Image.fromarray(np.minimum(np.array(g), np.array(k))))
            d = ImageDraw.Draw(q); a, b = (1, -1)[sx], (1, -1)[sy]; fleur(d, X + a * 92, Y + b * 74, 46, oc, ro, iv, 10); fleur(d, X + a * 205, Y + b * 52, 24, iv, ro, oc, 8); fleur(d, X + a * 60, Y + b * 168, 24, iv, ro, oc, 8)
    # le médaillon
    for a, b, n, k, c in ((372, 268, 16, .10, iv), (360, 257, 16, .10, bl), (270, 192, 16, .10, oc), (262, 185, 16, .10, ro), (150, 108, 12, .14, iv), (142, 101, 12, .14, bl)): d.polygon(feston(cx, cy, a, b, n, k), fill=c)
    for i in range(16): u = i * np.pi / 8; fleur(d, cx + 326 * np.cos(u), cy + 233 * np.sin(u), 23, iv if i % 2 else oc, ro, iv, 8)
    for i in range(12): u = i * np.pi / 6; fleur(d, cx + 214 * np.cos(u), cy + 151 * np.sin(u), 21, iv if i % 2 else oc, bl, iv, 8)
    fleur(d, cx, cy, 66, oc, ro, iv, 12)
    for s in (-1, 1): d.polygon(feston(cx + s * 452, cy, 58, 74, 8, .12), fill=iv); d.polygon(feston(cx + s * 452, cy, 50, 65, 8, .12), fill=bl); fleur(d, cx + s * 452, cy, 34, oc, ro, iv, 8)
    return q
def moderne():
    q = Image.new('RGB', (W, H), (196, 188, 174)); d = ImageDraw.Draw(q)
    for x, y, a, b, t, c in ((260, 250, 420, 330, .4, (52, 60, 68)), (1180, 820, 520, 330, -.3, (150, 92, 58)), (900, 210, 330, 220, .2, (214, 206, 192)), (470, 800, 360, 230, .1, (170, 150, 118)), (1320, 280, 230, 300, 0, (92, 104, 100))):
        P = [(x + a * np.cos(u) * (1 + .16 * np.sin(3 * u + t * 9)), y + b * np.sin(u) * (1 + .12 * np.cos(2 * u + t * 5))) for u in np.linspace(0, 2 * np.pi, 200)]; d.polygon(P, fill=c)
    for k in range(5): d.line([(x, 520 + 150 * np.sin(x / 260 + .5) + k * 17) for x in range(0, W, 8)], fill=(38, 38, 40), width=4)
    return q
def laine(q, u):   # le fil, l'usure, les nuances d'un vrai tissage
    a = np.asarray(q.filter(ImageFilter.GaussianBlur(1.1)), float); n = np.asarray(Image.fromarray((R.random((H // 32, W // 32)) * 255).astype('uint8')).resize((W, H), 3), float) / 255 - .5
    y = np.arange(H)[:, None]; x = np.arange(W)[None]; f = .06 * np.sin(y * np.pi / 2 + (x // 3 % 2) * np.pi) + .05 * (R.random((H, W)) - .5) + .16 * u * n + .05 * (R.random((H, 1)) - .5); g = a.mean(2, keepdims=True); a = a + (g - a) * .16 * u
    return Image.fromarray(np.clip(a * (1 + f[..., None]), 0, 255).astype('uint8'))
for i, (f, u) in enumerate(((persan, 1.0), (moderne, .6))): laine(f(), u).save(f'godot/assets/tex/carpette{i}.webp', quality=86)
