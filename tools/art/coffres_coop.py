"""Place les coffres en plus des parties à plusieurs, contre un mur libre des réserves : data/coop.json.
python3 tools/art/coffres_coop.py   [lieu…]   (à relancer si un lieu change ; lit data/<lieu>.json ; sans nom : tous, c'est long)"""
import json, math, os, sys
D=os.path.join(os.path.dirname(__file__),'../../godot/data/'); DIM={1:(.56,.6,.5),2:(.82,1.35,.62),3:(1.25,1.98,.78)}
LIEUX='laverie boulangerie epicerie tabac friperie station pharmacie bar caviste telephonie preteur change agence faubourg boreale delorme bijouterie galerie yacht train souveraine casinof raffinerie r_loups r_freres r_cercle'.split()
def emprise(k,x,z,r): w,h,d=DIM[k]; c,s=abs(math.cos(r)),abs(math.sin(r)); a,b=(w*c+d*s)/2,(w*s+d*c)/2; return (x-a,z-b,x+a,z+b)
def coupe(a,b,m=0.): return a[0]<b[2]+m and a[2]>b[0]-m and a[1]<b[3]+m and a[3]>b[1]-m
def dist(p,a): return math.hypot(max(a[0]-p[0],0,p[0]-a[2]),max(a[1]-p[1],0,p[1]-a[3]))
PAS=.1
def marche(d,plus):   # cases où l'on tient debout, reliées à la porte de derrière
    b0=[(b['x0'],b['z0'],b['x1'],b['z1']) for b in d['boxes'] if b['y0']<1.6 and b['y1']>.45]+plus; x0,z0=-15.,(float(d['bornes'][1]) if 'etages' in d or d['nom'] in('casinof','raffinerie') or d['nom'][:2]=='r_' else -20. if d['points']['arriere'][2]>-18 else -26.); W,H=300,int((6-z0)*10); plein=set()
    for a in b0:
        for i in range(max(0,int((a[0]-.4-x0)/PAS)),min(W,int((a[2]+.4-x0)/PAS)+1)):
            for j in range(max(0,int((a[1]-.4-z0)/PAS)),min(H,int((a[3]+.4-z0)/PAS)+1)):
                if dist((x0+i*PAS,z0+j*PAS),a)<.33: plein.add((i,j))
    f=d['points']['arriere']; s=(round((f[0]-x0)/PAS),round((f[2]-z0)/PAS)); vu={s}; q=[s]
    while q:
        i,j=q.pop()
        for n in((i+1,j),(i-1,j),(i,j+1),(i,j-1)):
            if 0<=n[0]<W and 0<=n[1]<H and n not in plein and n not in vu: vu.add(n); q.append(n)
    return lambda x,z,r=.35: any((round((x-x0)/PAS)+i,round((z-z0)/PAS)+j) in vu for i in range(-int(r/PAS),int(r/PAS)+1) for j in range(-int(r/PAS),int(r/PAS)+1))
def devant(k,x,z,r,e=.55): m=DIM[k][2]/2+e; return x+math.sin(r)*m,z+math.cos(r)*m
def cherche(d,k,deja,cle):
    murs=[(b['x0'],b['z0'],b['x1'],b['z1']) for b in d['boxes'] if b['y0']<1.9 and b['y1']>.05]; gr=[(g['x0'],g['z0'],g['x1'],g['z1']) for g in d['gates'].values()]
    pr=[(p['x'],p['z']) for p in d['props'] if p['y']<1.8]; pts=[(v[0],v[2]) for n,v in d['points'].items() if not n.startswith(('police','sortie'))]
    avant=marche(d,[e for _,e in deja]); buts=[(p[0],p[1]) for p in pts if avant(*p,.6)]+[q for q in (devant(s['k'],s['x'],s['z'],s['r']) for s in d['surs']) if avant(*q,.6)]; R=[]
    for zo in d['zones']:
        if zo['l'] in('ruelle','rue') or (cle==0 and zo['l'] in('magasin','bijou')): continue
        w,h,p=DIM[k]
        for r in(0,math.pi,math.pi/2,-math.pi/2):
            nx,nz=math.sin(r),math.cos(r); n=int((zo['x1']-zo['x0'] if nx==0 or abs(nx)<.1 else zo['z1']-zo['z0'])/.1); pas=1 if d['nom'] not in('casinof','raffinerie') and d['nom'][:2]!='r_' else 5      # les grands lieux : une place tous les 50 cm suffit
            for i in range(0,n,pas):
                t=i*.1
                if abs(nz)>.5: x=zo['x0']+t; z=(zo['z0'] if nz>0 else zo['z1'])+nz*(p/2+.03)
                else: z=zo['z0']+t; x=(zo['x0'] if nx>0 else zo['x1'])+nx*(p/2+.03)
                for dec in(0,.1,.2,.3):
                    X,Z=x+nx*dec,z+nz*dec; e=emprise(k,X,Z,r)
                    if any(coupe(e,m,-.005) for m in murs) or any(coupe(e,m[1],.05) for m in deja): continue
                    dos=emprise(k,X-nx*.12,Z-nz*.12,r)
                    if not any(coupe(dos,m) and m[2]-m[0]+m[3]-m[1]>1 for m in murs): break
                    if any(coupe(e,g,.75) for g in gr) or any(dist(q,e)<.35 for q in pr) or any(dist(q,e)<.55 for q in pts) or any(dist((b['x'],b['z']),e)<.1 for b in d['butin']) or any(dist(devant(s['k'],s['x'],s['z'],s['r'],.4),e)<.45 for s in d['surs']): break
                    fx,fz=devant(k,X,Z,r); 
                    if not avant(fx,fz,.1): break
                    m2=marche(d,[q for _,q in deja]+[e])
                    if not(m2(fx,fz,.1) and all(m2(a,b,.6) for a,b in buts)): break
                    q=(2 if zo['l'] not in('magasin','bijou') else 0)-dec*2+min(dist((fx,fz),(c['x'],c['z'],c['x'],c['z'])) for c in d['surs'])*.12; R.append((q,X,Z,r,zo['l'])); break
    return max(R) if R else None
def cle(d,s,deja):   # le deuxième boîtier : sur un mur, de 2 à 6 m, atteignable
    ok=marche(d,[e for _,e in deja]); murs=[(b['x0'],b['z0'],b['x1'],b['z1']) for b in d['boxes'] if b['t']=='mur' and b['y0']<1 and b['y1']>2]; bas=[(b['x0'],b['z0'],b['x1'],b['z1']) for b in d['boxes'] if b['t']!='mur' and b['y1']>.9]; f=devant(s['k'],s['x'],s['z'],s['r']); R=[]
    for m in murs:
        for nx,nz in((0,1),(0,-1),(1,0),(-1,0)):
            L=(m[2]-m[0]) if nz else (m[3]-m[1]); 
            if L<.8: continue
            for i in range(3,int(L/.1)-2):
                x,z=(m[0]+i*.1,(m[3] if nz>0 else m[1])) if nz else ((m[2] if nx>0 else m[0]),m[1]+i*.1); e=math.hypot(x+nx*.5-f[0],z+nz*.5-f[1])
                if not 2.0<e<6.5 or not ok(x+nx*.5,z+nz*.5,.1): continue
                p=(x+nx*.2,z+nz*.2)
                if any(dist(p,b)<.28 for b in bas) or any(dist(p,(q[0],q[2],q[0],q[2]))<.9 for n,q in d['points'].items()) or any(dist(p,q)<.5 for _,q in deja) or any(dist(p,(b['x'],b['z'],b['x'],b['z']))<.3 for b in d['butin']) or any(dist(p,(b['x'],b['z'],b['x'],b['z']))<.6 for b in d['props'] if b['y']+0<2): continue
                if any(coupe((x-.3,z-.3,x+.3,z+.3),(g['x0'],g['z0'],g['x1'],g['z1']),.3) for g in d['gates'].values()): continue
                if any(a<x+nx*.3<c and b_<z+nz*.3<e_ for a,b_,c,e_ in murs): continue
                dedans=[zo for zo in d['zones'] if zo['x0']<x+nx*.3<zo['x1'] and zo['z0']<z+nz*.3<zo['z1'] and zo['l'] not in('ruelle','rue')]
                if not dedans: continue
                if any(b['y0']>1 and b['y0']<2.3 and coupe((x-.1,z-.1,x+.1,z+.1),(b['x0'],b['z0'],b['x1'],b['z1'])) for b in d['boxes']): continue
                R.append((-abs(e-3.4)+(1.5 if dedans[0]['l'] not in('magasin','bijou') else 0),x,z,math.atan2(nx,nz)))
    return max(R) if R else None
def bas(d,y):   # un lieu à plusieurs niveaux : on ne regarde que celui-là, ramené à 0
    q=dict(d); dy=lambda o:{**o,**{k:o[k]-y for k in('y','y0','y1') if k in o}}
    for k in('boxes','props','butin','surs','zones'): q[k]=[dy(o) for o in d[k]]; q[k]=[o for o in q[k] if (-.5<o['y']<2.6 if 'y' in o and 'y1' not in o else -.5<o.get('y0',0)<3)]
    q['gates']={n:g for n,g in d['gates'].items() if abs(g['y0']-y)<.5}; q['points']={n:[p[0],p[1]-y,p[2],p[3]] for n,p in d['points'].items() if abs(p[1]-y)<.5}; q['points']['arriere']=q['points']['chambre']; q['zones']=[z for z in d['zones'] if abs(z.get('y',0)-y)<.5]; return q
S={} if len(sys.argv)<2 else json.load(open(D+'coop.json'))
for l in sys.argv[1:] or LIEUX:
    d=json.load(open(D+l+'.json')); Y=min(d.get('etages',[0])); d=bas(d,Y) if Y else d; deja=[]; o=[]
    for n in(0,1):
        t=None
        for k in((2,3,1) if n==0 else (3,2)):
            if k==1: continue
            t=cherche(d,k,deja,0) or None
            if t: break
        if not t:
            for k in(2,):
                t=cherche(d,k,deja,1)
        if not t: print('!!',l,n,'aucune place'); continue
        s=dict(k=k,x=round(t[1],3),y=Y,z=round(t[2],3),r=round(t[3],5),type=['mecanique','jumele'][n]); deja.append((s,emprise(k,s['x'],s['z'],s['r'])))
        if n:
            c=cle(d,s,deja)
            if not c: print('!!',l,'pas de deuxième clé'); s['type']='mecanique'
            else: s['cle']=[round(c[1],3),1.25+Y,round(c[2],3),round(c[3],5)]
        o.append(s); print(l,s,t[4])
    S[l]=o
json.dump(S,open(D+'coop.json','w'),separators=(',',':'))
