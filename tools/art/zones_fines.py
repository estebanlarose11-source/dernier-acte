# Affine les zones (haut, bas, peau) des modèles dont la garde-robe découpe les vêtements : bords de manches et bas de pantalon suivis sur l'image elle-même, taches retirées.
# Écrit aussi data/peaux.json : la couleur moyenne des mains, pour que des bras venus d'un autre modèle aient la peau du joueur. Usage : python3 tools/art/zones_fines.py
import re,json,os,sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd
from concurrent.futures import ProcessPoolExecutor
R='godot/'; P=R+'assets/persos/'
def lin(c): return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
# corrections à la main : (gauche, haut, droite, bas, zone), en part de la moitié gauche de l'image ; 1 haut, 2 bas, 3 peau
FIXE={'Business_Female_03':[(0,.505,.32,.71,2),(.70,.505,1,.71,2),(0,.73,.3,.98,3),(.70,.73,1,.98,3)],'Female_Adult_15':[(.33,.28,.67,1,1),(0,.725,.32,.86,3),(.70,.725,1,.86,3)]}
def un(m):
    f=P+'zones/%s.png'%m; z=np.asarray(Image.open(f).convert('RGBA')).astype(float)/255; W,H=1024,512
    z=np.stack([np.asarray(Image.fromarray(np.uint8(z[...,i]*255)).resize((W,H),Image.BILINEAR),float)/255 for i in range(4)],-1)
    c=lin(np.asarray(Image.open(P+'%s_%s_c.webp'%(m,m)).convert('RGB').resize((W,H),Image.BOX)).astype(float)/255); q=np.sqrt(c)
    lab=np.zeros((H,W),int); lab[z[...,0]>.5]=1; lab[z[...,1]>.5]=2; lab[z[...,2]>.5]=3
    Y=np.arange(H)[:,None]; X=np.arange(W)[None]; plein=c.sum(-1)>.0006
    for x0,y0,x1,y1,v in FIXE.get(m,[]): lab[(X>=x0*W/2)&(X<x1*W/2)&(Y>=y0*H)&(Y<y1*H)&plein]=v
    chair=(c[...,0]>c[...,1]*1.08)&(c[...,1]>c[...,2]*1.02)&(c[...,0]>.03); mains=chair&(lab==3)&(Y>H*.86)&(X<W*.5); peau=np.median(c[mains],0) if mains.sum()>200 else None
    elle=chair&(lab==3)&(Y<H*.27)&(X<W*.5); bras=peau is not None
    if not bras and elle.sum()>200: peau=np.median(c[elle],0)     # l'image des femmes est rangée autrement : manches et mains sont déjà des morceaux à part
    if bras:                                 # manches : une ligne par colonne, entre le tissu et la peau
        sk=np.exp(-((q-np.sqrt(peau))**2).sum(-1)/(2*.10**2)); d=np.where(plein,.45-sk,0.)
        k,n=nd.label((lab==1)|(lab==3))
        for i,s in enumerate(nd.find_objects(k),1):
            x0,x1=s[1].start,s[1].stop; y0=s[0].start
            if (x0+x1)/2>W*.5 or x1-x0<50 or not W*.0<(x0+x1)/2<W*.5: continue
            if y0<H*.35 or y0>H*.70: continue            # les bras commencent là
            M=k==i; y1=H if (lab[int(H*.86):,x0:x1]==3).any() else s[0].stop
            col=np.arange(x0+4,x1-4); cs=np.cumsum(d[y0:y1,x0+4:x1-4],0); r=y0+np.argmax(cs,0)+1.; larg=M[y0:y1,x0+4:x1-4].sum(0); bon=larg>40
            if bon.sum()<20: continue
            r=np.interp(col,col[bon],r[bon]); m0=np.median(r); r=np.where(abs(r-m0)>22,m0,r); r=nd.gaussian_filter1d(nd.median_filter(r,31,mode='nearest'),8,mode='nearest')
            rr=np.interp(np.arange(W),col,r); zone=(X>=x0-3)&(X<x1+3)&(Y>=y0-3)&(Y<y1)&((lab==1)|(lab==3)|(plein&(lab==0)&(abs(Y-rr)<26)&nd.binary_dilation(M,iterations=5)))
            lab[zone]=np.where((Y<rr)&np.ones((1,W),bool),1,3)[zone]
    trou=(lab==0)&nd.binary_closing(lab>0,iterations=2); lab=np.where(trou,nd.maximum_filter(lab,5),lab)
    o=np.stack([nd.gaussian_filter((lab==i).astype(float),.8) for i in (1,2,3)]+[z[...,3]],-1); Image.fromarray(np.uint8(np.clip(o,0,1)*255+.5)).save(f)
    tout=chair&(lab==3)&(X<W*.5); b2=np.median(c[tout],0) if tout.sum()>200 else peau
    return m,None if peau is None else [round(float(x),4) for x in [*peau,*b2]]
if __name__=='__main__':
    src=open(R+'scripts/habits.gd').read()+open(R+'scripts/allure.gd').read(); L=sorted(set(re.findall(r'(?:(?:Business|Medical|Military|Pilot|Sports|Construction|Delivery|Security)_(?:Male|Female)|(?:Male|Female)_Adult)_\d\d',src))); L=[m for m in L if os.path.exists(P+'zones/%s.png'%m)]
    with ProcessPoolExecutor(4) as e: r=dict(e.map(un,L))
    json.dump({k:v for k,v in r.items() if v},open(R+'data/peaux.json','w'),separators=(',',':')); print(len(L),[k for k in r if not r[k]])
