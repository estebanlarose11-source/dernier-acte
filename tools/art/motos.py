#!/usr/bin/env python3
# Motos de la ville : /tmp/sk/m_*/scene.gltf → godot/assets/ville/autos/<nom>.glb. Même forme que les voitures (ville_autos.py) : avant vers +z, au sol, longueur réelle,
# caisse + r0 (roue avant) + r1 (roue arrière), couleur et genre par sommet (alpha : 1 peinture, 0,8 mat, 0,6 chrome, 0,4 vitre, 0,2 phare, 0 feu arrière). Usage : python3 tools/art/motos.py [noms…]
import bpy,json,struct,os,sys,re,numpy as np
from PIL import Image
from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
OUT='godot/assets/ville/autos'
A={ # dossier, longueur, rotation, triangles, matières peintes, phare, feu arrière, chrome, image gardée
 'scooter':dict(de='scoot',l=1.76,r=180,t=120000,peint='body_main',phare='emissive_a|emissive_c',feu='emissive_b',chrome='body_sec|cylinder'),
 'cafe':dict(de='cafe',l=2.10,r=-90,peinture=[0.80,0.62,0.13],t=46000,peint='material',phare='xx',feu='xx',chrome='xx',image=1),
 'naked':dict(de='naked',l=2.08,r=180,t=60000,peint='^paint$',phare='light|glass',feu='tail|brake_light',chrome='shiny|alum|chrome|brass|gold',),
 'cross':dict(de='cross',l=2.20,r=0,braquee=1,peinture=[0.90,0.33,0.05],t=52000,peint='orange_plastics|stick|white',phare='glass|light',feu='red_refl',chrome='shiny|steel|rims|exhaust|dull_alum',image=1),
 'custom':dict(de='custom',dec=.45,l=2.25,r=0,t=62000,peint='gas_tank|fender',phare='headlight_?glass|light',feu='tail|stop',chrome='engine|exhaust|vent|pipe|chrome'),
 'sport':dict(de='sport',l=2.06,r=180,t=62000,peint='body_red_paint',phare=r'^material\.0(34|27|37)$',feu='xx',vitre='glass',noir='035|rubber',chrome='polish|heavy|metal|alum')}
def lin(c): c=np.clip(np.array(c,float),0,1); return np.where(c<=.0031308,c*12.92,1.055*c**(1/2.4)-.055)
def une(n,q):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f"/tmp/sk/m_{q['de']}/scene.gltf"); bpy.context.view_layer.update()
    M=[o for o in bpy.data.objects if o.type=='MESH' and 'Icosphere' not in o.name and not re.search(q.get('sans','zzz'),o.name)]; tot=sum(len(o.data.polygons) for o in M); f=min(1,q['t']/tot)
    P,N,U,K,mats=[],[],[],[],[]
    for o in M:
        if f<.95 and len(o.data.polygons)>60: m=o.modifiers.new('d','DECIMATE'); m.ratio=max(f,min(1,60/len(o.data.polygons))); 
        me=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); me.calc_loop_triangles(); L=np.array([t.loops for t in me.loop_triangles]); w=np.array(o.matrix_world)
        if not len(L): continue
        if np.linalg.det(w[:3,:3])<0: L=L[:,::-1]
        V=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',V); V=V.reshape(-1,3); li=np.empty(len(me.loops),int); me.loops.foreach_get('vertex_index',li); no=np.array([c.vector for c in me.corner_normals]); nm=np.linalg.inv(w[:3,:3]).T; uv=np.zeros(len(li)*2)
        if me.uv_layers: me.uv_layers[0].data.foreach_get('uv',uv)
        L=L.ravel(); P.append(V[li][L]@w[:3,:3].T+w[:3,3]); x=no[L]@nm.T; N.append(x/np.maximum(1e-9,np.linalg.norm(x,axis=1))[:,None]); U.append(uv.reshape(-1,2)[L]*[1,-1]+[0,1]); ix=[]
        for m in (list(me.materials) or [None]):
            if m not in mats: mats.append(m)
            ix.append(mats.index(m))
        K.append(np.array([ix[min(t.material_index,len(ix)-1)] for t in me.loop_triangles]))
    P,N,U,K=map(np.concatenate,(P,N,U,K)); a=np.radians(q['r']); R=np.array([[np.cos(a),-np.sin(a),0],[np.sin(a),np.cos(a),0],[0,0,1]]); P=P@R.T; N=N@R.T
    P=P[:,[0,2,1]]*[1,1,-1]; N=N[:,[0,2,1]]*[1,1,-1]; lo,hi=P.min(0),P.max(0); print(n,'brut',tot,'boîte',(hi-lo).round(2)); s=q['l']/(hi-lo)[2]; P=(P-[(lo[0]+hi[0])/2,lo[1],(lo[2]+hi[2])/2])*s; t=(hi-lo)*s
    C=np.empty((len(P),4),'f4'); img=[None]*len(mats); al=[]
    for k,m in enumerate(mats):
        g=np.repeat(K==k,3); nom=(m.name if m else '').lower(); c=[.5,.5,.5,1]; im=None; me_=0; ro=.5
        for nd in (m.node_tree.nodes if m and m.use_nodes else []):
            if nd.type=='BSDF_PRINCIPLED':
                c=list(nd.inputs['Base Color'].default_value); c[3]=nd.inputs['Alpha'].default_value; me_=nd.inputs['Metallic'].default_value; ro=nd.inputs['Roughness'].default_value; e=nd.inputs['Emission Color'].default_value; x=nd.inputs['Base Color'].links
                if x:
                    x=x[0].from_node
                    while x.type!='TEX_IMAGE' and any(i.links for i in x.inputs): x=next(i.links[0].from_node for i in x.inputs if i.links)
                    if x.type=='TEX_IMAGE': im=x.image; c[:3]=[1,1,1]
        k_=.8
        if re.search(q['feu'],nom): k_=0.; 
        elif re.search(q['phare'],nom): k_=.2
        elif re.search(q['peint'],nom): k_=1.
        elif c[3]<.9 and not im or re.search(q.get('vitre','zzz'),nom): k_=.4
        elif re.search(q['chrome'],nom) or me_>.7 and ro<.4: k_=.6
        rgb=np.tile(np.array([.09,.09,.095]) if re.search(q.get('noir','zzz'),nom) else lin(c[:3]),(g.sum(),1))
        if im and g.any():
            if q.get('image'): img[k]=im
            else:
                w,h=im.size; px=np.empty(w*h*4,'f4'); im.pixels.foreach_get(px); px=px.reshape(h,w,4)[:,:,:3]; j=max(1,min(w,h)//512); px=px[::j,::j]; h,w=px.shape[:2]; u=U[g]; rgb=px[((1-np.mod(u[:,1],1))*(h-1)).astype(int),(np.mod(u[:,0],1)*(w-1)).astype(int)]; im.buffers_free()
        C[g,:3]=rgb; C[g,3]=k_; al.append((nom,round(float((K==k).mean()),3),k_,[round(float(v),2) for v in (rgb.mean(0) if len(rgb) else [0]*3)],bool(im)))
    print('  matières',al)
    key=np.unique(np.round(P*4000).astype(int),axis=0,return_inverse=True)[1].ravel().reshape(-1,3); e=np.concatenate([key[:,[0,1]],key[:,[1,2]]]); lab=connected_components(coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),shape=(key.max()+1,)*2),directed=False)[1][key[:,0]]
    Q=P.reshape(-1,3,3); nl=lab.max()+1; mi=np.full((nl,3),9e9); ma=-mi
    for i in range(3): np.minimum.at(mi,lab,Q[:,i]); np.maximum.at(ma,lab,Q[:,i])
    d=ma-mi; ce=(ma+mi)/2; 
    if q.get('braquee'):   # modélisée roue avant tournée : on remet la roue, la fourche et le guidon droits
        cand=[i for i in range(nl) if d[i,1]>.55 and abs(d[i,1]-d[i,2])<.09 and ce[i,2]>.4 and mi[i,1]<.05]; b=max(cand,key=lambda i:d[i,1]); V=P[np.repeat(lab==b,3)][:,[0,2]]; V=V-V.mean(0); v=np.linalg.svd(V[::9],full_matrices=False)[2][0]; v=v*np.sign(v[1]); th=np.arctan2(v[0],v[1]); print('  roue tournée de',np.degrees(th).round(1))
        a0=np.array([0,.368,.80]); a1=np.array([0,1.22,.36]); u=(a1-a0)/np.linalg.norm(a1-a0); a0[0]=P[np.repeat(lab==b,3)][:,0].mean(); zl=a0[2]+(ce[:,1]-a0[1])*u[2]/u[1]; av=(ce[:,2]>zl-.085)|(np.hypot(ce[:,1]-ce[b,1],ce[:,2]-ce[b,2])<d[b,1]*.56); g=np.repeat(av[lab],3); t_=-th; Kx=np.array([[0,-u[2],u[1]],[u[2],0,-u[0]],[-u[1],u[0],0]]); R=np.eye(3)+np.sin(t_)*Kx+(1-np.cos(t_))*Kx@Kx; P[g]=(P[g]-a0)@R.T+a0; N[g]=N[g]@R.T
        Q=P.reshape(-1,3,3); mi[:]=9e9; ma[:]=-9e9
        for i in range(3): np.minimum.at(mi,lab,Q[:,i]); np.maximum.at(ma,lab,Q[:,i])
        d=ma-mi; ce=(ma+mi)/2
    pn=np.where((d[:,1]>.36)&(d[:,1]<.80)&(abs(d[:,1]-d[:,2])<.07)&(d[:,0]<.32)&(mi[:,1]<.05))[0]; ar=[i for i in pn if ce[i,2]<0]; dx=ce[max(ar,key=lambda i:d[i,1]),0] *q.get('dec',1) if ar else 0; P[:,0]-=dx; ce[:,0]-=dx; mi[:,0]-=dx; ma[:,0]-=dx; Q=P.reshape(-1,3,3); roue=np.full(len(K),-1); Ro=[]
    for sg in (1,-1):
        s_=[i for i in pn if ce[i,2]*sg>0]
        if not s_: print('  PAS DE ROUE',sg,[(d[i].round(2),ce[i].round(2)) for i in np.argsort(-d[:,1])[:12]]); continue
        b=max(s_,key=lambda i:d[i,1]); c0=ce[b]; r=d[b,1]/2; y,z=Q[:,:,1]-c0[1],Q[:,:,2]-c0[2]; rr=np.hypot(y,z).max(1); rm=np.zeros(nl); np.maximum.at(rm,lab,rr); ok=(rm<r*1.05)&((np.hypot(ce[:,1]-c0[1],ce[:,2]-c0[2])<.05)&(d[:,0]<.30)|(np.maximum(abs(ma[:,0]-c0[0]),abs(mi[:,0]-c0[0]))<.10)); roue[ok[lab]]=len(Ro); Ro.append((c0,r))
    B=bytearray(); G=dict(asset=dict(version='2.0',generator='motos.py'),scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],accessors=[],bufferViews=[],materials=[]); MT={}
    def acc(a,ty,ct,ci):
        while len(B)%4: B.append(0)
        G['bufferViews'].append(dict(buffer=0,byteOffset=len(B),byteLength=a.nbytes,target=ci)); B.extend(a.tobytes()); x=dict(bufferView=len(G['bufferViews'])-1,componentType=ct,count=len(a),type=ty)
        if ty=='VEC3': x['min']=[float(v) for v in a.min(0)]; x['max']=[float(v) for v in a.max(0)]
        G['accessors'].append(x); return len(G['accessors'])-1
    for part in range(-1,len(Ro)):
        pr=[]; o=np.zeros(3) if part<0 else Ro[part][0]; gr={}
        for k in range(len(mats)): gr.setdefault(img[k].name if img[k] else '',[]).append(k)
        for im,ks in gr.items():
            g=np.isin(K,ks)&(roue==part)
            if not g.any(): continue
            if im not in MT:
                MT[im]=len(MT); nomm=f'{n}_{len([x for x in MT if x])-1}' if im else 'plat'; G['materials'].append(dict(name=nomm))
                if im: i=bpy.data.images[im]; w,h=i.size; px=np.empty(w*h*4,'f4'); i.pixels.foreach_get(px); Image.fromarray((px.reshape(h,w,4)[::-1].clip(0,1)*255).astype('u1'),'RGBA').convert('RGB').resize((1024,1024),Image.LANCZOS).save(f'{OUT}/{nomm}.webp',quality=88); i.buffers_free()
            g3=np.repeat(g,3); X=np.column_stack([P[g3]-o,N[g3],U[g3],C[g3]]).astype('f4'); u,iv=np.unique(np.round(X,4),axis=0,return_inverse=True); u=u.astype('f4')
            pr.append(dict(attributes=dict(POSITION=acc(u[:,:3].copy(),'VEC3',5126,34962),NORMAL=acc(u[:,3:6]/np.maximum(1e-6,np.linalg.norm(u[:,3:6],axis=1))[:,None],'VEC3',5126,34962),TEXCOORD_0=acc(u[:,6:8].copy(),'VEC2',5126,34962),COLOR_0=acc(u[:,8:].copy(),'VEC4',5126,34962)),indices=acc(iv.ravel().astype('u4'),'SCALAR',5125,34963),material=MT[im]))
        nm='caisse' if part<0 else f'r{part}'; G['meshes'].append(dict(name=nm,primitives=pr)); G['nodes'].append(dict(name=nm,mesh=len(G['meshes'])-1,translation=[float(v) for v in o])); G['scenes'][0]['nodes'].append(len(G['nodes'])-1)
    p1=C[C[:,3]>.95]; b0=np.median(p1[:,:3],0) if len(p1) else [.5]*3; b0=q.get('peinture',b0); inf=dict(peinture=[round(float(v),3) for v in b0],taille=[round(float(v),2) for v in t],roues=len(Ro),jantes='',centres=[[0.0]+[round(float(v),3) for v in c[1:]] for c,_ in Ro],rayon=round(float(Ro[0][1]),3) if Ro else .3,rayon2=round(float(Ro[-1][1]),3) if Ro else .3,moto=True)
    while len(B)%4: B.append(0)
    G['buffers']=[dict(byteLength=len(B))]; j=json.dumps(G).encode(); j+=b' '*(-len(j)%4); open(f'{OUT}/{n}.glb','wb').write(struct.pack('<4sII',b'glTF',2,28+len(j)+len(B))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(B),b'BIN\0')+bytes(B))
    J=json.load(open('godot/data/ville_autos.json')); J[n]=inf; json.dump(J,open('godot/data/ville_autos.json','w'),ensure_ascii=False,separators=(',',':')); print('MOTO',n,len(K),'tri',inf,'images',[x for x in MT if x],flush=True)
for n in (sys.argv[1:] or A): une(n,A[n])
