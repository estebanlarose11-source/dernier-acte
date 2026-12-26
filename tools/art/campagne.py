#!/usr/bin/env python3
# La campagne autour de Valmère : relief, routes, champs, forêts, mer. Écrit godot/data/campagne.json (routes, sites), campagne_h.bin (hauteurs),
# campagne_arbres.bin (x, z, taille, sorte) et godot/assets/ville/tex/campagne_sol.webp (couleur du sol). Usage : python3 tools/art/campagne.py
import numpy as np,json
from scipy.ndimage import gaussian_filter,zoom
from scipy.spatial import cKDTree
from PIL import Image
R=np.random.default_rng(77); PAS=8.0; NX,NZ=641,481; X0,Z0=-2560.0,-1920.0
def bruit(w,h,ech,oct=5):
    s=np.zeros((h,w)); a=1; t=0
    for o in range(oct):
        n=max(3,int(w/ech*2**o)); m=max(3,int(h/ech*2**o)); g=R.normal(size=(m+3,n+3)); z=zoom(g,((h+8)/(m),(w+8)/(n)),order=3)[4:4+h,4:4+w]; s+=a*z/z.std(); t+=a*a; a*=.5
    return s/np.sqrt(t)
x=X0+np.arange(NX)*PAS; z=Z0+np.arange(NZ)*PAS; X,Z=np.meshgrid(x,z); st=lambda a,b,v:(lambda k:k*k*(3-2*k))(np.clip((v-a)/(b-a),0,1))
VX,VN,VS=1092.,-558.,682.   # la ville : ±VX, de VN au nord à VS au sud
dville=lambda x,z:np.hypot(np.maximum(0,abs(x)-VX-44),np.maximum(0,np.maximum(VN-40-z,z-VS-40)))
dv=dville(X,Z)
def loin(a,b): # les endroits placés autour de l'ancienne ville s'écartent avec elle
    x_=a if abs(a)<=588 else np.sign(a)*(VX+(abs(a)-588)*1108/1612); z_=b if abs(b)<=372 else (VN-(-b-372)*.857 if b<0 else VS+(b-372)*.86); return (round(float(x_)),round(float(z_)))
H=st(10,420,dv)*(bruit(NX,NZ,150)*13+16+np.maximum(0,bruit(NX,NZ,260,3))*26*st(500,1400,dv))
SITES=dict(ferme=[-1810,-430,130,9.0],piste=[1800,-600,330,7.0],usine=[-150,1420,150,12.0],phare=[2190,-250,60,11.0],domaine=[-420,-1120,110,24.0],port=[2120,330,90,1.2],station=[-800,-72,38,0.6],casse=[760,930,75,8.0],hameau1=[210,-1050,90,18.0],hameau2=[-900,800,90,14.0],hameau3=[1090,650,90,10.0])
SITES={n:[*loin(a,b),r,h] for n,(a,b,r,h) in SITES.items()}; SITES['piste'][0]=1880; SITES['prison']=[-1410,330,95,8.0]
H=np.logaddexp(H/5,.6)*5*st(4,90,dv)
H=np.where(True,H+(-9-H)*st(2140,2330,X+bruit(NX,NZ,60)*18),H)          # la mer, à l'est
for c,r_,l in((-1700,-1500,420),(1200,1500,380)): d=np.hypot(X-c,Z-r_); H+=np.exp(-(d/l)**2)*70  # deux grandes collines
for n,(sx,sz,r,h) in SITES.items():
    d=np.hypot((X-sx)*(1 if n!='piste' else 1),(Z-sz)*(1 if n!='piste' else 2.6)); k=st(r,r+130,d); H=h+(H-h)*k
RO=dict(ouest=[(-590,-62),(-700,-62),(-860,-84),(-1040,-180),(-1250,-230),(-1480,-330),(-1690,-370),(-1760,-400)],
 est=[(590,-62),(720,-62),(900,-110),(1100,-240),(1330,-330),(1500,-430),(1560,-520)],
 sud=[(0,374),(0,480),(50,620),(160,800),(120,1000),(-40,1150),(-130,1260),(-150,1340)],
 ceinture_o=[(-1250,-230),(-1310,-80),(-1320,93),(-1300,260),(-1170,520),(-930,740),(-620,900),(-300,1040),(-40,1150)],
 ceinture_e=[(160,800),(420,890),(740,850),(1050,600),(1250,380),(1320,250),(1340,93),(1350,-80),(1330,-330)],
 nord=[(-1690,-370),(-1660,-620),(-1450,-860),(-1000,-1000),(-420,-1010),(200,-1000),(800,-930),(1250,-720),(1500,-430)],
 cote=[(1320,250),(1600,300),(1900,330),(2070,330)],phare=[(1560,-520),(1700,-430),(1900,-330),(2080,-270),(2150,-250)])
RO={n:[loin(*q) if q not in((-590,-62),(590,-62),(0,374)) else {(-590,-62):(-1094,-62),(590,-62):(1094,-62),(0,374):(0,684)}[q] for q in P] for n,P in RO.items()}
def cat(P):
    P=np.array(P,float); Q=np.vstack([2*P[0]-P[1],P,2*P[-1]-P[-2]]); o=[]
    for i in range(1,len(Q)-2):
        a,b,c,d=Q[i-1:i+3]; n=max(2,int(np.linalg.norm(c-b)/6))
        for t in np.arange(n)/n: o.append(.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3))
    o.append(P[-1]); return np.array(o)
def ech(A,px,pz):
    u=np.clip((px-X0)/PAS,0,NX-1.001); v=np.clip((pz-Z0)/PAS,0,NZ-1.001); i=u.astype(int); j=v.astype(int); f=u-i; g=v-j
    return (A[j,i]*(1-f)+A[j,i+1]*f)*(1-g)+(A[j+1,i]*(1-f)+A[j+1,i+1]*f)*g
routes={}; T=[]; noeuds={}
for n,P in RO.items():
    p=cat(P); y=ech(H,p[:,0],p[:,1]); po=abs(p[:,1]-93)<46 if n.startswith('ceinture') else np.zeros(len(p),bool)
    y=np.maximum(y,.6*st(0,60,np.maximum(0,dville(p[:,0],p[:,1])+20))); y[abs(p[:,1]-93)<75 if n.startswith('ceinture') else np.zeros(len(p),bool)]=2.4
    y=np.pad(y,30,mode='edge'); y=gaussian_filter(y,9)[30:-30]
    for e,s in((0,1),(-1,-1)):
        k=tuple(P[e]); v=noeuds.setdefault(k,0.02 if (abs(k[0])<=1094 and -560<=k[1]<=684) else y[e]); m=np.arange(len(y)) if e==0 else np.arange(len(y))[::-1]; y+=(v-y[e])*np.clip(1-m/22,0,1)**2*(3-2*np.clip(1-m/22,0,1))
    routes[n]=dict(p=[[round(float(a),2),round(float(c),2),round(float(b),2)] for a,b,c in zip(p[:,0],p[:,1],y)],pont=[int(i) for i in np.where(po)[0][[0,-1]]] if po.any() else [])
    for q,h,b in zip(p,y,po): T.append([*q,h,b])
T=np.array(T)
kr=st(20,62,abs(Z-93)); H=np.where(dv>0,-7.5+(np.maximum(H,-7.5)-(-7.5))*kr,H)          # le lit du fleuve
seg=T[T[:,3]==0]; k=cKDTree(seg[:,:2]); d,i=k.query(np.column_stack([X.ravel(),Z.ravel()])); d=d.reshape(X.shape); hr=seg[i,2].reshape(X.shape)
fl=abs(Z-93)<50; kk=st(9,52,d); H=np.where(fl,H,(hr-.12)+(H-(hr-.12))*kk)
H=np.where(dv<=0,-3.0,np.where(dv<8,np.minimum(H,-.06),H))
Hf=H.astype('<f4'); open('godot/data/campagne_h.bin','wb').write(Hf.tobytes())
# ── sol peint
w,h=2560,1920; px=X0+(np.arange(w)+.5)*2; pz=Z0+(np.arange(h)+.5)*2; PX,PZ=np.meshgrid(px,pz); col=np.zeros((h,w,3)); hh=ech(H,PX,PZ); dv2=dville(PX,PZ)
G=R.uniform([X0,Z0],[-X0,-Z0],(620,2)); ang=.32; ro=np.array([[np.cos(ang),-np.sin(ang)],[np.sin(ang),np.cos(ang)]]); M=np.array([1,1.7]); kg=cKDTree(G@ro*M); q=np.column_stack([PX.ravel(),PZ.ravel()])@ro*M
dd,ii=kg.query(q,k=2,workers=-1); ii1=ii[:,0].reshape(h,w); bord=(dd[:,1]-dd[:,0]).reshape(h,w)
PAL=np.array([[.62,.53,.28],[.70,.60,.33],[.40,.47,.20],[.33,.43,.18],[.45,.34,.23],[.38,.46,.22],[.52,.55,.27],[.47,.40,.58],[.74,.66,.40],[.36,.45,.20]]); kind=R.integers(0,len(PAL),len(G)); col=PAL[kind][ii1]
foret=gaussian_filter(R.normal(size=(h//8,w//8)),9); foret=zoom(foret/foret.std(),8,order=1); mf=st(.55,.75,foret+.25*(hh>38)-1.2*(dv2<70)); 
sites=np.array([[a,b,r] for a,b,r,_ in SITES.values()]); ds=np.min([np.hypot(PX-a,(PZ-b)*(1 if r!=330 else 2.6))-r for a,b,r in sites],0); mf*=st(10,60,ds); dr=k.query(np.column_stack([PX.ravel(),PZ.ravel()]),workers=-1)[0].reshape(h,w); mf*=st(12,26,dr); mf*=(abs(PZ-93)>34); mf*=(hh>-2)
pre=np.array([.36,.44,.20]); rang=.5+.5*np.sin((PX*np.cos(ii1*1.7)+PZ*np.sin(ii1*1.7))*2*np.pi/6.0); cu=np.isin(kind[ii1],[2,4,7]); col=col*(1-.22*(rang*cu)[...,None]); 
L=lambda m,c:col*(1-m[...,None])+np.array(c)*m[...,None]
col=L(1-st(1.5,6,bord),pre*.8); col=L(1-st(-5,30,ds),pre); col=L(mf,[.24,.26,.13]); col=L(1-st(7,15,dr),[.42,.44,.25]); col=L(1-st(4.5,8,dr),[.44,.38,.29]); col=L(1-st(-1.8,2.2,hh),[.72,.65,.50]); col=L(1-st(10,60,dv2),pre)
col*=(.92+.14*zoom(gaussian_filter(R.normal(size=(h//4,w//4)),1.2)*2,4,order=1).clip(-1,1))[...,None]
Image.fromarray((col.clip(0,1)*255).astype('u1')).save('godot/assets/ville/tex/campagne_sol.webp',quality=92)
# ── arbres : forêts, haies des champs, bords de route
A=[]
def ok(a): 
    i=((a[:,0]-X0)/2).astype(int).clip(0,w-1); j=((a[:,1]-Z0)/2).astype(int).clip(0,h-1); return i,j
c=R.uniform([X0+30,Z0+30],[2130,-Z0-30],(60000,2)); i,j=ok(c); c=c[R.random(len(c))<mf[j,i]*.62]; A.append(c)
c=R.uniform([X0+30,Z0+30],[2130,-Z0-30],(110000,2)); i,j=ok(c); c=c[(bord[j,i]<3.5)&(ds[j,i]>12)&(dr[j,i]>11)&(dv2[j,i]>25)&(hh[j,i]>0)&(abs(c[:,1]-93)>40)]; c=c[R.random(len(c))<.42]; A.append(c)
for n,r in routes.items():
    p=np.array(r['p'])[:,[0,2]]; 
    for s in(-1,1):
        t=np.gradient(p,axis=0); t/=np.linalg.norm(t,axis=1)[:,None]; q_=p+np.column_stack([-t[:,1],t[:,0]])*s*8.5; q_=q_[::3]; i,j=ok(q_); A.append(q_[(np.sin(np.arange(len(q_))*.05+s)>.25)&(dr[j,i]>7.5)&(ds[j,i]>5)&(abs(q_[:,1]-93)>50)&(dv2[j,i]>10)])
A=np.concatenate(A); y=ech(H,A[:,0],A[:,1]); s=R.uniform(.75,1.35,len(A)); open('godot/data/campagne_arbres.bin','wb').write(np.column_stack([A[:,0],y-.1,A[:,1],s]).astype('<f4').tobytes())
json.dump(dict(pas=PAS,nx=NX,nz=NZ,x0=X0,z0=Z0,routes=routes,sites={n:[v[0],v[3],v[1],v[2]] for n,v in SITES.items()},arbres=len(A)),open('godot/data/campagne.json','w'),separators=(',',':'))
print('hauteurs',H.min(),H.max(),'arbres',len(A),'points de route',len(T),'pente max',max(np.max(abs(np.diff(np.array(r['p'])[:,1])))/6 for r in routes.values()))
