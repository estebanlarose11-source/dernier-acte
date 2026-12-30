#!/usr/bin/env python3
# La rue : immeubles haussmanniens, mobilier urbain, arbres → godot/assets/decor/rue.glb (dessinés ici, aucune image extérieure).
# Chaque sommet porte sa teinte, son ombre (occlusion calculée) et un code de matière lu par shaders/rue.gdshader. Usage : python3 tools/art/rue.py
import json,struct,math,sys,numpy as np
from math import pi,sin,cos
PI,VI,ZN,PE,BO,EN,BR,LU,FE,ME=range(10)   # pierre, vitre, zinc, peinture, boutique éclairée, enseigne, brique, lumière, feuillage, métal
LIN=lambda h:tuple((int(h[i:i+2],16)/255)**2.2 for i in(0,2,4))
G={}; cur=None
def objet(n):
    global cur; cur=G[n]=[]
def quad(P,c,t,uv=None,num=0.,n=None,ao=None):
    P=np.array(P,float)
    if n is None: n=np.cross(P[1]-P[0],P[2]-P[0]); 
    if np.linalg.norm(n)<1e-9: n=np.cross(P[2]-P[0],P[3]-P[0])
    n=np.array(n,float)
    if n.ndim==1: n=np.tile(n/max(1e-9,np.linalg.norm(n)),(4,1))
    if uv is None:
        m=n[0]; a=abs(m); uv=[(p[0],p[1]) if a[2]>=max(a[0],a[1]) else ((p[2],p[1]) if a[0]>a[1] else (p[0],p[2])) for p in P]
    cur.append((P,n,np.array(uv,float),t,c,num,ao))
def cube(x0,y0,z0,x1,y1,z1,c,t,skip='n',num=0.):   # n arrière, s devant, o gauche, e droite, d dessous, u dessus
    if 's' not in skip: quad([(x0,y0,z1),(x1,y0,z1),(x1,y1,z1),(x0,y1,z1)],c,t,num=num)
    if 'n' not in skip: quad([(x1,y0,z0),(x0,y0,z0),(x0,y1,z0),(x1,y1,z0)],c,t,num=num)
    if 'o' not in skip: quad([(x0,y0,z0),(x0,y0,z1),(x0,y1,z1),(x0,y1,z0)],c,t,num=num)
    if 'e' not in skip: quad([(x1,y0,z1),(x1,y0,z0),(x1,y1,z0),(x1,y1,z1)],c,t,num=num)
    if 'u' not in skip: quad([(x0,y1,z1),(x1,y1,z1),(x1,y1,z0),(x0,y1,z0)],c,t,num=num)
    if 'd' not in skip: quad([(x0,y0,z0),(x1,y0,z0),(x1,y0,z1),(x0,y0,z1)],c,t,num=num)
def tour(p,prof,c,t,n=10,ax='y'):   # révolution
    p=np.array(p,float); pr=np.array(prof,float)
    f=lambda r,h,a:p+(np.array((r*cos(a),h,r*sin(a))) if ax=='y' else (np.array((h,r*cos(a),r*sin(a))) if ax=='x' else np.array((r*cos(a),r*sin(a),h))))
    for i in range(len(pr)-1):
        (r0,h0),(r1,h1)=pr[i],pr[i+1]; k=np.array((h1-h0,-(r1-r0))); k/=np.linalg.norm(k)+1e-9
        for j in range(n):
            a,b=2*pi*j/n,2*pi*(j+1)/n; nn=lambda q:f(k[0],k[1],q)-p
            P=[f(r0,h0,b),f(r0,h0,a),f(r1,h1,a),f(r1,h1,b)]; N=[nn(b),nn(a),nn(a),nn(b)]
            if ax!='y': P=P[::-1]; N=N[::-1]
            quad(P,c,t,n=N)
def barre(a,b,r,c,t,n=6):   # tube droit
    a,b=np.array(a,float),np.array(b,float); d=b-a; d/=np.linalg.norm(d); u=np.cross(d,(0,1,0) if abs(d[1])<.9 else (1,0,0)); u/=np.linalg.norm(u); v=np.cross(d,u); ra,rb=(r,r) if np.isscalar(r) else r
    for j in range(n): p,q=[u*cos(2*pi*k/n)+v*sin(2*pi*k/n) for k in(j,j+1)]; quad([a+p*ra,a+q*ra,b+q*rb,b+p*rb],c,t,n=[p,q,q,p])
# ───── immeuble : façade vers +z, centrée en x, au sol en y = 0
STORES=[LIN(x) for x in('7a1420','16324f','1d4a36','8a5a1e','3b2350','20262e')]
def garde_corps(x0,x1,y,z,h=.95,c=(.018,.018,.022)):
    cube(x0,y+h-.04,z-.03,x1,y+h,z+.03,c,PE,'d'); cube(x0,y+.06,z-.015,x1,y+.09,z+.015,c,PE,'d'); cube(x0,y+h-.2,z-.012,x1,y+h-.18,z+.012,c,PE,'d'); n=max(2,int((x1-x0)/.14))
    for i in range(n+1): x=x0+(x1-x0)*i/n; quad([(x-.011,y+.05,z+.012),(x+.011,y+.05,z+.012),(x+.011,y+h,z+.012),(x-.011,y+h,z+.012)],c,PE)
    for i in range(0,n,2): x=x0+(x1-x0)*(i+.5)/n; m=y+h*.45; quad([(x,m-.16,z+.005),(x+.06,m,z+.005),(x,m+.16,z+.005),(x-.06,m,z+.005)],c,PE)
def fenetre(x,y,w,h,z,mur,num,cadre=True,volets=0):   # trou déjà fait dans le mur : retour, châssis, vitre
    e=.24; zz=z-e
    quad([(x-w/2,y,zz),(x-w/2,y,z),(x-w/2,y+h,z),(x-w/2,y+h,zz)][::-1],mur,PI); quad([(x+w/2,y,z),(x+w/2,y,zz),(x+w/2,y+h,zz),(x+w/2,y+h,z)][::-1],mur,PI); quad([(x-w/2,y+h,zz),(x-w/2,y+h,z),(x+w/2,y+h,z),(x+w/2,y+h,zz)][::-1],mur,PI); quad([(x-w/2,y,z),(x-w/2,y,zz),(x+w/2,y,zz),(x+w/2,y,z)][::-1],mur,PI)
    b=(.52,.50,.46); quad([(x-w/2,y,zz),(x+w/2,y,zz),(x+w/2,y+h,zz),(x-w/2,y+h,zz)],(.02,.03,.05),VI,uv=[(-w/2,0),(w/2,0),(w/2,h),(-w/2,h)],num=num)
    for a,c in((-w/2,-w/2+.07),(w/2-.07,w/2),(-.05,.05)): cube(x+a,y,zz,x+c,y+h,zz+.05,b,PE,'nud')
    for v in(0,h*.36,h*.70,h-.07): cube(x-w/2,y+v,zz,x+w/2,y+v+(.07 if v in(0,h-.07) else .035),zz+.04,b,PE,'noe')
    if volets:
        for s in(-1,1): a=x+s*(w/2+.02); g=sorted((a,a+s*w*.5)); cube(g[0],y,z,g[1],y+h,z+.05,volets,PE,'nud'); [cube(g[0]+.05,y+.12+k*.2,z+.05,g[1]-.05,y+.14+k*.2,z+.065,tuple(q*.6 for q in volets),PE,'noed') for k in range(int(h/.2)-1)]
def mur_perce(x0,x1,y0,y1,z,ou,c):   # mur plein autour des ouvertures (x, y, largeur, hauteur)
    X=sorted({x0,x1}|{x+s*w/2 for x,_,w,_ in ou for s in(-1,1)}); Y=sorted({y0,y1}|{v for _,y,_,h in ou for v in(y,y+h)})
    for a,b in zip(X,X[1:]):
        for d,e in zip(Y,Y[1:]):
            m=((a+b)/2,(d+e)/2)
            if any(abs(m[0]-x)<w/2 and y<m[1]<y+h for x,y,w,h in ou): continue
            quad([(a,d,z),(b,d,z),(b,e,z),(a,e,z)],c,PI)
def corniche(x0,x1,y,z,p,c,s=1.):   # moulure en profil, avec retours aux bouts
    P=[(z,y-.30*s),(z+.06*s,y-.30*s),(z+.10*s,y-.18*s),(z+.26*s*p,y-.12*s),(z+.42*s*p,y-.02*s),(z+.42*s*p,y+.08*s),(z,y+.12*s)]
    for (a,b),(d,e) in zip(P,P[1:]): quad([(x0,b,a),(x1,b,a),(x1,e,d),(x0,e,d)],c,PI)
    for x,o in((x0,1),(x1,-1)):
        for (a,b),(d,e) in zip(P,P[1:]): q=[(x,b,z),(x,b,a),(x,e,d),(x,e,z)]; quad(q if o>0 else q[::-1],c,PI)
def boutique(x0,x1,h,r,k,num,rec=.5,etat=None):   # devanture en bois peint, vitrine éclairée, enseigne, store
    c=STORES[k%6]; cl=tuple(min(1,q*1.5+.01) for q in c); z=0.; L=x1-x0; cube(x0,0,z,x0+.22,h-.35,z+.14,c,PE); cube(x1-.22,0,z,x1,h-.35,z+.14,c,PE); cube(x0,h-.95,z,x1,h-.30,z+.20,c,PE); corniche(x0,x1,h-.28,z+.14,.5,c,.5); [cube(x0+q+.05,.2,z+.14,x0+q+.17,h-1.1,z+.155,cl,PE,'nd') for q in(0,L-.22)]
    ye=h-.88; le=min(L-.8,3.6); xm=(x0+x1)/2; quad([(xm-le/2,ye,z+.205),(xm+le/2,ye,z+.205),(xm+le/2,ye+.45,z+.205),(xm-le/2,ye+.45,z+.205)],(1,1,1),EN,uv=[(0,1-(1+num%6)/8),(1,1-(1+num%6)/8),(1,1-(2+num%6)/8),(0,1-(2+num%6)/8)][::1],num=1. if num%5 else .0)
    a,b=x0+.22,x1-.22; xd=(a+b)/2; ou=r.random()<.72; ou=ou if etat is None else etat; dp=.9
    for u,v in((a,xd-dp/2),(xd+dp/2,b)):
        cube(u,0,z-.05,v,.55,z+.08,c,PE,'n'); cube(u+.08,.10,z+.08,v-.08,.45,z+.095,cl,PE,'n')
        quad([(u,.55,z),(v,.55,z),(v,h-.95,z),(u,h-.95,z)],(1,.80,.52) if ou else (.02,.025,.03),BO if ou else VI,uv=[(u-xm,.55),(v-xm,.55),(v-xm,h-.95),(u-xm,h-.95)],num=num+.3)
        for q in(u,v-.05,(u+v)/2-.02): cube(q,.55,z,q+.05,h-.95,z+.05,c,PE,'nud')
        cube(u,h-1.5,z,v,h-1.45,z+.045,c,PE,'noe')
    zr=z-rec; [quad(q,c,PE) for q in([(xd-dp/2,0,z),(xd-dp/2,0,zr),(xd-dp/2,h-.95,zr),(xd-dp/2,h-.95,z)][::-1],[(xd+dp/2,0,zr),(xd+dp/2,0,z),(xd+dp/2,h-.95,z),(xd+dp/2,h-.95,zr)][::-1])]; quad([(xd-dp/2,0,zr),(xd+dp/2,0,zr),(xd+dp/2,h-.95,zr),(xd-dp/2,h-.95,zr)],(1,.80,.52) if ou else (.02,.025,.03),BO if ou else VI,uv=[(xd-dp/2-xm,0),(xd+dp/2-xm,0),(xd+dp/2-xm,h-.95),(xd-dp/2-xm,h-.95)],num=num+.6)
    for q in(xd-dp/2,xd+dp/2-.08): cube(q,0,zr,q+.08,h-.95,zr+.05,c,PE,'nud')
    cube(xd-dp/2,0,zr,xd+dp/2,.3,zr+.045,c,PE,'n'); cube(xd-dp/2,2.2,zr,xd+dp/2,2.28,zr+.045,c,PE,'n')
    if not ou:   # rideau de fer baissé
        cube(a,.02,z+.09,b,h-.95,z+.12,(.20,.21,.22),ME,'n',num=1.)
    elif r.random()<.6:   # store en toile
        d=1.25; y1,y0=h-.98,h-1.55; n=max(4,int(L/.45))
        for i in range(n):
            p,q=x0+.1+(L-.2)*i/n,x0+.1+(L-.2)*(i+1)/n; cc=cl if i%2 else (.62,.58,.50)
            quad([(p,y0,z+d),(q,y0,z+d),(q,y1,z+.2),(p,y1,z+.2)],cc,PE); quad([(q,y0-.005,z+d),(p,y0-.005,z+d),(p,y1-.005,z+.2),(q,y1-.005,z+.2)],tuple(v*.7 for v in cc),PE); quad([(p,y0-.2,z+d),(q,y0-.2,z+d),(q,y0,z+d),(p,y0,z+d)],cc,PE)
def porte_cochere(x0,x1,h,mur,k):
    xm=(x0+x1)/2; w=min(2.3,x1-x0-.6); hp=h-.9; c=LIN(['16281e','2a1a12','14202e'][k%3]); mur_perce(x0,x1,0,h,0,[(xm,0,w,hp)],mur); e=.4
    quad([(xm-w/2,0,0),(xm-w/2,0,-e),(xm-w/2,hp,-e),(xm-w/2,hp,0)],mur,PI); quad([(xm+w/2,0,-e),(xm+w/2,0,0),(xm+w/2,hp,0),(xm+w/2,hp,-e)],mur,PI); quad([(xm-w/2,hp,0),(xm-w/2,hp,-e),(xm+w/2,hp,-e),(xm+w/2,hp,0)],mur,PI)
    quad([(xm-w/2,0,-e),(xm+w/2,0,-e),(xm+w/2,hp,-e),(xm-w/2,hp,-e)],c,PE); cube(xm-.02,0,-e,xm+.02,hp-.7,-e+.03,(.01,.01,.01),PE); cube(xm-w/2,hp-.75,-e,xm+w/2,hp-.65,-e+.08,c,PE)
    for s in(-1,1):
        for y0,y1 in((.25,.95),(1.1,2.0),(2.1,hp-.85)):
            if y1>y0+.2: g=sorted((xm+s*.15,xm+s*(w/2-.15))); cube(g[0],y0,-e,g[1],y1,-e+.05,tuple(q*1.5 for q in c),PE)
        tour((xm+s*.12,1.05,-e+.06),[(0,.06),(.05,.03),(.05,0),(.02,-.02)][::-1],(.55,.38,.12),ME,8,'z')
    for s in(-1,1): cube(xm+s*(w/2+.12)-.12,0,0,xm+s*(w/2+.12)+.12,hp+.1,.07,mur,PI)
    cube(xm-w/2-.24,hp,0,xm+w/2+.24,hp+.28,.11,mur,PI); cube(xm-.18,hp-.05,.0,xm+.18,hp+.38,.17,mur,PI)
def immeuble(nm,W,et,graine,teinte,rdc):
    r=np.random.default_rng(graine); H0=4.3; nb=round(W/2.75); T=W/nb; X=[-W/2+T*(i+.5) for i in range(nb)]; mur=teinte; D=11; vol=[0,0,0,LIN('8d8f86'),LIN('5f6f74')][graine%5]
    objet(nm+'_bas'); i=0; num=graine*7; pc=int(r.integers(0,nb))
    while i<nb:
        if i==pc: porte_cochere(-W/2+T*i,-W/2+T*(i+1),H0,mur,graine); i+=1; continue
        n=2 if i+1<nb and i+1!=pc else 1; a,b=-W/2+T*i,-W/2+T*(i+n)
        if rdc and n==2:
            cube(a,0,-.1,a+.35,H0,.10,mur,PI); cube(b-.35,0,-.1,b,H0,.10,mur,PI); quad([(a+.35,H0-.25,.02),(b-.35,H0-.25,.02),(b-.35,H0,.02),(a+.35,H0,.02)],mur,PI); boutique(a+.35,b-.35,H0-.2,r,num,num)
        else:
            ou=[(a+T*(q+.5),1.05,1.2,2.2) for q in range(n)]; mur_perce(a,b,0,H0,0,ou,mur)
            for q in ou: fenetre(q[0],q[1],q[2],q[3],0,mur,r.random()); garde_corps(q[0]-.6,q[0]+.6,q[1]+.02,-.05,.9); cube(q[0]-.75,q[1]-.12,0,q[0]+.75,q[1],.12,mur,PI)
        num+=3; i+=n
    cube(-W/2,0,-.02,W/2,.45,.05,tuple(q*.72 for q in mur),PI,'n') if not rdc else None
    for x,o in((-W/2,1),(W/2,-1)): q=[(x,0,-D),(x,0,0),(x,H0,0),(x,H0,-D)]; quad(q if o>0 else q[::-1],mur,PI)
    objet(nm+'_haut'); y=H0; corniche(-W/2,W/2,y+.12,0,.8,mur,.8)
    for f in range(et):
        h=[3.45,3.25,3.15,3.0,2.95,2.9][min(f,5)]; hw=[2.35,2.25,2.1,2.0,1.9,1.9][min(f,5)]; w=1.18; bas=.42; ou=[(x,y+bas,w,hw) for x in X]; mur_perce(-W/2,W/2,y,y+h,0,ou,mur); filant=f in(1 if et>4 else 0,et-1)
        for q in ou:
            x=q[0]; fenetre(*q[:4],0,mur,r.random(),volets=vol if not filant and f<et-1 else 0)
            if not vol or filant or f==et-1:
                for s in(-1,1): cube(x+s*(w/2+.09)-.09,y+bas,0,x+s*(w/2+.09)+.09,y+bas+hw,.06,mur,PI)
            cube(x-w/2-.18,y+bas+hw,0,x+w/2+.18,y+bas+hw+.17,.08,mur,PI)
            if f<2: cube(x-w/2-.26,y+bas+hw+.17,0,x+w/2+.26,y+bas+hw+.25,.24,mur,PI); [cube(x+s*(w/2+.09)-.07,y+bas+hw-.12,0,x+s*(w/2+.09)+.07,y+bas+hw+.17,.18,mur,PI) for s in(-1,1)]
            elif f<4: cube(x-.10,y+bas+hw-.03,0,x+.10,y+bas+hw+.24,.13,mur,PI)
            if not filant: garde_corps(x-w/2+.01,x+w/2-.01,y+bas,.03,.85); cube(x-w/2-.1,y+bas-.10,0,x+w/2+.1,y+bas,.12,mur,PI)
        if filant:   # balcon sur toute la façade, avec ses consoles
            p=.78; yb=y+.40; cube(-W/2+.1,yb-.16,0,W/2-.1,yb,p,mur,PI); cube(-W/2+.06,yb-.22,0,W/2-.06,yb-.16,p-.1,mur,PI); garde_corps(-W/2+.14,W/2-.14,yb,p-.05)
            for x in[-W/2+.3]+[a+T/2 for a in X[:-1]]+[W/2-.3]: cube(x-.10,yb-.62,0,x+.10,yb-.2,.22,mur,PI); cube(x-.10,yb-.40,.22,x+.10,yb-.2,.55,mur,PI)
        else: cube(-W/2,y+h-.10,0,W/2,y+h+.04,.07,mur,PI)
        for x,o in((-W/2,1),(W/2,-1)): q=[(x,y,-D),(x,y,0),(x,y+h,0),(x,y+h,-D)]; quad(q if o>0 else q[::-1],tuple(v*.85 for v in mur),PI if o>0 else BR,num=.5)
        y+=h
    corniche(-W/2-.02,W/2+.02,y+.28,0,1.35,mur,1.15); n=int(W/.55); [cube(-W/2+W*(i+.5)/n-.09,y-.06,0,-W/2+W*(i+.5)/n+.09,y+.14,.24,mur,PI) for i in range(n)]
    # comble brisé en zinc, lucarnes, cheminées
    zc=(.30,.335,.38); y0=y+.40; hm=2.75; rec=.95; quad([(-W/2,y0,.30),(W/2,y0,.30),(W/2,y0,-.05),(-W/2,y0,-.05)],zc,ZN)
    n=nb*2
    for i in range(n): a,b=-W/2+W*i/n,-W/2+W*(i+1)/n; quad([(a,y0,-.05),(b,y0,-.05),(b,y0+hm,-.05-rec),(a,y0+hm,-.05-rec)],zc,ZN)
    cube(-W/2,y0+hm-.06,-1.12,W/2,y0+hm+.08,-.92,zc,ZN); quad([(-W/2,y0+hm+.05,-1),(W/2,y0+hm+.05,-1),(W/2,y0+hm+1.3,-D/2),(-W/2,y0+hm+1.3,-D/2)],zc,ZN); quad([(W/2,y0+hm+.05,-D),(-W/2,y0+hm+.05,-D),(-W/2,y0+hm+1.3,-D/2),(W/2,y0+hm+1.3,-D/2)],zc,ZN)
    for i,x in enumerate(X):
        if nb>5 and i%2 and graine%2: continue
        w,h=1.05,1.75; yl=y0+.35; zf=.0; cube(x-w/2-.16,yl-.05,-.8,x-w/2,yl+h,zf,mur,PI); cube(x+w/2,yl-.05,-.8,x+w/2+.16,yl+h,zf,mur,PI); cube(x-w/2-.2,yl-.2,-.5,x+w/2+.2,yl,zf+.05,mur,PI); cube(x-w/2-.26,yl+h,-1.2,x+w/2+.26,yl+h+.16,zf+.12,mur,PI)
        for k in range(5): a0,a1=pi*k/5,pi*(k+1)/5; f=lambda a:(x-cos(a)*(w/2+.26),yl+h+.14+sin(a)*.38); p,q=f(a0),f(a1); quad([(p[0],p[1],zf+.10),(q[0],q[1],zf+.10),(q[0],q[1],-1.3),(p[0],p[1],-1.3)][::-1],zc,ZN); quad([(p[0],yl+h+.14,zf+.10),(q[0],yl+h+.14,zf+.10),(q[0],q[1],zf+.10),(p[0],p[1],zf+.10)],mur,PI)
        fenetre(x,yl,w,h,zf+.02,mur,r.random())
    for x,o in((-W/2,1),(W/2,-1)):
        for P in([(x,y0-.4,-D),(x,y0-.4,-.05),(x,y0+hm,-1),(x,y0+hm,-D)],[(x,y0+hm,-D),(x,y0+hm,-1),(x,y0+hm+1.3,-D/2),(x,y0+hm+1.3,-D/2-.01)]): quad(P if o>0 else P[::-1],(.36,.17,.11),BR)
        cb=(.38,.18,.12); xa,xb=(x,x+.55) if o>0 else (x-.55,x); yt=y0+hm+2.1
        for z0,z1 in((-3.4,-1.7),(-8.8,-6.9)):
            cube(xa,y0+hm-.6,z0,xb,yt,z1,cb,BR,''); cube(xa-.06,yt-.18,z0-.06,xb+.06,yt,z1+.06,mur,PI,'')
            for q in np.arange(z0+.25,z1-.1,.36): tour(((xa+xb)/2,yt,q),[(.12,0),(.09,.42),(.11,.45),(0,.45)],(.42,.16,.08),PE,7)
    for x in(-W/2+.12,): tour((x,H0,.10),[(.055,0),(.055,y-H0+.1)],(.16,.17,.18),ME,6)
    return y0+hm+2.6
MURS=[LIN(x) for x in('d9cdb4','cfc2a8','e0d7c4','c9bca6','d6c6a6','ded2bd')]
HT=[immeuble(f'imm{i}',W,et,11+i*3,MURS[i],True) for i,(W,et) in enumerate(((16.5,5),(13.75,5),(19.25,4),(11,5),(16.5,4),(13.75,6)))]
# les magasins voisins d'un petit commerce, plaqués sur le mur (rue.gd _voisins) : six ouverts, trois fermés
for i in range(9): objet(f'bout{i}'); boutique(-1.78,1.78,4.0,np.random.default_rng(3 if i%2 else 5),[0,1,2,3,4,5,1,3,5][i],i+1 if i<6 else 31+i,rec=0,etat=i<6)
# ───── mobilier
NOIR=(.020,.024,.024); VERT=LIN('17352a')
objet('lampadaire'); tour((0,0,0),[(.20,0),(.20,.12),(.13,.2),(.12,.55),(.07,.65),(.055,.8),(.045,3.4),(.07,3.45),(.05,3.55)],NOIR,PE,12)
for s in(-1,1): barre((0,3.35,0),(s*.5,3.36,0),.024,NOIR,PE); barre((0,2.95,0),(s*.36,3.35,0),.018,NOIR,PE); tour((s*.5,3.30,0),[(.03,0),(.10,.05),(.11,.08)],NOIR,PE,10); a=np.linspace(-pi/2,pi/2,8); tour((s*.5,3.55,0),[(.15*cos(q),.17*sin(q)) for q in a],(1,.70,.38),LU,12); tour((s*.5,3.70,0),[(.09,0),(.03,.06),(0,.12)],NOIR,PE,10)
objet('banc')
for z in(-.62,.62): cube(z-.03,0,-.22,z+.03,.42,.2,VERT,PE,''); cube(z-.03,.42,-.24,z+.03,.88,-.18,VERT,PE,'')
for k in range(5): cube(-.9,.42,-.20+k*.09,.9,.455,-.13+k*.09,LIN('5a3c1f'),PE,'')
for k in range(3): cube(-.9,.55+k*.12,-.20,.9,.64+k*.12,-.165,LIN('5a3c1f'),PE,'')
objet('potelet'); tour((0,0,0),[(.045,0),(.045,.95),(.06,.97),(.06,1.02),(.03,1.08),(0,1.10)],NOIR,PE,8)
objet('corbeille'); tour((0,.25,0),[(.0,0),(.19,0),(.21,.62),(.23,.62),(.23,.66)],LIN('2c5f3b'),PE,12); tour((0,0,0),[(.03,0),(.03,1.15),(0,1.16)],NOIR,PE,6); tour((0,1.0,0),[(.24,0),(.24,.03),(.05,.09)],NOIR,PE,12)
objet('morris'); tour((0,0,0),[(.75,0),(.75,.35),(.62,.42),(.60,.5),(.60,.51)],VERT,PE,20)
for j in range(20): a,b=2*pi*j/20,2*pi*(j+1)/20; f=lambda q,y:(.6*cos(q),y,.6*sin(q)); quad([f(b,.5),f(a,.5),f(a,3.1),f(b,3.1)],(1,1,1),EN,uv=[(1.5+j*.15+.15,0),(1.5+j*.15,0),(1.5+j*.15,1),(1.5+j*.15+.15,1)],num=2.)
tour((0,3.1,0),[(.60,0),(.80,.05),(.82,.16),(.70,.22),(.68,.42),(.55,.75),(.30,1.05),(.10,1.18),(.06,1.3),(.09,1.36),(0,1.5)],VERT,PE,20)
objet('kiosque'); [cube(-1.5,0,-1.1,1.5,.12,1.1,VERT,PE,'')]; cube(-1.45,.12,-1.05,1.45,2.4,-.95,VERT,PE,''); [cube(x0,.12,-1.05,x1,2.4,.9,VERT,PE,'') for x0,x1 in((-1.45,-1.35),(1.35,1.45))]; cube(-1.45,.12,.75,1.45,.95,.9,VERT,PE,'')
quad([(-1.35,.95,-.2),(1.35,.95,-.2),(1.35,2.4,-.2),(-1.35,2.4,-.2)],(1,.86,.62),BO,num=3.3); quad([(-1.35,2.38,-.2),(-1.35,2.38,.9),(1.35,2.38,.9),(1.35,2.38,-.2)],(1,.85,.6),LU); quad([(-1.35,.95,.9),(1.35,.95,.9),(1.35,.95,-.2),(-1.35,.95,-.2)],(.5,.35,.2),PE)
for x in(-1,-.35,.3,.95): quad([(x-.28,.97,.70),(x+.28,.97,.70),(x+.28,1.25,.25),(x-.28,1.25,.25)],(.8,.75,.65),BO,num=3.3)
cube(-1.7,2.4,-1.25,1.7,2.62,1.35,VERT,PE,''); quad([(-1.2,2.44,1.36),(1.2,2.44,1.36),(1.2,2.60,1.36),(-1.2,2.60,1.36)],(1,1,1),EN,uv=[(0,1),(1,1),(1,.875),(0,.875)],num=1.)
for a,b,y,z in((1.7,1.3,2.62,.95),(.7,.5,3.0,.6)): P=lambda q,h:[(-q,h,q*.72),(q,h,q*.72),(q,h,-q*.72),(-q,h,-q*.72)]; A,B=P(a,y),P(a*.42,y+.38); [quad([A[i],A[(i+1)%4],B[(i+1)%4],B[i]],VERT,PE) for i in range(4)]
tour((0,3.35,0),[(.12,0),(.05,.2),(.09,.28),(0,.42)],LIN('b08a35'),ME,8)
objet('metro')   # une bouche de métro : trémie, garde-corps en fonte, panneau lumineux
for s in(-1,1): cube(s*1.35-.10,0,-2.6,s*1.35+.10,.45,2.4,MURS[1],PI,''); [cube(s*1.35-.015,.45,z-.015,s*1.35+.015,1.15,z+.015,VERT,PE,'d') for z in np.arange(-2.5,2.4,.16)]; cube(s*1.35-.04,1.12,-2.6,s*1.35+.04,1.18,2.4,VERT,PE,'')
cube(-1.45,0,-2.7,1.45,.45,-2.5,MURS[1],PI,''); [cube(x-.015,.45,-2.6,x+.015,1.15,-2.57,VERT,PE,'d') for x in np.arange(-1.3,1.35,.16)]; cube(-1.45,1.12,-2.64,1.45,1.18,-2.56,VERT,PE,'')
for i in range(8): z=2.2-i*.34; quad([(-1.25,-.02-i*.001,z+.34),(1.25,-.02-i*.001,z+.34),(1.25,.01,z),(-1.25,.01,z)],tuple(q*max(.03,(.55-.08*i)) for q in MURS[1]),PI)
quad([(-1.25,.012,-.5),(1.25,.012,-.5),(1.25,.012,-2.5),(-1.25,.012,-2.5)],(.006,.006,.008),PE)
for s in(-1,1): tour((s*1.35,0,2.45),[(.07,0),(.05,.4),(.04,2.9)],VERT,PE,8); tour((s*1.35,3.0,2.45),[(.0,-.12),(.10,-.08),(.12,0),(.08,.12),(0,.18)],(1,.45,.12),LU,10)
cube(-1.0,2.45,2.42,1.0,2.85,2.48,VERT,PE,''); quad([(-.95,2.49,2.485),(.95,2.49,2.485),(.95,2.81,2.485),(-.95,2.81,2.485)],(1,1,1),EN,uv=[(0,.125),(1,.125),(1,0),(0,0)],num=1.)
objet('feu'); tour((0,0,0),[(.08,0),(.06,.3),(.05,3.1)],NOIR,PE,8); cube(-.14,2.3,.04,.14,3.1,.28,NOIR,PE,''); [tour((0,2.97-.24*k,.28),[(0,.02),(.09,.012),(.09,0)][::-1],[(1,.06,.03),(.05,.03,0),(0,.04,.015)][k],LU if k==0 else PE,10,'z') for k in range(3)]
objet('panneau_p'); tour((0,0,0),[(.03,0),(.03,2.5)],(.3,.3,.31),ME,6); cube(-.25,2.0,.02,.25,2.5,.05,LIN('123a8a'),PE,'')
objet('terre_plein'); cube(-13.5,0,-3.2,13.5,.12,3.2,(.62,.60,.56),10,'d',num=1.); [cube(-13.56,0,z-.08,13.56,.135,z+.08,(.8,.78,.74),PI,'d') for z in(-3.2,3.2)]; [cube(x-.08,0,-3.2,x+.08,.135,3.2,(.8,.78,.74),PI,'d') for x in(-13.5,13.5)]
objet('sol_rue'); cube(-15,-.2,-3.3,15,0,4,(1,1,1),10,'nsoed',num=0.)
for z0,z1 in((-7.4,-3.3),(4,7.6)): cube(-15,-.2,z0,15,.01,z1,(.62,.60,.56),10,'nsoed',num=1.); cube(-15,0,(-3.38 if z0<0 else 3.95),15,.03,(-3.24 if z0<0 else 4.1),(.8,.78,.74),PI,'d')
# ───── arbres : platanes, tronc et branches en tubes, feuillage en plaques de feuilles
def arbre(nm,graine,H=8.5):
    objet(nm); r=np.random.default_rng(graine); ec=(.115,.10,.075); F=[]
    def br(p,d,L,ra,n):
        q=p+d*L; barre(p,q,(ra,ra*.68),ec,PI,8 if n>2 else 5)
        if n<=1: F.append(q); F.append(p+d*L*.5)
        if n==0: return
        for k in range(3 if n>1 else 2): e=d+r.normal(0,.55,3); e[1]=abs(e[1])*.7+.12; br(q,e/np.linalg.norm(e),L*r.uniform(.62,.82),ra*.62,n-1)
    br(np.zeros(3),np.array((.02,1,.01)),H*.33,.17,4); F=np.array(F); ce=F.mean(0); R=np.ptp(F,0)/2; k=0
    F=F[r.permutation(len(F))[:150]]
    for f in F:
        for _ in range(2):
            c=f+r.normal(0,.35,3); s=r.uniform(.75,1.25); u=r.normal(0,1,3); u/=np.linalg.norm(u); v=np.cross(u,r.normal(0,1,3)); v/=np.linalg.norm(v); n=(c-ce)/R+np.array((0,.35,0)); n/=np.linalg.norm(n); d=min(1,np.linalg.norm((c-ce)/R)); t=.45+.55*d; g=r.uniform(.75,1.15)
            quad([c-u*s-v*s,c+u*s-v*s,c+u*s+v*s,c-u*s+v*s],(.10*g*1.25,.15*g,.030*g),FE,uv=[(0,0),(1,0),(1,1),(0,1)],n=np.tile(n,(4,1)),ao=t*(.55+.45*max(0,min(1,(c[1]-H*.35)/(H*.5)))))
arbre('arbre0',5); arbre('arbre1',18,7.6)
objet('grille_arbre'); quad([(-.9,.012,.9),(.9,.012,.9),(.9,.012,-.9),(-.9,.012,-.9)],(.02,.021,.022),ME); [quad([(x-.03,.016,.86),(x+.03,.016,.86),(x+.03,.016,-.86),(x-.03,.016,-.86)],(.06,.06,.062),ME) for x in np.arange(-.8,.85,.13)]
# ───── ombres : rayons sur l'objet lui-même (et le sol)
import bpy; from mathutils.bvhtree import BVHTree; from mathutils import Vector
rg=np.random.default_rng(3); U=rg.normal(0,1,(28,3)); U/=np.linalg.norm(U,axis=1)[:,None]
def occlusion(L,n):
    V=[];F=[]
    for q in L:
        if q[3] in(FE,LU): continue
        i=len(V); V+=[tuple(p) for p in q[0]]; F.append((i,i+1,i+2,i+3))
    if n not in('arbre0','arbre1') and not n.endswith('_haut') and n!='grille_arbre': i=len(V); V+=[(-60,0,60),(60,0,60),(60,0,0 if 'imm' in n else -60),(-60,0,0 if 'imm' in n else -60)]; F.append((i,i+1,i+2,i+3))
    b=BVHTree.FromPolygons(V,F,epsilon=0.0); C={}; dm=2.6 if 'imm' in n else 1.2; o=[]
    for P,N,_,t,_,_,a in L:
        if a is not None or t in(LU,EN,FE): o.append(np.full(4,1. if a is None else a)); continue
        m=P.mean(0); r=[]
        for p,q in zip(P,N):
            p=p*.42+m*.58 if abs(q[2])>.9 and t==PI and 'imm' in n else p*.93+m*.07; k=tuple(np.round((*p,*q),2))
            if k not in C:
                h=0; s=U[(U@q)>.08]; O_=Vector(p+q*.012)
                for d in s:
                    l=b.ray_cast(O_,Vector(d),dm)[3]
                    if l is not None: h+=1-(l/dm)**1.3
                C[k]=1-h/max(1,len(s))
            r.append(C[k])
        o.append(np.array(r))
    return o
# ───── enseignes : le texte seul, découpé dans la planche
from PIL import Image,ImageDraw,ImageFont; import io; from fontTools.ttLib import TTFont
def police(f,t): q=TTFont(f'godot/assets/polices/{f}.woff2'); q.flavor=None; b=io.BytesIO(); q.save(b); b.seek(0); return ImageFont.truetype(b,t)
A=Image.new('RGBA',(1024,1024),(226,190,120,0)); d=ImageDraw.Draw(A)
for i,(x,f,c) in enumerate((('MÉTRO','barlow-semi-condensed-latin-700-normal',(255,214,110)),('Épicerie des Quais','bodoni-moda-latin-700-normal',(236,214,168)),('Café de la Place','bodoni-moda-latin-500-italic',(246,226,190)),('Mode Colette','bodoni-moda-latin-500-italic',(240,220,190)),('TABAC MOREL','barlow-semi-condensed-latin-700-normal',(240,232,215)),('PHARMACIE','barlow-semi-condensed-latin-600-normal',(235,240,245)),('Brasserie Valmère','bodoni-moda-latin-700-normal',(238,206,130)),('PRESSE · JOURNAUX','barlow-semi-condensed-latin-700-normal',(245,238,220)))):
    p=police(f,92); w=d.textlength(x,font=p); d.text((512-w/2,i*128+8),x,font=p,fill=c+(255,))
n=np.array(A); n[...,:3][n[...,3]==0]=(230,205,150); Image.fromarray(n).save('godot/assets/tex/rue_ens.webp',quality=92,exact=True)
# ───── écriture du .glb
B=bytearray(); J={'asset':{'version':'2.0','generator':'rue.py'},'scene':0,'scenes':[{'nodes':[]}],'nodes':[],'meshes':[],'accessors':[],'bufferViews':[],'materials':[{'name':'rue'},{'name':'rue_d','doubleSided':True}]}
def acc(a,ty,ct,cible=34962):
    while len(B)%4: B.append(0)
    J['bufferViews'].append({'buffer':0,'byteOffset':len(B),'byteLength':a.nbytes,'target':cible}); B.extend(a.tobytes()); d={'bufferView':len(J['bufferViews'])-1,'componentType':ct,'count':len(a),'type':ty}
    if ty=='VEC3' and cible==34962 and 'min' not in d: d['min']=[float(x) for x in a.min(0)]; d['max']=[float(x) for x in a.max(0)]
    J['accessors'].append(d); return len(J['accessors'])-1
for n,L in G.items():
    o=occlusion(L,n); PR=[]
    for mt in(0,1):
        S=[(q,a) for q,a in zip(L,o) if (q[3] in(FE,EN))==bool(mt)]
        if not S: continue
        P=np.concatenate([q[0] for q,_ in S]).astype('f4'); N=np.concatenate([q[1] for q,_ in S]); N[np.linalg.norm(N,axis=1)<1e-6]=(0,1,0); N=(N/np.linalg.norm(N,axis=1)[:,None]).astype('f4'); T=np.concatenate([q[2] for q,_ in S]).astype('f4'); C=np.concatenate([np.column_stack([np.tile(q[4],(4,1)),a]) for q,a in S]).astype('f4'); K=np.concatenate([np.tile((q[3],q[5]),(4,1)) for q,_ in S]).astype('f4')
        I=(np.arange(len(S))[:,None]*4+np.array((0,1,2,0,2,3))).ravel().astype('u4'); PR.append({'attributes':{'POSITION':acc(P,'VEC3',5126),'NORMAL':acc(N,'VEC3',5126),'TEXCOORD_0':acc(T,'VEC2',5126),'TEXCOORD_1':acc(K,'VEC2',5126),'COLOR_0':acc(C.clip(0,1),'VEC4',5126)},'indices':acc(I,'SCALAR',5125,34963),'material':mt})
    J['meshes'].append({'name':n,'primitives':PR}); J['nodes'].append({'name':n,'mesh':len(J['meshes'])-1}); J['scenes'][0]['nodes'].append(len(J['nodes'])-1); print(n,len(L)*2,'triangles',round(max(float(q[0][:,1].max()) for q in L),1),'m')
while len(B)%4: B.append(0)
J['buffers']=[{'byteLength':len(B)}]; j=json.dumps(J).encode(); j+=b' '*(-len(j)%4)
open('godot/assets/decor/rue.glb','wb').write(struct.pack('<4sII',b'glTF',2,28+len(j)+len(B))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(B),b'BIN\0')+bytes(B)); print(round(len(B)/1e6,1),'Mo')
