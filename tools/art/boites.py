#!/usr/bin/env python3
# La musique des boîtes composée pour le jeu (tout est calculé, aucun échantillon) : python3 tools/art/boites.py [noms…]
# Les airs connus sont du domaine public : Grieg (1875), Beethoven (1810), Pachelbel (vers 1690), Bizet (1875).
import sys,os,subprocess,numpy as np
from scipy.signal import butter,sosfilt,fftconvolve
SR=44100; TAU=2*np.pi; rng=np.random.default_rng(11); ICI=os.path.dirname(os.path.abspath(__file__))
hz=lambda n:440*2**((n-69)/12); T=lambda d:np.arange(max(1,int(d*SR)))/SR
def f_(s,b,t='low',o=2): return sosfilt(butter(o,b,t,fs=SR,output='sos'),s,axis=0)
def scie(f,d,p=0):                          # dent de scie sans repliement (polyBLEP)
    n=int(d*SR); dt=f/SR; x=(p+np.arange(n)*dt)%1; y=2*x-1; m=x<dt; y[m]-=(-(x[m]/dt-1)**2); m=x>1-dt; y[m]-=((x[m]-1)/dt+1)**2; return y
def ir(d,k,c): s=rng.normal(0,1,(int(d*SR),2))*np.exp(-T(d)/k)[:,None]; s=f_(f_(s,c),180,'high'); return s/np.sqrt((s**2).sum(0))
SALLE,CLUB=ir(3,.8,5500),ir(1.2,.25,7000)
def rev(x,h,w): return x*(1-w*.3)+np.stack([fftconvolve(x[:,c],h[:,c])[:len(x)] for c in(0,1)],1)*w
def ste(x,p=0): return np.stack([x*np.cos((p+1)*np.pi/4),x*np.sin((p+1)*np.pi/4)],1)*1.41
class Piece:
    def __init__(s,bpm,mes): s.b=60/bpm; s.bpm=bpm; s.mes=mes; s.n=int(mes*4*s.b*SR); s.B={k:np.zeros((s.n,2)) for k in('kick','basse','lead','nappe','perc','fx')}; s.k=[]; s.c={}
    def met(s,bus,t,x,v=1,pan=0):           # t en temps ; ce qui dépasse la fin revient au début : la boucle est parfaite
        i=int(t*s.b*SR); x=(ste(x,pan) if x.ndim==1 else x)*v; o=s.B[bus]; i%=s.n; a=min(len(x),s.n-i); o[i:i+a]+=x[:a]
        if a<len(x): r=x[a:][:s.n]; o[:len(r)]+=r
    def cache(s,k,f):
        if k not in s.c: s.c[k]=f()
        return s.c[k]
    def kick(s,t,x,v=1): s.met('kick',t,x,v); s.k.append(t)
    def fini(s,nom,duck=.75,forme=.55,gains=None,drive=1.5):
        g=np.ones(s.n); d=np.clip((T(s.b*.95)/(s.b*forme)),0,1)**1.6; e=1-duck*(1-d)
        for t in s.k: i=int(t*s.b*SR)%s.n; a=min(len(e),s.n-i); g[i:i+a]=np.minimum(g[i:i+a],e[:a])
        B=s.B; G=dict(kick=1,basse=1,lead=1,nappe=1,perc=1,fx=1); G.update(gains or {}); L=rev(B['lead'],SALLE,.22); q=int(.75*s.b*SR); L[q:]+=np.roll(B['lead'],1,1)[:-q]*.22
        h=lambda x:20*np.log10(np.sqrt((f_(x[int(.4*s.n):int(.48*s.n)],[300,5000],'band')**2).mean())+1e-9); print(nom,'médiums en dB : pied %.0f, chant %.0f, percus %.0f, basse %.0f'%(h(B['kick']*G['kick']),h(L*g[:,None]*G['lead']),h(B['perc']),h(B['basse']*g[:,None])))
        m=B['kick']*G['kick']+(B['basse']*G['basse']+f_(L,160,'high')*G['lead']+rev(f_(B['nappe'],170,'high'),SALLE,.4)*G['nappe'])*g[:,None]+rev(B['perc'],CLUB,.10)*G['perc']+rev(B['fx'],SALLE,.35)*G['fx']*(.4+.6*g[:,None])
        m=f_(m,28,'high'); m/=np.percentile(np.abs(m),99.7); m=np.tanh(m*drive)/np.tanh(drive); m*=.89/np.abs(m).max()
        subprocess.run(['ffmpeg','-y','-loglevel','error','-f','f32le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a','4',ICI+f'/../../godot/assets/musique/{nom}.ogg'],input=m.astype(np.float32).tobytes(),check=True); print(nom,'%.0f s'%(s.n/SR),'bpm',s.bpm,flush=True)
# ── les instruments
def gros_kick(f,d,dur=6.,mordant=900):      # le pied du hardcore : une sinusoïde qui tombe, écrasée deux fois
    t=T(d); fr=f+mordant*np.exp(-t/.0035)+190*np.exp(-t/.022); x=np.sin(TAU*np.cumsum(fr)/SR); x=np.tanh(x*dur*(1+1.4*np.exp(-t/.05))); x=x+.45*f_(x,[900,2600],'band'); x=np.tanh(f_(x,42,'high')*2.2); x=.62*x+.75*f_(x,170); e=np.minimum(1,t/.0008)*np.minimum(1,(d-t)/.02); return np.tanh((x+f_(rng.normal(0,1,len(t)),5000,'high')*np.exp(-t/.004)*.5)*1.2)*e
def kick_club(d=.33,f=48): t=T(d); x=np.sin(TAU*np.cumsum(f+260*np.exp(-t/.012)+60*np.exp(-t/.05))/SR)*np.exp(-t/.16); return np.tanh(x*1.9)*np.minimum(1,(d-t)/.03)+f_(rng.normal(0,.4,len(t)),3000,'high')*np.exp(-t/.004)
def charley(d,k,c=7500): return f_(rng.normal(0,.5,int(d*SR)),c,'high')*np.exp(-T(d)/k)
def clap(d=.3):
    t=T(d); e=sum(np.where(t>=q,np.exp(-(t-q)/k),0) for q,k in((0,.006),(.011,.006),(.022,.007),(.032,.085))); return f_(rng.normal(0,.6,len(t)),[900,6500],'band')*e
def caisse(d=.16): t=T(d); return f_(rng.normal(0,.5,len(t)),[700,8000],'band')*np.exp(-t/.045)+np.sin(TAU*np.cumsum(190+120*np.exp(-t/.01))/SR)*np.exp(-t/.04)*.6
def super_(n,d,c=6000,env=.0,vx=7,l=.013,att=.004,rel=.05):      # sept scies désaccordées, larges
    t=T(d+rel); o=np.zeros((len(t),2))
    for i in range(vx): k=(i-(vx-1)/2)/((vx-1)/2); o+=ste(scie(hz(n)*(1+l*k),d+rel+.001,rng.random())[:len(t)],k*.85)
    o=f_(o/vx**.5,c); e=np.minimum(1,t/att)*np.where(t<d,1,np.exp(-(t-d)/(rel/3)))*(1-env+env*np.exp(-t/.09)); return o*e[:,None]*.5
def acide(n,d,c,res=.86,dist=3.,gl=None):  # la 303 : filtre résonant qui se referme
    t=T(d); f=hz(n); x=scie(f,d+.001)[:len(t)]; y=np.zeros(len(t)); a=b=e_=g=0.; fc=np.minimum(2*np.sin(np.pi*np.minimum((220+c*np.exp(-t/.07))/SR,.12)),.7); q=1-res
    for i in range(len(t)): b+=fc[i]*a; h=x[i]-b-q*2*a*.5; a+=fc[i]*h; y[i]=b
    return np.tanh(y*dist)*np.minimum(1,t/.002)*np.minimum(1,(d-t)/.008)
def cri(n,d,m=1.):                           # le cri du hardcore : modulation de fréquence, formants, écrasé
    t=T(d); f=hz(n)*(1+.06*np.exp(-t/.02)); ph=np.cumsum(f)/SR; x=np.sin(TAU*ph+(2.5+3.5*m*np.abs(np.sin(TAU*t*2.1)))*np.sin(TAU*ph*2.005)); y=f_(x,[700+500*m,2600+1500*m],'band'); return np.tanh((y*4+x*.6)*2)*np.minimum(1,t/.003)*np.minimum(1,(d-t)/.02)*.6
def montee(d,mul=1): t=T(d); n=rng.normal(0,.5,len(t)); P=[f_(n,[c,c*2],'band') for c in(300,700,1500,3000,6000)]; x=t/d*(len(P)-1); o=sum(p*np.maximum(0,1-np.abs(x-i)) for i,p in enumerate(P)); return (o+np.sin(TAU*np.cumsum(180*2**(t/d*3))/SR)*.18)*(t/d)**1.7*mul
def choc(d=3): t=T(d); return f_(rng.normal(0,.8,len(t)),2600)*np.exp(-t/.7)+np.sin(TAU*np.cumsum(38+90*np.exp(-t/.08))/SR)*np.exp(-t/.6)*1.2
def piano(n,d,v=.8): t=T(d); f=hz(n); return sum(np.sin(TAU*f*h*(1+.0004*h*h)*t)*np.exp(-t*(1.6+h*.9))*g for h,g in((1,1),(2,.55),(3,.35),(4,.22),(5,.13),(6,.08),(8,.05)))*v*np.minimum(1,t/.002)*np.minimum(1,(d-t)/.03)*.5
def batterie(p,m0,m1,k,fort=1,hat=True,clp=True,creux=()):
    ho,hf,cl=p.cache('ho',lambda:charley(.12,.05)),p.cache('hf',lambda:charley(.05,.014,9000)),p.cache('cl',clap)
    for i in range(m0*4,m1*4):
        if i%16==15 and (i//16) in creux: continue
        p.kick(i,k,fort)
        if hat: p.met('perc',i+.5,ho,.55,.1); [p.met('perc',i+q,hf,.28,-.3) for q in(.25,.75)]
        if clp and i%2==1: p.met('perc',i,cl,.5)
def roulement(p,m,n=2):                     # la montée avant que ça reparte
    s=p.cache('sn',caisse); t=0
    while t<n*4: r=t/(n*4); p.met('perc',m*4+t,s,.25+.5*r); t+=1 if r<.25 else .5 if r<.5 else .25 if r<.8 else .125
    p.met('fx',m*4,montee(n*4*p.b),.55); p.met('fx',(m+n)*4,choc(),.5)
def theme(p,bus,m,N,f,v,rep=1,pan=0):       # N : (temps, note, durée)
    L=max(4,int(np.ceil(max(t+d for t,_,d in N)/4)*4))
    for r in range(rep): [p.met(bus,m*4+r*L+t,f(n,d*p.b),v,pan) for t,n,d in N]
# ── les morceaux
def grieg(o=0):                             # Dans l'antre du roi de la montagne, en si mineur, deux fois plus vite que l'original
    A=[59,61,62,64,66,62,66]; a=[(i*.5,n,.5) for i,n in enumerate(A)]; a[-1]=(3,66,1); b=[(4,65,.5),(4.5,61,.5),(5,65,1),(6,64,.5),(6.5,60,.5),(7,64,1)]
    c=[(8+t,n,d) for t,n,d in a[:6]]+[(11,66,.5),(11.5,71,.5),(12,69,.5),(12.5,66,.5),(13,62,.5),(13.5,66,.5),(14,69,2)]; q=a+b+c; h=[(t+16,n+7,d) for t,n,d in q]; return [(t,n+o,d) for t,n,d in q+h]
ELISE=[(0,76),(.5,75),(1,76),(1.5,75),(2,76),(2.5,71),(3,74),(3.5,72),(4,69),(5.5,60),(6,64),(6.5,69),(7,71),(8.5,64),(9,68),(9.5,71),(10,72),(11.5,64),(12,76),(12.5,75),(13,76),(13.5,75),(14,76),(14.5,71),(15,74),(15.5,72),(16,69),(17.5,60),(18,64),(18.5,69),(19,71),(20.5,64),(21,72),(21.5,71),(22,69)]
def elise(): return [(t,n,min(.95 if i+1==len(ELISE) else ELISE[i+1][0]-t,1.4)) for i,(t,n) in enumerate(ELISE)]
def dur(nom,bpm,racine,N,LB,seconde):       # frenchcore : intro, thème seul, départ, cris, thème, sortie
    p=Piece(bpm,96); k=gros_kick(hz(racine),p.b*.97); k2=gros_kick(hz(racine),p.b*.97,9,1400); S=lambda c,e=0,v=7:(lambda n,d:super_(n,d*.92,c,e,v)); mod=lambda m:LB[(m//2)%len(LB)]
    def basses(a,b):                         # la basse roule entre les coups : c'est elle qui fait courir
        for m in range(a,b):
            for i in range(4):
                for q in(.5,.75): p.met('basse',m*4+i+q,p.cache(('b',mod(m),q),lambda:np.tanh(f_(scie(hz(mod(m)+12),p.b*.24),900)*3)*np.minimum(1,(p.b*.24-T(p.b*.24))/.01)),.32)
    batterie(p,0,16,k,.95,creux=(1,3)); basses(8,16); [p.met('lead',m*4+t,p.cache(('c',n),lambda n=n:cri(n,p.b*.45,.6)),.30,.2) for m in range(8,16) for t,n in((0,mod(m)+36),(1.5,mod(m)+36),(2.5,mod(m)+39),(3.25,mod(m)+34))]
    theme(p,'nappe',16,N,lambda n,d:piano(n,d+.8),.75); theme(p,'nappe',24,N,S(2600,0,5),.42); [p.met('nappe',m*4,super_(mod(m)+24+x,8*p.b,900,0,5,.01,.4,.5),.18) for m in range(16,32,2) for x in(0,7,12)]
    theme(p,'lead',24,N,lambda n,d:piano(n+12,d+.5),.35); roulement(p,30)
    batterie(p,32,48,k,1,creux=(9,)); basses(32,48); theme(p,'lead',32,N,S(7500,.25),.85,2); theme(p,'lead',32,N,lambda n,d:super_(n-12,d*.9,3500,.2,5),.5,2)
    batterie(p,48,64,k2,1,creux=(13,15)); [seconde(p,m,mod(m)) for m in range(48,64)]
    theme(p,'nappe',64,N,S(3200,0,7),.55); theme(p,'nappe',64,N,lambda n,d:piano(n+12,d+.8),.4); [p.met('nappe',m*4,super_(mod(m)+24+x,8*p.b,1300,0,5,.01,.4,.5),.18) for m in range(64,72,2) for x in(0,7,12)]; roulement(p,70)
    batterie(p,72,96,k,1,creux=(19,21)); basses(72,96); theme(p,'lead',72,N,S(9500,.2),.9,3); theme(p,'lead',72,N,lambda n,d:super_(n+12,d*.8,8000,.5,5),.3,3); theme(p,'lead',72,N,lambda n,d:super_(n-12,d*.9,3500,.2,5),.5,3)
    p.fini(nom,.72,.6,dict(kick=1.05,lead=.95,nappe=1.1),1.7)
def cris(p,m,r):
    for t,o,d in((0,36,.5),(.75,36,.25),(1.5,39,.5),(2.25,36,.25),(2.75,34,.5),(3.5,43 if m%4==3 else 31,.5)): p.met('lead',m*4+t,p.cache(('k',r+o,d,m%4==3),lambda:cri(r+o,d*p.b,1.3 if m%4==3 else .8)),.55,.25*(-1)**int(t*4))
def ligne(p,m,r):
    for i in range(16): n=r+24+(0,0,12,0,3,0,12,15,0,7,0,12,10,0,3,-2)[i]; c=600+3200*abs(np.sin((m*16+i)*.045)); c=round(c/300)*300; p.met('lead',m*4+i/4,p.cache(('a',n,c),lambda:acide(n,p.b*.24,c)),.5,.15)
def mus_frenchcore1(): dur('frenchcore1',200,35,grieg(12),[35,35,35,35,30,30,35,35],cris)
def mus_frenchcore2(): dur('frenchcore2',195,33,elise(),[33,33,28,33],lambda p,m,r:(cris if m%8<4 else ligne)(p,m,r))
def mus_hardtechno():                       # 155 : grondement, coups de sirène, stabs
    p=Piece(155,80); k=gros_kick(46,p.b*.62,4.2,700); g=np.concatenate([k,np.zeros(int(p.b*SR)-len(k))]); r=fftconvolve(g,ir(1.,.22,900)[:,0])[:int(p.b*SR)]; r=np.tanh(f_(r,130)*3)*np.clip(T(p.b)[:len(r)]/(p.b*.35),0,1)*.6; gr=lambda a,b:[p.met('basse',i,r,.75) for i in range(a*4,b*4)]
    st=lambda n,c:p.cache(('s',n,c),lambda:np.tanh((super_(n,p.b*.3,c,.6,7,.02)+super_(n+3,p.b*.3,c,.6,7,.02)+super_(n+7,p.b*.3,c,.6,7,.02))*2.2)*.5); hoo=lambda n,d:np.tanh(super_(n,d,2600,0,7,.03,.02)*np.array([1.,1.])*3)*.45
    def stabs(a,b,c): [p.met('lead',m*4+t,st(42+(1 if m%8>5 else 0),c),.55,.2*(-1)**m) for m in range(a,b) for t in((.75,1.5,3.25) if m%2 else (.75,2.25,2.75))]
    batterie(p,0,8,k,1,True,False); gr(0,32); batterie(p,8,32,k,1,creux=(3,5,7)); stabs(16,32,1800); [ligne(p,m,30) for m in range(24,32)]
    [p.met('nappe',m*4,hoo(30+n,4*p.b),.5) for m,n in((32,12),(33,13),(34,12),(35,8),(36,12),(37,13),(38,15),(39,20))]; stabs(32,38,900); roulement(p,36,4)
    batterie(p,40,64,k,1,creux=(11,13)); gr(40,80); stabs(40,64,4200); [p.met('lead',m*4+t,p.cache(('h',n,d),lambda n=n,d=d:cri(n,d*p.b,.4)),.4) for m in range(48,64,2) for t,n,d in((0,66,1),(1.5,67,.5),(2,66,1),(4,61,1.5),(6,66,.5),(7,69,.5))]; [ligne(p,m,30) for m in range(56,64)]
    [p.met('nappe',m*4,hoo(42+n,4*p.b),.4) for m,n in((64,0),(65,1),(66,0),(67,-4))]; batterie(p,64,66,k,.9,False,False); roulement(p,66,2); batterie(p,68,80,k,1,creux=(19,)); stabs(68,80,5500); [ligne(p,m,30) for m in range(68,80)]
    p.fini('hardtechno',.8,.7,dict(basse=1.0,lead=.85),1.8)
def mus_tekno():                             # 172 : tekno acide, deux 303 qui se répondent
    p=Piece(172,80); k=gros_kick(49,p.b*.8,5,900); B=lambda a,b:[p.met('basse',i+.5,p.cache('bb',lambda:np.tanh(f_(scie(hz(31),p.b*.42),500)*3)*np.minimum(1,(p.b*.42-T(p.b*.42))/.01)),.5) for i in range(a*4,b*4)]
    def deux(m): [p.met('lead',m*4+i/4,p.cache(('z',n,c),lambda n=n,c=c:acide(n,p.b*.22,c,.9,4)),.4,-.4) for i in range(16) if i%3!=2 for n,c in((55+(0,3,0,7,10,0,12,0,3,0,5,7,0,-2,0,3)[i],900+300*((m*5+i)%9)),)]
    batterie(p,0,24,k,1,creux=(3,5)); B(8,24); [ligne(p,m,31) for m in range(8,28)]; [deux(m) for m in range(16,30)]; [p.met('nappe',m*4,super_(43+x,16*p.b,1500,0,7,.012,1,.8),.3) for m in(24,28) for x in(0,3,7,10)]; roulement(p,28,4)
    batterie(p,32,56,k,1,creux=(9,11,13)); B(32,56); [ligne(p,m,31) for m in range(32,56)]; [deux(m) for m in range(40,56)]; [p.met('lead',m*4+t,p.cache(('st',n),lambda n=n:np.tanh(sum(super_(n+x,p.b*.4,5000,.5) for x in(0,3,7))*2)*.5),.5) for m in range(48,56) for t,n in((0,55),(1.5,55),(3,53 if m%2 else 58))]
    [p.met('nappe',m*4,super_(43+x,16*p.b,2600,0,7,.012,.3,.8),.4) for m in(56,60) for x in(0,3,7,14)]; [deux(m) for m in range(56,64)]; roulement(p,60,4); batterie(p,64,80,k,1,creux=(17,)); B(64,80); [ligne(p,m,31) for m in range(64,80)]; [deux(m) for m in range(64,80)]
    p.fini('tekno',.75,.55,dict(lead=.8),1.7)
def maison(nom,bpm,AC,N,tr,basse,swing=0):       # house : piano, cordes, l'air connu en vedette
    p=Piece(bpm,72); k=kick_club(); L=len(AC); ac=lambda m:AC[m%L]; bs=lambda n,d:np.tanh(f_(scie(hz(n),d)+np.sin(TAU*hz(n)*T(d))*1.2,650)*1.6)*np.minimum(1,(d-T(d))/.02)*.6
    def basses(a,b): [p.met('basse',m*4+t,p.cache(('b',ac(m)[0]+o,d),lambda:bs(ac(m)[0]+o,d*p.b)),.8) for m in range(a,b) for t,o,d in basse]
    def accords(a,b,c,v): [(p.met('lead',m*4+t,p.cache(('p',n),lambda n=n:piano(n,p.b*.7,1)),v,.2),p.met('lead',m*4+t,p.cache(('q',n,c),lambda n=n:super_(n,p.b*.3,c,.5,5)),v*.35)) for m in range(a,b) for t in(0,.75,1.5,2.5,3.25) for n in ac(m)[1:]]
    def nappes(a,b,c,v): [p.met('nappe',m*4,p.cache(('n',n,c),lambda n=n:super_(n,4*p.b,c,0,7,.01,.15,.4)),v) for m in range(a,b) for n in ac(m)[1:]]
    chant=lambda n,d:super_(n+tr,d*.9,6500,.25,7,.013,.004,.05)+ste(piano(n+tr,d*.9+.05,1.),0)[:len(T(d*.9+.05))]*.8
    tours=max(1,round(64/(max(t for t,_,_ in N)+3))); debut=[q for q in N if q[0]<32]
    batterie(p,0,8,k,1,True,False); batterie(p,8,24,k,1,creux=(5,)); basses(8,24); accords(4,24,2500,.30); theme(p,'lead',16,debut,lambda n,d:ste(piano(n+tr,d+.6,1.2)),.7)
    nappes(24,32,1600,.20); theme(p,'nappe',24,debut,lambda n,d:super_(n+tr,d,3000,0,5,.008,.03,.2),.55); roulement(p,30,2)
    batterie(p,32,48,k,1,creux=(11,)); basses(32,48); accords(32,48,5000,.30); nappes(32,48,2500,.14); theme(p,'lead',32,N,chant,.75,tours)
    accords(48,54,1500,.28); nappes(48,56,2200,.22); theme(p,'nappe',48,debut,lambda n,d:ste(piano(n+tr,d+1,1.3)),.6); roulement(p,54,2); batterie(p,56,72,k,1,creux=(17,)); basses(56,72); accords(56,72,6000,.32); nappes(56,72,3000,.16); theme(p,'lead',56,N,chant,.8,tours)
    p.fini(nom,.6,.6,dict(kick=1.1,perc=.9),1.25)
def mus_canon():                             # Pachelbel : les huit accords, le chant en longues notes, puis en croches
    D=[(38,62,66,69),(33,61,64,69),(35,62,66,71),(30,61,66,69),(31,59,62,67),(38,62,66,69),(31,59,62,67),(33,61,64,69)]; a=[78,76,74,73,71,69,71,73]; N=[(i*4,n,3.8) for i,n in enumerate(a)]
    for i,x in enumerate(a): g=[(0,1,2),(0,2,3),(0,1,2),(0,2,3),(0,2,3),(0,2,3),(0,2,3),(0,1,3)][i]; ton=[q for q in range(62,86) if q%12 in(2,4,6,7,9,11,1)]; k=ton.index(x); N+=[(32+i*4+q*.5,ton[k+o],.46) for q,o in enumerate((0,-1,0,1,2,1,0,-2 if k>1 else 0))]
    maison('canon',124,D,N,0,((0,0,.7),(.75,0,.2),(1.5,12,.4),(2.5,0,.7),(3.5,7,.4)))
def mus_habanera():                          # Bizet, Carmen : la descente chromatique, sur le balancement de l'original
    ch=[(0,74,1),(1,73,.5),(1.5,72,.33),(1.83,72,.33),(2.16,72,.33),(2.5,71,.5),(3,70,1),(4,69,.5),(4.5,69,.5),(5,68,.5),(5.5,67,.5),(6,65,.33),(6.33,67,.33),(6.66,65,.33),(7,64,.5),(7.5,65,.5),(8,67,1),(9,65,.5),(9.5,64,.5),(10,65,.33),(10.33,64,.33),(10.66,62,.33),(11,64,.5),(12,62,2.5)]
    maison('habanera',126,[(38,62,65,69),(38,62,65,69),(33,61,64,67),(38,62,65,69)],[(t+16*k,n,d) for k in(0,1) for t,n,d in ch],0,((0,0,.7),(1.5,7,.45),(2,12,.45),(3,7,.7)))
if __name__=='__main__':
    for n,f in list(globals().items()):
        if n.startswith('mus_') and (len(sys.argv)<2 or n[4:] in sys.argv[1:]): f()
