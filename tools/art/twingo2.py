#!/usr/bin/env python3
# La première voiture du joueur : Renault Twingo de 2e génération (2007), modelée ici de bout en bout, aux dimensions réelles (3,60 × 1,66 × 1,47 m, empattement 2,37 m).
# Le volume est une surface implicite (silhouettes de côté, de dessus et de face, arrondies entre elles) ; vitres, feux, portes et joints sont découpés dedans au trait.
# Sortie au format de ville_autos.py : godot/assets/ville/autos/twingo2.glb. Avant vers +z, roues à part (r0 à r3), genre par sommet (alpha : 1 peinture, 0,8 mat, 0,6 chrome, 0,4 vitre, 0,2 phare, 0 feu).
# Usage : python3 -W ignore tools/art/twingo2.py [dossier de sortie]
import numpy as np,json,struct,sys,os
from skimage.measure import marching_cubes
from scipy.ndimage import map_coordinates
OUT=sys.argv[1] if len(sys.argv)>1 else 'godot/assets/ville/autos'
AV,AR,RAY=1.095,-1.272,.288       # axes des roues, rayon du pneu
PEINT=(.25,.45,.62)               # bleu d'origine
# ───── outils 2D
def lisse(P,n=3,ferme=True):      # arrondit les angles d'un tracé (Chaikin) ; un point donné deux fois reste vif
    P=np.array(P,float)
    for _ in range(n):
        Q=np.roll(P,-1,0) if ferme else P[1:]; A=P if ferme else P[:-1]; R=np.empty((len(A)*2,2)); R[::2]=A*.75+Q*.25; R[1::2]=A*.25+Q*.75
        P=R if ferme else np.vstack([P[:1],R,P[-1:]])
    return P
def dist(P,u,v):                  # distance signée à un contour fermé (négative dedans)
    u=np.asarray(u,float); s=u.shape; u=u.ravel(); v=np.asarray(v,float).ravel(); A=P; B=np.roll(P,-1,0); m=np.full(u.shape,9e9); ins=np.zeros(u.shape,bool)
    for a,b in zip(A,B):
        e=b-a; l=e@e
        if l<1e-14: continue
        du,dv=u-a[0],v-a[1]; t=np.clip((du*e[0]+dv*e[1])/l,0,1); m=np.minimum(m,(du-t*e[0])**2+(dv-t*e[1])**2)
        c=(a[1]>v)!=(b[1]>v); 
        if e[1]!=0: ins^=c&(u<e[0]*(v-a[1])/e[1]+a[0])
    return np.where(ins,-1,1).reshape(s)*np.sqrt(m).reshape(s)
class Champ:                      # le même, gardé dans une grille fine pour aller vite
    def __init__(s,P,u0,u1,v0,v1,p=.006): s.o=(u0,v0); s.p=p; U,V=np.meshgrid(np.arange(u0,u1,p),np.arange(v0,v1,p),indexing='ij'); s.g=dist(P,U,V)
    def __call__(s,u,v): return map_coordinates(s.g,[(np.asarray(u)-s.o[0])/s.p,(np.asarray(v)-s.o[1])/s.p],order=1,mode='nearest')
def smax(a,b,k): h=np.maximum(k-abs(a-b),0)/k; return np.maximum(a,b)+h*h*k/4
def smin(a,b,k): return -smax(-a,-b,k)
def cb(x,X,Y): from scipy.interpolate import PchipInterpolator as I; X=np.array(X,float); return I(X,Y)(np.clip(x,X[0],X[-1]))
def bosse(x,c,l): return np.exp(-((x-c)/l)**2)
# ───── le volume
BAS=Champ(lisse([(1.62,.17),(1.765,.24),(1.800,.42),(1.785,.60),(1.735,.735),(1.60,.835),(1.35,.925),(1.02,1.005),(.60,1.035),(-.6,1.05),(-1.45,1.06),(-1.665,1.01),(-1.725,.86),(-1.745,.68),(-1.80,.56),(-1.795,.36),(-1.72,.22),(-1.55,.17)]),-2.1,2.1,-.2,1.9)
PLAN=Champ(lisse([(1.80,0),(1.795,.30),(1.755,.52),(1.62,.70),(1.36,.795),(.9,.822),(0,.8275),(-.9,.826),(-1.38,.800),(-1.66,.705),(-1.775,.52),(-1.80,.28),(-1.80,0),(-1.80,-.3),(-1.4,-.9),(1.4,-.9),(1.80,-.3)]),-2.1,2.1,-1.1,1.1)
CAB=Champ(lisse([(1.10,.90),(1.02,.985),(.86,1.085),(.58,1.245),(.31,1.378),(.05,1.445),(-.35,1.472),(-.80,1.462),(-1.20,1.428),(-1.43,1.390),(-1.50,1.352),(-1.525,1.29),(-1.60,1.13),(-1.665,.98),(-1.66,.85),(-1.4,.7),(.8,.7)]),-2.1,2.1,-.2,1.9)
def bas(x,y,z):
    ax=np.sqrt(x*x+1e-6); s=cb(y,[.17,.30,.50,.62,.80,.95,1.1],[.055,.018,.002,.0,.012,.042,.09])
    s=s+.006*bosse(y,.42,.035)*(abs(z)<1.0)              # creux au-dessus du bas de caisse
    d=smax(BAS(z,y),PLAN(z,ax)+s,.15)
    for c in (AV,AR):                                       # ailes un peu gonflées
        r=np.hypot(z-c,y-RAY); d=d-.020*bosse(r,.375,.07)*np.clip((ax-.55)/.15,0,1)*(y>.1)
    d=d+.008*bosse(x,.50,.05)*np.clip((z-1.0)/.3,0,1)*np.clip((y-.80)/.06,0,1)   # nervures du capot
    return d
def cabine(x,y,z):
    x2=x*x; zz=z+.30*x2*np.clip(z+.1,0,1)-.17*x2*np.clip(-z-.9,0,.6)/.6; w=cb(y,[.8,.98,1.15,1.32,1.42,1.5],[.785,.765,.708,.640,.592,.55])-.05*np.clip(-z-.5,0,1.2)**2-.03*np.clip(z-.1,0,1)**2
    return smax(CAB(zz,y+.045*x2),(np.sqrt(x2+1e-6)-w)*.93,.13)
def becquet(x,y,z): d=np.array([np.abs(x)-.43,np.abs(y-(1.383-.075*x*x+.16*(z+1.45)))-.006,np.abs(z+1.450-.20*x*x)-.075]); return np.linalg.norm(np.maximum(d,0),axis=0)+np.minimum(d.max(0),0)-.012
def F(p): x,y,z=p[...,0],p[...,1],p[...,2]; return smin(smin(bas(x,y,z),cabine(x,y,z),.055),becquet(x,y,z),.06)
def grad(f,p,e=.002): return np.stack([(f(p+np.eye(3)[i]*e)-f(p-np.eye(3)[i]*e))/(2*e) for i in range(3)],-1)
def norme(g): return g/np.maximum(1e-9,np.linalg.norm(g,axis=-1))[...,None]
def peau(f,lo,hi,h):
    G=[np.arange(a,b,h) for a,b in zip(lo,hi)]; M=np.stack(np.meshgrid(*G,indexing='ij'),-1); v=f(M); V,T,_,_=marching_cubes(v,0,spacing=(h,)*3); V=V+lo
    for _ in range(4): g=grad(f,V); d=f(V); V=V-(d/np.maximum(.05,(g*g).sum(-1)))[:,None]*g
    n=grad(f,V[T].mean(1)); c=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); 
    if ((n*c).sum(1)<0).mean()>.5: T=T[:,::-1]
    return V,T
def coupe(V,T,fd):                # fend les triangles le long de fd = 0, en cherchant le point exact sur chaque arête
    d=fd(V); d=np.where(abs(d)<1e-5,0,d); s=np.sign(d)[T]; m=(s.min(1)<0)&(s.max(1)>0); K=T[~m]; X=T[m]
    if not len(X): return V,T
    N=[V]; n=len(V); cle={}; E=[]; R=[]
    def mil(a,b):
        k=(min(a,b),max(a,b))
        if k not in cle: t=d[k[0]]/(d[k[0]]-d[k[1]]); cle[k]=n+len(E); E.append((k[0],k[1],t))
        return cle[k]
    for t in X:
        q=np.sign(d[t]).astype(int)
        if (q==0).any(): i=int(np.where(q==0)[0][0]); a,b,c=t[i],t[(i+1)%3],t[(i+2)%3]; e=mil(b,c); R+=[(a,b,e),(a,e,c)]
        else:
            i=next(i for i in range(3) if q[i]!=q[(i+1)%3] and q[i]!=q[(i+2)%3]); a,b,c=t[i],t[(i+1)%3],t[(i+2)%3]; e,f=mil(a,b),mil(a,c); R+=[(a,e,f),(e,b,c),(e,c,f)]
    E=np.array(E); A,B=V[E[:,0].astype(int)],V[E[:,1].astype(int)]; sa=np.sign(d[E[:,0].astype(int)]); lo,hi=np.zeros(len(E)),np.ones(len(E)); t=E[:,2]
    for _ in range(11): m=np.sign(fd(A+(B-A)*t[:,None]))==sa; lo=np.where(m,t,lo); hi=np.where(m,hi,t); t=(lo+hi)/2
    return np.vstack([V,A+(B-A)*t[:,None]]),np.vstack([K,np.array(R,int)])
# ───── morceaux : [positions, normales, uv, couleur+genre], par triangles
MO=[]
def ajoute(P,N,c,g,uv=None,miroir=False,ou=None):
    P=np.asarray(P,float).reshape(-1,3); N=np.asarray(N,float).reshape(-1,3); C=np.empty((len(P),4)); C[:,:3]=c; C[:,3]=g; U=np.zeros((len(P),2)) if uv is None else np.asarray(uv,float)
    (MO if ou is None else ou).append((P,N,U,C,uv is not None))
    if miroir: i=np.arange(len(P)).reshape(-1,3)[:,::-1].ravel(); ajoute((P*[-1,1,1])[i],(N*[-1,1,1])[i],C[i][:,:3],C[i][:,3],None if uv is None else U[i],False,ou)
def facettes(V,T): P=np.asarray(V,float)[np.asarray(T)]; return P.reshape(-1,3),np.repeat(norme(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0])),3,0)
def boite(c,t,R=np.eye(3)):
    V=np.array([[x,y,z] for x in(-.5,.5) for y in(-.5,.5) for z in(-.5,.5)])*t@R.T+c; T=[(0,1,3),(0,3,2),(4,6,7),(4,7,5),(0,4,5),(0,5,1),(2,3,7),(2,7,6),(0,2,6),(0,6,4),(1,5,7),(1,7,3)]; return facettes(V,T)
def tour(prof,n=36,axe='x'):      # révolution d'un profil [(position sur l'axe, rayon)], normales lissées par bande
    pr=np.array(prof,float); a=np.linspace(0,2*np.pi,n+1); P=[];N=[]
    for (x0,r0),(x1,r1) in zip(pr[:-1],pr[1:]):
        nx,nr=-(r1-r0),(x1-x0); l=np.hypot(nx,nr)+1e-9; nx,nr=nx/l,nr/l
        for i in range(n):
            c,s=np.cos(a[[i,i+1]]),np.sin(a[[i,i+1]]); q=[(x0,r0*c[0],r0*s[0]),(x1,r1*c[0],r1*s[0]),(x1,r1*c[1],r1*s[1]),(x0,r0*c[1],r0*s[1])]; m=[(nx,nr*c[0],nr*s[0])]*2+[(nx,nr*c[1],nr*s[1])]*2
            for t in ((0,2,1),(0,3,2)): P+=[q[k] for k in t]; N+=[m[k] for k in t]
    P,N=np.array(P),np.array(N); f=np.cross(P[1::3]-P[::3],P[2::3]-P[::3]); mauvais=(f*N[::3]).sum(1)<0; i=np.arange(len(P)).reshape(-1,3); i[mauvais]=i[mauvais][:,::-1]; return P[i.ravel()],N[i.ravel()]
# ───── les tracés
NOIR,GRIS,SOMBRE=(.05,.05,.055),(.30,.31,.32),(.085,.087,.09)
def pol(P,n=2): return lisse(P,n)
VIT=pol([(.70,1.045),(.735,1.065),(.55,1.185),(.27,1.325),(.02,1.378),(-.42,1.392),(-.93,1.362),(-1.13,1.318),(-1.215,1.225),(-1.20,1.115),(-1.10,1.075),(-.7,1.050),(0,1.025),(.55,1.012)])
PARE=pol([(0,1.020),(.36,1.022),(.60,1.032),(.665,1.055),(.640,1.13),(.575,1.27),(.520,1.362),(.44,1.390),(0,1.402),(-.44,1.390),(-.520,1.362),(-.575,1.27),(-.640,1.13),(-.665,1.055),(-.60,1.032),(-.36,1.022)])
LUN=pol([(0,.985),(.28,1.005),(.50,1.045),(.555,1.09),(.545,1.18),(.50,1.31),(.46,1.348),(.30,1.36),(0,1.364),(-.30,1.36),(-.46,1.348),(-.50,1.31),(-.545,1.18),(-.555,1.09),(-.50,1.045),(-.28,1.005)])
PORTE=pol([(.86,.33),(.905,.40),(.905,.62),(.875,.86),(.80,1.03),(.60,1.185),(.29,1.357),(.02,1.408),(-.20,1.413),(-.262,1.36),(-.285,1.05),(-.305,.80),(-.30,.42),(-.26,.305),(.2,.295),(.7,.295)],2)
# u : ce qu'on parcourt en tournant autour du coin de la voiture (|x| + recul depuis le bout)
PHARE=pol([(.44,.690),(.50,.640),(.68,.622),(.86,.655),(1.00,.735),(1.115,.840),(1.12,.872),(1.03,.868),(.86,.838),(.66,.795),(.49,.745)])
FEU=pol([(.70,.735),(.80,.700),(.90,.715),(.955,.78),(.955,.92),(.93,1.03),(.86,1.065),(.80,1.03),(.785,.93),(.72,.86),(.69,.79)])
HAUTF=pol([(0,.655),(.30,.655),(.415,.672),(.43,.695),(.40,.712),(.2,.706),(0,.704),(-.2,.706),(-.40,.712),(-.43,.695),(-.415,.672),(-.30,.655)],1)
BOUCHE=pol([(0,.255),(.40,.255),(.50,.285),(.46,.40),(.40,.455),(0,.462),(-.40,.455),(-.46,.40),(-.50,.285),(-.40,.255)])
CAPOT=pol([(0,.722),(.40,.724),(.52,.79),(.66,.90),(.715,1.0),(.71,1.12),(0,1.12),(-.71,1.12),(-.715,1.0),(-.66,.90),(-.52,.79),(-.40,.724)],2)
HAYON=pol([(0,.560),(.44,.565),(.555,.60),(.635,.70),(.655,.80),(.645,.99),(.63,1.13),(.575,1.33),(.51,1.392),(0,1.405),(-.51,1.392),(-.575,1.33),(-.63,1.13),(-.645,.99),(-.655,.80),(-.635,.70),(-.555,.60),(-.44,.565)],2)
TRAPPE=np.array([(-1.03+.075*np.cos(a),.80+.075*np.sin(a)) for a in np.linspace(0,2*np.pi,28,endpoint=False)])
CLIGN=pol([(.79,.74),(.86,.745),(.86,.775),(.79,.77)],1)
def corps():
    V,T=peau(F,np.array([-.03,.10,-1.95]),np.array([.95,1.56,1.95]),.034)
    V,T=coupe(V,T,lambda V:V[:,0]); T=T[V[T].mean(1)[:,0]>0]
    V,T=coupe(V,T,lambda V:V[:,1]-.185); T=T[V[T].mean(1)[:,1]>.185]
    for c in (AV,AR):
        f=lambda V:np.where(V[:,0]>.45,np.hypot(V[:,2]-c,V[:,1]-RAY)-.338,1.); V,T=coupe(V,T,f); T=T[f(V[T].mean(1))>0]
    n=lambda V:norme(grad(F,V))
    # chaque trait : (distance au tracé, vraie seulement du bon côté)
    av=lambda V:abs(V[:,0])+(1.80-V[:,2]); ar=lambda V:abs(V[:,0])+(V[:,2]+1.80)
    def loin(d,ok): return np.where(ok,d,.5)
    Z={ 'vit':lambda V:loin(dist(VIT,V[:,2],V[:,1]),V[:,0]>.45),'pare':lambda V:loin(dist(PARE,V[:,0],V[:,1]),(V[:,2]>.1)&(V[:,1]>.95)),'lun':lambda V:loin(dist(LUN,V[:,0],V[:,1]),(V[:,2]<-1.25)&(V[:,1]>.9)),
        'phare':lambda V:loin(dist(PHARE,av(V),V[:,1]),V[:,2]>1.0),'feu':lambda V:loin(dist(FEU,ar(V),V[:,1]),V[:,2]<-1.2),'hautf':lambda V:loin(dist(HAUTF,V[:,0],V[:,1]),V[:,2]>1.4),'bouche':lambda V:loin(dist(BOUCHE,V[:,0],V[:,1]),V[:,2]>1.4),
        'clign':lambda V:loin(dist(CLIGN,V[:,2],V[:,1]),V[:,0]>.6) }
    J={ 'porte':lambda V:loin(dist(PORTE,V[:,2],V[:,1]),V[:,0]>.45),'capot':lambda V:loin(dist(CAPOT,V[:,0],V[:,1]),(V[:,2]>.75)&(V[:,1]>.70)),'hayon':lambda V:loin(dist(HAYON,V[:,0],V[:,1]),V[:,2]<-1.25),'trappe':lambda V:loin(dist(TRAPPE,V[:,2],V[:,1]),V[:,0]>.5),
        'pcav':lambda V:loin(V[:,1]-(.60+.10*np.clip((1.60-V[:,2])/.28,0,1)),(V[:,2]>1.36)&(V[:,0]>.52)&(V[:,1]<.75)),'pcar':lambda V:loin(V[:,1]-(.555+.13*np.clip((V[:,2]+1.62)/.2,0,1)),(V[:,2]<-1.30)&(V[:,1]<.75)&(V[:,0]>.45)),
        'baguette':lambda V:loin(np.maximum(abs(V[:,1]-.475)-.020,abs(V[:,2]-.285)-.555),V[:,0]>.5) }
    B={'vit':.016,'pare':.018,'lun':.020,'phare':.006,'feu':.005}        # joint noir autour
    for k,f in Z.items():
        V,T=coupe(V,T,f)
        if k in B: V,T=coupe(V,T,lambda V:f(V)-B[k])
    for k in ('hautf','bouche'): V,T=coupe(V,T,lambda V:Z[k](V)+.007)      # un rebord régulier autour des creux
    V,T=coupe(V,T,lambda V:V[:,1]-.215)
    l=.0032
    for k,f in J.items():
        if k=='baguette': V,T=coupe(V,T,f); continue
        for e in (0,-l,l): V,T=coupe(V,T,lambda V:f(V)-e)
    mont=lambda V:np.where(V[:,0]>.45,abs(V[:,2]+.262)-.030,1.); V,T=coupe(V,T,mont)      # montant noir entre les deux vitres
    # phares : deux optiques rondes dans le bloc
    o1=lambda V:loin(np.hypot(av(V)-.715,(V[:,1]-.712)*1.0)-.062,V[:,2]>1.0); o2=lambda V:loin(np.hypot((av(V)-.875),(V[:,1]-.757))-.050,V[:,2]>1.0); f1=lambda V:loin(np.hypot(ar(V)-.845,(V[:,1]-.80)*1.0)-.052,V[:,2]<-1.2)
    for f in (o1,o2,f1): V,T=coupe(V,T,f); V,T=coupe(V,T,lambda V:f(V)+.012)
    c=V[T].mean(1); C=np.empty((len(T),4)); C[:]=[*PEINT,1.]; q={k:f(c) for k,f in Z.items()}
    def met(m,col,g): C[m]=[*col,g]
    met(c[:,1]<.215,NOIR,.8)
    for k,f in J.items():
        d=f(c)
        if k=='baguette': met(d<0,SOMBRE,.8)
        elif k in('porte',): met((abs(d)<l)&(q['vit']>.0),NOIR,.8)
        else: met(abs(d)<l,NOIR,.8)
    for k,b in B.items(): met((q[k]<b)&(q[k]>=0),NOIR,.8)
    met(q['vit']<0,NOIR,.4); met((q['vit']<0)&(mont(c)<0),SOMBRE,.8); met(q['pare']<0,NOIR,.4); met(q['lun']<0,NOIR,.4); met(q['hautf']<0,NOIR,.8); met(q['bouche']<0,NOIR,.8); met(q['clign']<0,(.95,.45,.05),.8)
    p=q['phare']<0; met(p,(.70,.72,.74),.6); a=o1(c); b=o2(c); met(p&(a<0),(.12,.12,.13),.8); met(p&(a<-.012),(.95,.96,1.),.2); met(p&(b<0),(.12,.12,.13),.8); met(p&(b<-.012),(.9,.9,.92),.2); met(p&(av(c)>1.045),(.90,.45,.10),.8)
    p=q['feu']<0; met(p,(.5,.01,.01),0.); a=f1(c); met(p&(a<0),(.75,.76,.78),.6); met(p&(a<-.012),(.85,.80,.78),.8)
    # les creux : joints enfoncés, vitres en retrait, calandres profondes
    N=n(V); en=np.zeros(len(V))
    for k,f in J.items():
        if k=='baguette': en=np.where(f(V)<-1e-4,-.007,en); continue
        en=np.where(abs(f(V))<2e-4,np.maximum(en,.007),en)
    for k,e,b in (('vit',.004,0),('pare',.004,0),('lun',.004,0),('hautf',.03,.0069),('bouche',.045,.0069)): en=np.where(Z[k](V)<-b-1e-4,e,en)
    V=V-N*en[:,None]; P=V[T]; NN=N[T]
    return P.reshape(-1,3),NN.reshape(-1,3),np.repeat(C,3,0)
def tout():
    P,N,C=corps(); ajoute(P,N,C[:,:3],C[:,3],None,True)
    # dessous et passages de roue
    y=.186; zs=np.linspace(-1.70,1.70,35); L=lambda z:np.maximum(.05,-0+[next((x for x in np.arange(.9,.02,-.01) if F(np.array([[x,.19,z]]))[0]<0),.05)][0])
    w=[L(z) for z in zs]; 
    for a,b,wa,wb in zip(zs[:-1],zs[1:],w[:-1],w[1:]): ajoute([(-wa,y,a),(wa,y,a),(wb,y,b),(-wa,y,a),(wb,y,b),(-wb,y,b)],[(0,-1,0)]*6,NOIR,.8)
    for c in (AV,AR):
        a=np.linspace(-.35,np.pi+.35,33); R=.3385; T=[];M=[]
        for u,v in zip(a[:-1],a[1:]):
            q=[(x,RAY+R*np.sin(k),c+R*np.cos(k)) for x,k in ((.46,u),(.845,u),(.845,v),(.46,v))]
            ext=[]
            for x_,y_,z_ in q:
                if x_>.5:   # le bord suit exactement la tôle
                    xs=np.arange(.90,.55,-.004); f=F(np.stack([xs,np.full_like(xs,y_),np.full_like(xs,z_)],-1)); i=np.argmax(f<0); x_=xs[i]+.002 if (f<0).any() else .6
                ext.append((x_,y_,z_))
            m=[(0,-np.sin(k),-np.cos(k)) for k in (u,u,v,v)]
            for t in ((0,1,2),(0,2,3)): T+=[ext[k] for k in t]; M+=[m[k] for k in t]
            T+=[(.46,RAY,c),q[0],q[3]]; M+=[(1,0,0)]*3
        T,M=np.array(T),np.array(M,float); f=np.cross(T[1::3]-T[::3],T[2::3]-T[::3]); i=np.arange(len(T)).reshape(-1,3); s=(f*M[::3]).sum(1)<0; i[s]=i[s][:,::-1]; ajoute(T[i.ravel()],M[i.ravel()],(.03,.03,.032),.8,None,True)
    # rétroviseurs
    def ret(p): x,y,z=p[...,0]-.905,p[...,1]-1.055,p[...,2]-.625; return smax(np.sqrt((x/.095)**2+(y/.068)**2+(z/.075)**2+1e-9)*.075-.075,-(z+.035),.02)
    V,T=peau(ret,np.array([.78,.95,.5]),np.array([1.03,1.16,.74]),.012); c=V[T].mean(1); g=c[:,2]<.594; P=V[T].reshape(-1,3); M=norme(grad(ret,V))[T].reshape(-1,3); K=np.empty((len(T),4)); K[:]=[*PEINT,1]; K[g]=[.5,.52,.55,.6]; ajoute(P,M,np.repeat(K,3,0)[:,:3],np.repeat(K,3,0)[:,3],None,True)
    P,M=boite((.80,1.035,.635),(.12,.030,.045)); ajoute(P,M,SOMBRE,.8,None,True)
    # poignées, essuie-glaces, antenne, pot
    def surf(y,z): xs=np.arange(.95,.3,-.001); f=F(np.stack([xs,np.full_like(xs,y),np.full_like(xs,z)],-1)); return xs[np.argmax(f<0)]
    def devant(x,y,s): zs=s*np.arange(1.95,.1,-.001); f=F(np.stack([np.full_like(zs,x),np.full_like(zs,y),zs],-1)); return zs[np.argmax(f<0)]
    h=surf(.885,-.17)
    def poi(p): x,y,z=(p[...,0]-h-.012)/.014,(p[...,1]-.885)/.018,(p[...,2]+.17)/.095; return ((x**4+y**4+z**4+1e-9)**.25-1)*.014
    V,T=peau(poi,np.array([h-.02,.85,-.29]),np.array([h+.045,.92,-.05]),.006); ajoute(V[T],norme(grad(poi,V))[T],PEINT,1.,None,True)
    for x0,x1 in ((-.56,.02),(.03,.60)):
        A=np.array([x0,1.045,0]); B_=np.array([x1,1.035 if x0<0 else 1.040,0]); A[2]=devant(A[0],A[1],1)+.012; pts=[]
        for t in np.linspace(0,1,9): q=A+(B_-A)*t; q[1]=1.045+.02*np.sin(t*np.pi); q[2]=devant(q[0],q[1],1)+.013; pts.append(q)
        for p0,p1 in zip(pts[:-1],pts[1:]):
            e=p1-p0; l=np.linalg.norm(e); X=e/l; Y=norme(np.cross((0,0,1),X)); R=np.stack([X,Y,np.cross(X,Y)],1); P,M=boite((p0+p1)/2,(l*1.02,.014,.012),R); ajoute(P,M,NOIR,.8)
    zl=devant(0,1.03,-1)
    for t in np.linspace(0,1,8)[:-1]:
        q0=np.array([-.02+.36*t,1.035+.015*t,0]); q1=np.array([-.02+.36*(t+1/7),1.035+.015*(t+1/7),0]); q0[2]=devant(q0[0],q0[1],-1)-.012; q1[2]=devant(q1[0],q1[1],-1)-.012; e=q1-q0; l=np.linalg.norm(e); X=e/l; Y=norme(np.cross((0,0,1),X)); P,M=boite((q0+q1)/2,(l*1.02,.013,.011),np.stack([X,Y,np.cross(X,Y)],1)); ajoute(P,M,NOIR,.8)
    a=np.radians(58); R=np.array([[1,0,0],[0,np.cos(a),-np.sin(a)],[0,np.sin(a),np.cos(a)]]).T; P,M=boite((0,1.525,.055),(.007,.007,.20),np.array([[1,0,0],[0,np.cos(-.6),np.sin(-.6)],[0,-np.sin(-.6),np.cos(-.6)]])@np.eye(3)); ajoute(P,M,NOIR,.8)
    P,M=tour([(0,.018),(.09,.018),(.09,.024),(0,.024)],16); ajoute(P[:,[1,2,0]]+[.45,.215,-1.80],M[:,[1,2,0]],GRIS,.6)
    # barre de calandre et losange
    for yb in (.31,.36,.41):
        for xa,xb in zip(np.linspace(-.43,.43,13)[:-1],np.linspace(-.43,.43,13)[1:]):
            q0=np.array([xa,yb,devant(xa,yb,1)-.022]); q1=np.array([xb,yb,devant(xb,yb,1)-.022]); e=q1-q0; l=np.linalg.norm(e); X=e/l; Y=np.array([0,1.,0]); P,M=boite((q0+q1)/2,(l*1.02,.010,.02),np.stack([X,Y,np.cross(X,Y)],1)); ajoute(P,M,SOMBRE,.8)
    def losange(x,y,s,h):
        z=devant(x,y,s); g=norme(grad(F,np.array([[x,y,z]])))[0]; X=norme(np.cross((0,1,0),g)); Y=np.cross(g,X); o=np.array([x,y,z])+g*.004; R=[(0,h),(h*.76,0),(0,-h),(-h*.76,0)]; E=[(a*1.0,b*1.0) for a,b in R]; I=[(a*.50,b*.50) for a,b in R]; Mi=[(a*.75,b*.75) for a,b in R]
        at=lambda p,k:o+X*p[0]+Y*p[1]+g*k; T=[]
        for i in range(4):
            j=(i+1)%4
            for A,B,a,b in ((E,Mi,0,.016),(Mi,I,.016,.004)):
                q=[at(A[i],a),at(A[j],a),at(B[j],b),at(B[i],b)]; T+=[q[0],q[2],q[1],q[0],q[3],q[2]]
        T=np.array(T).reshape(-1,3,3); f=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); T[(f@g)<0]=T[(f@g)<0][:,::-1]; ajoute(T.reshape(-1,3),np.repeat(norme(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0])),3,0),(.82,.83,.85),.6)
    losange(0,.752,1,.062); losange(0,.915,-1,.050)
    # plaques et antibrouillards
    def plaque(y,s,k):
        z=devant(0,y,s)+s*.010; w,h_=.26,.056; x=w*s; q=[(-x,y-h_,z),(x,y-h_,z),(x,y+h_,z),(-x,y+h_,z)]; u=[(0,1),(1,1),(1,0),(0,0)]; t=(0,1,2,0,2,3); ajoute([q[i] for i in t],[(0,0,s)]*6,(1,1,1),.8,[u[i] for i in t]); P,M=boite((0,y,z-s*.008),(w*2+.02,h_*2+.02,.012)); ajoute(P,M,NOIR,.8)
    plaque(.525,1,0); plaque(.455,-1,1)
    x=.60; z=devant(x,.36,1); g=norme(grad(F,np.array([[x,.36,z]])))[0]; X=norme(np.cross((0,1,0),g)); Y=np.cross(g,X)
    for r0,r1,k,col,ge in ((.0,.040,.010,(.9,.92,.95),.2),(.040,.056,.012,NOIR,.8)):
        P,M=tour([(k,r1),(k,r0)] if r0 else [(k,r1),(k,.0)],24); R=np.stack([g,Y,X],1); q=P@R.T+[x,.36,z]; m=np.tile(g,(len(q),1)); T=q.reshape(-1,3,3).copy(); f=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0])@g; T[f<0]=T[f<0][:,::-1]; ajoute(T.reshape(-1,3),m,col,ge,None,True)
# ───── une roue : pneu, jante à huit branches, disque
def roue(cote):
    L=[]; s=cote; e=.0875
    P,M=tour([(-e*.75,.196),(-e,.215),(-e,.262),(-e*.72,RAY),(e*.72,RAY),(e,.262),(e,.215),(e*.72,.196)],40); ajoute(P,M,(.045,.045,.048),.8,None,False,L)
    P,M=tour([(e*.72,.197),(e*.80,.190),(e*.80,.180),(e*.30,.172)],40); ajoute(P,M,(.72,.73,.75),.6,None,False,L)
    P,M=tour([(e*.10,.174),(e*.10,.0)],36); ajoute(P,M,(.06,.06,.065),.8,None,False,L); P,M=tour([(e*.10,.135),(e*.22,.130),(e*.22,.0)],30); ajoute(P,M,(.42,.42,.43),.6,None,False,L); P,M=tour([(-e*.8,.18),(-e*.8,.0)],20); ajoute(P,M,NOIR,.8,None,False,L)
    for i in range(8):
        a=i*np.pi/4; w0,w1=.024,.019; x0,x1=e*.66,e*.74; q=np.array([(x0,.030,-w0),(x0,.030,w0),(x1,.184,w1),(x1,.184,-w1),(x0-.028,.030,-w0*1.3),(x0-.028,.030,w0*1.3),(x1-.028,.184,w1*1.4),(x1-.028,.184,-w1*1.4)]); c,d=np.cos(a),np.sin(a); q=np.column_stack([q[:,0],q[:,1]*c-q[:,2]*d,q[:,1]*d+q[:,2]*c]); P,M=facettes(q,[(0,1,2),(0,2,3),(0,3,7),(0,7,4),(1,5,6),(1,6,2)]); o=q.mean(0); i=np.arange(len(P)).reshape(-1,3); m=((P[::3]-o)*M[::3]).sum(1)<0; i[m]=i[m][:,::-1]; M[np.repeat(m,3)]*=-1; P,M=P[i.ravel()],M[i.ravel()]; ajoute(P,M,(.74,.75,.77),.6,None,False,L)
    P,M=tour([(e*.30,.050),(e*.72,.044),(e*.80,.034),(e*.80,.0)],24); ajoute(P,M,(.70,.71,.73),.6,None,False,L)
    for i in range(4): a=i*np.pi/2+.4; P,M=tour([(e*.70,.007),(e*.82,.006),(e*.82,0)],8); ajoute(P+[0,.030*np.cos(a),.030*np.sin(a)],M,(.25,.25,.26),.6,None,False,L)
    if s<0: L=[((P*[-1,1,1]).reshape(-1,3,3)[:,::-1].reshape(-1,3),(N*[-1,1,1]).reshape(-1,3,3)[:,::-1].reshape(-1,3),U,C.reshape(-1,3,4)[:,::-1].reshape(-1,4),i) for P,N,U,C,i in L]
    R=[]
    for P,N,U,C,i in L: f=np.cross(P[1::3]-P[::3],P[2::3]-P[::3]); m=(f*N[::3]).sum(1)<0; k=np.arange(len(P)).reshape(-1,3); k[m]=k[m][:,::-1]; k=k.ravel(); R.append((P[k],N[k],U[k],C[k],i))
    return R
def image(f):
    from PIL import Image,ImageDraw,ImageFont
    i=Image.new('RGB',(512,112),'#f2f2ee'); d=ImageDraw.Draw(i); d.rectangle((0,0,44,112),fill='#1b3f94'); d.rectangle((468,0,512,112),fill='#1b3f94'); po=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',60); d.text((256,56),'TW-207-GO',font=po,fill='#111',anchor='mm'); pf=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',28); d.text((22,88),'F',font=pf,fill='#f2f2ee',anchor='mm')
    for a in range(12): x,y=22+14*np.cos(a*np.pi/6),38+14*np.sin(a*np.pi/6); d.ellipse((x-2,y-2,x+2,y+2),fill='#f5d020')
    i.save(f,quality=88)
def ecrire(parts,nom_='twingo2',extra=None):
    B=bytearray(); G=dict(asset=dict(version='2.0',generator='twingo2.py'),scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],accessors=[],bufferViews=[],materials=[dict(name='plat'),dict(name='twingo2_0')]); nt=0
    def acc(a,ty,ct,ci):
        while len(B)%4: B.append(0)
        G['bufferViews'].append(dict(buffer=0,byteOffset=len(B),byteLength=a.nbytes,target=ci)); B.extend(a.tobytes()); x=dict(bufferView=len(G['bufferViews'])-1,componentType=ct,count=len(a),type=ty)
        if ty=='VEC3': x['min']=[float(v) for v in a.min(0)]; x['max']=[float(v) for v in a.max(0)]
        G['accessors'].append(x); return len(G['accessors'])-1
    for nom,o,L in parts:
        pr=[]
        for im in (False,True):
            l=[q for q in L if q[4]==im]
            if not l: continue
            X=np.concatenate([np.column_stack(q[:4]) for q in l]).astype('f4'); u,iv=np.unique(np.round(X,4),axis=0,return_inverse=True); u=u.astype('f4'); iv=iv.ravel(); t=iv.reshape(-1,3); t=t[(t[:,0]!=t[:,1])&(t[:,1]!=t[:,2])&(t[:,0]!=t[:,2])]; nt+=len(t)
            pr.append(dict(attributes=dict(POSITION=acc(u[:,:3].copy(),'VEC3',5126,34962),NORMAL=acc(norme(u[:,3:6]).astype('f4'),'VEC3',5126,34962),TEXCOORD_0=acc(u[:,6:8].copy(),'VEC2',5126,34962),COLOR_0=acc(u[:,8:].copy(),'VEC4',5126,34962)),indices=acc(t.ravel().astype('u4'),'SCALAR',5125,34963),material=int(im)))
        G['meshes'].append(dict(name=nom,primitives=pr)); G['nodes'].append(dict(name=nom,mesh=len(G['meshes'])-1,translation=[float(v) for v in o])); G['scenes'][0]['nodes'].append(len(G['nodes'])-1)
    G['asset']['extras']=extra or dict(peinture=list(PEINT),taille=[1.78,1.48,3.60],roues=4,jantes='',centres=[list(c) for c in CEN],rayon=RAY)
    while len(B)%4: B.append(0)
    G['buffers']=[dict(byteLength=len(B))]; j=json.dumps(G).encode(); j+=b' '*(-len(j)%4); open(OUT+'/%s.glb'%nom_,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(j)+len(B))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(B),b'BIN\0')+bytes(B)); print(nom_,':',nt,'triangles,',len(B)//1024,'Ko')
CEN=[(s*.715,RAY,z) for z in (AV,AR) for s in (1,-1)]
if __name__=='__main__':
    tout(); image(OUT+'/twingo2_0.webp'); ecrire([('caisse',(0,0,0),MO)]+[('r%d'%i,CEN[i],roue(1 if i%2==0 else -1)) for i in range(4)])
