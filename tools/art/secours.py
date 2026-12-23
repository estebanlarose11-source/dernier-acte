# « PARAMEDIC » devient « SECOURS » sur le dos des ambulanciers :  python3 tools/art/secours.py
from PIL import Image,ImageDraw,ImageFont
for n in ['Medical_Female_03','Medical_Male_02']:
    f=f'godot/assets/persos/{n}_{n}_c.webp'; m=Image.open(f).convert('RGB'); K=8; t=Image.new('L',(146*K,24*K),0); d=ImageDraw.Draw(t); p=ImageFont.truetype('/usr/share/fonts/truetype/crosextra/Carlito-Bold.ttf',25*K)
    x0,y0,x1,y1=d.textbbox((0,0),'SECOURS',font=p); d.text((73*K-(x0+x1)/2,12*K-(y0+y1)/2),'SECOURS',font=p,fill=255); t=t.rotate(180).resize((146,24),Image.LANCZOS)
    B=(311,223); fond=m.getpixel((370,222)); r=Image.new('RGB',(142,24),(196,196,196)); 
    for y in range(24):
        for x in range(142):
            q=m.getpixel((B[0]+x,B[1]+y)); 
            if max(q)-min(q)<40 : m.putpixel((B[0]+x,B[1]+y),tuple(max(c,190+int(8*((x*7+y*3)%5)/5)) for c in q))
    m.paste((12,12,14),(B[0]-3,B[1]-1),t); m.save(f,quality=92)
# « S.W.A.T. » devient « POLICE », la marque des pompiers « POMPIERS », le drapeau américain un drapeau français
def bloc(n,b,txt,coul,tourne=0,fond=None,cadre=None):
    f=f'godot/assets/persos/{n}_{n}_c.webp'; m=Image.open(f).convert('RGB'); x0,y0,x1,y1=b; w,h=x1-x0,y1-y0
    if fond is None:   # la bande de tissu juste au-dessous, étirée sur l'ancien texte
        fond=m.crop((x0,y1+1,x1,y1+7)).resize((w,h),Image.BICUBIC)
    else: fond=Image.new('RGB',(w,h),fond)
    K=8; t=Image.new('RGBA',(w*K,h*K)); d=ImageDraw.Draw(t); s=8; F=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/crosextra/Carlito-Bold.ttf',s)
    while d.textbbox((0,0),txt,font=F(s))[2]<w*K*.88 and d.textbbox((0,0),txt,font=F(s))[3]-d.textbbox((0,0),txt,font=F(s))[1]<h*K*.72: s+=4
    q=d.textbbox((0,0),txt,font=F(s)); d.text((w*K/2-(q[0]+q[2])/2,h*K/2-(q[1]+q[3])/2),txt,font=F(s),fill=coul)
    if cadre: d.rectangle((K,K,w*K-K,h*K-K),outline=cadre,width=K)
    t=t.rotate(tourne).resize((w,h),Image.LANCZOS); fond.paste(t,(0,0),t); m.paste(fond,(x0,y0)); m.save(f,quality=92)
bloc('Police_Male_02',(334,199,430,238),'POLICE',(235,235,235),180,(20,20,21),(235,235,235)); bloc('Police_Male_02',(304,326,368,358),'POLICE',(235,235,235),0,(20,20,21))
bloc('Fire_Male_01',(342,174,424,197),'POMPIERS',(205,205,200),180); bloc('Fire_Male_02',(342,174,424,197),'POMPIERS',(225,222,205),180)
f='godot/assets/persos/Military_Male_01_Military_Male_01_c.webp'; m=Image.open(f).convert('RGB'); d=ImageDraw.Draw(m)
for i,c in enumerate([(32,44,110),(205,205,205),(170,36,40)]): d.rectangle((116+i*12,409,127+i*12,430),fill=c)
m.save(f,quality=92)
bloc('Security_Female_01',(331,178,437,209),'SÉCURITÉ',(235,235,235),180,(20,20,21),(235,235,235)); bloc('Security_Female_01',(293,361,331,381),'SÉCURITÉ',(235,235,235),-7,(20,20,21))
