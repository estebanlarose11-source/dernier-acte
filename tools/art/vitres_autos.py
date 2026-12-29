"""Vitres, phares et feux des 205 et 206, dont l'image ne distingue rien de la peinture : python3 tools/art/vitres_autos.py
Le genre de chaque face va dans l'alpha des sommets (voir ville_autos.py). Peut être relancé sans risque."""
import json,struct,numpy as np
from PIL import Image
D='godot/assets/ville/autos/'
def genre(c,k,m,T):   # couleur, milieu de la face, taille → alpha
    r,g,b=k; cl=min(k); y=m[1]/T[1]; z=m[2]/T[2]; avant=z>.36; arr=z<-.36
    if c=='205':
        if b>.7 and r<.3: return .4
        if avant and cl>.75 and .38<y<.62: return .2
        if arr and r>.5 and y>.35 and y<.62 and (g>.4 or (r>.6 and g<.15)): return 0. if g>.4 else 1.
    if c=='206':
        gris=max(k)-cl<.12
        if gris and cl>.45 and y>.60: return .4
        if gris and cl>.6 and z>.28 and .25<y<.60: return .2
        if r>.7 and g>.3 and b<.3 and z<-.25: return 0.
    return 1.
for c in('205','206'):
    F=D+c+'.glb'; f=open(F,'rb').read(); n=struct.unpack('<I',f[12:16])[0]; J=json.loads(f[20:20+n]); B=bytearray(f[28+n:])
    def acc(i):
        a=J['accessors'][i]; v=J['bufferViews'][a['bufferView']]; q={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
        return np.frombuffer(bytes(B),{5126:'f4',5123:'u2',5121:'u1',5125:'u4'}[a['componentType']],a['count']*q,v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,q)
    p=J['meshes'][[x for x in J['nodes'] if x['name']=='caisse'][0]['mesh']]['primitives'][0]; at=p['attributes']; A=np.asarray(Image.open(D+J['materials'][p['material']]['name']+'.webp').convert('RGB'))
    P,N,U,C=[acc(at[k]) for k in('POSITION','NORMAL','TEXCOORD_0','COLOR_0')]; I=acc(p['indices']).ravel().astype(int).reshape(-1,3); T=P.max(0)-[0,0,P.min(0)[2]]
    if C.dtype!=np.float32: C=C/np.iinfo(C.dtype).max
    u=U[I].mean(1)%1; k=A[(u[:,1]*(A.shape[0]-1)).astype(int),(u[:,0]*(A.shape[1]-1)).astype(int)]/255; m=P[I].mean(1); al=np.array([genre(c,k[i],m[i],T) for i in range(len(I))]); v=I.ravel()
    W=np.concatenate([P[v],N[v],U[v],C[v][:,:3],np.repeat(al,3)[:,None]],1).astype('f4'); W,inv=np.unique(W,axis=0,return_inverse=True)
    def ajoute(d,t,ty,cible):
        while len(B)%4: B.append(0)
        J['bufferViews'].append(dict(buffer=0,byteOffset=len(B),byteLength=d.nbytes,target=cible)); B.extend(d.tobytes()); a=dict(bufferView=len(J['bufferViews'])-1,componentType=ty,count=len(d),type=t)
        if t=='VEC3': a['min']=d.min(0).tolist(); a['max']=d.max(0).tolist()
        J['accessors'].append(a); return len(J['accessors'])-1
    for nom,a,b,t in(('POSITION',0,3,'VEC3'),('NORMAL',3,6,'VEC3'),('TEXCOORD_0',6,8,'VEC2'),('COLOR_0',8,12,'VEC4')): at[nom]=ajoute(W[:,a:b].copy(),t,5126,34962)
    p['indices']=ajoute(inv.ravel().astype('u2').reshape(-1,1),'SCALAR',5123,34963)
    while len(B)%4: B.append(0)
    J['buffers'][0]['byteLength']=len(B); s=json.dumps(J,separators=(',',':')).encode(); s+=b' '*(-len(s)%4)
    open(F,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(s)+len(B))+struct.pack('<I4s',len(s),b'JSON')+s+struct.pack('<I4s',len(B),b'BIN\0')+B); print(c,{str(a):int((al==a).sum()) for a in np.unique(al)})
