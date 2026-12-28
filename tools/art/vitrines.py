"""La planche des vitrines : python3 tools/art/vitrines.py
/tmp/vit/<lieu>_vitrine.png (--scenes=<lieu>_vitrine --nu) et /tmp/gc (--vueint) -> godot/assets/ville/tex/vitrines.webp (6 x 5 cases, ordre de Vitrines.PHOTOS)"""
import re,os
from PIL import Image,ImageEnhance
R='/home/user/dernier-acte/godot/'
P=re.findall(r'"(\w+)"',open(R+'scripts/vitrines.gd').read().split('const PHOTOS := [')[1].split(']')[0])
G={'salon':'c_salon','cafe':'cafe','s_bar':'s_bar-0','s_market':'s_market-0','s_pharma':'s_pharma-0','auto':'expo_tun','avocat':'credit_3'}
W,H=480,270; S=Image.new('RGB',(W*6,H*5),(20,18,16))
for i,k in enumerate(P):
    f='/tmp/vit/%s_vitrine.png'%k
    if not os.path.exists(f): f='/tmp/gc/%s.png'%G.get(k,k)
    if not os.path.exists(f): print('manque',k); continue
    m=Image.open(f).convert('RGB'); w,h=m.size; m=m.crop((int(w*.18),int(h*.26),int(w*.86),int(h*.94))) if k=='auto' else m; m=m.resize((W,H),Image.LANCZOS); l=sum(m.convert('L').resize((32,18)).getdata())/576
    S.paste(ImageEnhance.Brightness(m).enhance(max(.9,min(2.2,105/l))),(i%6*W,i//6*H))
S.save(R+'assets/ville/tex/vitrines.webp',quality=86); S.save('/tmp/vit/planche.jpg')
