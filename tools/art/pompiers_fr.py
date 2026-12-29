# Les vestes beiges des pompiers passent en bleu nuit, comme en France, et « FIRE » devient « POMPIERS ».
# Une seule fois, sur les images d'origine : git checkout godot/assets/persos/Fire_* puis python3 tools/art/pompiers_fr.py
import numpy as np
from PIL import Image, ImageDraw, ImageFont
D = 'godot/assets/persos/'
P = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
for n in ['Fire_Male_02', 'Fire_Male_03', 'Fire_Female_01', 'Fire_Female_02']:
    f = f'{D}{n}_{n}_c.webp'; im = Image.open(f); a = np.asarray(im.convert('RGB')).astype(np.float32) / 255; h, w = a.shape[:2]
    mx, mn = a.max(2), a.min(2); s = (mx - mn) / np.maximum(mx, 1e-3); r, g, b = a[..., 0], a[..., 1], a[..., 2]
    hue = np.where(r >= g, 60 * (g - b) / np.maximum(mx - mn, 1e-3), 90)
    k = np.clip((s - .16) / .14, 0, 1) * np.clip((42 - hue) / 5, 0, 1) * np.clip((hue - 14) / 5, 0, 1) * (r >= g) * (mx > .10); k[:, w // 2:] = 0
    part = float((k > .5).mean())
    if part < .08: print(n, 'déjà sombre', round(part, 3)); continue
    l = (a @ np.array([.3, .59, .11]))[..., None]; bleu = np.clip(l * .46, 0, 1) * np.array([.55, .66, 1.0]) + .012
    a = a * (1 - k[..., None]) + bleu * k[..., None]
    o = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
    if n == 'Fire_Male_03':   # l'écusson du dos, à l'envers sur l'image
        z = [round(v * q) for v, q in ((.2205, w), (.241, h), (.2765, w), (.2805, h))]; e = Image.new('RGB', ((z[2] - z[0]) * 4, (z[3] - z[1]) * 4), (196, 200, 204)); d = ImageDraw.Draw(e); t = 200
        while d.textlength('POMPIERS', ImageFont.truetype(P, t)) > e.width * .92: t -= 2
        d.text((e.width / 2, e.height / 2), 'POMPIERS', (150, 16, 20), ImageFont.truetype(P, t), 'mm')
        o.paste(e.rotate(180).resize((z[2] - z[0], z[3] - z[1]), Image.LANCZOS), z[:2])
    o.save(f, quality=92, method=6); print(n, w, round(part, 2))
