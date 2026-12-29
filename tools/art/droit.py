#!/usr/bin/env python3
"""Remet une voiture droite : python3 tools/art/droit.py police 2.0 -0.02   (degrés, décalage ; mesurés par « --axes »). Une seule fois par voiture : elle garde le résultat."""
import json,math,struct,sys
k,an,dx=sys.argv[1],math.radians(float(sys.argv[2])),float(sys.argv[3]); f='godot/assets/ville/autos/%s.glb'%k; b=bytearray(open(f,'rb').read()); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); o=28+n; c,s=math.cos(an),math.sin(an)
def tour(p): return (p[0]*c+p[2]*s,p[1],-p[0]*s+p[2]*c)
fait=set(); caisse={q['mesh'] for q in j['nodes'] if q['name']=='caisse'}
for i,m in enumerate(j['meshes']):
    for p in m['primitives']:
        for a in ('POSITION','NORMAL','TANGENT'):
            x=p['attributes'].get(a)
            if x is None or x in fait: continue
            fait.add(x); A=j['accessors'][x]; V=j['bufferViews'][A['bufferView']]; pas=V.get('byteStride',16 if a=='TANGENT' else 12); d=o+V.get('byteOffset',0)+A.get('byteOffset',0); L=[]
            for z in range(A['count']):
                q=list(tour(struct.unpack_from('<3f',b,d+z*pas)))
                if a=='POSITION' and i in caisse: q[0]+=dx
                struct.pack_into('<3f',b,d+z*pas,*q); L.append(struct.unpack_from('<3f',b,d+z*pas))
            if 'min' in A: A['min']=[min(q[t] for q in L) for t in range(3)]; A['max']=[max(q[t] for q in L) for t in range(3)]
D=json.load(open('godot/data/ville_autos.json')); D[k]['centres']=[[round(t(q)[0]+dx,3),q[1],round(t(q)[2],3)] for t in [tour] for q in D[k]['centres']]
for q in j['nodes']:
    if 'translation' in q: t=tour(q['translation']); q['translation']=[t[0]+(dx if q['name']!='caisse' else 0),t[1],t[2]]
J=json.dumps(j,separators=(',',':')).encode(); J+=b' '*(-len(J)%4); R=bytes(b[20+n:]); open(f,'wb').write(struct.pack('<4sII',b'glTF',2,20+len(J)+len(R))+struct.pack('<I4s',len(J),b'JSON')+J+R)
json.dump(D,open('godot/data/ville_autos.json','w'),**({'indent':1} if 0 else {})); print(D[k]['centres'])
