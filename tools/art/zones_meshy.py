# Personnages Meshy : où sont le haut, le bas, la peau, les cheveux et les chaussures (pour la garde-robe pièce par pièce et les couleurs). Leur image n'est pas rangée comme celle des autres
# modèles : chaque point de l'image est retrouvé sur le corps, puis classé par sa place et par sa couleur. Écrit assets/persos/zones/<nom>.png, data/zones.json et data/peaux.json.
# Usage : python3 tools/art/zones_meshy.py [noms…] [--voir=dossier]     (vert : bas, rouge : haut, bleu : peau, transparent : cheveux, noir : chaussures)
import bpy,sys,os,json,glob
import numpy as np
from PIL import Image
from scipy import ndimage as nd
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../godot/'); P=R+'assets/persos/'; T=1024
# ce que la couleur ne dit pas : manches (longues : pas de peau avant le poignet), jambes (nues), cheveux (couleur de peau), mains (teint pris sur les mains : lunettes), pied (hauteur de la chaussure), l = bas du haut (mètres) quand haut et bas se ressemblent, long = manteau long, botte = hauteur sûre de la chaussure (pantalon de la même couleur)
AIDE={'Awa':{'botte':.13},'Falco':{'l':.99},'Irene':{'l':.93,'jambes':1},'Vasseur':{'l':.86},'Keller':{'l':.90},'Sorel':{'long':1,'l':.55},'Lina':{'long':1,'l':.55},'Camel':{'long':1,'l':.50,'manches':1},'Selim':{'long':1,'l':.5},
 'Tailleur':{'l':.86,'jambes':1},'Diva':{'l':1.05,'manches':1},'Etoile':{'l':1.0},'Cabaret':{'l':.9},'Hugo':{'l':.95},'Dj':{'l':.85,'mains':1},'Danseur':{'l':1.03},'Teddy':{'l':1.0},'Raveuse':{'l':.95,'cheveux':1,'manches':1},'Raveur':{'l':.9,'mains':1,'pied':.09},'Nadia':{'l':.93,'jambes':1}}
def lin(c): return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
def groupe(n):
    if any(k in n for k in('Head','Eye','Jaw','Lip','Nose','Cheek','Tongue','Pony')): return 0
    if 'Neck' in n: return 1
    if any(k in n for k in('Arm','arm','Hand','Finger')): return 3
    if 'Thigh' in n or 'Calf' in n: return 4
    if 'Foot' in n or 'Toe' in n: return 5
    return 2
def palette(X,k=4):                              # les couleurs principales d'un morceau
    if len(X)>4000: X=X[np.random.RandomState(1).choice(len(X),4000,False)]
    C=X[np.random.RandomState(2).choice(len(X),k,False)]
    for _ in range(12): d=((X[:,None]-C[None])**2).sum(-1).argmin(1); C=np.array([X[d==i].mean(0) if (d==i).any() else C[i] for i in range(k)])
    n=np.bincount(d,minlength=k); return C[n>len(X)*.06]
def dist(Q,C): return np.sqrt(((Q[...,None,:]-C)**2).sum(-1)).min(-1)
COLS={'Malik':1.668,'Leo':1.612,'Camel':1.640,'Puffer':1.70,'Hugo':1.625,'Fennec':1.655,'Sacha':1.675,'Danseur':1.525,'Jade':1.452,'Awa':1.50,'Tailleur':1.505,'Teddy':1.512,'Etoile':1.515,'Raveuse':1.535,'Chloe':1.535,'Irene':1.54,'Dj':1.665,'Selim':1.635,'Raveur':1.59,'Smoking':1.60}   # haut du col derrière (mètres) : au-dessous, jamais de cheveux ; au-dessus, jamais de tissu
def col(nom,q,x,y,z,gr,lab,plein,pf,haut_t):
    # autour du cou, point par point : peau, cheveux ou tissu, d'après les couleurs du visage, du dessus de la tête et du vêtement (jamais « entre deux »)
    fe='Female' in nom; b0=1.27 if fe else 1.31; B=np.isin(gr,(0,1,2))&(y>b0)&(y<1.72)&(abs(x)<.30)
    vis=plein&(gr==0)&(abs(x)<.05)&(y>haut_t-.21)&(y<haut_t-.10)&(z>np.nanpercentile(z[plein&(gr==0)],70)); S=palette(q[vis],5); S=np.r_[S,S*.8,S*.62]
    C=q[plein&(gr==0)&(y>haut_t-.07)]; C=palette(C,3) if len(C)>50 else S[:0]
    t=np.maximum(q[...,0]-q[...,2],0)/np.maximum(q[...,0],.03); tf=(pf[0]-pf[2])/pf[0]
    T_=palette(q[plein&(gr==2)&(y>1.05)&(y<b0+(.13 if fe else .04))&((lab==1)&((not fe)|(y<b0+.04))|(t<tf*.5)&(q[...,0]>.5))],7); d=[dist(q,T_),dist(q,S)-.02,dist(q,C) if len(C) else np.full(q.shape[:2],9.)]
    d[1]=d[1]+np.where((t<tf*.55)|(q[...,1]<q[...,0]*.55)|(q[...,2]>q[...,1]*1.02),.5,0)
    m=nom.split('_')[-1]; h=COLS.get(m,1.54 if fe else 1.60); d[2]=d[2]+np.where(y<h,.8,0); d[0]=d[0]+np.where((y>h+.015)|(gr==0)&(z>.02)&(y>(1.62 if m=='Puffer' else 1.575-(.06 if fe else 0)))&(abs(x)<.07),.8,0)
    d[1]=d[1]+np.where((y<h)&(abs(x)>.095)|(y<h)&(z<.0)&(m in('Camel','Fennec'))|(m=='Irene')&(y<1.47)&(t<tf*.8)|(m=='Fennec')&(y<h)&(abs(x)>.072)|(y<1.575)&(m=='Camel')|(y<1.505)&(m=='Sacha'),1.0,0)
    vieux=lab.copy(); nu=dist(q,C) if len(C) else np.full(q.shape[:2],9.)
    k=np.argmin(np.stack(d),0); lab[B]=np.array([1,3,4])[k[B]]; f=B&(vieux==4)&(y>h-.005)&(lab!=1); lab[f]=4      # ce qui était déjà des cheveux sur la tête le reste
    if len(C) and m!='Irene': f=B&(gr<2)&(y>h-.12)&(nu<.10)&(nu<dist(q,T_)-.03)&((z<.0)|(abs(x)>.06)); lab[f]=4      # mèches qui tombent sur le col
    if m=='Jade': lab[B&(gr<2)&(z<-.02)&(y>1.40)&(q[...,0]<.5)&(q[...,1]>q[...,0]*.72)]=4
    if m=='Irene': lab[(abs(x)>.085)&(y>1.49)&(gr<3)&(lab==1)]=4      # boucles d'oreilles
    if m=='Awa': lab[(gr!=3)&(z<-.03)&(y>1.18)&(abs(x)<.115)&(q.max(-1)<.27)]=4      # ses cheveux longs dans le dos
def poignets(nom,q,pos,gr,doigt,lab,plein,pm,voir):
    # le bout des manches : une coupe nette tout autour du poignet, là où la couleur passe du tissu à la main (sans dents de scie ni bord oublié)
    vues=[]
    for sg in (1,-1):
        m=(gr==3)&(pos[...,0]*sg>0); 
        if (m&plein&(doigt==1)).sum()<80: return
        H=pos[m&plein&(doigt==1)].mean(0); X=pos[m&plein&(doigt==0)]; dd=np.linalg.norm(X-H,axis=1); F=X[(dd>.13)&(dd<.24)]
        if len(F)<80: return
        E=F.mean(0); ax=(H-E)/np.linalg.norm(H-E); s=((pos-H)@ax); C=E+(((F-E)@ax)[:,None]*ax).mean(0); u=np.cross(ax,[0,0,1.]); u/=np.linalg.norm(u); w=np.cross(ax,u); r=pos-H; an=((np.arctan2(r@u,r@w)/(2*np.pi)+.5)*20); k=an.astype(int)%20
        z=m&(s>-.16)&(s<.03)&(doigt<2); main=q[m&plein&(doigt==1)&(s>.0)]; S=palette(main,4); b=z&(s<-.12)&plein
        if b.sum()<40: return
        T_=palette(q[b],4)
        if np.mean(lab[b]==1)<.7: return          # manches courtes ou retroussées
        cl=dist(q,T_)-dist(q,S); sombre=q.max(-1)<S.max(-1).min()*.62; cl=np.where(sombre,-.15,cl).clip(-.15,.15); pas=np.arange(-.12,.012,.003); Y=np.full(20,np.nan)
        for i in range(20):
            f=z&plein&(k==i)
            if f.sum()<20: continue
            Y[i]=pas[int(np.argmin([cl[f&(s<c)].clip(0).sum()+(-cl[f&(s>=c)]).clip(0).sum() for c in pas]))]
        M=np.nanmedian(Y)
        if np.isnan(M) or M<-.105: return
        Y=np.where(np.isnan(Y),M,Y); Y=nd.median_filter(np.clip(Y,M-.014,M+.014),5,mode='wrap'); Y=nd.uniform_filter1d(Y,5,mode='wrap'); v=an-.5; i0=np.floor(v).astype(int); fr=v-i0; yc=Y[i0%20]*(1-fr)+Y[(i0+1)%20]*fr
        lab[z&(s<yc)]=1; lab[z&(s>=yc)]=3; vues.append((z,s,an,yc))
    if voir:
        im=np.ones((180,2*520,3))
        for n,(z,s,an,yc) in enumerate(vues):
            f=z&plein; Xx=(((s[f]+.16)/.19)*250).astype(int).clip(0,249); Yy=(an[f]*9).astype(int).clip(0,179); C=np.array([[0,0,0],[.9,.2,.2],[.2,.8,.2],[.95,.75,.6],[.6,.3,.9],[.1,.1,.1]])
            for dx in range(3):
                for dy in range(3): im[(Yy+dy).clip(0,179),n*520+(Xx+dx).clip(0,249)]=q[f]; im[(Yy+dy).clip(0,179),n*520+260+(Xx+dx).clip(0,249)]=C[lab[f]]
        Image.fromarray(np.uint8(im*255)).save('%s/%s_poignet.png'%(voir,nom))
def un(nom,voir):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=P+nom+'.glb'); o=[x for x in bpy.data.objects if x.type=='MESH' and len(x.vertex_groups)>10][0]; me=o.data; me.calc_loop_triangles()
    M=np.array(o.matrix_world); v=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',v); v=v.reshape(-1,3)@M[:3,:3].T+M[:3,3]; v=np.c_[v[:,0],v[:,2],-v[:,1]]      # x, hauteur, devant
    mn=[('Hand' in x.name)+2*('Finger' in x.name) for x in o.vertex_groups]; ma=np.zeros(len(v),int); g=np.zeros(len(v),int); gn=[groupe(x.name) for x in o.vertex_groups]
    for q in me.vertices:
        i=max(q.groups,key=lambda z:z.weight).group if q.groups else -1; g[q.index]=gn[i] if i>=0 else 2; ma[q.index]=mn[i] if i>=0 else 0
    t=np.empty(len(me.loop_triangles)*3,int); me.loop_triangles.foreach_get('loops',t); t=t.reshape(-1,3); li=np.empty(len(me.loops),int); me.loops.foreach_get('vertex_index',li); uv=np.empty(len(me.loops)*2); me.uv_layers[0].data.foreach_get('uv',uv); uv=uv.reshape(-1,2); uv=np.c_[uv[:,0],1-uv[:,1]]*T-.5
    pos=np.full((T,T,3),np.nan); gr=np.full((T,T),-1); doigt=np.zeros((T,T),int)
    for a in t:
        U=uv[a]; x0,y0=np.maximum(np.floor(U.min(0)-1),0).astype(int); x1,y1=np.minimum(np.ceil(U.max(0)+1),T-1).astype(int)
        if x1<x0 or y1<y0: continue
        X,Y=np.meshgrid(np.arange(x0,x1+1),np.arange(y0,y1+1)); d=(U[1,1]-U[2,1])*(U[0,0]-U[2,0])+(U[2,0]-U[1,0])*(U[0,1]-U[2,1])
        if abs(d)<1e-9: continue
        w0=((U[1,1]-U[2,1])*(X-U[2,0])+(U[2,0]-U[1,0])*(Y-U[2,1]))/d; w1=((U[2,1]-U[0,1])*(X-U[2,0])+(U[0,0]-U[2,0])*(Y-U[2,1]))/d; w2=1-w0-w1; k=(w0>-.08)&(w1>-.08)&(w2>-.08)
        i=li[a]; pos[Y[k],X[k]]=w0[k,None]*v[i[0]]+w1[k,None]*v[i[1]]+w2[k,None]*v[i[2]]; G=np.stack([w0[k],w1[k],w2[k]],-1).argmax(-1); gr[Y[k],X[k]]=g[i][G]; doigt[Y[k],X[k]]=ma[i][G]
    plein=gr>=0; j=nd.distance_transform_edt(~plein,return_distances=False,return_indices=True); pos=pos[j[0],j[1]]; gr=gr[j[0],j[1]]; doigt=doigt[j[0],j[1]]; bord=nd.binary_dilation(plein,iterations=6)
    c=lin(np.asarray(Image.open(P+'%s_%s_c.webp'%(nom,nom)).convert('RGB').resize((T,T),Image.BOX)).astype(float)/255); q=np.sqrt(nd.gaussian_filter(c,(1.2,1.2,0))); x,y,z=pos[...,0],pos[...,1],pos[...,2]
    A=AIDE.get(nom.split('_')[-1],{}); haut_t=np.nanmax(y[plein&(gr==0)]); vis=plein&(gr==0)&(abs(x)<.045)&(y>haut_t-.19)&(y<haut_t-.11)&(z>np.nanpercentile(z[plein&(gr==0)],70)); mains=plein&(gr==3)&(abs(x)>np.nanpercentile(abs(x[plein&(gr==3)]),88))
    pf=np.median(q[vis],0); pm=np.median(q[mains],0); gants=np.linalg.norm(pm-pf)>.28
    if A.get('mains'): pf=pm; gants=False
    dp=np.linalg.norm(q-pf,axis=-1); dm=np.linalg.norm(q-pm,axis=-1) if not gants else dp; rg=q[...,0]-q[...,2]; rouge=rg>(pf[0]-pf[2])*.55
    peau=(np.minimum(dp,dm)<.17)&rouge&np.isin(gr,(0,1,3)); peau|=(gr==0)&(dp<.24)&rouge; peau|=(dp<.12)&rouge&(gr==2)&(y>haut_t-.42)&(z>0)&(abs(x)<.12); peau|=(np.minimum(dp,dm)<.13)&rouge&(gr>=4)&(y<(.62 if A.get('jambes') else .0))
    if A.get('manches'): peau&=(gr!=3)|(abs(x)>np.nanpercentile(abs(x[plein&(gr==3)]),100)-.21)
    if A.get('cheveux'): peau&=(gr!=0)|(z>np.nanpercentile(z[plein&(gr==0)],62))&(y<haut_t-.10)&(abs(x)<.075)
    e=np.where(abs(x)>.62,1,0)
    lab=np.zeros((T,T),int)                      # 1 haut, 2 bas, 3 peau, 4 cheveux, 5 chaussures
    hau=(gr==2)&(y>1.15)&(y<1.40)&~peau; jam=(gr==4)&(y>.28)&(y<.62)&~peau; semelle=(gr>=4)&(y<.035); l=A.get('l',1.0)
    lab[np.isin(gr,(2,3))]=1; lab[(gr==1)]=1; lab[gr>=4]=2; ventre=np.isin(gr,(2,4))
    if hau[plein].sum()>50 and jam[plein].sum()>50:
        H=palette(q[hau&plein]); B=palette(q[jam&plein]); ecart=np.linalg.norm(H.mean(0)-B.mean(0)); dh=dist(q,H)-dist(q,B)
        if A.get('long'):                         # le manteau se reconnaît à la couleur du dos, le pantalon à celle du bas des jambes
            H=palette(q[hau&plein&(z<-.02)]); B=palette(q[plein&(gr==4)&(y>.2)&(y<l-.08)]); dh=dist(q,H)-dist(q,B); zone=ventre&(y<1.12)&(y>l-.10); lab[ventre]=np.where(y[ventre]>1.0,1,2); lab[zone]=np.where(dh[zone]<0,1,2)
        else:
            y1,y0=(l+.12,l-.12) if 'l' in A else (1.16,.78); lab[ventre]=np.where(y[ventre]>l,1,2); zone=ventre&(y<y1)&(y>y0)
            if ecart>.10:                         # par secteur autour du corps : la hauteur où la couleur change
                s=((np.arctan2(x,z)/(2*np.pi)+.5)*24).astype(int)%24; Yc=np.full(24,np.nan); pas=np.arange(y0,y1,.01)
                for k in range(24):
                    m=zone&plein&(s==k)
                    if m.sum()<40: continue
                    ys,dd=y[m],np.clip(dh[m],-.2,.2); cout=[dd[ys>p].clip(0).sum()+(-dd[ys<=p]).clip(0).sum()+.002*m.sum()*abs(p-l) for p in pas]; Yc[k]=pas[int(np.argmin(cout))]
                f=np.nanmedian(Yc); Yc=np.where(np.isnan(Yc),f,Yc); Yc=np.clip(nd.median_filter(Yc,5,mode='wrap'),f-.07,f+.07); u=((np.arctan2(x,z)/(2*np.pi)+.5)*24-.5); i0=np.floor(u).astype(int); fr=u-i0; yc=Yc[i0%24]*(1-fr)+Yc[(i0+1)%24]*fr
                lab[ventre]=np.where(y[ventre]>yc[ventre],1,2)
    S=palette(q[semelle&plein]) if (semelle&plein).sum()>50 else None; pied=(gr>=4)&(y<A.get('pied',.24))
    tige=(gr==5)&(z>.03)&(y<.11); Sp=palette(q[tige&plein],3) if (tige&plein).sum()>50 else S
    if Sp is not None and jam[plein].sum()>50:
        D=dist(q,np.r_[Sp,S] if S is not None else Sp)-dist(q,palette(q[jam&plein])); lab[pied&(D<0)]=5; lab[pied&(D>=0)]=2; lab[pied&(y<.05)]=5; lab[pied&(z>.06)&(y<.10)]=5
    if A.get('botte'): lab[pied]=2; lab[(gr>=4)&(y<A['botte'])]=5
    lab[peau]=3; lab[(gr==0)&~peau]=4; face=(gr==0)&(z>np.nanpercentile(z[plein&(gr==0)],62))&(y<haut_t-.075)&(abs(x)<.062); lab[face]=3
    col(nom,q,x,y,z,gr,lab,plein,pf,haut_t)
    if nom.endswith('_Raveuse'): lab[(lab==2)&(gr==2)&(y>.985)]=1; lab[(lab==3)&(gr==2)&(y<1.50)]=1      # coupe-vent : ni trou dans le dos, ni peau sur la fermeture
    # taches retirées : le même avis que les voisins, sur le corps (et pas seulement sur l'image)
    from scipy.spatial import cKDTree
    I=np.argwhere(plein); I=I[np.random.RandomState(3).permutation(len(I))[:120000]]; K=pos[I[:,0],I[:,1]]; tr=cKDTree(K); L=lab[I[:,0],I[:,1]]; W=np.argwhere(bord); n=tr.query(pos[W[:,0],W[:,1]],k=25,workers=4)[1]; vo=np.stack([(L[n]==k).sum(1) for k in range(6)],-1); r=vo.argmax(1); hd=gr[W[:,0],W[:,1]]==0; r[hd&(vo[:,3]+vo[:,4]>0)]=np.where(vo[hd&(vo[:,3]+vo[:,4]>0),4]>vo[hd&(vo[:,3]+vo[:,4]>0),3],4,3); L2=np.zeros((T,T),int); L2[W[:,0],W[:,1]]=r; lab=L2
    if not gants and (doigt>0).any():              # une main nue est toute en peau : pas de tache du haut sur la paume ou les ongles
        h=doigt==1; w=np.nanpercentile(abs(x[h&plein]),2); ch=(np.minimum(np.linalg.norm(q-pf,axis=-1),np.linalg.norm(q-pm,axis=-1))<.30)&(q[...,0]-q[...,2]>(pf[0]-pf[2])*.5); lab[(doigt>1)|h&(abs(x)>w+.03)&ch|h&(abs(x)>w+.065)]=3
    lab[(lab==1)&(gr==0)&(y>COLS.get(nom.split('_')[-1],1.54 if 'Female' in nom else 1.60)+.06)]=4      # rien du haut au-dessus du col : ce sont des cheveux
    if nom.endswith('_Camel'): lab[(gr==3)&(doigt==0)&(lab==3)]=1
    if nom.endswith('_Awa'): lab[(doigt==1)&(lab==1)&(q[...,0]>q[...,2]*1.22)]=3
    if nom.endswith('_Awa'): lab[(lab==4)&(gr<=1)&(q.max(-1)>.36)]=3
    if not gants: poignets(nom,q,pos,gr,doigt,lab,plein,pm,voir)
    im=np.zeros((T,T,4),np.uint8); im[...,3]=255; im[lab==1,0]=255; im[lab==2,1]=255; im[lab==3,2]=255; im[lab==4,3]=0; Image.fromarray(im).save(P+'zones/%s.png'%nom)      # en 1024 : ces images sont faites de tout petits morceaux
    moy=lambda k:[round(float(u),4) for u in (np.median(c[(lab==k)&plein],0) if ((lab==k)&plein).sum()>30 else (.05,.05,.05))]
    import fcntl; ve=open('/tmp/zones_meshy.verrou','w'); fcntl.flock(ve,fcntl.LOCK_EX)      # plusieurs à la fois
    Z=json.load(open(R+'data/zones.json')); Z[nom]={'bas':moy(2),'cheveux':moy(4),'haut':moy(1),'peau':[round(float(u),4) for u in pf**2]}; f=open(R+'data/zones.json','w'); json.dump(Z,f); f.close()
    Q=json.load(open(R+'data/peaux.json')); h=(pm if not gants else pf)**2; Q[nom]=[round(float(u),4) for u in h]*2; f=open(R+'data/peaux.json','w'); json.dump(Q,f); f.close(); ve.close()
    if voir:                                       # le corps de face et de dos, colorié
        C=np.array([[0,0,0],[.9,.2,.2],[.2,.8,.2],[.95,.75,.6],[.6,.3,.9],[.1,.1,.1]]); im=np.ones((900,1000,3)); 
        for k,(sg,ox) in enumerate(((1,250),(-1,750))):
            m=plein&(z*sg>-.02); a=np.argsort((z*sg)[m]); X=(ox+sg*x[m][a]*430).astype(int).clip(0,999); Y=(880-y[m][a]*460).astype(int).clip(0,899); im[Y,X]=(C[lab[m][a]]*.75+q[m][a]*.25)
        Image.fromarray(np.uint8(im*255)).save('%s/%s.png'%(voir,nom))
        im=np.ones((520,1600,3))                   # le cou de près : classes puis couleurs, face et dos
        for k,(sg,ox) in enumerate(((1,200),(-1,600),(1,1000),(-1,1400))):
            m=plein&(z*sg>-.02)&(y>1.22)&(y<1.74)&(abs(x)<.2); a=np.argsort((z*sg)[m]); X=(ox+sg*x[m][a]*1000).astype(int).clip(0,1599); Y=((1.74-y[m][a])*1000).astype(int).clip(0,519); f=C[lab[m][a]] if k<2 else q[m][a]
            for dx in (0,1):
                for dy in (0,1): im[(Y+dy).clip(0,519),(X+dx).clip(0,1599)]=f
        Image.fromarray(np.uint8(im*255)).save('%s/%s_col.png'%(voir,nom))
    print(nom,'peau',np.round(pf,2),'gants' if gants else '',{k:int(((lab==k)&plein).sum()) for k in range(1,6)},flush=True)
if __name__=='__main__':
    voir=next((a[7:] for a in sys.argv if a.startswith('--voir=')),''); N=[a for a in sys.argv[1:] if not a.startswith('--')] or sorted(os.path.basename(f)[:-4] for f in glob.glob(P+'Meshy_*.glb'))
    for n in N: un(n,voir)
