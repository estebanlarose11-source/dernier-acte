#!/usr/bin/env python3
"""Enseignes des grands lieux : python3 tools/art/enseignes.py → assets/tex/ens_<lieu>.webp et godot/assets/tex/"""
import io,sys
from PIL import Image,ImageDraw,ImageFont
from fontTools.ttLib import TTFont
def police(n,t):
    f=TTFont(f'godot/assets/polices/{n}.woff2'); f.flavor=None; b=io.BytesIO(); f.save(b); b.seek(0); return ImageFont.truetype(b,t)
E={'souveraine':('BANQUE SOUVERAINE','bodoni-moda-latin-700-normal',(16,18,24),(226,192,120)),
   'casinof':('DIRECTION  ·  CAISSE CENTRALE','barlow-semi-condensed-latin-600-normal',(12,12,14),(222,190,132)),
   'aurifere':('RAFFINERIE AURIFÈRE','barlow-semi-condensed-latin-700-normal',(38,40,42),(240,186,70)),
   'loups':('TRANSPORTS DU CANAL','barlow-semi-condensed-latin-700-normal',(20,44,66),(225,230,235)),
   'fratrie':('MARBRERIE FRATRIE & FILS','bodoni-moda-latin-700-normal',(58,20,20),(236,220,196)),
   'cercle':('LE CERCLE  ·  CLUB PRIVÉ','bodoni-moda-latin-700-normal',(14,30,24),(216,196,140))}
for k,(t,p,f,c) in E.items():
    if len(sys.argv)>1 and k not in sys.argv[1:]: continue
    im=Image.new('RGB',(2048,320),f); d=ImageDraw.Draw(im); s=190
    while True:
        F=police(p,s); a=d.textbbox((0,0),t,font=F)
        if a[2]-a[0]<1880: break
        s-=6
    d.text((1024-(a[0]+a[2])/2,160-(a[1]+a[3])/2),t,font=F,fill=c); d.rectangle((14,14,2033,305),outline=tuple(int(v*.6) for v in c),width=5)
    im=im.resize((1024,160),Image.LANCZOS)
    for r in('assets/tex/','godot/assets/tex/'): im.save(f'{r}ens_{k}.webp',quality=92)
    print(k,s)
