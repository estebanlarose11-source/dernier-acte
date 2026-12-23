#!/usr/bin/env python3
# Enlève des décors cuits les anciens immeubles en cubes (la rue de scripts/rue.gd les remplace). À relancer après decor.py ou lieux.py : python3 tools/art/sans_immeubles.py
import json,struct,glob,os,numpy as np
CT={5121:'u1',5123:'<u2',5125:'<u4',5126:'<f4'}
for f in sorted(glob.glob('godot/assets/decor/*.glb')):
    L=os.path.basename(f)[:-4]; b=bytearray(open(f,'rb').read()); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); o=28+n; ch=0
    if not os.path.exists(f'godot/assets/decor/{L}_lum.webp') and L!='banque' or L=='planque': continue
    for m in j['meshes']:
        for p in list(m['primitives']):
            nm=j['materials'][p['material']]['name'].split('.')[0]
            if nm not in('immeuble','pierre','brique','eau','zinc'): continue
            if nm=='immeuble': m['primitives'].remove(p); ch+=1; continue
            def lire(k): a=j['accessors'][k]; v=j['bufferViews'][a['bufferView']]; q=o+v.get('byteOffset',0)+a.get('byteOffset',0); c={'SCALAR':1,'VEC3':3}[a['type']]; return a,q,np.frombuffer(bytes(b[q:q+a['count']*c*np.dtype(CT[a['componentType']]).itemsize]),CT[a['componentType']]).reshape(-1,c)
            a,q,I=lire(p['indices']); _,_,P=lire(p['attributes']['POSITION']); T=I.reshape(-1,3); c=P[T].mean(1)
            g=((c[:,2]<57.05)&(abs(c[:,0])<43.4)&(c[:,2]>-25.5)|(c[:,1]<.11)) if L=='banque' else (c[:,2]<14.4)|(c[:,1]<.2)
            if not g.any(): a['count']=3; m['primitives'].remove(p); ch+=1; continue
            if g.all(): continue
            N=T[g].astype(CT[a['componentType']]).tobytes(); b[q:q+len(N)]=N; a['count']=int(g.sum()*3); ch+=1; print(L,nm,len(T),'→',int(g.sum()))
    if ch:
        s=json.dumps(j,separators=(',',':')).encode(); s+=b' '*(-len(s)%4); r=bytes(b[20+n:]); open(f,'wb').write(struct.pack('<4sII',b'glTF',2,20+len(s)+len(r))+struct.pack('<I4s',len(s),b'JSON')+s+r)
