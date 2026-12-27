# Écrans des bureaux de la ville : huit images de 512 x 256 (deux colonnes, quatre rangées) -> assets/tex/bureaux.webp
import os, random, math
from PIL import Image, ImageDraw, ImageFont
from fontTools.ttLib import TTFont
def police(n,z):
    f='/tmp/pol_%s.ttf'%n
    if not os.path.exists(f): t=TTFont('godot/assets/polices/%s.woff2'%n); t.flavor=None; t.save(f)
    return ImageFont.truetype(f,z)
B=lambda z: police('barlow-semi-condensed-latin-600-normal',z)
R=random.Random(7); im=Image.new('RGB',(1024,1024)); S=2
def case(i,f):
    c=Image.new('RGB',(512*S,256*S)); f(ImageDraw.Draw(c)); im.paste(c.resize((512,256),Image.LANCZOS),((i%2)*512,(i//2)*256))
def fen(d,t,fond,barre,txt=(255,255,255)):
    d.rectangle((0,0,1024,512),fill=fond); d.rectangle((0,0,1024,40),fill=barre); d.text((18,20),t,font=B(26),fill=txt,anchor='lm')
    for k,c in enumerate([(230,90,80),(235,190,80),(110,200,120)]): d.ellipse((930+k*28,12,946+k*28,28),fill=c)
def tableur(d):
    fen(d,'Bilan annuel : version 7, la vraie',(246,247,248),(34,112,76))
    for r in range(17):
        for c in range(8):
            x,y=c*128,40+r*28; d.rectangle((x,y,x+128,y+28),outline=(208,212,216),fill=(226,232,228) if r==0 or c==0 else None)
            t='ABCDEFGH'[c] if r==0 else (R.choice(['Loyer','Achats','Primes','Frais','Divers','Impôts','Voyages']) if c==0 else '%d %03d'%(R.randint(1,98),R.randint(0,999)))
            d.text((x+64,y+14),t,font=B(20),fill=(190,40,40) if c>5 and R.random()<.3 and r else (50,56,62),anchor='mm')
def courrier(d):
    fen(d,'Courrier (214 non lus)',(250,250,252),(38,84,150)); d.rectangle((0,40,190,512),fill=(232,236,242))
    for k,t in enumerate(['Reçus','Envoyés','Brouillons','Urgent','Corbeille']): d.text((20,72+k*40),t,font=B(24),fill=(40,60,90),anchor='lm')
    L=[('Direction','Réunion sur les réunions'),('Informatique','Changez votre mot de passe'),('Comptabilité','Note de taxi introuvable'),('Accueil','Qui a pris mon parapluie ?'),('Sécurité','Badges perdus : rappel'),('Direction','Re : Re : Re : budget'),('Syndic','Ascenseur en panne'),('Cantine','Menu de la semaine')]
    for k,(a,b) in enumerate(L):
        y=40+k*58; d.rectangle((190,y,1024,y+58),fill=(255,255,255) if k%2 else (244,247,252)); d.text((210,y+29),a,font=B(25),fill=(20,30,50),anchor='lm'); d.text((410,y+29),b,font=B(24),fill=(80,90,110),anchor='lm'); d.text((1000,y+29),'%d h %02d'%(R.randint(8,18),R.randint(0,59)),font=B(20),fill=(140,150,165),anchor='rm')
def code(d):
    d.rectangle((0,0,1024,512),fill=(22,25,32)); d.rectangle((0,0,60,512),fill=(30,34,43))
    y=18; r=0
    while y<500:
        d.text((44,y),str(r+1),font=B(18),fill=(90,98,112),anchor='rm'); x=80+R.randint(0,3)*36
        for _ in range(R.randint(1,5)): w=R.randint(30,150); d.rounded_rectangle((x,y-6,x+w,y+6),4,fill=R.choice([(198,120,221),(97,175,239),(152,195,121),(209,154,102),(171,178,191)])); x+=w+14
        y+=25; r+=1
def agenda(d):
    fen(d,'Semaine 51',(252,252,252),(120,60,130))
    for c,t in enumerate(['Lundi','Mardi','Mercredi','Jeudi','Vendredi']):
        x=c*204; d.line((x,40,x,512),fill=(220,220,224)); d.text((x+102,62),t,font=B(24),fill=(70,60,80),anchor='mm'); y=88
        while y<480:
            h=R.randint(36,90)
            if R.random()<.72: q=R.choice([(255,214,165),(202,232,255),(214,245,214),(245,208,222)]); d.rounded_rectangle((x+8,y,x+196,min(500,y+h)),8,fill=q); d.text((x+18,y+18),R.choice(['Point client','Café','Réunion','Audit','Déjeuner','Formation']),font=B(21),fill=(50,50,60),anchor='lm')
            y+=h+8
def verrou(d):
    for y in range(512): t=y/512; d.line((0,y,1024,y),fill=(int(18+30*t),int(38+44*t),int(72+60*t)))
    d.text((512,150),'18:42',font=B(120),fill=(240,244,250),anchor='mm'); d.text((512,238),'Session verrouillée',font=B(36),fill=(200,214,232),anchor='mm'); d.rounded_rectangle((332,300,692,352),10,fill=(240,244,250)); d.text((352,326),'•  •  •  •  •  •  •',font=B(30),fill=(60,70,90),anchor='lm')
def alarmes(d):
    fen(d,'Alarmes de Valmère : 412 abonnés',(10,20,26),(18,60,66),(160,240,220))
    for x in range(0,1024,64): d.line((x,40,x,512),fill=(18,40,46))
    for y in range(40,512,44): d.line((0,y,1024,y),fill=(18,40,46))
    d.line((0,330,300,300,620,360,1024,318),fill=(30,86,110),width=22)
    for k in range(70): x,y=R.randint(20,700),R.randint(60,500); c=(255,86,64) if k%17==0 else (90,235,170); q=9 if k%17==0 else 5; d.ellipse((x-q,y-q,x+q,y+q),fill=c)
    d.rectangle((740,40,1024,512),fill=(14,30,36))
    for k in range(11): d.text((760,72+k*40),'%s-%04d'%(R.choice(['VIL','BIJ','APT','BUR']),R.randint(1000,9999)),font=B(24),fill=(200,240,230),anchor='lm'); d.text((1006,72+k*40),'alerte' if k==3 else 'actif',font=B(22),fill=(255,86,64) if k==3 else (90,235,170),anchor='rm')
def ondes(d):
    fen(d,'Relais radio : secteur centre',(8,12,24),(26,42,86),(190,210,255))
    for k in range(4):
        y=100+k*104; d.rectangle((20,y-44,760,y+44),outline=(36,52,92)); p=[(20+i,y+math.sin(i*.03*(k+1)+k)*22*math.sin(i*.007+k)+R.uniform(-6,6)) for i in range(0,741,4)]; d.line(p,fill=[(90,190,255),(255,190,80),(120,240,160),(255,110,130)][k],width=3)
        d.text((784,y),'%.3f MHz'%(R.uniform(380,400)),font=B(34),fill=(225,234,255),anchor='lm')
def bourse(d):
    fen(d,'Crédit Valmère : salle des marchés',(14,14,18),(120,24,34)); y=300; p=[]
    for i in range(0,1000,14):
        o=y; y=max(100,min(450,y+R.uniform(-26,24))); c=(80,210,130) if y<o else (235,80,80); d.rectangle((14+i,min(o,y),23+i,max(o,y)+2),fill=c); d.line((18+i,min(o,y)-12,18+i,max(o,y)+12),fill=c,width=2); p.append((18+i,y-30))
    d.line(p,fill=(230,190,100),width=4)
for i,f in enumerate([tableur,courrier,code,agenda,verrou,alarmes,ondes,bourse]): case(i,f)
os.makedirs('assets/tex',exist_ok=True)
for o in ('assets/tex/','godot/assets/tex/'): im.save(o+'bureaux.webp',quality=88)
im.save('/tmp/cap/b0/bureaux.png')
