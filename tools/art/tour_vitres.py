"""La tour Valmère : ce qui est vitre et ce qui est mur (avant, toute la tour passait pour une fenêtre et s'allumait par gros carrés).
python3 tools/art/tour_vitres.py, puis --import. Les bureaux allumés la nuit sont les photos de tour2_0 (uniforme `tour` de ville_bat.gdshader)."""
from PIL import Image
import numpy as np
# les vitres dans l'image (repère de 800 points)
R=[(18,162,82,226),(118,162,182,226),(218,162,282,226),(318,162,382,226),(5,305,280,372),(0,396,284,440),(402,2,568,62),(647,107,693,186),(617,267,683,336),(717,267,783,336),(617,350,683,418),(717,350,783,418)]+[(0,y,800,y+h) for y,h in [(669,22),(695,22),(721,24)]]+[(i*53.33+3,750,i*53.33+51,796) for i in range(15)]
D='godot/assets/ville/tex/'
for n in ['tour2_1','tour2_5']:
    a=np.asarray(Image.open(D+n+'.webp').convert('RGBA')).copy(); v=np.zeros(a.shape[:2],bool)
    for x0,y0,x1,y1 in R: k=a.shape[0]/800; v[int(y0*k):int(y1*k),int(x0*k):int(x1*k)]=True
    a[...,3]=np.where(v,147,255); print(n,round(v.mean(),2))
    Image.fromarray(a).save(D+n+'.webp',quality=90,method=6,exact=True); Image.fromarray((v*255).astype(np.uint8)).save('/tmp/%s_v.png'%n)
for n in ['tour2_2','tour2_3']: Image.open(D+n+'.webp').convert('RGB').save(D+n+'.webp',quality=90,method=6)
