#!/usr/bin/env python3
# Tous les bruits et la musique du jeu, fabriqués par calcul (aucun fichier extérieur). python3 tools/art/sons.py [sons|musique] [noms…]
import sys,subprocess,numpy as np
from scipy.signal import butter,sosfilt,sosfiltfilt,fftconvolve
SR=44100; rng=np.random.default_rng(7); PI=np.pi; TAU=2*PI
T=lambda d:np.arange(int(d*SR))/SR
def nz(d): return rng.normal(0,.33,int(d*SR))
def f_(s,b,t='low',o=2): return sosfilt(butter(o,b,t,fs=SR,output='sos'),s)
def ex(d,a,k): t=T(d); return np.minimum(1,t/max(a,1e-5))*np.exp(-t/k)
def pad(s,d): n=int(d*SR); return s[:n] if len(s)>=n else np.concatenate([s,np.zeros(n-len(s))])
def mix(d,*L):
    o=np.zeros(int(d*SR))
    for t,s,v in L: i=int(t*SR); s=s[:max(0,len(o)-i)]; o[i:i+len(s)]+=s*v
    return o
def ch(f0,f1,d,k): t=T(d); f=f1+(f0-f1)*np.exp(-t/k); return np.sin(TAU*np.cumsum(f)/SR)
def ir(d=1.8,c=3200,k=.45,pre=.012): s=nz(d)*np.exp(-T(d)/k); s=f_(f_(s,c),120,'high'); s[:int(pre*SR)]=0; [s.__setitem__(int(q*SR),s[int(q*SR)]+g) for q,g in((.017,.5),(.029,-.4),(.043,.35),(.061,-.3),(.083,.22))]; return s/np.sqrt((s**2).sum())
HALL,CAVE,PETIT=ir(2.4,2800,.6),ir(1.5,2200,.35),ir(.6,4500,.12,.004)
def rev(s,h,w,d=None): r=fftconvolve(s,h)[:int((d or len(s)/SR)*SR)] if d else fftconvolve(s,h); return pad(s,len(r)/SR)*(1-w*.3)+r*w
def ecrit(n,s,g=.9,dos='sons',q='4'):
    s=np.asarray(s,np.float32); s=s/np.abs(s).max()*g; st=1 if s.ndim==1 else 2
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','f32le','-ar',str(SR),'-ac',str(st),'-i','-','-c:a','libvorbis','-q:a',q,f'godot/assets/{dos}/{n}.ogg'],input=s.astype(np.float32).tobytes(),check=True)
SONS={}
def son(f): SONS[f.__name__]=f; return f
def coup(corps,crac,basse,k,meca,d=1.7,w=.55):
    n=nz(.5); a=f_(n,[corps*.45,corps*1.8],'band')*ex(.5,.0004,k)*3.2; b=f_(nz(.12),4200,'high')*ex(.12,.0002,.012)*2.6*crac; c=ch(basse*2.4,basse*.45,.45,.03)*ex(.45,.0006,.075)*1.5; e=f_(nz(.5),420)*ex(.5,.002,.13)*1.8
    m=mix(.4,(.045,f_(nz(.05),[2200,6500],'band')*ex(.05,.0004,.008),meca),(.075,f_(nz(.05),[1400,4200],'band')*ex(.05,.0004,.012),meca*.8)); s=mix(d,(0,np.tanh(mix(.5,(0,a,1),(0,b,1),(0,c,1),(0,e,1))*1.9),1),(0,m,.5)); return np.tanh(rev(s,HALL,w,d)*1.2)
@son
def tir():
    for n,a in dict(xd=(1300,.9,95,.05,.5),m4a1=(1900,1.2,82,.055,.55),ak74=(1250,1.15,70,.07,.7),spas12=(700,.95,52,.13,.35),scorpion=(1700,.9,105,.038,.6),sniper=(1000,1.4,45,.2,.1)).items():
        for v in(1,2,3): b=[x*(1+.05*(v-2)) for x in a[:1]]+list(a[1:]); ecrit(f'tir_{n}_{v}',coup(*b,d=2.4 if n=='sniper' else 1.7),.95)
@son
def tir2():                                  # les armes qu'on achète ; la Saiga porte un vrai silencieux
    for n,a in dict(p38=(1150,.8,100,.045,.7),kdw=(1500,.95,110,.036,.7),deagle=(780,1.3,58,.11,.45)).items():
        for v in(1,2,3): ecrit(f'tir_{n}_{v}',coup(a[0]*(1+.05*(v-2)),*a[1:],d=2.0 if n=='deagle' else 1.6),.95)
    for v in(1,2,3): s=mix(.5,(0,f_(nz(.3),[260,1300+90*v],'band')*ex(.3,.0008,.045),1),(0,ch(170,70,.2,.03)*ex(.2,.001,.05),.8),(.035,f_(nz(.05),[2200,6000],'band')*ex(.05,.0004,.009),.7),(.07,f_(nz(.05),[1500,4200],'band')*ex(.05,.0004,.012),.5)); ecrit(f'tir_saiga_{v}',rev(s,PETIT,.35,.8),.6)
@son
def pas():
    for v in range(1,5):
        s=mix(.35,(0,f_(nz(.05),[700+60*v,2600],'band')*ex(.05,.001,.009),1),(0,ch(150,70,.09,.02)*ex(.09,.001,.022),.5),(.045+.006*v,f_(nz(.05),[1200,3800],'band')*ex(.05,.001,.007),.45)); ecrit(f'pas_marbre_{v}',rev(s,HALL,.35,.8),.55)
        s=mix(.3,(0,f_(nz(.09),[180,1100+80*v],'band')*ex(.09,.002,.02),1),(0,ch(110,55,.09,.02)*ex(.09,.001,.024),.7),(.05,f_(nz(.06),3000,'high')*ex(.06,.004,.012),.18)); ecrit(f'pas_beton_{v}',rev(s,CAVE,.2,.6),.55)
@son
def petits():
    c=lambda f,k,d=.12:f_(nz(d),[f*.7,f*1.4],'band')*ex(d,.0004,k)
    ecrit('vide',mix(.2,(0,c(3400,.006),1),(.012,c(2100,.01),.5)),.5); ecrit('clic',mix(.1,(0,c(2600,.004),1),(0,ch(900,500,.03,.01)*ex(.03,.001,.006),.4)),.4)
    for v in(1,2,3): ecrit(f'meca_{v}',rev(mix(.4,(0,c(1500+300*v,.012),1),(.05,c(2600,.01),.8),(.055,ch(420,240,.08,.02)*ex(.08,.001,.018),.4)),PETIT,.3),.6)
    t=T(.5); b=lambda f,k:sum(np.sin(TAU*f*h*t)*np.exp(-t/k*h)*g for h,g in((1,1),(2.01,.35),(3.03,.15)))
    ecrit('ok',rev(mix(.7,(0,b(587,.12),.5),(.09,b(880,.2),.6)),HALL,.3),.4); ecrit('non',rev(mix(.6,(0,b(196,.16),.6),(.13,b(147,.22),.7)),HALL,.2),.5)
    ecrit('radio',mix(.32,(0,f_(nz(.05),[900,3200],'band')*ex(.05,.001,.02),1),(.06,f_(nz(.2),[1200,3400],'band')*ex(.2,.01,.09),.35)),.35)
    ecrit('sac',rev(mix(.6,(0,f_(nz(.3),420)*ex(.3,.002,.06),2),(0,ch(130,48,.2,.03)*ex(.2,.001,.05),1.2),(.01,f_(nz(.25),[2500,7000],'band')*ex(.25,.004,.05),.35)),CAVE,.25),.8)
    z=np.concatenate([f_(nz(.02),[2600+i*90,6500],'band')*ex(.02,.0006,.006) for i in range(16)]); ecrit('zip',z,.35)
    ecrit('touche',mix(.15,(0,ch(1900,900,.05,.01)*ex(.05,.0005,.012),1),(0,c(4200,.006),.6)),.35); ecrit('aie',rev(mix(.5,(0,f_(nz(.2),500)*ex(.2,.001,.04),2.2),(0,ch(170,50,.25,.03)*ex(.25,.001,.06),1.3)),PETIT,.3),.8)
    for v in(1,2,3): f=2100+500*v; t=T(.7); ecrit(f'impact_{v}',rev(mix(.8,(0,f_(nz(.12),[900,5200],'band')*ex(.12,.0004,.018),2),(.01,np.sin(TAU*np.cumsum(f*np.exp(-t*1.4)+90*np.sin(t*70))/SR)*np.exp(-t/.13),.22)),HALL,.35),.55)
    d=np.zeros(int(.9*SR)); [d.__setitem__(slice(int(q*SR),int(q*SR)+6615),d[int(q*SR):int(q*SR)+6615]+sum(np.sin(TAU*f*T(.15))*np.exp(-T(.15)/.022) for f in(4300,6150,7900))*g) for q,g in((.0,1),(.13,.6),(.21,.35),(.26,.2))]; ecrit('douille',rev(d,HALL,.25),.16)
    ecrit('billets',f_(nz(.35),[1800,6000],'band')*(.4+.6*np.abs(np.sin(T(.35)*70)))*ex(.35,.02,.12),.4)
@son
def gros():
    t=T(5); m=sum(np.sin(TAU*f*t+i)*np.exp(-t/k)*g for i,(f,k,g) in enumerate(((58,1.4,1),(87.3,1.1,.6),(131,.8,.4),(216,.5,.3),(347,.35,.22),(611,.2,.15)))); r=f_(nz(5),[90,420],'band')*np.minimum(1,t/1.2)*np.exp(-np.maximum(0,t-3)/.4)*(1+.4*np.sin(t*23)); ecrit('porte',rev(mix(5,(0,m,1),(0,f_(nz(.3),900)*ex(.3,.001,.05),2.5),(.5,r,1.6),(4.1,m,.5)),HALL,.6,7),.95)
    b=mix(3,(0,ch(130,26,1.6,.12)*ex(1.6,.001,.5),1.6),(0,f_(nz(2.5),1500)*ex(2.5,.001,.35),2.4),(.02,f_(nz(2.5),2800,'high')*ex(2.5,.001,.12),.7)); [b.__iadd__(mix(3,(q,f_(nz(.15),[500,3500],'band')*ex(.15,.001,.02),.5*rng.random()))) for q in rng.uniform(.3,1.8,30)]; ecrit('boum',np.tanh(rev(b,HALL,.6,4)*1.6),1)
    ecrit('coffre',rev(mix(1.6,(0,f_(nz(.06),[900,3600],'band')*ex(.06,.0005,.012),2),(.10,f_(nz(.06),[700,2400],'band')*ex(.06,.0005,.018),1.8),(.28,ch(190,72,.8,.05)*ex(.8,.002,.2),1.1),(.28,sum(np.sin(TAU*f*T(1.2))*np.exp(-T(1.2)/k) for f,k in((233,.3),(377,.2),(702,.1))),.25)),CAVE,.45),.85)
    q=np.concatenate([f_(nz(.05),[1500,5000],'band')*ex(.05,.001,.01)*(1-i/16) for i in range(12)]); ecrit('panne',rev(mix(1.8,(0,np.sign(ch(330,30,.9,.35))*ex(.9,.002,.4)*.5,1),(0,f_(nz(.8),[600,2600],'band')*ex(.8,.001,.18),2),(.15,q,.8),(1.0,f_(nz(.7),4000,'high')*ex(.7,.05,.25),.5)),CAVE,.35),.8)
    ecrit('eau',rev(f_(nz(2.2),3000,'high')*ex(2.2,.02,.7)+f_(nz(2.2),[400,900],'band')*ex(2.2,.02,.3)*(.5+.5*np.sin(T(2.2)*60)),CAVE,.2),.6)
    for v in(1,2): ecrit(f'barr_{v}',rev(mix(.8,(0,f_(nz(.2),[250,1400],'band')*ex(.2,.0008,.03),2.4),(0,ch(240,95,.2,.02)*ex(.2,.001,.04),1.3),(.18,f_(nz(.15),[400,2000],'band')*ex(.15,.001,.02),1)),HALL,.35),.85)
    v=np.zeros(int(1.6*SR)); [v.__iadd__(mix(1.6,(q,np.sin(TAU*rng.uniform(2600,9000)*T(.3))*np.exp(-T(.3)/rng.uniform(.01,.07)),rng.uniform(.1,.6)*np.exp(-q*2)))) for q in rng.exponential(.18,70) if q<1.2]; ecrit('verre',rev(mix(1.6,(0,v,.5),(0,f_(nz(.3),2500,'high')*ex(.3,.0005,.05),2)),HALL,.35),.7)
    t=T(3.2); g=sum(np.sin(TAU*f*t)*np.exp(-t/k)*a for f,k,a in((73.4,1.6,1),(110,1.2,.7),(146.8,1,.5),(220.5,.6,.25))); ecrit('sting',np.tanh(rev(mix(3.2,(0,g,1),(0,f_(nz(1),700)*ex(1,.001,.16),2.5)),HALL,.7,4.5)*1.3),.95)
@son
def casino():                               # rouleaux, points, bonus, cartes, jetons, bille
    c=lambda f,k,d=.12:f_(nz(d),[f*.7,f*1.4],'band')*ex(d,.0004,k); clo=lambda f,k,d=1.2:sum(np.sin(TAU*f*h*T(d))*np.exp(-T(d)/k*h**.7)*g for h,g in((1,1),(2.0,.45),(3.01,.22),(4.2,.12)))
    ecrit('c_rouleau',rev(mix(.3,(0,c(520,.02),1.6),(0,ch(180,90,.1,.02)*ex(.1,.001,.03),.9),(.02,c(2400,.006),.5)),PETIT,.25),.5)
    ecrit('c_point',rev(mix(1,(0,clo(880,.16),.5),(.07,clo(1174.7,.2),.5)),HALL,.25),.4); ecrit('c_eclat',rev(mix(.5,(0,f_(nz(.2),[1800,7000],'band')*ex(.2,.001,.035),1.4),(0,ch(900,240,.16,.04)*ex(.16,.001,.04),.6)),PETIT,.3),.45)
    ecrit('c_gain',rev(mix(1.6,*[(i*.085,clo(f,.24),.4) for i,f in enumerate((659.3,784,987.8,1318.5))]),HALL,.3),.45)
    ecrit('c_bonus',rev(mix(2.2,*[(i*.07,clo(f,.35),.35) for i,f in enumerate((523.3,659.3,784,1046.5,784,1046.5,1318.5,1568))]),HALL,.35),.55)
    ecrit('c_gros',rev(mix(3.6,*([(i*.11,clo(f,.4),.32) for i,f in enumerate((523.3,659.3,784,1046.5,659.3,784,1046.5,1318.5,784,1046.5,1318.5,1568))]+[(1.35,clo(f,1.0,2.2),.35) for f in(523.3,659.3,784,1046.5)]+[(1.4+q,clo(rng.uniform(2600,4200),.05,.2),.16) for q in rng.uniform(0,1.6,26)])),HALL,.4),.6)
    for v in(1,2,3): ecrit(f'carte_{v}',mix(.22,(0,f_(nz(.12),[1400+200*v,7500],'band')*np.minimum(1,T(.12)/.03)*np.exp(-T(.12)/.03),1.3),(.075,c(1500,.008),.8)),.4); ecrit(f'jeton_{v}',rev(mix(.3,(0,c(3300+260*v,.007),1),(.035+.01*v,c(4100,.006),.7),(.08,c(2900,.005),.35)),PETIT,.2),.45)
    d=6.2; t=T(d); q=np.minimum(1,t/.15)*np.clip((5.0-t)/2.2,0,1); b=f_(nz(d),[700,2600],'band')*q*(.7+.3*np.sin(TAU*np.cumsum(9*np.clip(1-t/6,.12,1))/SR)); ecrit('c_bille',rev(mix(d,(0,b,1),*[(p,c(2300+rng.uniform(-300,500),.008),1.5*g) for p,g in((4.75,.8),(4.95,.9),(5.12,.7),(5.27,.8),(5.42,.5),(5.55,.45),(5.68,.3))]),PETIT,.2),.6)
def boucle(d,s,h=None,w=0):
    n=int(d*SR); s=np.asarray(s); o=np.zeros(n)
    for i in range(0,len(s),n): c=s[i:i+n]; o[:len(c)]+=c
    if h is not None: H=np.zeros(n); k=min(n,len(h)); H[:k]=h[:k]; o=o*(1-w*.3)+np.fft.irfft(np.fft.rfft(o)*np.fft.rfft(H),n)*w
    return o
def bcl(d,b,t='band',o=2): # bruit périodique (se répète sans coupure)
    s=nz(d); return sosfiltfilt(butter(o,b,t,fs=SR,output='sos'),np.tile(s,3))[len(s):2*len(s)]
@son
def boucles():
    d=4; t=T(d); f=lambda q:np.round(q*d)/d
    p=sum(((t*f(q)*h)%1-.5)*g for q,h,g in((47,1,.5),(94,1,.6),(94,2.02,.25),(188,3,.12)))+np.sin(TAU*f(1240)*t+6*np.sin(TAU*f(7)*t))*.12+bcl(d,[2200,5200])*1.3*(1+.35*np.sin(TAU*f(47)*t))+bcl(d,[300,700])*1.2; ecrit('b_perceuse',boucle(d,p*(1+.12*np.sin(TAU*f(1.5)*t)),CAVE,.3),.8)
    d=2.4; t=T(d); q=np.where((t%1.2)<.6,435,488); ph=np.cumsum(q)/SR; ph*=np.round(ph[-1])/ph[-1]; s=sum(np.sin(TAU*ph*h)*g for h,g in((1,1),(2,.5),(3,.6),(5,.25),(7,.1))); ecrit('b_sirene',boucle(d,f_(s,2600),HALL,.5),.6)
    d=2; t=T(d); s=np.zeros(len(t)); [s.__iadd__(mix(d,(q/16,sum(np.sin(TAU*f*T(.12))*np.exp(-T(.12)/.05) for f in(1650,2480,3910,5200)),1))) for q in range(32)]; ecrit('b_alarme',boucle(d,s,HALL,.5),.5)
    d=6; t=T(d); ecrit('b_salle',bcl(d,[40,240])*(1+.2*np.sin(TAU*t/6))+np.sin(TAU*100*t)*.03+bcl(d,[2500,6000])*.05,.5); ecrit('b_tunnel',boucle(d,bcl(d,[50,200])+sum(mix(d,(q,ch(1500,900,.05,.02)*ex(.05,.001,.01),.5)) for q in(.7,2.9,3.6,5.1)),HALL,.7),.6); ecrit('b_rue',bcl(d,[60,420])*(1+.3*np.sin(TAU*t/6))+bcl(d,[800,1600])*.12,.5)
    d=2; t=T(d); ecrit('b_helico',np.tanh((bcl(d,[40,260])*3+bcl(d,[600,2200])*.5)*(np.maximum(0,np.sin(TAU*11*t))**3+.12)*2),.9)
    d=.86; ecrit('b_coeur',f_(mix(d,(0,ch(75,38,.2,.04)*ex(.2,.004,.05),1),(.24,ch(62,34,.2,.04)*ex(.2,.004,.05),.75)),200),.9)
    d=4; t=T(d); s=np.where(t%4<1.8,1,0)*sum(np.sin(TAU*f*t)*g for f,g in((1010,1),(1262,.8),(2524,.3),(3030,.2)))*(np.maximum(0,np.sin(TAU*22*t))**.5); ecrit('b_telephone',boucle(d,s,HALL,.35),.5)
    # murmure de la foule : beaucoup de voix mélangées
    import glob; L=sorted(glob.glob('godot/assets/voix/*.ogg'))
    if L:
        d=14; o=np.zeros(int(d*SR))
        for i in range(70):
            a=np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',L[i*7%len(L)],'-af',f'asetrate=32000*{rng.uniform(.88,1.18):.3f},aresample={SR}','-f','f32le','-ac','1','-'],capture_output=True).stdout,np.float32); j=int(rng.uniform(0,d)*SR); k=(np.arange(len(a))+j)%len(o); np.add.at(o,k,a*rng.uniform(.3,1))
        ecrit('b_foule',boucle(d,f_(o,1500),HALL,1.2),.6)
@son
def caisse(): t=T(1.4); ecrit('caisse',mix(1.4,(0,f_(nz(.05),[900,4000],'band')*ex(.05,.0005,.012)*2,1),(.03,(np.sin(TAU*2093*t)+.6*np.sin(TAU*4190*t)+.3*np.sin(TAU*6270*t))*ex(1.4,.001,.32)*.4,1),(.06,f_(nz(.3),[180,1400],'band')*ex(.3,.02,.07)*1.8,1),(.30,ch(190,80,.2,.03)*ex(.2,.001,.05)*1.4,1)))
@son
def sonnerie(): t=T(1.5); s_=(np.sin(TAU*1180*t)+np.sin(TAU*1490*t)*.8+.4*np.sin(TAU*2960*t))*(.55+.45*np.sign(np.sin(TAU*22*t)))*np.minimum(1,t/.01)*np.minimum(1,np.maximum(0,(1.05-t))/.25); ecrit('sonnerie',s_*.3,.6)
@son
def prison():   # trousseau de clés, porte de cellule qui roule et claque
    for v in(1,2,3):
        L=[(t+rng.uniform(0,.03),sum(np.sin(TAU*f*rng.uniform(.96,1.04)*T(.16))*np.exp(-T(.16)/k) for f,k in((3900,.02),(5600,.03),(7300,.018)))*rng.uniform(.4,1),1) for t in np.linspace(0,.42+.1*v,6+2*v)]
        ecrit(f'cles_{v}',rev(mix(.9,*L),HALL,.3,1.3),.4)
    for v in(1,2):
        r=f_(nz(.75),[160,900],'band')*ex(.75,.05,.5)*(.55+.45*np.sin(TAU*(17+4*v)*T(.75)))*1.6; ecrit(f'cellule_{v}',rev(mix(1.6,(0,f_(nz(.06),[1200,4200],'band')*ex(.06,.0004,.012)*1.6,1),(.06,r,1),(.80,ch(150,58,.5,.03)*ex(.5,.001,.12)*2.4,1),(.80,f_(nz(.4),[500,3400],'band')*ex(.4,.0005,.06)*2.4,1),(.86,sum(np.sin(TAU*f*T(.7))*np.exp(-T(.7)/k) for f,k in((233,.2),(417,.14),(690,.09)))*.5,1)),HALL,.55,2.6),.8)
@son
def battant(): ecrit('battant',rev(mix(.9,(0,f_(nz(.05),[1400,5200],'band')*ex(.05,.0004,.008)*1.6,1),(.03,ch(300,170,.1,.02)*ex(.1,.001,.03),.7),(.08,f_(nz(.6),[180,900],'band')*ex(.6,.10,.16)*(.5+.5*np.sin(TAU*19*T(.6)+6*T(.6)**2*TAU)),.55)),PETIT,.25),.7)
@son
def ferme(): ecrit('ferme',rev(mix(.9,(0,f_(nz(.35),[160,700],'band')*ex(.35,.12,.10),.35),(.34,ch(150,70,.2,.03)*ex(.2,.001,.05)*1.8,1),(.345,f_(nz(.05),[900,4200],'band')*ex(.05,.0004,.012)*1.5,1),(.40,f_(nz(.04),[1800,6000],'band')*ex(.04,.0004,.007)*1.3,.7)),PETIT,.3),.8)
@son
def serrure(): ecrit('serrure',mix(1.1,(0,f_(nz(.06),[1500,6000],'band')*ex(.06,.0004,.01)*2,1),(.12,f_(nz(.06),[1200,5000],'band')*ex(.06,.0004,.012)*2.2,1),(.24,ch(260,120,.15,.02)*ex(.15,.001,.04)*1.6,1),(.36,f_(nz(.7),[250,1300],'band')*ex(.7,.12,.18)*(.6+.4*np.sin(TAU*13*T(.7)))*1.1,1)))

# ───────── musique : ré mineur, thème original « Dernier acte »
hz=lambda n:440*2**((n-69)/12)
class Piste:
    def __init__(s,bpm,mes): s.b=60/bpm; s.n=int(mes*4*s.b*SR); s.L=np.zeros((2,s.n)); s.H=np.zeros((2,s.n)); s.mes=mes
    def met(s,t,x,v=1,p=0,r=.25):
        k=(np.arange(len(x))+int(t*s.b*SR))%s.n; g,d=np.cos((p+1)*PI/4)*v,np.sin((p+1)*PI/4)*v
        for c,q in((0,g),(1,d)): np.add.at(s.L[c],k,x*q); np.add.at(s.H[c],k,x*q*r)
    def fini(s,nom,gain=.85,comp=1.2):
        o=[]
        for c in(0,1): h=ir(3.2,4200,.8,.02+.004*c); H=np.zeros(s.n); H[:min(s.n,len(h))]=h[:s.n]; o.append(s.L[c]+np.fft.irfft(np.fft.rfft(s.H[c])*np.fft.rfft(H),s.n)*1.6)
        o=np.array(o); o/=np.percentile(np.abs(o),99.7); o=np.tanh(o*comp); ecrit(nom,o.T.reshape(-1,2),gain,'musique','5')
def corde(n,d,bri=.5): # corde pincée
    f=hz(n); N=int(SR/f); b=f_(rng.uniform(-1,1,N),2500+6000*bri); o=np.empty(int(d*SR)); buf=b.copy(); k=.996 if n<60 else .992
    for i in range(0,len(o),N): m=min(N,len(o)-i); o[i:i+m]=buf[:m]; buf=k*(.5*buf+.5*np.roll(buf,1))
    return o*np.minimum(1,(len(o)-np.arange(len(o)))/800)
def nappe(n,d,c=1400,a=.5):
    t=T(d+1.2); f=hz(n); s=sum((((t*f*(1+q*.0028+.0009*np.sin(t*4.6+q)))+q*.37)%1-.5) for q in(-2,-1,0,1,2))*.3; return f_(s,c)*np.minimum(1,t/a)*np.minimum(1,np.maximum(0,d+1.2-t)/1.2)
def archet(n,d,v=1): t=T(d); f=hz(n); vib=1+.0045*np.sin(TAU*5.6*t)*np.minimum(1,t/.35); ph=np.cumsum(f*vib)/SR; s=sum(((ph*(1+.0015*q)+.3*q)%1-.5) for q in(-1,0,1)); return f_(f_(s,min(9000,f*7)),f*.8,'high')*np.minimum(1,t/.09)*np.minimum(1,(d-t)/.12)*.45*v
def piano(n,d,v=1): t=T(d); f=hz(n); return sum(np.sin(TAU*f*h*np.sqrt(1+.0004*h*h)*t)*np.exp(-t*(1.1+.55*h)*(f/260)**.4)/h**1.35 for h in range(1,9))*np.minimum(1,t/.002)*v*.6+f_(nz(d),[300,1500],'band')*np.exp(-t/.012)*.15*v
def basse(n,d): t=T(d); f=hz(n); return f_(np.tanh((((t*f)%1-.5)+.7*np.sin(TAU*f*t))*1.6),520)*ex(d,.004,d*.6)
def gc(d=.45): return np.tanh((ch(155,42,d,.035)*ex(d,.001,.14)+f_(nz(d),2500,'high')*ex(d,.0003,.004)*.3)*1.6)
def tk(k=1.): return np.tanh((ch(120*k,58*k,.9,.05)*ex(.9,.002,.24)+f_(nz(.9),[120,900],'band')*ex(.9,.001,.05)*1.4)*1.5)
def cl(): return f_(nz(.25),[900,5200],'band')*(ex(.25,.001,.05)+.6*np.roll(ex(.25,.001,.03),900))*1.6
def chh(k=.018): return f_(nz(.12),7500,'high')*ex(.12,.0004,k)
def tic(): return f_(nz(.05),[2300,3600],'band')*ex(.05,.0003,.005)*2+np.sin(TAU*2050*T(.05))*ex(.05,.0004,.008)*.4
def cuivre(n,d): t=T(d); f=hz(n); s=sum(((t*f*(1+.003*q)+q*.2)%1-.5) for q in(-2,-1,0,1,2)); e=np.minimum(1,t/.06)*np.exp(-t/(d*.55)); return np.tanh(f_(s,240)*1.5+f_(s,1500)*np.minimum(1,t/.25)*np.exp(-t/(d*.3))*1.1)*e
AC=[(38,(62,65,69)),(34,(62,65,70)),(41,(60,65,69)),(36,(60,64,67)),(38,(62,65,69)),(43,(62,67,70)),(33,(61,64,69)),(33,(61,64,67))]     # Dm Bb F C Dm Gm A A7
TH=[(0,69,1.5),(1.5,70,.5),(2,69,1),(3,65,1),(4,62,3),(7,64,1),(8,65,1.5),(9.5,67,.5),(10,65,1),(11,64,1),(12,67,3),(15,65,1),(16,69,1.5),(17.5,70,.5),(18,72,1),(19,74,1),(20,70,2),(22,67,2),(24,69,1.5),(25.5,67,.5),(26,65,1),(27,64,1),(28,61,4)]
def mus_titre():
    p=Piste(66,16)
    for r in(0,1):
        for i,(b,a) in enumerate(AC):
            m=(r*8+i)*4
            for k,q in enumerate((b+12,a[0]-0,a[1],a[2],a[1]+0,a[2],a[0]+12,a[2])): p.met(m+k*.5,piano(q,3.2,.34 if k else .6),.55,-.3+.08*k,.5)
            for q in a: p.met(m,nappe(q-12*(r==0),4*p.b,900+500*r,1.2),.16,rng.uniform(-.6,.6),.6)
            p.met(m,archet(b+12,4*p.b),.32,.3,.5)
        for t,n,d in TH: x=n+(12 if r==0 else 0); p.met(r*32+t,piano(x,3,.8) if r==0 else archet(n,d*p.b*1.02,1.1),.8,.1,.6)
    p.fini('titre',.7,1.0)
def mus_infiltration():
    p=Piste(92,16); mot=(0,None,7,None,3,None,7,10,None,7,None,3,5,None,3,None)
    for i in range(16):
        b,a=AC[(i//2)%8]; m=i*4
        for k in range(16):
            if k%4==0: p.met(m+k/4,tic(),.32 if k%8==0 else .2,.5,.3)
            if mot[k] is not None and (i%4!=3 or k<10): q=min([a[0]+z for z in(0,3,4,5,7,10,12)],key=lambda z:abs(z-(b+24+mot[k]))); p.met(m+k/4,corde(b+24+mot[k] if b in(38,33,43) else q,.7,.6),.42,-.35 if k%2 else .25,.35)
        for t in(0,1.75,2.5): p.met(m+t,basse(b,.5),.75,0,.05)
        if i%2==0: [p.met(m,nappe(q,8*p.b,700,2),.13,rng.uniform(-.7,.7),.6) for q in a]
        if i%4==3: p.met(m+2,corde(a[2]+12,1.6,.9),.35,.6,.8); p.met(m+3,corde(a[1]+12,1.6,.9),.3,-.6,.8)
        if i>=8: [p.met(m+k/2+.25,chh(.01),.12,.3,.1) for k in range(8)]
    p.fini('infiltration',.75)
def mus_percee():
    p=Piste(108,16); arp=(0,7,12,15,12,7,14,12,0,7,12,17,15,12,10,7)
    for i in range(16):
        b,a=AC[i%8]; m=i*4
        for k in range(16):
            n=[b,b+12,b,b,b+12,b,b+7,b,b,b+12,b,b+10,b+12,b,b+7,b][k]; p.met(m+k/4,basse(n,.19),.62 if k%4 else .8,0,.03); sc=sorted({(z%12) for z in a}|{b%12}); z=b+24+arp[k]; z=min((w for w in range(z-3,z+4) if w%12 in sc),key=lambda w:abs(w-z))
            if i>=2: p.met(m+k/4,corde(z,.35,.8),.26+.1*(k%4==0),.5*np.sin(k),.35)
            p.met(m+k/4,chh(.014 if k%4!=2 else .06),.16 if k%2 else .24,.2,.1)
        for t in(0,1,2,3): p.met(m+t,gc(),.95,0,.04)
        for t in(1,3): p.met(m+t,cl(),.42,.1,.3)
        if i%2==0: [p.met(m,nappe(q,8*p.b,1100,.6),.14,rng.uniform(-.7,.7),.5) for q in a]
        if i%8==7: [p.met(m+2+k/4,tk(1+k*.06),.25+.05*k,-.4+.1*k,.4) for k in range(8)]
    for t,n,d in TH: p.met(32+t,archet(n,d*p.b*1.03),.42,-.2,.5); p.met(32+t,archet(n-12,d*p.b*1.03),.28,.35,.5)
    p.fini('percee',.8)
def mus_siege():
    p=Piste(84,16)
    for i in range(16):
        b,a=AC[(i//2)%8]; m=i*4; p.met(m,tk(.6),.85,0,.5); p.met(m+.5,tk(.55),.45,0,.5); [p.met(m+t,tic(),.16,.6*(-1)**t,.4) for t in range(4)]
        if i%2==0: [p.met(m,nappe(q-12,8*p.b,620,1.8),.24,rng.uniform(-.6,.6),.6) for q in a]; p.met(m,cuivre(b-0,3.2),.34,0,.6)
        [p.met(m+k/4,archet(b+24+(0 if k%8<6 else 1),.13),.13+.03*(k%4==0),.4,.3) for k in range(16) if i>=4]
        if i%4==2: p.met(m+1,piano(a[2]+12,3,.8),.4,.5,.9); p.met(m+2.5,piano(a[1]+12,3,.7),.35,.3,.9)
    p.fini('siege',.75)
def mus_assaut(nom='assaut',theme=False):
    p=Piste(134,16)
    for i in range(16):
        b,a=AC[(i//(1 if theme else 2))%8]; m=i*4
        for k in range(16):
            p.met(m+k/4,archet(b+12+(0,0,7,0,0,8,7,0,0,0,7,0,10,8,7,3)[k],.12),.34+.16*(k%4==0),-.3+.6*(k%2),.2); p.met(m+k/4,basse(b,.14),.6 if k%4 else .8,0,.02); p.met(m+k/4,chh(),.15+.1*(k%4==2),.2,.08)
        for t,k,v in((0,.8,1),(.75,1,.6),(1.5,.8,.9),(2,1.25,.55),(2.75,1,.7),(3.25,1.1,.6),(3.5,.9,.7)): p.met(m+t,tk(k),v*.8,rng.uniform(-.5,.5),.35)
        for t in(0,1,2,3): p.met(m+t,gc(.3),.8,0,.03)
        for t in(1,3): p.met(m+t,cl(),.5,0,.35)
        if i%4==0: p.met(m,cuivre(b-12+12,2.8),.75,0,.6); p.met(m,cuivre(b+7,2.8),.4,.3,.6)
        if theme or i%2==0: [p.met(m,nappe(q,(4 if theme else 8)*p.b,1500,.2),.15,rng.uniform(-.7,.7),.4) for q in a]
        if i%4==3: [p.met(m+3+k/8,tk(1.3),.2+.06*k,.3,.3) for k in range(8)]
    if theme:
        for r in(0,1):
            for t,n,d in TH: p.met(r*32+t,archet(n+12,d*p.b*1.05),.42,-.3,.5); p.met(r*32+t,cuivre(n-12,max(.5,d*p.b*1.3)),.38,.25,.5)
    p.fini(nom,.85,1.35)
def mus_final(): mus_assaut('final',True)
def mus_planque(): # la planque : contrebasse qui marche, balais, piano, un peu de cordes
    p=Piste(84,16); sw=lambda t: int(t)+(.64 if t%1 else 0); G=[(38,(60,65,69)),(43,(58,65,69)),(36,(58,64,67)),(41,(57,64,67)),(34,(57,62,65)),(40,(58,62,67)),(33,(61,67,70)),(38,(60,65,69))]
    for i in range(16):
        b,a=G[i%8]; nx=G[(i+1)%8][0]; m=i*4
        for k,n in enumerate((b,b+(3 if i%8 in(0,1,7) else 4),b+7,nx+(1 if i%2 else -1))): p.met(m+k,corde(n,1.1,.12)*1.3+pad(basse(n,.6),1.1)*.35,.95 if k%2==0 else .8,-.08,.12)
        for t in(0,1,1.5,2,3,3.5): p.met(m+sw(t),f_(nz(.22),[3200,9000],'band')*ex(.22,.03,.07),.16 if t in(1,3) else .10,.35,.25)
        for t in(1,3): p.met(m+t,cl()*.5,.10,.2,.4)
        for t in((.5,2.5),(1.5,),(.5,3.5),(1,2.5))[i%4]: [p.met(m+sw(t)+.01*q,piano(z,1.1,.6),.30,-.35+.12*q,.45) for q,z in enumerate(a)]
        if i%4==3: [p.met(m+sw(2+q/2),piano(a[q%3]+12,1.8,.6),.34,.4,.7) for q in range(4)]
        if i>=8: [p.met(m,nappe(q,4*p.b,800,1),.07,rng.uniform(-.6,.6),.6) for q in a]
    for t,n,d in((32,69,1),(33.5,72,.5),(34,70,2),(37,69,.5),(37.5,67,1.5),(40,64,1),(41.5,67,.5),(42,65,3),(48,65,1),(49.5,69,.5),(50,67,2),(53,65,.5),(53.5,64,1.5),(56,61,1),(57.5,64,.5),(58,62,4)): p.met(sw(t),piano(n+12,2.6,.8),.5,.12,.6)
    p.fini('planque',.62,1.0)
def mus_rideau():
    p=Piste(60,8)
    for i,(b,a) in enumerate(AC): m=i*4; [p.met(m+.02*k,piano(q,5,.7),.4,-.3+.2*k,.8) for k,q in enumerate((b,b+12)+a)]; p.met(m,archet(b+12,4*p.b),.3,.3,.6); [p.met(m,nappe(q,4*p.b,900,1),.14,rng.uniform(-.6,.6),.7) for q in a]
    for t,n,d in TH: p.met(t,archet(n,d*p.b*1.02),.55,0,.7)
    p.fini('rideau',.7,1.)
@son
def moteur():   # une boucle courte : le jeu en change la hauteur avec le régime
    d=1.0; t=T(d); f=lambda q:round(q*d)/d; s=sum(((t*f(q)*h)%1-.5)*g*(1+.25*np.sin(TAU*f(13)*t+p)) for q,h,g,p in((55,1,.6,0),(55,2,.45,1),(110,1.0,.35,2),(27,1,.5,.5),(165,1,.18,3)))
    ecrit('b_moteur',f_(np.tanh(s*1.6),1500)+bcl(d,[90,400])*.25,.7); d=1.2; t=T(d); ecrit('b_crisse',bcl(d,[1500,3800])*.7+np.sin(TAU*1870*t+3*np.sin(TAU*20*t))*.10,.5)
    ecrit('klaxon',f_(sum(np.sign(np.sin(TAU*q*T(.55))) for q in(392,494))*np.minimum(1,T(.55)/.01)*np.minimum(1,(.55-T(.55))/.05)*.3,3500),.6)
    ecrit('tole',mix(.9,(0,f_(nz(.9),[200,3200],'band')*ex(.9,.001,.09)*3,1),(0,ch(180,60,.4,.05)*ex(.4,.001,.09)*1.5,1),(.05,f_(nz(.5),[2500,7000],'band')*ex(.5,.001,.05),.6)),.9)
    ecrit('coup',mix(.3,(0,ch(160,60,.2,.03)*ex(.2,.001,.05)*1.6,1),(0,f_(nz(.08),[300,1800],'band')*ex(.08,.001,.02)*2,1)),.8)
def _boite(bpm,mes,nom,ac,acide,dur):
    p=Piste(bpm,mes); b=p.b
    for i in range(mes*4):
        p.met(i*b,gc(.38 if dur else .32),1.0 if dur else .85)
        ch_=f_(nz(.07),6500,'high')*ex(.07,.0005,.018); p.met((i+.5)*b,f_(nz(.22),7500,'high')*ex(.22,.001,.06),.45,.15)
        for q in(.25,.75): p.met((i+q)*b,ch_,.28,-.2)
        if i%2==1: p.met(i*b,f_(nz(.25),[900,5200],'band')*ex(.25,.001,.06),.55,0,.5)
        r=ac[(i//8)%len(ac)][0]
        for q in(.25,.5,.75): p.met((i+q)*b,basse(r-12 if q!=.5 else r,b*.24),.6)
        if acide and (i//32)%2==1:
            for q in range(4): n=ac[(i//8)%len(ac)][(i*3+q*5)%len(ac[0])]; p.met((i+q/4)*b,f_(np.tanh((((T(b*.24)*hz(n+12))%1)-.5)*3),900+1500*abs(np.sin(i*.19)))*ex(b*.24,.003,b*.09),.24,.3*np.sin(i),.3)
        elif not acide and i%2==0: [p.met((i+.5)*b,piano(n,b*.9,.5),.30,-.3+.2*k,.4) for k,n in enumerate(ac[(i//8)%len(ac)][1:])]
    for i in range(mes//2): [p.met(i*8*b,nappe(n,8*b,1100,.6),.07,rng.uniform(-.7,.7),.6) for n in ac[i%len(ac)][1:]]
    p.fini(nom,.72,1.4)
def mus_club(): _boite(122,32,'club',[(45,57,60,64),(41,57,60,65),(48,55,60,64),(43,55,59,62)],False,False)
def mus_techno(): _boite(138,32,'techno',[(43,55,58,62),(43,55,58,63),(41,53,56,60),(43,55,60,62)],True,True)
@son
def gestes():   # les petits bruits des mains et de la bouche (gestes.gd)
    def air(d,b,mont,desc): t=T(d); return f_(nz(d),b,'band',2)*np.minimum(1,t/mont)*np.minimum(1,(d-t)/desc)
    def nez(d,v=1.): t=T(d); s=f_(nz(d),[900,5200],'band')*.9+f_(nz(d),[2400,3400],'band')*1.3+f_(nz(d),[250,600],'band')*.7; e=np.minimum(1,t/.05)*np.minimum(1,(d-t)/.06)**1.5; return s*e*(1+.25*np.sin(TAU*31*t)*np.minimum(1,t/d))*(.6+.6*t/d)*v
    ecrit('renifle',rev(mix(1.2,(0,nez(.62),1),(.82,nez(.24),.7)),PETIT,.12,1.3),.6); ecrit('renifle_court',mix(.6,(0,nez(.18),1),(.3,nez(.14),.6)),.45)
    ecrit('inspire',air(.9,[700,3800],.35,.2),.28); ecrit('souffle',air(1.15,[350,2600],.08,.95),.4)
    pi=f_(nz(.09),[2500,9000],'band')*ex(.09,.0005,.018); ecrit('briquet',mix(.8,(0,pi,1),(.012,f_(nz(.05),[3500,8000],'band')*ex(.05,.001,.02),.7),(.16,pi,.9),(.20,f_(nz(.55),[300,1800],'band')*ex(.55,.02,.22),.45)),.5)
    def gorge(f): d=.2; t=T(d); return np.sin(TAU*np.cumsum(f*(1+.55*np.sin(PI*t/d)))/SR)*np.sin(PI*t/d)**2*.8+f_(nz(d),[300,1100],'band')*np.sin(PI*t/d)**3*.7
    ecrit('avale',mix(.4,(0,f_(nz(.03),[900,3000],'band')*ex(.03,.001,.006),.4),(.04,gorge(170),1),(.17,ch(260,120,.08,.03)*ex(.08,.004,.02),.35)),.5)
    L=[(rng.uniform(0,.16),f_(nz(.03),[1200+rng.uniform(0,2500),5200+rng.uniform(0,3000)],'band')*ex(.03,.0004,rng.uniform(.002,.007)),rng.uniform(.3,1)) for _ in range(26)]; M=[(.34+.27*k+rng.uniform(0,.07),f_(nz(.09),[350,1900],'band')*ex(.09,.02,.03),.55) for k in range(3)]; ecrit('croque',mix(1.25,*L,*M),.5)
    ecrit('bouchon',mix(.5,(0,ch(900,1500,.03,.01)*ex(.03,.002,.01),1),(.0,f_(nz(.2),[1500,7000],'band')*ex(.2,.002,.05),.6),(.12,f_(nz(.3),[4000,11000],'band')*ex(.3,.03,.1),.25)),.45)
    V=lambda f,k:sum(np.sin(TAU*f*m*T(.5))*np.exp(-T(.5)/(k/(1+i)))*a for i,(m,a) in enumerate([(1,1),(2.71,.6),(5.1,.35)])); ecrit('verre_pose',mix(.6,(0,V(2150,.09),1),(0,f_(nz(.03),900)*ex(.03,.001,.01),.9)),.45)
    ecrit('cachets',mix(.6,*[(rng.uniform(0,.36),f_(nz(.02),[2600,7500],'band')*ex(.02,.0004,.003),rng.uniform(.4,1)) for _ in range(15)]),.4)
    ecrit('crochet',mix(.3,*[(t0,f_(nz(.03),[2800,9000],'band')*ex(.03,.0003,k)+.4*np.sin(TAU*4300*T(.03))*ex(.03,.0003,.006),v) for t0,k,v in((0,.003,1),(.07,.002,.5),(.12,.004,.8))]),.42)
    ecrit('fouille',mix(.8,*[(rng.uniform(0,.55),f_(nz(.12),[700+rng.uniform(0,900),4200+rng.uniform(0,2500)],'band')*np.sin(PI*T(.12)/.12)**2,rng.uniform(.3,1)) for _ in range(11)]),.38)
if __name__=='__main__':
    k=sys.argv[1] if len(sys.argv)>1 else 'sons'; L=sys.argv[2:]
    if k=='sons': [f() for n,f in SONS.items() if not L or n in L]
    else: [f() for n,f in list(globals().items()) if n.startswith('mus_') and (not L or n[4:] in L)]
