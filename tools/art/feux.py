#!/usr/bin/env python3
# Feux arrière pris pour des phares par ville_autos.py : tout « phare » (alpha 0,2) placé au bout arrière devient un feu rouge (alpha 0). À passer après ville_autos.py, puis --import.
# Usage : python3 tools/art/feux.py [voir]
import json,struct,sys,numpy as np
for n in ('720s','golf','police','taxi'):
    f='godot/assets/ville/autos/%s.glb'%n; b=bytearray(open(f,'rb').read()); k=struct.unpack('<I',b[12:16])[0]; J=json.loads(bytes(b[20:20+k])); B0=28+k
    zm=min(J['accessors'][p['attributes']['POSITION']]['min'][2] for m in J['meshes'] if m.get('name','').startswith('caisse') for p in m['primitives']); t=0
    for m in J['meshes']:
        for p in m['primitives']:
            A=p['attributes']
            if 'COLOR_0' not in A or not m.get('name','').startswith('caisse'): continue
            a=J['accessors'][A['POSITION']]; c=J['accessors'][A['COLOR_0']]; va=J['bufferViews'][a['bufferView']]; vc=J['bufferViews'][c['bufferView']]
            T={5126:'<f4',5123:'<u2',5121:'u1'}[c['componentType']]; M={5126:1.0,5123:65535,5121:255}[c['componentType']]; w=np.dtype(T).itemsize*4
            for i in range(a['count']):
                P=struct.unpack_from('<3f',b,B0+va.get('byteOffset',0)+a.get('byteOffset',0)+i*va.get('byteStride',12)); o=B0+vc.get('byteOffset',0)+c.get('byteOffset',0)+i*vc.get('byteStride',w); x=np.frombuffer(bytes(b[o:o+w]),T)/M
                if abs(x[3]-.2)<.05 and P[2]<zm*.62:
                    t+=1
                    if 'voir' in sys.argv: print(n,np.round(P,2),np.round(x,2)) if t%12==0 else None
                    else: b[o:o+w]=(np.array([.62,.02,.02,0.0])*M).astype(T).tobytes()
    if 'voir' not in sys.argv: open(f,'wb').write(b)
    print(n,t,'points')
