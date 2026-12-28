#!/usr/bin/env python3
# La voiturette du golf (deux places, toit, deux sacs de clubs à l'arrière), faite maison au format des autres voitures (voir twingo2.py).
# Usage : python3 -W ignore tools/art/voiturette.py && python3 tools/art/profils.py
import sys,json,os; sys.path.insert(0,os.path.dirname(__file__)); import numpy as np, twingo2 as T
from twingo2 import ajoute,boite,tour,facettes,norme,lisse
RAY=.225; AV,AR=.80,-.80; CEN=[(s*.50,RAY,z) for z in (AV,AR) for s in (1,-1)]
CREME=(.86,.84,.78); NOIR=(.05,.05,.055); BEIGE=(.62,.50,.36); GRIS=(.30,.31,.32); CH=(.72,.73,.75); VERT=(.05,.20,.12)
M=[]
def b(c,t,col,g,R=np.eye(3)): P,N=boite(np.array(c,float),np.array(t,float),R); ajoute(P,N,col,g,None,False,M)
def rx(a): c,s=np.cos(a),np.sin(a); return np.array([[1,0,0],[0,c,-s],[0,s,c]])
def rz(a): c,s=np.cos(a),np.sin(a); return np.array([[c,-s,0],[s,c,0],[0,0,1]])
def cyl(a,z,r,col,g,n=14,r2=None):   # un tube du point a au point z
    a,z=np.array(a,float),np.array(z,float); d=z-a; L=np.linalg.norm(d); d/=L; P,N=tour([(0,0),(0,r),(L,r if r2 is None else r2),(L,0)],n); u=np.cross(d,[0,1,0] if abs(d[1])<.9 else [1,0,0]); u/=np.linalg.norm(u); w=np.cross(d,u); R=np.stack([d,u,w],1); P=P@R.T+a; N=N@R.T
    f=np.cross(P[1::3]-P[::3],P[2::3]-P[::3]); m=(f*N[::3]).sum(1)<0; i=np.arange(len(P)).reshape(-1,3); i[m]=i[m][:,::-1]; i=i.ravel(); ajoute(P[i],N[i],col,g,None,False,M)
def loft(coupes,col,g):   # une peau tendue sur des coupes (x, y) à des z croissants, normales lissées
    S=np.array([[(x,y,z) for x,y in c] for z,c in coupes],float); n,m=S.shape[:2]; V=S.reshape(-1,3); F=[]
    for i in range(n-1):
        for j in range(m): a,b_,c,d=i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j; F+=[(a,b_,c),(a,c,d)]
    F=np.array(F); f=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); ce=V.mean(0)
    if ((f*(V[F].mean(1)-[0,ce[1],0]*np.array([1,1,1])-[0,0,0])[:, :])[:,:2].sum()<0): F=F[:,::-1]; f=-f
    N=np.zeros_like(V)
    for k in range(3): np.add.at(N,F[:,k],f)
    N=norme(N); P=V[F].reshape(-1,3); fn=norme(f); nn=N[F]; ok=(nn*fn[:,None]).sum(-1,keepdims=True)>.6; nn=np.where(ok,nn,fn[:,None]); ajoute(P,nn.reshape(-1,3),col,g,None,False,M)
    for i,s in ((0,-1),(n-1,1)):
        c=S[i].mean(0); q=[]
        for j in range(m): t=[c,S[i][j],S[i][(j+1)%m]]; k=np.cross(t[1]-t[0],t[2]-t[0])[2]; q+=t if k*s>0 else [t[0],t[2],t[1]]
        ajoute(q,[(0,0,s)]*len(q),col,g,None,False,M)
def arrondi(w,y0,y1,k=.10): return lisse([(-w,y0),(w,y0),(w,y1-k*.2),(w-k*.2,y1),(-w+k*.2,y1),(-w,y1-k*.2)],3)
# le plancher et le châssis
b((0,.27,.06),(1.06,.07,1.90),NOIR,.8); b((0,.315,.36),(1.04,.025,.62),GRIS,.8)
for i in range(7): b((0,.331,.12+i*.08),(.96,.008,.02),NOIR,.8)
# le nez : capot rond, pare-chocs, phares
loft([(.60,arrondi(.55,.26,.80)),(.70,arrondi(.56,.26,.80)),(.86,arrondi(.55,.30,.74)),(1.02,arrondi(.51,.32,.64)),(1.14,arrondi(.43,.34,.54)),(1.19,arrondi(.34,.36,.48))],CREME,1.)
for s in (1,-1):
    cyl((s*.34,.55,1.04),(s*.34,.545,1.135),.062,NOIR,.8,20); cyl((s*.34,.545,1.12),(s*.34,.545,1.142),.050,(.95,.96,1.),.2,20)
    b((s*.565,.47,.80),(.03,.05,.52),NOIR,.8)
b((0,.36,1.17),(.92,.09,.07),NOIR,.8); b((0,.80,.66),(1.02,.05,.20),NOIR,.8,rx(-.25)); b((0,.46,1.175),(.16,.07,.03),VERT,.8)
# le volant
cyl((-.0+.27,.60,.60),(.27,.90,.40),.018,NOIR,.8); a=np.linspace(0,2*np.pi,25); d=np.array([0,.30,-.20]); d/=np.linalg.norm(d); u=np.array([1.,0,0]); w=np.cross(d,u)
for i in range(24): p=[np.array([.27,.905,.397])+.165*(np.cos(t)*u+np.sin(t)*w) for t in (a[i],a[i+1])]; cyl(p[0],p[1],.014,NOIR,.8,8)
for t in (0,2.1,4.2): cyl((.27,.90,.40),np.array([.27,.905,.397])+.16*(np.cos(t+.5)*u+np.sin(t+.5)*w),.010,GRIS,.8,6)
# l'arrière et la banquette
loft([(-1.06,arrondi(.50,.30,.62)),(-.98,arrondi(.54,.28,.68)),(-.60,arrondi(.55,.28,.70)),(-.10,arrondi(.55,.28,.68)),(-.04,arrondi(.54,.30,.64))],CREME,1.)
for x in (-.27,.27):
    loft([(-.52,lisse([(x-.25,.68),(x+.25,.68),(x+.25,.80),(x-.25,.80)],3)),(-.30,lisse([(x-.25,.68),(x+.25,.68),(x+.25,.81),(x-.25,.81)],3)),(-.02,lisse([(x-.24,.67),(x+.24,.67),(x+.24,.79),(x-.24,.79)],3))],BEIGE,.8)
    b((x,1.02,-.55),(.48,.40,.09),BEIGE,.8,rx(-.12)); b((x,1.02,-.50),(.36,.02,.02),(.45,.35,.25),.8,rx(-.12))
for s in (1,-1): cyl((s*.53,.70,-.10),(s*.53,.92,-.14),.016,NOIR,.8); cyl((s*.53,.92,-.14),(s*.53,.92,-.50),.022,NOIR,.8)
# montants, toit, pare-brise
for s in (1,-1): cyl((s*.50,.72,.70),(s*.50,1.80,.42),.018,NOIR,.8); cyl((s*.50,.60,-.70),(s*.50,1.80,-.78),.018,NOIR,.8)
loft([(-.98,arrondi(.50,1.80,1.83,.03)),(-.92,arrondi(.58,1.79,1.86,.05)),(-.20,arrondi(.60,1.79,1.89,.05)),(.52,arrondi(.58,1.79,1.86,.05)),(.60,arrondi(.50,1.80,1.83,.03))],CREME,1.)
b((0,1.26,.565),(.98,1.02,.012),(.5,.55,.58),.4,rx(-.255)); b((0,1.27,.572),(1.0,.025,.02),NOIR,.8,rx(-.255))
# les deux sacs de clubs et leur panier
b((0,.50,-1.10),(1.0,.05,.26),NOIR,.8); b((0,1.10,-.97),(1.0,.04,.04),NOIR,.8)
for x,c in ((-.24,VERT),(.24,(.12,.12,.14))):
    cyl((x,.52,-1.13),(x,1.30,-1.03),.125,c,.8,20,.135); cyl((x,1.29,-1.031),(x,1.35,-1.024),.142,(.80,.78,.72),.8,20); b((x,.78,-1.23),(.17,.30,.08),c,.8,rx(-.12))
    for i in range(6): t=i*1.05; e=np.array([x+.075*np.cos(t),1.30,-1.03+.075*np.sin(t)]); z=e+[.02*np.cos(t),.26+.05*(i%3),.02]; cyl(e,z,.007,CH,.6,6); (b(z,(.05,.07,.09),NOIR,.8) if i%3==0 else b(z,(.022,.06,.075),CH,.6))
for s in (1,-1): b((s*.40,.56,-1.055),(.12,.06,.03),(.55,.01,.01),0.)
def roue(s):
    L=[]; e=.075; P,N=tour([(-e,.12),(-e,.20),(-e*.7,RAY),(e*.7,RAY),(e,.20),(e,.12)],32); ajoute(P,N,(.05,.05,.052),.8,None,False,L)
    P,N=tour([(e*.95,.125),(e*.6,.10),(e*.6,.045),(e*1.05,.04),(e*1.05,0)],24); ajoute(P,N,(.80,.80,.80),.6,None,False,L); P,N=tour([(-e*.9,.12),(-e*.9,0)],16); ajoute(P,N,NOIR,.8,None,False,L)
    if s<0: L=[(P*[-1,1,1],N*[-1,1,1],U,C,i) for P,N,U,C,i in L]
    R=[]
    for P,N,U,C,i in L: f=np.cross(P[1::3]-P[::3],P[2::3]-P[::3]); m=(f*N[::3]).sum(1)<0; k=np.arange(len(P)).reshape(-1,3); k[m]=k[m][:,::-1]; k=k.ravel(); R.append((P[k],N[k],U[k],C[k],i))
    return R
x=dict(peinture=list(CREME),taille=[1.20,1.89,2.46],roues=4,jantes='',centres=[list(c) for c in CEN],rayon=RAY)
T.ecrire([('caisse',(0,0,0),M)]+[('r%d'%i,CEN[i],roue(1 if i%2==0 else -1)) for i in range(4)],'voiturette',x)
F='godot/data/ville_autos.json'; J=json.load(open(F)); J['voiturette']=x; json.dump(J,open(F,'w'),ensure_ascii=False,separators=(',',':'))
