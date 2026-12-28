"""Range dans le jeu ce que sortir.gd a fabriqué. Usage : python3 -I ranger.py <copie/godot> <sortie> <jeu/godot>"""
import sys, os, shutil
R, S, J = sys.argv[1:4]; A = os.path.join(J, "assets/aeroport"); os.makedirs(A, exist_ok=True)
voulu = {l.rstrip("\n").split("\t")[1].rsplit("/", 1)[1] for l in open(os.path.join(S, "images.txt"))} | {f for f in os.listdir(S)} | {"objets_passerelles.scn"}
for f in os.listdir(A):   # ce qui ne sert plus
    if f.removesuffix(".import").removesuffix(".uid") not in voulu: os.remove(os.path.join(A, f))
for f in os.listdir(S):
    if f.endswith((".scn", ".res")): shutil.copy(os.path.join(S, f), os.path.join(A, "objets_passerelles.scn" if "@" in f else f))
shutil.copy(os.path.join(S, "aeroport.bin"), os.path.join(J, "data/aeroport.bin"))
from PIL import Image
for l in open(os.path.join(S, "images.txt")):
    a, b = l.rstrip("\n").split("\t"); src = os.path.join(R, a[6:]); dst = os.path.join(J, b[6:])
    ext = b.rsplit(".", 1)[-1]
    if ext in ("webp", "jpg", "png"):
        im = Image.open(src)
        if max(im.size) > 1024: im = im.resize((im.width * 1024 // max(im.size), im.height * 1024 // max(im.size)), Image.LANCZOS); im.save(dst, quality=90)
        else: shutil.copy(src, dst)
    else: shutil.copy(src, dst)
# les sols des halls : lavés (les grandes taches s'en vont, le grain reste)
from PIL import ImageFilter, ImageChops
for n in ("terrazzo", "granit", "marbre"):
    q = os.path.join(A, "aero_tex_%s_diff.jpg" % n); im = Image.open(q).convert("RGB"); W, H = im.size; g = Image.new("RGB", (W * 3, H * 3))
    for i in range(9): g.paste(im, (i % 3 * W, i // 3 * H))
    fl = g.filter(ImageFilter.GaussianBlur(W / 22)).crop((W, H, 2 * W, 2 * H)); my = im.resize((1, 1), Image.BOX).getpixel((0, 0))
    ImageChops.add(ImageChops.subtract(im, fl, 1, 128), Image.new("RGB", im.size, my), 1, -128).save(q, quality=92)
    q = os.path.join(A, "aero_tex_%s_arm.jpg" % n); im = Image.open(q).convert("RGB"); my = im.resize((1, 1), Image.BOX).getpixel((0, 0)); Image.blend(im, Image.new("RGB", im.size, my), 0.82).save(q, quality=92)
print(len(os.listdir(A)), "fichiers")
# réglages d'images : compressées, tailles réduites, relief reconnu comme dans le jeu d'origine (après un premier --import, relancer puis --import)
import re
n = 0
for l in open(os.path.join(S, "images.txt")):
    a, b = l.rstrip("\n").split("\t"); q = os.path.join(J, b[6:]) + ".import"; o = os.path.join(R, a[6:]) + ".import"
    if not os.path.exists(q) or "compress/mode" not in open(q).read(): continue
    s = open(q).read(); t = open(o).read(); nm = re.search(r"compress/normal_map=(\d)", t).group(1)
    s2 = s.replace("compress/mode=0", "compress/mode=2").replace("mipmaps/generate=false", "mipmaps/generate=true").replace("detect_3d/compress_to=1", "detect_3d/compress_to=0")
    s2 = re.sub(r"compress/normal_map=\d", "compress/normal_map=" + nm, s2)
    if s2 != s: open(q, "w").write(s2); n += 1
print(n, "réglages")
# le sol se dessine d'après sa place dans l'aéroport, tourné d'un demi-tour autour de Aeroport.C ; teintes accordées à la lumière de la ville
p = os.path.join(A, "shaders_sol_aero.gdshader"); t = open(p).read()
t = t.replace("w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;", "w = vec3(4100.0, 0.0, 600.0) - (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;").replace("ALBEDO = col *", "ALBEDO = col * mix(vec3(mix(0.24, 0.20, bi)), vec3(0.22, 0.30, 0.15), he) *")
open(p, "w").write(t)
