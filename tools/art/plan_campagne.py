"""Le fond de la carte : relief, mer, champs et bois autour de Valmère. python3 tools/art/plan_campagne.py"""
import numpy as np, json, os
from PIL import Image, ImageFilter
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot')
NX, NZ, P, X0, Z0, K = 769, 737, 8.0, -3584.0, -3200.0, 3
H = np.fromfile(R + '/data/campagne_h.bin', '<f4')[:NX * NZ].reshape(NZ, NX)
im = Image.fromarray(H).resize((NX * K, NZ * K), Image.BICUBIC); h = np.asarray(im).astype(float)
gz, gx = np.gradient(h, P / K); n = np.sqrt(gx**2 + gz**2 + 1); om = np.clip((-gx * -0.6 - gz * -0.6 + 0.75) / n / 0.75, 0.55, 1.35)
rng = np.random.default_rng(4)
# parcelles : des champs de tons un peu différents
yy, xx = np.mgrid[0:NZ * K, 0:NX * K]; wx = xx * P / K; wz = yy * P / K
a = (wx * 0.94 + wz * 0.34); b = (-wx * 0.34 + wz * 0.94); T = rng.random((80, 80)); champ = T[(b // 118).astype(int) % 80, (a // (150 + 40 * ((b // 118) % 3))).astype(int) % 80]
def c(x): return np.array([int(x[i:i + 2], 16) for i in (0, 2, 4)], float)
terre = c('27382f') + (c('3a4632') - c('27382f')) * champ[..., None]
terre = terre * om[..., None]
terre += np.clip((h - 26) / 60, 0, 1)[..., None] * 26
# les bois
A = np.fromfile(R + '/data/campagne_arbres.bin', '<f4').reshape(-1, 4); D = np.zeros(h.shape)
for x, y, z, s in A:
    i = int((x - X0) / P * K); j = int((z - Z0) / P * K)
    if 0 <= j < h.shape[0] and 0 <= i < h.shape[1]: D[j, i] += 1
D = np.asarray(Image.fromarray((np.clip(D, 0, 1) * 255).astype('uint8')).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(0.8))) / 255.0
terre = terre * (1 - 0.8 * D[..., None]) + c('1c4a33') * 0.8 * D[..., None]
# l'eau : plus sombre au large, une ligne claire au bord
eau = c('1b4a68') + (c('0f2c42') - c('1b4a68')) * np.clip((-h - 2.6) / 14, 0, 1)[..., None]
m = np.clip((h + 2.6) / 0.5 + 0.5, 0, 1)[..., None]; r = eau * (1 - m) + terre * m
bord = np.exp(-((h + 2.4) / 0.55)**2)[..., None]; r = r * (1 - 0.55 * bord) + c('9fb7a8') * 0.55 * bord
Image.fromarray(np.clip(r, 0, 255).astype('uint8')).save(R + '/assets/ui/terrain.webp', quality=92)
