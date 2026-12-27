#!/usr/bin/env python3
# Silhouette de chaque voiture et moto (hauteur, demi-largeur, dessous en 40 tranches de l'arrière vers l'avant), écrite dans data/ville_autos.json : sert à poser ailerons, jupes, échappements (Tuning).
import json,struct,numpy as np,os,sys
D='godot/assets/ville/autos/'; F='godot/data/ville_autos.json'; J=json.load(open(F)); NB=40
CT={5121:'u1',5123:'<u2',5125:'<u4',5126:'<f4'}; NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
for n in J:
    d=open(D+n+'.glb','rb').read(); l=struct.unpack('<I',d[12:16])[0]; G=json.loads(d[20:20+l]); B=d[28+l:]
    def acc(i): a=G['accessors'][i]; v=G['bufferViews'][a['bufferView']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); k=NC[a['type']]; return np.frombuffer(B,CT[a['componentType']],a['count']*k,o).reshape(-1,k)
    P=[]
    for no in G['nodes']:
        if 'mesh' not in no or no['name'] in('butin',): continue
        for p in G['meshes'][no['mesh']]['primitives']: P.append((acc(p['attributes']['POSITION'])[acc(p['indices']).ravel()]+np.array(no.get('translation',[0,0,0])),no['name']))
    def pts(f): Q=np.concatenate([p for p,m in P if f(m)]).reshape(-1,3,3); r=np.random.default_rng(1).dirichlet([1,1,1],12); return np.concatenate([Q.reshape(-1,3),np.einsum('ij,njk->nik',r,Q).reshape(-1,3)])
    A=pts(lambda m:not m.startswith('r')); W,H,L=J[n]['taille']; k=np.clip(((A[:,2]/L+.5)*NB).astype(int),0,NB-1); h=[];w=[];b=[]; mo=J[n].get('moto')
    for i in range(NB):
        q=A[k==i]; c=q[abs(q[:,0])<(.25*W if not mo else .12)]; h.append(round(float(c[:,1].max()),3) if len(c) else 0); m=q[(q[:,1]>.22*H)&(q[:,1]<.55*H)]; w.append(round(float(np.quantile(abs(m[:,0]),.985)),3) if len(m) else 0); b.append(round(float(np.quantile(c[:,1],.01)),3) if len(c) else 0)
    J[n]['haut']=h; J[n]['large']=w; J[n]['bas']=b
json.dump(J,open(F,'w'),ensure_ascii=False,separators=(',',':'))
for n in ('golf','e46','720s','sport'): print(n,J[n]['taille'],J[n]['haut'][:14],J[n]['large'][::6],J[n]['bas'][:5],J[n]['bas'][-5:])
