#!/usr/bin/env python3
# Images du casino : symboles et affiches des machines à sous de SpinBet (le site du propriétaire, dépôt lu et jamais modifié), cartes à jouer, tapis et roulette dessinés ici.
# → godot/assets/casino/*.webp. Usage : python3 tools/art/casino.py [dossier de bling-casino]
import sys,os,re,json,math
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageEnhance
from fontTools.ttLib import TTFont
SRC=(sys.argv[1] if len(sys.argv)>1 else '/home/user/estebanlarose11-source/bling-casino')+'/assets/games/'; OUT='godot/assets/casino/'; os.makedirs(OUT,exist_ok=True)
T='/tmp/polices_casino'; os.makedirs(T,exist_ok=True); P={}
for k,f in dict(b='bodoni-moda-latin-700-normal',i='bodoni-moda-latin-500-italic',s='barlow-semi-condensed-latin-700-normal').items():
    P[k]=f'{T}/{k}.ttf'; t=TTFont(f'godot/assets/polices/{f}.woff2'); t.flavor=None; t.save(P[k])
F=lambda k,n: ImageFont.truetype(P[k] if k in P else '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',n)
# ── les machines : une planche de 5 × 4 cases par machine (symboles dans l'ordre, puis joker, bonus, pièce, pierre), et l'affiche
gd=open('godot/scripts/machines.gd').read(); C=192
for m in re.finditer(r'^\t"(\w+)": \{"n".*$',gd,re.M):
    k=m[1]; L=m[0]; n=len(json.loads('['+re.search(r'"w": \[(.*?)\]',L)[1]+']')); sy=re.search(r'"sym": \[(.*?)\]',L); sy=json.loads('['+sy[1]+']') if sy else [f's{i}' for i in range(n)]
    im=json.loads('['+re.search(r'"img": \[(.*?)\]',L)[1]+']'); A=Image.new('RGBA',(C*5,C*4))
    for i,f in enumerate(sy+im+(['stone'] if '"vide"' in L else [])):
        if not f: continue
        p=SRC+f'{k}/{f}.webp'
        if f=='orb' and not os.path.exists(p): print('manque',p); continue
        q=Image.open(p).convert('RGBA'); s=(C-10)/max(q.size); q=q.resize((max(1,round(q.width*s)),max(1,round(q.height*s))),Image.LANCZOS); A.alpha_composite(q,((i%5)*C+(C-q.width)//2,(i//5)*C+(C-q.height)//2))
    A.save(OUT+f'{k}.webp',quality=88)
    c=SRC+f'{k}/cover.webp'
    if os.path.exists(c): q=Image.open(c).convert('RGB')
    else:   # Les Pirates n'ont pas d'affiche : le pirate devant sa mer
        q=Image.open(SRC+f'{k}/bg.webp').convert('RGB'); w=q.height*3//4; q=q.crop(((q.width-w)//2,0,(q.width+w)//2,q.height)).resize((600,800)); s=Image.open(SRC+f'{k}/s6.webp').convert('RGBA'); s=s.resize((580,580*s.height//s.width),Image.LANCZOS); q.paste(s,(10,190),s)
    w,h=q.size; r=3/4; q=q.crop(((w-min(w,int(h*r)))//2,0,(w+min(w,int(h*r)))//2,h)).resize((384,512),Image.LANCZOS); q.save(OUT+f'{k}_aff.webp',quality=86)
    b=q.resize((1024,1365)).crop((0,260,1024,1028)).filter(ImageFilter.GaussianBlur(9)); ImageEnhance.Brightness(b).enhance(.42).resize((512,384)).save(OUT+f'{k}_fond.webp',quality=80)
# ── les cartes : 13 colonnes (2 … As), 4 rangées (pique, cœur, trèfle, carreau), une cinquième pour le dos
w,h=150,210; S=2; A=Image.new('RGBA',(13*w*S,5*h*S)); R=['2','3','4','5','6','7','8','9','10','V','D','R','A']; CO='♠♥♣♦'
PT={1:[(0,0)],2:[(0,-1),(0,1)],3:[(0,-1),(0,0),(0,1)],4:[(-1,-1),(1,-1),(-1,1),(1,1)]}; PT[5]=PT[4]+[(0,0)]; PT[6]=PT[4]+[(-1,0),(1,0)]; PT[7]=PT[6]+[(0,-.5)]; PT[8]=PT[7]+[(0,.5)]
Q=[(x,y) for x in(-1,1) for y in(-1,-.33,.33,1)]; PT[9]=Q+[(0,0)]; PT[10]=Q+[(0,-.66),(0,.66)]
def signe(d,x,y,t,c,col,ret=False,cible=None):
    f=F('d',t); g=Image.new('RGBA',(t*2,t*2)); ImageDraw.Draw(g).text((t,t),c,font=f,fill=col,anchor='mm'); g=g.rotate(180) if ret else g; cible.alpha_composite(g,(int(x-t),int(y-t)))
for r in range(4):
    col=(176,20,28,255) if r in(1,3) else (20,20,26,255)
    for v in range(13):
        K=Image.new('RGBA',(w*S,h*S)); d=ImageDraw.Draw(K); d.rounded_rectangle((3,3,w*S-4,h*S-4),22,fill=(250,248,242,255),outline=(190,184,172,255),width=2)
        E=Image.new('RGBA',(w*S,h*S)); e=ImageDraw.Draw(E); e.text((35,40),R[v],font=F('s',52),fill=col,anchor='mm'); signe(e,35,88,42,CO[r],col,cible=E); K.alpha_composite(E); K.alpha_composite(E.rotate(180))
        cx,cy=w*S/2,h*S/2
        if v<9 or v==12:
            n=v+2 if v<9 else 1
            for a,b in PT[n]: signe(d,cx+a*54,cy+b*126,150 if n==1 else 66,CO[r],col,b>0,K)
        else:   # figures : une couronne, une grande lettre et un cadre, tête-bêche
            d.rounded_rectangle((66,52,w*S-66,h*S-52),10,fill=(243,232,205,255),outline=(190,150,60,255),width=4)
            H=Image.new('RGBA',(w*S,h*S)); q=ImageDraw.Draw(H); o=(196,150,44,255); x,y=cx,112; m=[34,40,46][v-9]
            q.polygon([(x-m,y+20),(x-m-4,y-14),(x-m/2,y+4),(x,y-28),(x+m/2,y+4),(x+m+4,y-14),(x+m,y+20)],fill=o,outline=(120,84,16,255))
            for a in(-m-4,0,m+4): q.ellipse((x+a-6,y-(34 if a==0 else 20)-6,x+a+6,y-(34 if a==0 else 20)+6),fill=col)
            q.text((x,y+58),R[v],font=F('b',74),fill=col,anchor='mm'); K.alpha_composite(H); K.alpha_composite(H.rotate(180)); d=ImageDraw.Draw(K); d.line((70,cy,w*S-70,cy),fill=(190,150,60,255),width=3)
        A.paste(K,(v*w*S,r*h*S))
K=Image.new('RGBA',(w*S,h*S)); d=ImageDraw.Draw(K); d.rounded_rectangle((3,3,w*S-4,h*S-4),22,fill=(250,248,242,255)); d.rounded_rectangle((16,16,w*S-17,h*S-17),14,fill=(110,16,30,255)); M=Image.new('L',(w*S,h*S)); q=ImageDraw.Draw(M)
for i in range(-30,50): q.line((i*18,0,i*18+h*S,h*S),fill=70,width=2); q.line((i*18,h*S,i*18+h*S,0),fill=70,width=2)
z=Image.new('L',(w*S,h*S)); ImageDraw.Draw(z).rounded_rectangle((22,22,w*S-23,h*S-23),10,fill=255); K.paste((222,178,90,255),(0,0),Image.composite(M,Image.new('L',M.size),z)); d.ellipse((w*S/2-44,h*S/2-44,w*S/2+44,h*S/2+44),fill=(110,16,30,255),outline=(222,178,90,255),width=4); d.text((w*S/2,h*S/2),'L',font=F('b',58),fill=(222,178,90,255),anchor='mm')
A.paste(K,(0,4*h*S)); A.resize((13*w,5*h),Image.LANCZOS).save(OUT+'cartes.webp',quality=92)
# ── les tapis
from PIL import ImageChops
import random; random.seed(4)
def feutre(W,H,c):
    im=Image.new('RGB',(W,H),c); n=Image.effect_noise((W,H),26).convert('L'); return ImageChops.multiply(im,Image.merge('RGB',[n.point(lambda v:min(255,int(205+(v-128)*.55)))]*3))
OR=(226,188,104); BL=(240,236,224)
def arc(im,t,cx,cy,r,a0,a1,f,c):   # texte en arc
    for i,ch in enumerate(t):
        a=a0+(a1-a0)*i/(len(t)-1); g=Image.new('RGBA',(f.size*3,)*2); ImageDraw.Draw(g).text((f.size*1.5,)*2,ch,font=f,fill=c,anchor='mm'); g=g.rotate(-(a-90)*-1 if False else 90-a,resample=Image.BICUBIC); im.paste(g,(int(cx+r*math.cos(math.radians(a))-f.size*1.5),int(cy+r*math.sin(math.radians(a))-f.size*1.5)),g)
# blackjack : 2,2 × 1,24 m, le croupier en haut
W,H=1408,794; im=feutre(W,H,(20,92,62)); d=ImageDraw.Draw(im); cx=W/2
arc(im,'LE BLACKJACK PAIE 3 POUR 2',cx,-330,760,113,67,F('b',46),OR); arc(im,'Le croupier tire jusqu’à 16 et reste à 17',cx,-330,830,108,72,F('i',30),BL)
for r in (712,868): d.arc((cx-r,-330-r,cx+r,-330+r),62,118,fill=OR,width=4)
for i in range(5):
    a=math.radians(90+(i-2)*16); x,y=cx+math.cos(a)*1010,-330+math.sin(a)*1010
    if 0<x<W: d.ellipse((x-62,y-62,x+62,y+62),outline=OR,width=5); d.ellipse((x-52,y-52,x+52,y+52),outline=OR,width=2)
im.save(OUT+'tapis_bj.webp',quality=88)
# poker : 2,6 × 1,4 m
W,H=1664,896; im=feutre(W,H,(24,44,92)); d=ImageDraw.Draw(im); d.rounded_rectangle((150,140,W-150,H-140),310,outline=OR,width=5); d.rounded_rectangle((166,156,W-166,H-156),296,outline=OR,width=2)
for i in range(5): x=W/2+(i-2)*132; d.rounded_rectangle((x-54,H/2-76,x+54,H/2+76),12,outline=(150,164,205),width=3)
d.text((W/2,H/2-168),'LE CASINO DU LAC',font=F('b',50),fill=OR,anchor='mm'); d.text((W/2,H/2+158),'Texas Hold’em',font=F('i',44),fill=BL,anchor='mm'); im.save(OUT+'tapis_poker.webp',quality=88)
# roulette : 14 × 5 cases de 100 px ; la colonne 0 est le zéro. Le jeu lit la case sous la souris (JeuRoulette)
W,H=1400,520; im=feutre(W,H,(18,88,58)); d=ImageDraw.Draw(im); RO={1,3,5,7,9,12,14,16,18,19,21,23,25,27,30,32,34,36}; RG=(172,24,30); NO=(22,22,26)
def case(x,y,l,h,t,c=None,z=44):
    d.rectangle((x+2,y+2,x+l-2,y+h-2),fill=c,outline=BL,width=3)
    if t: d.text((x+l/2,y+h/2),t,font=F('s',z),fill=BL,anchor='mm')
case(0,10,100,300,'0',(18,120,60),70)
for n in range(1,37): case(100+(n-1)//3*100,10+(2-(n-1)%3)*100,100,100,str(n),RG if n in RO else NO,56)
for i in range(3): case(1300,10+i*100,100,100,'2 à 1',None,34); case(100+i*400,310,400,100,['1re DOUZAINE','2e DOUZAINE','3e DOUZAINE'][i])
for i,t in enumerate(['1 à 18','PAIR','','','IMPAIR','19 à 36']): case(100+i*200,410,200,100,t,[None,None,RG,NO,None,None][i])
im.save(OUT+'tapis_roulette.webp',quality=90)
# le cylindre vu de dessus : 37 cases
O=[0,32,15,19,4,21,2,25,17,34,6,27,13,36,11,30,8,23,10,5,24,16,33,1,20,14,31,9,22,18,29,7,28,12,35,3,26]; N=1024; im=Image.new('RGBA',(N*2,N*2)); d=ImageDraw.Draw(im); c=N
d.ellipse((4,4,2*N-4,2*N-4),fill=(74,38,18,255)); d.ellipse((30,30,2*N-30,2*N-30),fill=(196,152,66,255)); R0=N-46
for i,n in enumerate(O):
    a=i*360/37-90-180/37; co=(18,120,60,255) if n==0 else ((168,22,28,255) if n in RO else (20,20,24,255)); d.pieslice((c-R0,c-R0,c+R0,c+R0),a,a+360/37,fill=co,outline=(214,176,96,255),width=5)
R1=N*.66; d.ellipse((c-R1,c-R1,c+R1,c+R1),outline=(214,176,96,255),width=10)
for i,n in enumerate(O):
    a=i*360/37; g=Image.new('RGBA',(200,200)); ImageDraw.Draw(g).text((100,100),str(n),font=F('s',104),fill=BL,anchor='mm'); g=g.rotate(-a,resample=Image.BICUBIC); r=N*.82; im.alpha_composite(g,(int(c+r*math.sin(math.radians(a))-100),int(c-r*math.cos(math.radians(a))-100)))
R2=N*.46; d=ImageDraw.Draw(im); d.ellipse((c-R2,c-R2,c+R2,c+R2),fill=(92,48,24,255),outline=(214,176,96,255),width=12)
for i in range(8): a=math.radians(i*45); d.line((c+math.cos(a)*R2*.2,c+math.sin(a)*R2*.2,c+math.cos(a)*R2,c+math.sin(a)*R2),fill=(150,96,44,255),width=6)
im.resize((N,N),Image.LANCZOS).save(OUT+'cylindre.webp',quality=92)
# ── la moquette de la salle : grenat, éventails dorés ; elle se répète
W=512; S=2; im=Image.new('RGB',(W*S,W*S),(92,14,26)); d=ImageDraw.Draw(im); r=128*S
for j in range(-1,10):
    for i in range(-1,6):
        cx=i*r*2+(r if j%2 else 0); cy=j*r//1*1
        cy=j*r
        if cy>W*S+r: continue
        for k,(q,c) in enumerate([(1.0,(168,124,52)),(.965,(70,10,22)),(.78,(150,108,46)),(.755,(104,18,32)),(.55,(168,124,52)),(.525,(58,8,18)),(.28,(190,146,66)),(.25,(120,22,36))]): d.pieslice((cx-r*q,cy-r*q,cx+r*q,cy+r*q),180,360,fill=c)
n=Image.effect_noise((W*S,W*S),30).convert('L').point(lambda v:min(255,int(214+(v-128)*.5))); im=ImageChops.multiply(im,Image.merge('RGB',[n]*3)).resize((W,W),Image.LANCZOS); im.save(OUT+'moquette.webp',quality=88)
# ── la roue du jour : seize parts (Jetons.ROUE dans le même ordre)
LOTS=['500 €','1 000 €','UN VERRE','2 500 €','500 €','5 000 €','RIEN','1 000 €','10 000 €','500 €','UN VERRE','2 500 €','LA VOITURE','1 000 €','RIEN','25 000 €']; N=1024; im=Image.new('RGBA',(N,N)); d=ImageDraw.Draw(im); c=N/2; CL=[(122,18,34),(24,40,86),(18,86,58),(70,30,92)]
d.ellipse((2,2,N-2,N-2),fill=(196,152,66,255))
for i,t in enumerate(LOTS):
    a=i*22.5-90-11.25; f=(214,170,70) if 'VOIT' in t else CL[i%4]; d.pieslice((26,26,N-26,N-26),a,a+22.5,fill=f+(255,),outline=(226,188,104,255),width=5)
    g=Image.new('RGBA',(N,N)); ImageDraw.Draw(g).text((c+300,c),t,font=F('s',54 if len(t)<9 else 44),fill=(30,16,8,255) if 'VOIT' in t else BL+(255,),anchor='mm'); im.alpha_composite(g.rotate(-(a+11.25),resample=Image.BICUBIC))
d=ImageDraw.Draw(im); d.ellipse((c-92,c-92,c+92,c+92),fill=(196,152,66,255),outline=(120,84,30,255),width=8)
for i in range(16): a=math.radians(i*22.5-90+11.25); x,y=c+math.cos(a)*(c-14),c+math.sin(a)*(c-14); d.ellipse((x-9,y-9,x+9,y+9),fill=(255,240,200,255))
im.save(OUT+'roue.webp',quality=90)
