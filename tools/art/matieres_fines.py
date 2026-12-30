"""Les petites irrégularités des matières unies (laque, plastique, peinture, métal) : traces, micro-rayures, peau d'orange. Sans elles une couleur unie fait jouet.
python3 -W ignore tools/art/matieres_fines.py -> assets/tex/fin_{lisse,mat,metal}{,_n,_r}.webp"""
import numpy as np
from PIL import Image
N=512; R=np.random.default_rng(4)
def bruit(fx,fy,p=1.0):   # bruit qui se répète sans couture
    a=np.fft.fft2(R.standard_normal((N,N))); u=np.fft.fftfreq(N)*N; X,Y=np.meshgrid(u,u); d=np.sqrt((X/fx)**2+(Y/fy)**2); a*=np.exp(-d**2/2)*(d>0)**p; b=np.fft.ifft2(a).real; return (b-b.mean())/b.std()
def rayures(n,l,larg=1):
    a=np.zeros((N,N)); 
    for _ in range(n):
        x,y=R.random(2)*N; t=R.random()*np.pi*2; k=R.uniform(.3,1); c=R.uniform(-.006,.006)
        for s in range(int(R.uniform(.3,1)*l)): x+=np.cos(t); y+=np.sin(t); t+=c; a[int(y)%N,int(x)%N]=max(a[int(y)%N,int(x)%N],k)
    return a
def normale(h,f): gx=(np.roll(h,-1,1)-np.roll(h,1,1))*f; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*f; n=np.dstack((-gx,gy,np.ones_like(h))); n/=np.linalg.norm(n,axis=2,keepdims=True); return n*.5+.5
def ecrire(n,col,h,f,r):
    s=lambda a,x,q:Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8)).convert('RGB').save(f'godot/assets/tex/{x}.webp',quality=q)
    s(col,n,84); s(normale(h,f),n+'_n',90); s(r,n+'_r',86); print(n,round(float(np.clip(col,0,1).mean()),3),round(float(np.clip(r,0,1).mean()),3))
g=bruit(3,3); m=bruit(12,12); f=bruit(90,90); ff=bruit(200,200)
ray=rayures(150,170); traces=np.clip(m*.5+g*.5,0,2)
ecrire('fin_lisse',.955+.005*m+.004*g-.05*ray*.4,.10*m-.5*ray,.35,.64+.035*traces+.02*m+.16*ray+.03*f)
ecrire('fin_mat',.94+.016*g+.012*m+.018*ff,.6*f+.35*ff,.10,.80+.05*m+.05*f)
br=bruit(4,190); br2=bruit(1.5,60)
ecrire('fin_metal',.93+.030*br+.004*g,.5*br+.3*br2,.16,.66+.08*br+.015*np.clip(g,-1,2)+.10*rayures(60,120))
