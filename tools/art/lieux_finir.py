#!/usr/bin/env python3
"""Retouche les lieux déjà fabriqués, sans refaire leur lumière : python3 tools/art/lieux_finir.py [lieu…]   (à relancer après lieux.py)
- les cadres des plafonniers, en laiton usé (on aurait dit du bois), passent en blanc ;
- les fausses vitrines des voisins (panneaux noirs, dalle en guise de store) sont retirées ; leur place est notée dans data/<lieu>.json (« voisins »),
  rue.gd y pose de vraies boutiques."""
import json,struct,sys,glob,os,numpy as np
R='godot/'
def finir(L):
    f=R+f'assets/decor/{L}.glb'; b=open(f,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; J=json.loads(b[20:20+n]); B=bytearray(b[28+n:]); D=json.load(open(R+f'data/{L}.json'))
    T={5121:'u1',5123:'<u2',5125:'<u4',5126:'<f4'}; K={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
    def lire(i): a=J['accessors'][i]; v=J['bufferViews'][a['bufferView']]; assert not v.get('byteStride') or v['byteStride']==K[a['type']]*np.dtype(T[a['componentType']]).itemsize; o=v.get('byteOffset',0)+a.get('byteOffset',0); return np.frombuffer(bytes(B),T[a['componentType']],a['count']*K[a['type']],o).reshape(-1,K[a['type']]).copy()
    def ecrire(a,ty,ct,c):
        while len(B)%4: B.append(0)
        J['bufferViews'].append({'buffer':0,'byteOffset':len(B),'byteLength':a.nbytes,'target':c}); B.extend(a.tobytes()); d={'bufferView':len(J['bufferViews'])-1,'componentType':ct,'count':len(a),'type':ty}; J['accessors'].append(d); return len(J['accessors'])-1
    nom=[m['name'].split('.')[0] for m in J['materials']]; X=set(); nb=0
    for me in J['meshes']:
        plus=[]
        for p in list(me['primitives']):
            m=nom[p['material']]
            if m not in('laiton','globe','eau','rouge','bleu','vert','store_t','noir'): continue
            P=lire(p['attributes']['POSITION']); I=lire(p['indices']).reshape(-1,3); C=P[I]; lo,hi=C.min(1),C.max(1)
            if m=='laiton':
                k=np.zeros(len(I),bool)
                for l in D['lamps']:
                    if l.get('q')!='dalle' and 'w' not in l: continue
                    k|=(lo[:,0]>l['x']-l['w']-.1)&(hi[:,0]<l['x']+l['w']+.1)&(lo[:,2]>l['z']-l['d']-.1)&(hi[:,2]<l['z']+l['d']+.1)&(lo[:,1]>l['y']-.12)&(hi[:,1]<l['y']+.1)
                if k.any():
                    q={'attributes':p['attributes'],'indices':ecrire(I[k].reshape(-1),'SCALAR',J['accessors'][p['indices']]['componentType'],34963),'material':None}; plus.append(q); nb+=int(k.sum())
            else:
                v=(np.abs(lo[:,2]-.31)<.012)&(np.abs(hi[:,2]-.31)<.012)&(lo[:,1]>.45)&(hi[:,1]<2.65)&(np.abs(hi[:,0]-lo[:,0]-2.7)<.03) if m in('globe','eau') else ((lo[:,1]>2.68)&(hi[:,1]<2.97)&(lo[:,2]>.28)&(hi[:,2]<1.12)&(hi[:,0]-lo[:,0]<3.22) if m!='noir' else (lo[:,1]>.28)&(hi[:,1]<3.02)&(lo[:,2]>.22)&(hi[:,2]<.31)&(hi[:,0]-lo[:,0]<3.02))
                if m in('globe','eau'): X|={round(float(x)+1.35,2) for x in lo[v][:,0]}
                k=v
            if k.any():
                r=I[~k]
                if len(r): p['indices']=ecrire(r.reshape(-1),'SCALAR',J['accessors'][p['indices']]['componentType'],34963)
                else: me['primitives'].remove(p)
        if plus:
            if 'blanc' not in nom: J['materials'].append({'name':'blanc'}); nom.append('blanc')
            for q in plus: q['material']=nom.index('blanc')
            me['primitives']+=plus
    if X: D['voisins']=sorted(X)
    J['buffers'][0]['byteLength']=len(B)
    while len(B)%4: B.append(0)
    j=json.dumps(J,separators=(',',':')).encode(); j+=b' '*(-len(j)%4)
    open(f,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(j)+len(B))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(B),b'BIN\0')+bytes(B)); json.dump(D,open(R+f'data/{L}.json','w'),separators=(',',':'))
    print(L,'cadres',nb,'triangles ; voisins',D.get('voisins'))
# des salles volontairement sombres (noyer, moquette) : l'œil s'y habitue, l'image s'éclaircit en y entrant
EXPO={'casinof':{'Direction financière':1.8,'Bureau du directeur':2.0,'Couloir du personnel':1.4},'r_cercle':{'Salons du Cercle':1.75,'Le Cercle, club privé':1.2,'Bureau du chef':1.2}}
for L in sys.argv[1:] or 'laverie boulangerie epicerie tabac friperie station pharmacie bar caviste telephonie preteur change agence faubourg boreale delorme bijouterie galerie yacht train souveraine casinof raffinerie r_loups r_freres r_cercle'.split(): finir(L)
for L in sys.argv[1:] or list(EXPO):
    if L in EXPO:
        f=R+f'data/{L}.json'; D=json.load(open(f)); [z.update(expo=EXPO[L].get(z['n'],EXPO[L].get('*',1.0))) for z in D['zones']]; json.dump(D,open(f,'w'),separators=(',',':'),ensure_ascii=False)
