"""L'image de la 205 est dessinée en gros pixels : on arrondit ses bords (Scale2x, deux fois). À lancer une fois sur l'image d'origine."""
import numpy as np
from PIL import Image,ImageFilter
F='godot/assets/ville/autos/205_0.webp'; a=np.asarray(Image.open(F).convert('RGB').resize((256,256),Image.NEAREST)).astype(int)
a=(a+4)//8*8   # la compression avait un peu mélangé les teintes
def deux(a):
    P=np.pad(a,((1,1),(1,1),(0,0)),'edge'); H,B,G,D=P[:-2,1:-1],P[2:,1:-1],P[1:-1,:-2],P[1:-1,2:]; e=lambda x,y:(np.abs(x-y).sum(2)<40)[...,None]
    o=np.repeat(np.repeat(a,2,0),2,1); ok=~e(H,B)&~e(G,D)
    o[0::2,0::2]=np.where(ok&e(G,H),G,a); o[0::2,1::2]=np.where(ok&e(H,D),D,a); o[1::2,0::2]=np.where(ok&e(G,B),G,a); o[1::2,1::2]=np.where(ok&e(B,D),D,a); return o
Image.fromarray(np.clip(deux(deux(a)),0,255).astype('u1')).filter(ImageFilter.GaussianBlur(1.6)).save(F,quality=92)
# une vraie plaque à la place des pattes de mouche
from PIL import ImageDraw,ImageFont
i=Image.open(F).convert('RGB'); d=ImageDraw.Draw(i); po=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',21)
for x,y in((108,184),(344,562)): d.rounded_rectangle((x,y,x+132,y+30),3,fill=(238,238,232),outline=(30,30,34),width=2); d.rectangle((x+3,y+3,x+15,y+27),fill=(24,60,150)); d.text((x+74,y+15),'205 GT 93',fill=(16,16,18),font=po,anchor='mm')
i.save(F,quality=94)
