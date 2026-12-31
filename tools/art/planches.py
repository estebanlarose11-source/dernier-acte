"""Des photos rangées en planches de 42, avec leur nom : python3 tools/art/planches.py <dossier> <sortie>"""
import sys, glob, os
from PIL import Image, ImageDraw
L = sorted(glob.glob(sys.argv[1] + '/*.jpg')); W, H, C, R = 320, 180, 6, 7
for k in range(0, len(L), C * R):
    P = Image.new('RGB', (W * C, H * R)); D = ImageDraw.Draw(P)
    for i, f in enumerate(L[k:k + C * R]):
        x, y = i % C * W, i // C * H; P.paste(Image.open(f).resize((W, H), Image.LANCZOS), (x, y)); t = os.path.basename(f)[:-4]; D.rectangle((x, y, x + 8 + 6 * len(t), y + 12), fill=(0, 0, 0)); D.text((x + 3, y), t, fill=(255, 255, 0))
    P.save('%s_%02d.jpg' % (sys.argv[2], k // (C * R)), quality=84)
print(len(L), 'photos')
