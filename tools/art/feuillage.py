"""Feuillage des arbres : de vraies feuilles photographiées, rangées sur de petites branches. python3 -I tools/art/feuillage.py <dossier des LeafSet d'ambientCG (CC0)> <écorces Poly Haven (CC0)>
-> godot/assets/tex/rue_feuilles.webp (carte de feuillage, transparente), ecorce.webp, ecorce_n.webp"""
import sys,glob,math,random
from PIL import Image,ImageDraw,ImageFilter,ImageEnhance
R='/home/user/dernier-acte/godot/assets/tex/'; random.seed(4); N=2048
def feuilles(n,e):
    d=glob.glob('%s/%s/*_Color.jpg'%(sys.argv[1],n))[0]; c=Image.open(d).convert('RGB'); a=Image.open(d.replace('_Color','_Opacity')).convert('L'); m=a.resize((64,64)).point(lambda v:255*(v>60)); o=[]
    P=m.load(); vu=set()
    for y in range(64):
        for x in range(64):
            if P[x,y] and (x,y) not in vu:
                f=[(x,y)]; vu.add((x,y)); b=[x,y,x,y]
                while f:
                    i,j=f.pop(); b=[min(b[0],i),min(b[1],j),max(b[2],i),max(b[3],j)]
                    for u,v in((i+1,j),(i-1,j),(i,j+1),(i,j-1)):
                        if 0<=u<64 and 0<=v<64 and P[u,v] and (u,v) not in vu: vu.add((u,v)); f.append((u,v))
                if b[2]-b[0]<6: continue
                k=c.size[0]/64; q=[int((b[0]-1)*k),int((b[1]-1)*k),int((b[2]+2)*k),int((b[3]+2)*k)]; i=c.crop(q); i.putalpha(a.crop(q)); s=e/max(i.size); o.append(i.resize((int(i.size[0]*s),int(i.size[1]*s)),Image.LANCZOS))
    return o
F=feuilles('010',190)
S=Image.new('RGBA',(N,N),(0,0,0,0)); D=ImageDraw.Draw(S); C=N/2; L=[]
def tige(x,y,a,l,w,n):
    X,Y=x,y
    for k in range(int(l/24)):
        a+=random.gauss(0,.07); X2=X+math.cos(a)*24; Y2=Y+math.sin(a)*24
        if math.hypot(X2-C,Y2-C)>N*.42: break
        D.line((X,Y,X2,Y2),fill=(74,60,42,255),width=max(3,int(w*(1-k*24/l*.6)))); X,Y=X2,Y2
        if k%2==0 and math.hypot(X-C,Y-C)>N*.07: s=1 if k%4 else -1; L.append((X,Y,a+s*random.uniform(.5,1.2)))
        if n and k%6==4: tige(X,Y,a+random.choice((-1,1))*random.uniform(.5,.95),l*.55,w*.6,n-1)
    L.append((X,Y,a))
for k in range(9): tige(C,C,k/9*math.tau+random.uniform(-.25,.25),N*.43,13,1)
random.shuffle(L); print(len(L),'feuilles')
for i,(x,y,a) in enumerate(L):
    f=random.choice(F); e=random.uniform(.62,1.08); f=f.resize((int(f.size[0]*e),int(f.size[1]*e)),Image.LANCZOS); lu=.50+.62*i/len(L)+random.uniform(-.08,.08)
    b=f.getchannel('A'); f=ImageEnhance.Brightness(f.convert('RGB')).enhance(lu); f=ImageEnhance.Color(f).enhance(random.uniform(.72,.95)); f.putalpha(b); w,h=f.size
    g=Image.new('RGBA',(h*2+8,h*2+8),(0,0,0,0)); g.paste(f,(h+4-w//2,4)); g=g.rotate(-math.degrees(a)-90,Image.BICUBIC); S.alpha_composite(g,(max(0,min(N-g.size[0],int(x-g.size[0]/2))),max(0,min(N-g.size[1],int(y-g.size[1]/2)))))
S=S.resize((1024,1024),Image.LANCZOS); A=S.getchannel('A'); fond=S.convert('RGB').filter(ImageFilter.GaussianBlur(1)); z=Image.new('RGB',S.size,(58,74,28))
P=S.convert('RGBa').resize((128,128),Image.BOX).convert('RGBA').resize((1024,1024)); z.paste(P.convert('RGB'),(0,0),P.getchannel('A').point(lambda v:255*(v>8))); z.paste(S.convert('RGB'),(0,0),A.point(lambda v:255*(v>40))); z.putalpha(A); z.save(R+'rue_feuilles.webp',quality=90,exact=True)
Image.open(sys.argv[2]+'/bark_platanus_c.jpg').resize((512,512),Image.LANCZOS).save(R+'ecorce.webp',quality=86); Image.open(sys.argv[2]+'/bark_platanus_n.jpg').resize((512,512),Image.LANCZOS).save(R+'ecorce_n.webp',quality=88)
