"""Répare la Mustang ou la Tesla (une seule fois, sur le modèle sorti de ville_autos.py) : python3 tools/art/mustang.py [mustang|model3]
Leurs roues avant étaient soudées à la caisse, et vitres, phares et plastiques passaient pour de la peinture.
Le genre de chaque face va dans l'alpha des sommets (voir ville_autos.py)."""
import json,struct,sys,numpy as np
CAR=(sys.argv+['mustang'])[1]; TES=CAR=='model3'; F='godot/assets/ville/autos/%s.glb'%CAR
f=open(F,'rb').read(); n=struct.unpack('<I',f[12:16])[0]; J=json.loads(f[20:20+n]); B=f[28+n:]
TY={5126:'f4',5123:'u2',5121:'u1',5125:'u4'}; NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def acc(i):
    a=J['accessors'][i]; v=J['bufferViews'][a['bufferView']]; c=NC[a['type']]
    return np.frombuffer(B,TY[a['componentType']],a['count']*c,v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,c)
q=[x for x in J['nodes'] if x['name']=='caisse'][0]; p=J['meshes'][q['mesh']]['primitives'][0]; at=p['attributes']
P,N,U=[acc(at[k]) for k in('POSITION','NORMAL','TEXCOORD_0')]; I=acc(p['indices']).ravel().astype(int).reshape(-1,3)
k=np.unique(P.round(3),axis=0,return_inverse=True)[1].ravel(); par=list(range(k.max()+1))
def fd(x):
    while par[x]!=x: par[x]=par[par[x]]; x=par[x]
    return x
for t in I:
    a=fd(k[t[0]])
    for z in t[1:]: par[fd(k[z])]=a
g=np.array([fd(k[t[0]]) for t in I]); u=(U[I]%1).mean(1); cel=np.where(u[:,1]<.125,(u[:,0]*8).astype(int),9); m=P[I].mean(1)
gros=np.bincount(g).argmax(); garde=np.ones(len(I),bool); al=np.full(len(I),1.0); sombre=np.zeros(len(I),bool)
T=P.max(0)
for z in np.unique(g):
    s=g==z; X=P[I[s].ravel()]; lo,hi=X.min(0),X.max(0)
    if (s.sum()==156 or TES) and lo[1]<.02 and hi[1]<.8 and lo[2]>.6 and hi[2]-lo[2]<1: garde[s]=False                      # une roue soudée
    if not TES and s.sum()==54 and hi[2]<-2: al[s]=.6                              # sorties d'échappement
for i in range(len(I)):
    if al[i]!=1: continue
    c=cel[i]; x,y,z=m[i]
    if TES:
        verre=y>.62*T[1] and c==2; al[i]=.4 if verre else 1. if c==9 else .2 if c in(3,4,7) and z>1.5 else 0. if (c==6 or c in(3,7)) and z<-1.5 else .2 if c==5 else .8
        continue
    if c==2:
        if g[i]==gros and y>.92 and z>-1.95: al[i]=.4
        else: al[i]=.8; sombre[i]=True
    elif c in(0,1): al[i]=.8
    elif c==3 and z>1.6 and .55<y<.9 and abs(x)>.45: al[i]=.2
    elif c in(4,5): al[i]=.2
    elif c==6: al[i]=0
print('roues ôtées',(~garde).sum()); assert (~garde).sum()>200,'déjà réparée ?'
I=I[garde]; al=al[garde]; sombre=sombre[garde]; v=I.ravel()
W=np.concatenate([P[v],N[v],U[v],np.ones((len(v),3),'f4'),np.repeat(al,3)[:,None]],1).astype('f4'); W[np.repeat(sombre,3),6:8]=(.187,.06)
if TES: W[np.repeat(cel[garde]==9,3),6:8]=(.5,.5)   # le dégradé de l'image gênait la nouvelle peinture
W,inv=np.unique(W,axis=0,return_inverse=True); inv=inv.ravel()
new=bytearray(B); 
def ajoute(d,t,c,cible):
    while len(new)%4: new.append(0)
    J['bufferViews'].append(dict(buffer=0,byteOffset=len(new),byteLength=d.nbytes,target=cible)); new.extend(d.tobytes())
    a=dict(bufferView=len(J['bufferViews'])-1,componentType=c,count=len(d),type=t)
    if t=='VEC3': a['min']=d.min(0).tolist(); a['max']=d.max(0).tolist()
    J['accessors'].append(a); return len(J['accessors'])-1
for nom,a,b,t in(('POSITION',0,3,'VEC3'),('NORMAL',3,6,'VEC3'),('TEXCOORD_0',6,8,'VEC2'),('COLOR_0',8,12,'VEC4')): at[nom]=ajoute(W[:,a:b].copy(),t,5126,34962)
p['indices']=ajoute(inv.astype('u2').reshape(-1,1),'SCALAR',5123,34963)
while len(new)%4: new.append(0)
J['buffers'][0]['byteLength']=len(new); s=json.dumps(J,separators=(',',':')).encode(); s+=b' '*(-len(s)%4)
open(F,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(s)+len(new))+struct.pack('<I4s',len(s),b'JSON')+s+struct.pack('<I4s',len(new),b'BIN\0')+new)
print(CAR,len(W),'sommets',{str(a):int((al==a).sum()) for a in np.unique(al)})
