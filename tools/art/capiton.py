#!/usr/bin/env python3
# Cuir capitonné en losanges pour les murs, les façades de bar et les banquettes : godot/assets/tex/capiton{,_n,_r}.webp (gris clair, teinté par le jeu)
import numpy as np
from PIL import Image
from scipy import ndimage as nd
N=1024; g=np.random.default_rng(4); y,x=np.mgrid[0:N,0:N]/N; k=4
u,v=(x*k+y*k)%1,(x*k-y*k)%1          # losanges : un bouton à chaque croisement
du,dv=np.minimum(u,1-u),np.minimum(v,1-v)
h=(np.sin(np.pi*u)*np.sin(np.pi*v))**.42                                   # le bombé de chaque coussin
pli=np.exp(-(du/.035)**2)+np.exp(-(dv/.035)**2); d=np.hypot(du,dv)
h-=.16*pli; bt=d<.052; cr=np.exp(-(d/.10)**2); h-=.35*cr; h=np.where(bt,.05+.22*np.sqrt(np.clip(1-(d/.052)**2,0,1)),h)
w=lambda s:nd.gaussian_filter(g.standard_normal((N,N)),s,mode='wrap'); grain=w(1.4); grain/=grain.std(); a=np.arctan2(dv,du+1e-6); rides=np.exp(-((d-.13)/.07)**2)*np.sin(a*26)*.022
H=h*34+rides*34+grain*.16
gx,gy=(np.roll(H,-1,1)-np.roll(H,1,1))/2,(np.roll(H,-1,0)-np.roll(H,1,0))/2; n=np.dstack([-gx,gy,np.ones_like(gx)]); n/=np.linalg.norm(n,axis=2)[...,None]
S='godot/assets/tex/capiton'
Image.fromarray(((n*.5+.5)*255).astype('u1')).save(S+'_n.webp',quality=92)
oc=np.clip(.42+.62*np.clip(h,0,1)+grain*.012,0,1); oc=np.where(bt,.62,oc); Image.fromarray((np.dstack([oc]*3)*238).astype('u1')).save(S+'.webp',quality=90)
r=np.clip(.40+.22*(1-np.clip(h,0,1))+grain*.02,0,1); Image.fromarray((np.dstack([r]*3)*255).astype('u1')).save(S+'_r.webp',quality=88)
