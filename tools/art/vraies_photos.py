"""Vraies photos (Poly Haven, CC0) → sols de la ville en 2K, paroi de montagne, nuages.  python3 tools/art/vraies_photos.py <dossier des fichiers> [sols] [ciel]
Dossier : <nom>_c.jpg (couleur), _n (relief gl), _r (rugosité), _a (creux), et les ciels .hdr en 4K. La rugosité est rangée dans la transparence de l'image de couleur."""
import sys,os,numpy as np
from PIL import Image
from scipy import ndimage as nd
D=sys.argv[1]; quoi=sys.argv[2:] or ['sols','ciel']; T='godot/assets/ville/tex/'; X='godot/assets/tex/'
def im(n,s,m='RGB',t=2048):
    for e in ('jpg','png'):
        if os.path.exists(f'{D}/{n}_{s}.{e}'):
            q=Image.open(f'{D}/{n}_{s}.{e}')
            if q.mode.startswith('I'): q=Image.fromarray((np.asarray(q)/257).astype('u1'))
            return np.asarray(q.convert(m).resize((t,t),Image.LANCZOS)).astype('f4')/255
def pose(n,nom,sat=1.0,gain=1.0,ao=.7,rug=True,t=2048,ton=None):
    c=im(n,'c',t=t); a=im(n,'a','L',t); r=im(n,'r','L',t); g=c.mean(-1,keepdims=True); c=(g+(c-g)*sat)*gain
    if a is not None: c*=1-ao*(1-a[...,None])
    if ton is not None: c*=np.array(ton)
    c=(c.clip(0,1)*255).astype('u1')
    q=np.dstack([c,(r.clip(.02,1)*255).astype('u1')]) if rug and r is not None else c
    Image.fromarray(q).save(T+nom+'.webp',quality=86,method=4,alpha_quality=70); Image.fromarray((im(n,'n',t=t)*255).astype('u1')).save(T+nom+'_n.webp',quality=86,method=4); print(nom,q.shape)
def hdr(f):
    d=open(f,'rb').read(); i=d.index(b'\n\n')+2; j=d.index(b'\n',i); t=d[i:j].split(); H,W=int(t[1]),int(t[3]); b=np.frombuffer(d,'u1'); p=j+1; o=np.zeros((H//2,W,4),'u1')
    for y in range(H//2):
        p+=4
        for c in range(4):
            x=0
            while x<W:
                n=int(b[p]); p+=1
                if n>128: o[y,x:x+n-128,c]=b[p]; p+=1; x+=n-128
                else: o[y,x:x+n,c]=b[p:p+n]; p+=n; x+=n
    return o[...,:3].astype('f4')*np.exp2(o[...,3:].astype('f4')-136)
if 'sols' in quoi:
    pose('asphalt_02','s_goudron'); pose('concrete_pavement_02','s_dalles'); pose('cobblestone_floor_04','s_paves',ao=1.0); pose('leafy_grass','s_herbe',ao=.9,rug=False)
    pose('marble_cliff_01','m_paroi',sat=.22,gain=.80,ao=.8,rug=False,ton=(.97,.99,1.04))
if 'ciel' in quoi:   # rouge : lumière des nuages, vert : où il y en a, bleu : ciel tout couvert
    a=hdr(f'{D}/kloofendal_48d_partly_cloudy_puresky.hdr'); H,W=a.shape[:2]; w=('nearest','wrap'); s=1-a[...,0]/np.maximum(a[...,2],1e-4); s=nd.gaussian_filter(s,1,mode=w)
    pt=s[::8,::8]; m=nd.maximum_filter(pt,(25,71),mode=w); m=nd.gaussian_filter(m,(10,24),mode=w); m=np.asarray(Image.fromarray(m).resize((W,H),Image.BICUBIC)); k=np.clip((.86*m-s)/(.42*m),0,1); k=k*k*(3-2*k)
    l=a@np.array([.3,.5,.2],'f4'); L=np.log2(np.maximum(l,.02)); q=np.clip((L-np.log2(.30))/(np.log2(1.9)-np.log2(.30)),0,1)
    b=hdr(f'{D}/overcast_soil_puresky.hdr')@np.array([.3,.5,.2],'f4'); B=np.log2(np.maximum(b,.02)); lo,hi=np.percentile(B,[1,99]); B=np.clip((B-lo)/(hi-lo),0,1)
    Image.fromarray((np.dstack([q,k,B])*255).astype('u1')).save(X+'nuages.webp',quality=92,method=6); print('nuages',H,W,k.mean())
if 'dedans' in quoi:   # les intérieurs : une vraie photo prend la place du dessin, à la même teinte moyenne (l'éclairage déjà calculé reste juste)
    def vieux(n):
        import subprocess,io
        return np.asarray(Image.open(io.BytesIO(subprocess.run(['git','show',f'{BASE}:{X}{n}.webp'],capture_output=True).stdout)).convert('RGB')).astype('f4')/255
    BASE='7c62644'   # la dernière version dessinée
    def ecris(n,c=None,nm=None,r=None):
        if c is not None: Image.fromarray((c.clip(0,1)*255).astype('u1')).save(X+n+'.webp',quality=88,method=5)
        if nm is not None: Image.fromarray((nm*255).astype('u1')).save(X+n+'_n.webp',quality=88,method=5)
        if r is not None: r=r/r.mean()*.88; Image.fromarray((np.dstack([r]*3).clip(.05,1)*255).astype('u1')).save(X+n+'_r.webp',quality=82,method=5)
    for n,(src,force) in dict(parquet_clair=('laminate_floor_03',.9),parquet=('wood_floor',1.15),bois_clair=('oak_veneer_01',1.0),brique=('red_brick_03',1.0),brique_claire=('red_brick_03',.9),platre=('painted_plaster_wall',1.0),plafond=('ceiling_interior',.8),lambris=('white_planks_clean',1.0)).items():
        o=vieux(n).reshape(-1,3).mean(0); c=im(src,'c',t=1024); a=im(src,'a','L',1024); c=c*(1-.6*(1-a[...,None])) if a is not None else c; nn=im(src,'n',t=1024); nn=np.array([.5,.5,1],'f4')+(nn-np.array([.5,.5,1],'f4'))*(.4 if n=='plafond' else 1); ecris(n,o*(c/c.reshape(-1,3).mean(0))**force,nn,im(src,'r','L',1024)); print(n,src)
    # les dessins gardés : la brillance se déduit des joints (mats) et de traces de passage prises sur un vrai enduit
    tr=im('painted_concrete','r','L',1024); tr=nd.gaussian_filter(tr,2,mode='wrap'); tr=(tr-tr.mean())/tr.std()
    for n,j in dict(carrelage=.5,damier=.35,metro=.6,tomettes=.4,lino=.0,pierre=.1,beton=.1,beton_sol=.1,marbre_mur=.0,marbre_noir=.0).items():
        g=np.asarray(Image.fromarray((vieux(n).mean(-1)*255).astype('u1')).resize((1024,1024),Image.LANCZOS)).astype('f4')/255; f=nd.median_filter(g[::2,::2],15,mode='wrap').repeat(2,0).repeat(2,1); jo=np.clip((f-g)/.12,0,1); ecris(n,r=np.clip(.62+.075*tr+j*jo,.3,1.4)); print(n)
