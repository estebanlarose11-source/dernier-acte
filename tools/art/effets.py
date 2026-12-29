#!/usr/bin/env python3
# Les effets du jeu (Effekseer) : images fabriquées ici, arbres de particules écrits ici, puis passés dans le vrai exporteur d'Effekseer (tools/effets, à compiler avec dotnet).
# Usage : python3 tools/art/effets.py <dossier de efk.dll> [images]      →  godot/assets/effets/*.efkefc
# Une image = 1/60 s. Longueurs en mètres. L'axe +Y de l'effet est la « sortie » (normale du mur, haut du feu, bout du pot).
import sys,os,subprocess,tempfile,numpy as np
from PIL import Image; from scipy import ndimage as nd
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../godot/assets/effets/'); G=9.8/3600
# ───── les images
def bruit(n,f,t,g):                       # bruit doux en trois dimensions, tranche t
    s=np.zeros((n,n)); a=1
    for o in range(5):
        k=f*2**o; q=g[o%4]; y,x=np.mgrid[0:n,0:n]/n*k; s+=a*nd.map_coordinates(q,[np.full((n,n),t*k*.35),y,x],order=3,mode='grid-wrap'); a*=.55
    return np.clip((s/2.1-.5)*1.25+.5,0,1)
def images():
    r=np.random.default_rng(7); n=256; F=np.zeros((n*4,n*4,4),np.uint8); E=F.copy(); O=F.copy(); y,x=np.mgrid[0:n,0:n]/n*2-1; R=np.hypot(x,y); g=[r.random((48,48,48)) for _ in range(4)]
    for i in range(16):
        t=i/15; h=bruit(n,3.2,t*1.3+.2,g); w=bruit(n,2.4,t+5,g); rr=np.hypot(x+(w-.5)*.38,y+(h-.5)*.38); d=np.clip((.92-rr)*1.5+(h-.5)*1.9-t*.22,0,1); d=d*d*(3-2*d); a=d*(1-t*.25)*np.clip((1-R)*4,0,1)
        b=nd.gaussian_filter(a+h*.8,2.2); li=np.clip(.66+(b-np.roll(b,-7,0))*2.4+(h-.5)*.75-y*.14,.22,1)      # éclairé par le haut
        c=(i//4*n,i%4*n); F[c[0]:c[0]+n,c[1]:c[1]+n]=np.dstack([li*255]*3+[a*255*.92])
        q=np.clip((.80-rr)*2.4+(h-.5)*3.2-t*1.15+.25,0,1.6); T=np.clip(q*(1.15-t*.35),0,1.5); al=np.clip(q*2.2,0,1)*np.clip((1-R)*5,0,1)
        E[c[0]:c[0]+n,c[1]:c[1]+n]=np.dstack([np.clip(T*2.6,0,1)*255,np.clip(T*1.45-.14,0,1)**1.25*255,np.clip(T*1.2-.62,0,1)**1.5*255,al*255])
        e=np.clip((.72-R*1.02)*1.3+(h-.5)*3.4-.12-t*.45,0,1); O[c[0]:c[0]+n,c[1]:c[1]+n]=np.dstack([np.full((n,n),232),np.full((n,n),242),np.full((n,n),250),np.clip(e*1.9,0,1)*200*np.clip((1-R)*5,0,1)])
    for a,k in ((F,'fumee'),(E,'feu'),(O,'eau')): Image.fromarray(a.astype(np.uint8)).save(D+f'tex/{k}.png')
    y,x=np.mgrid[0:128,0:128]/63.5-1; g0=np.clip(1-np.hypot(x,y),0,1); Image.fromarray(np.dstack([np.full((128,128),255)]*3+[g0**2.2*255]).astype(np.uint8)).save(D+'tex/lueur.png')
    y,x=np.mgrid[0:128,0:32]; x=x/15.5-1; y=y/63.5-1; s=np.clip(1-abs(x)**1.3-abs(y)**5,0,1)**1.4*np.clip(.55-y*.45,0,1); Image.fromarray(np.dstack([np.full(s.shape,255),190+s*65,90+s*165,np.clip(s*1.8,0,1)*255]).astype(np.uint8)).save(D+'tex/trait.png'); Image.fromarray(np.dstack([np.full(s.shape,255)]*3+[np.clip(s*1.8,0,1)*255]).astype(np.uint8)).save(D+'tex/filet.png')
    M=np.zeros((512,512,4),np.uint8); y,x=np.mgrid[0:256,0:256]/127.5-1; R=np.hypot(x,y); A=np.arctan2(y,x)
    for i in range(4):
        p=r.random(9)*6.28; b=sum(np.maximum(0,np.cos((A-p[k]))) ** (60+k*26)*(.55+.45*r.random()) for k in range(5+i%2)); s=np.clip(np.clip(1-R/(.26+.70*np.clip(b,0,1)),0,1)**1.3*2.1,0,1); c=(i//2*256,i%2*256)
        M[c[0]:c[0]+256,c[1]:c[1]+256]=np.dstack([np.full(s.shape,255),120+s*130,40+s*190,s*255])
    Image.fromarray(M).save(D+'tex/bouche.png'); C=np.zeros((128,128,4),np.uint8)
    for i in range(4):
        y,x=np.mgrid[0:64,0:64]/31.5-1; o=np.ones((64,64),bool); a0=r.random()*6.28
        for k in range(5): a=a0+k*1.257+r.random()*.5; o&=(x*np.cos(a)+y*np.sin(a))<.45+r.random()*.35
        v=150+70*(x*.5-y*.6)+r.random((64,64))*30; C[i//2*64:i//2*64+64,i%2*64:i%2*64+64]=np.dstack([v]*3+[nd.gaussian_filter(o*255.,.7)])
    Image.fromarray(C).save(D+'tex/eclats.png'); Image.fromarray(np.full((8,8,4),255,np.uint8)).save(D+'tex/blanc.png')
# ───── les arbres
def x(k,v):
    if v is None: return ''
    if isinstance(v,dict): return f'<{k}>'+''.join(x(a,b) for a,b in v.items())+f'</{k}>'
    if isinstance(v,list): return f'<{k}>'+''.join(v)+f'</{k}>'
    return f'<{k}>{v}</{k}>'
def al(a,b=None):                         # au hasard entre a et b
    b=a if b is None else b; return {'Center':round((a+b)/2,6),'Max':round(max(a,b),6),'Min':round(min(a,b),6)}
def v3(a,ent=False): return {k:(al(*q) if isinstance(q,tuple) else al(q)) for k,q in zip('XYZ',a)}
def coul(c): return {k:al(int(min(255,q[0])),int(min(255,q[1]))) if isinstance(q,tuple) else al(int(min(255,q))) for k,q in zip('RGBA',c)}
def noeud(nom,tex,n,vie,*,tous=0.00001,retard=0,vit=None,acc=None,pos=None,rond=None,cercle=None,t=(1,1),t2=None,etire=None,add=False,c0=(255,255,255,255),c1=None,emis=1,entre=0,sort=.4,grille=None,anime=None,tourne=None,bb=3,suit=1,frein=0,turb=0,enf=(),prio=0,doux=0.35,libre=False):
    life=vie if isinstance(vie,tuple) else (vie,vie)
    cv={'MaxGeneration':{'Infinite':'True'} if n==0 else {'Value':n},'LocationEffectType':suit,'RotationEffectType':1,'ScaleEffectType':1,'Life':{'Center':sum(life)//2,'Max':life[1],'Min':life[0]},'Generation':{'GenerationTime':al(tous),'GenerationTimeOffset':al(*retard) if isinstance(retard,tuple) else al(retard)}}
    lv={'Type':1,'PVA':{'Velocity':v3(vit) if vit else None,'Acceleration':v3(acc) if acc else None}}
    ch={}; i=1
    if frein: ch[f'LocalForceField{i}']={'Type':7,'Power':frein}; i+=1
    if turb: ch[f'LocalForceField{i}']={'Type':1,'Power':turb,'Turbulence':{'TurbulenceType':1,'FieldScale':1.2}}
    gl={'EffectsRotation':'True' if (rond is not None and vit is not None and libre) else 'False'}
    if rond is not None: gl.update({'Type':1,'Sphere':{'Radius':al(*rond) if isinstance(rond,tuple) else al(rond),'RotationX':al(-180,180),'RotationY':al(-180,180)}})
    elif cercle is not None: gl.update({'Type':3,'Circle':{'AxisDirection':1,'Division':24,'Radius':al(*cercle),'AngleStart':al(0),'AngleEnd':al(360)}})
    elif pos: gl.update({'Type':0,'Point':{'Location':v3(pos)}})
    if etire: sc={'Type':2,'Easing':{'Start':v3(etire[0]),'End':v3(etire[1]),'StartSpeed':0,'EndSpeed':0}}
    else: sc={'Type':4,'SingleEasing':{'Start':al(*t),'End':al(*(t2 or t)),'StartSpeed':20 if t2 and t2[0]>t[0] else 0,'EndSpeed':-20 if t2 and t2[0]>t[0] else 0}}
    ro=None
    if tourne is not None: ro={'Type':1,'PVA':{'Rotation':{'Z':al(-180,180)},'Velocity':{'Z':al(-tourne,tourne)} if bb!=2 else {k:al(-tourne,tourne) for k in 'XYZ'}}}
    rc={'EmissiveScaling':emis,'ColorTexture':f'tex/{tex}.png','AlphaBlend':2 if add else 1,'FadeInType':1 if entre else 0,'FadeIn':{'Frame':entre} if entre else None,'FadeOutType':1,'FadeOut':{'Frame':max(1,int(sort*life[0]))}}
    if grille:
        w,h,cx,cy=grille; rc.update({'UV':2,'UVAnimation':{'AnimationParams':{'Size':{'X':w,'Y':h},'FrameLength':{'Value':anime or 9999},'FrameCountX':cx,'FrameCountY':cy,'LoopType':0 if anime else 1,'StartSheet':al(0,0) if anime else al(0,cx*cy-1)},'FlipbookInterpolationType':1 if anime else 0}})
    dr={'Type':2,'Sprite':{'Billboard':bb},'ColorAll':{'Type':2,'Easing':{'Start':coul(c0),'End':coul(c1 or c0)}}}
    return x('Node',{'CommonValues':cv,'LocationValues':lv,'LocationAbsValues':ch or None,'RotationValues':ro,'ScalingValues':sc,'GenerationLocationValues':gl,'RendererCommonValues':rc,'DrawingValues':dr,'AdvancedRendererCommonValuesValues':{'SoftParticleParams':{'Enabled':'True','Distance':doux}} if doux else None,'DepthValues':{'DrawingPriority':prio} if prio else None,'Name':nom,'Children':list(enf)})
FU=(256,256,4,4)
def fumee(nom,n,vie,c,**k): return noeud(nom,'fumee',n,vie,grille=FU,anime=k.pop('anime',max(2,(vie[0] if isinstance(vie,tuple) else vie)//16)),c0=c,tourne=k.pop('tourne',.6),entre=k.pop('entre',4),sort=k.pop('sort',.6),**k)
def flamme(nom,n,vie,**k): return noeud(nom,'feu',n,vie,grille=FU,anime=max(1,(vie[0] if isinstance(vie,tuple) else vie)//16),add=k.pop('add',True),emis=k.pop('emis',2.2),tourne=k.pop('tourne',1.2),entre=k.pop('entre',0),sort=.35,**k)
def traits(nom,n,vie,v,**k): return noeud(nom,k.pop('tex','trait'),n,vie,vit=v,acc=(0,-G*k.pop('g',1),0),etire=k.pop('etire',(((.010,.018),(.10,.26),1),(.004,.05,1))),add=True,emis=k.pop('emis',7),c0=k.pop('c0',(255,225,170,255)),c1=k.pop('c1',(255,95,20,255)),bb=4,sort=.3,doux=0,**k)
def lueur(nom,vie,t,c,**k): return noeud(nom,'lueur',k.pop('n',1),vie,t=(t,t),t2=(t*.4,t*.4),add=True,emis=k.pop('emis',4),c0=c,bb=0,sort=.8,**k)
def debris(nom,n,vie,v,t,c,**k): return noeud(nom,'eclats',n,vie,vit=v,acc=(0,-G,0),t=t,grille=(64,64,2,2),c0=c,tourne=14,sort=.2,doux=0,**k)
EFF={
# une voiture ou un fourgon qui saute
'explosion':[lueur('eclair',9,13,(255,205,130,255),emis=9),
  flamme('boule',16,(26,44),rond=(.1,.9),vit=((-.05,.05),(.015,.10),(-.05,.05)),t=(1.3,2.4),t2=(3.4,5.2),emis=2.0,frein=.05),
  flamme('langues',12,(20,34),retard=(2,9),rond=(.5,1.5),vit=((-.03,.03),(.04,.13),(-.03,.03)),t=(.9,1.6),t2=(2.4,3.6),emis=1.5),
  fumee('colonne',26,(150,250),(74,68,64,235),tous=2.2,retard=6,rond=(.2,1.0),vit=((-.014,.014),(.030,.062),(-.014,.014)),t=(1.6,2.6),t2=(5.5,8.5),c1=(38,37,38,150),turb=.004),
  fumee('couronne',22,(60,100),(120,108,94,190),cercle=(.6,1.2),vit=((-.10,.10),(.004,.02),(-.10,.10)),t=(.9,1.5),t2=(3.0,4.6),frein=.07),
  traits('gerbe',90,(30,80),((-.15,.15),(.05,.24),(-.15,.15)),etire=(((.02,.04),(.25,.7),1),(.008,.12,1)),emis=9),
  debris('morceaux',34,(70,120),((-.13,.13),(.08,.23),(-.13,.13)),(.06,.22),(70,66,62,255)),
  fumee('trainees',9,(45,70),(66,62,60,200),vit=((-.12,.12),(.10,.20),(-.12,.12)),acc=(0,-G,0),t=(.35,.6),t2=(1.2,2.0))],
# une balle dans la tôle, un pare-chocs qui frotte : l'axe +Y sort de la surface
'impact_tole':[lueur('eclair',4,.55,(255,215,150,255)),traits('gerbe',16,(9,24),((-.055,.055),(.02,.13),(-.055,.055)),etire=(((.006,.011),(.06,.17),1),(.002,.03,1))),fumee('poudre',2,(16,26),(170,168,164,90),vit=(0,(.004,.012),0),t=(.06,.10),t2=(.28,.42))],
'impact_mur':[fumee('poussiere',5,(26,52),(176,168,156,170),vit=((-.012,.012),(.010,.042),(-.012,.012)),t=(.07,.14),t2=(.38,.78),frein=.06),debris('eclats',10,(26,48),((-.035,.035),(.02,.075),(-.035,.035)),(.012,.034),(180,172,160,255)),traits('gerbe',4,(6,13),((-.04,.04),(.02,.09),(-.04,.04)),etire=(((.004,.008),(.04,.10),1),(.002,.02,1)))],
'choc':[lueur('eclair',5,1.1,(255,205,140,255),emis=2.5),traits('gerbe',44,(14,42),((-.10,.10),(.015,.14),(-.10,.10)),etire=(((.008,.016),(.09,.30),1),(.003,.05,1))),debris('verre',26,(34,60),((-.06,.06),(.02,.10),(-.06,.06)),(.012,.030),(205,226,230,255)),fumee('poussiere',6,(30,60),(150,145,138,120),vit=((-.02,.02),(.004,.024),(-.02,.02)),t=(.25,.45),t2=(1.0,1.8),frein=.05)],
# en continu (sans fin, on l'arrête) : frottement, fumée d'un moteur, feu, nitro, borne à incendie
'frotte':[traits('gerbe',0,(10,30),((-.045,.045),(.01,.09),(-.045,.045)),tous=.45,etire=(((.006,.012),(.07,.20),1),(.002,.03,1))),lueur('lumiere',3,.5,(255,190,110,150),n=0,tous=2.0,emis=2)],
'fumee':[fumee('volute',0,(80,130),(96,94,94,150),tous=5,pos=((-.22,.22),0,(-.18,.18)),vit=((-.006,.006),(.016,.030),(-.006,.006)),t=(.25,.42),t2=(1.3,2.2),c1=(60,60,62,110),turb=.003)],
'feu':[flamme('flammes',0,(24,42),tous=1.5,pos=((-.35,.35),0,(-.28,.28)),vit=((-.004,.004),(.018,.040),(-.004,.004)),t=(.45,.80),t2=(.25,.5),emis=1.15),fumee('volute',0,(90,140),(46,43,42,200),tous=5,retard=10,pos=((-.3,.3),.5,(-.25,.25)),vit=((-.006,.006),(.026,.044),(-.006,.006)),t=(.5,.8),t2=(2.2,3.6),c1=(30,30,32,120),turb=.003),traits('braises',0,(40,80),((-.012,.012),(.02,.05),(-.012,.012)),tous=7,g=-.05,etire=(((.008,.014),(.012,.02),1),(.003,.004,1))),lueur('lumiere',6,2.4,(255,150,60,90),n=0,tous=4,emis=.8)],
'nitro':[noeud('jet','fumee',0,(5,8),tous=.6,vit=(0,(.05,.085),0),grille=FU,add=True,emis=5,c0=(70,130,255,255),c1=(210,110,255,140),t=(.10,.15),t2=(.20,.30),tourne=4,suit=2,doux=0),lueur('lumiere',3,.45,(110,170,255,190),n=0,tous=1.5,emis=3)],
'geyser':[noeud('colonne','eau',0,(46,66),tous=.55,vit=((-.007,.007),(.15,.19),(-.007,.007)),acc=(0,-G,0),grille=FU,c0=(236,245,252,205),c1=(224,236,246,40),t=(.26,.38),t2=(.9,1.5),tourne=2,entre=1,sort=.5),noeud('gouttes','filet',0,(56,84),tous=.22,vit=((-.030,.030),(.12,.18),(-.030,.030)),acc=(0,-G,0),etire=(((.012,.022),(.06,.13),1),(.010,.07,1)),c0=(226,238,246,190),bb=4,doux=0),fumee('brume',0,(50,80),(225,234,240,34),tous=4,cercle=(.3,1.2),vit=((-.012,.012),(.002,.010),(-.012,.012)),t=(.5,.8),t2=(1.8,2.8))],
# le bout du canon : +Y dans l'axe du tir
'bouche':[noeud('etoile','bouche',1,3,t=(.24,.34),grille=(256,256,2,2),add=True,emis=7,tourne=0,bb=3,sort=.5,doux=0),noeud('langue','trait',2,3,vit=(0,.012,0),etire=(((.05,.07),(.20,.34),1),(.02,.10,1)),add=True,emis=7,bb=4,doux=0),fumee('poudre',3,(18,34),(190,188,184,70),vit=((-.003,.003),(.010,.030),(-.003,.003)),t=(.05,.08),t2=(.30,.5),frein=.08),traits('grains',4,(3,8),((-.02,.02),(.08,.20),(-.02,.02)),etire=(((.003,.006),(.03,.08),1),(.001,.02,1)))],
'confettis':[noeud(f'papier{i}','blanc',26,(150,240),tous=.5,vit=((-.05,.05),(.07,.135),(-.05,.05)),acc=(0,-G*.42,0),frein=.03,etire=(((.018,.03),(.03,.05),1),((.018,.03),(.03,.05),1)),c0=c,bb=2,tourne=9,sort=.1,doux=0,turb=.004) for i,c in enumerate([(240,190,70,255),(225,60,70,255),(70,150,235,255),(245,245,240,255),(90,205,130,255)])],
'court_circuit':[lueur('eclair',4,.32,(170,205,255,255),n=5,tous=4,emis=5),traits('gerbe',34,(8,26),((-.04,.04),(-.005,.055),(-.04,.04)),tous=.6,tex='filet',c0=(215,232,255,255),c1=(120,160,255,255),etire=(((.004,.009),(.03,.10),1),(.002,.02,1))),fumee('odeur',3,(30,50),(150,150,152,80),tous=5,vit=(0,(.006,.014),0),t=(.08,.12),t2=(.35,.55))],
}
if __name__=='__main__':
    if 'images' in sys.argv or not os.path.exists(D+'tex/fumee.png'): images()
    T=tempfile.mkdtemp(); A=[]
    for k,L in EFF.items():
        f=T+f'/{k}.xml'; open(f,'w').write('<?xml version="1.0" encoding="utf-8"?><EffekseerProject><Root><Name>Root</Name><Children>'+''.join(L)+'</Children></Root><ToolVersion>1.80.7</ToolVersion><Version>3</Version><StartFrame>0</StartFrame><EndFrame>240</EndFrame><IsLoop>False</IsLoop></EffekseerProject>'); A+=[f,D+k+'.efkefc']
    print(subprocess.run(['dotnet',sys.argv[1]+'/efk.dll']+A,capture_output=True,text=True).stdout)
