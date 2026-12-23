# Fluidité : découpe le gros décor de la banque en morceaux (≈ 14 × 12 m) pour que le jeu ne dessine que ce qu'on voit.
# À lancer après decor.py et sans_immeubles.py :  python3 tools/art/decoupe.py [godot/assets/decor/banque.glb]
import json,struct,sys,numpy as np
F=(sys.argv[1:] or ['godot/assets/decor/banque.glb'])[0]; b=open(F,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; g=json.loads(b[20:20+n]); B=b[28+n:]
if len(g['nodes'])>2: sys.exit('déjà découpé')
T={5123:np.uint16,5125:np.uint32,5126:np.float32}; C={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def lit(i):
    a=g['accessors'][i]; v=g['bufferViews'][a['bufferView']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); c=C[a['type']]; assert not v.get('byteStride') or v['byteStride']==c*np.dtype(T[a['componentType']]).itemsize
    return np.frombuffer(B,T[a['componentType']],a['count']*c,o).reshape(-1,c)
out=bytearray(); V=[]; A=[]
def met(x,ty,cible,bornes=False):
    while len(out)%4: out.append(0)
    V.append({'buffer':0,'byteOffset':len(out),'byteLength':x.nbytes,'target':cible}); out.extend(x.tobytes()); a={'bufferView':len(V)-1,'componentType':{'uint16':5123,'uint32':5125,'float32':5126}[x.dtype.name],'count':len(x),'type':ty}
    if bornes: a['min']=[float(q) for q in x.min(0)]; a['max']=[float(q) for q in x.max(0)]
    A.append(a); return len(A)-1
def prim(d,I,mat):
    u,inv=np.unique(I,return_inverse=True); inv=inv.reshape(-1); at={k:met(x[u],'VEC%d'%x.shape[1],34962,k=='POSITION') for k,x in d.items()}
    return {'attributes':at,'indices':met(inv.astype(np.uint16 if len(u)<65535 else np.uint32)[:,None],'SCALAR',34963),'material':mat}
M={}; tri=0; ombre=[]; PETIT={'laiton':17.5,'pierre':3,'colonne':3,'buis':3,'cuir':3,'marbre_blanc':3,'noir':3,'comptoir':3,'plateau':3}
for nd in g['nodes']:
    for p in g['meshes'][nd['mesh']]['primitives']:
        d={k:lit(i) for k,i in p['attributes'].items()}; I=lit(p['indices']).reshape(-1,3); tri+=len(I)
        if nd['name']=='g0':   # la maquette des ombres : tous les grands pans, et les détails seulement là où le soleil entre
            q=d['POSITION'][I]; c=q.mean(1); aire=np.linalg.norm(np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]),axis=1)/2; n_=g['materials'][p['material']]['name'].split('.')[0]
            if n_ not in('globe','lampe','ecrans','verre_perle','feuille','asphalte','bande'): ombre.append(q[(c[:,1]>-.6)&(c[:,1]<30)&((aire>.02)|(c[:,2]>PETIT.get(n_,1e9)))])
        if len(I)<5000: M.setdefault((nd['name'],),[]).append(prim(d,I.ravel(),p['material'])); continue
        c=d['POSITION'][I].mean(1); cx=np.floor((c[:,0]+14)/14).astype(int); cz=np.floor((c[:,2]+4)/12).astype(int)
        for k in sorted(set(zip(cx.tolist(),cz.tolist()))): M.setdefault((nd['name'],)+k,[]).append(prim(d,I[(cx==k[0])&(cz==k[1])].ravel(),p['material']))
q=np.concatenate(ombre).reshape(-1,3).astype(np.float32); u,inv=np.unique(np.round(q,3),axis=0,return_inverse=True); inv=inv.reshape(-1,3); inv=inv[(inv[:,0]!=inv[:,1])&(inv[:,1]!=inv[:,2])&(inv[:,0]!=inv[:,2])]
M[('ombres',)]=[{'attributes':{'POSITION':met(u.astype(np.float32),'VEC3',34962,True)},'indices':met(inv.reshape(-1,1).astype(np.uint32),'SCALAR',34963),'material':0}]; print('ombres',len(inv)); tri+=len(inv)
K=sorted(M,key=str); g['meshes']=[{'name':'_'.join(map(str,k)).replace('-','m'),'primitives':M[k]} for k in K]; g['nodes']=[{'mesh':i,'name':m['name']} for i,m in enumerate(g['meshes'])]; g['scenes'][0]['nodes']=list(range(len(K)))
assert sum(g['accessors'][0]['count']*0+A[p['indices']]['count']//3 for m in g['meshes'] for p in m['primitives'])==tri
g['accessors']=A; g['bufferViews']=V; 
while len(out)%4: out.append(0)
g['buffers']=[{'byteLength':len(out)}]; j=json.dumps(g,separators=(',',':')).encode(); j+=b' '*(-len(j)%4)
open(F,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(j)+len(out))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(out),b'BIN\0')+out); print(len(K),'morceaux',tri,'triangles',len(out)>>10,'Ko')
