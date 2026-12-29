#!/usr/bin/env python3
# Voitures de la ville : /tmp/sk/v_*/scene.gltf → godot/assets/ville/autos/<nom>.glb. Avant vers +z, au sol, longueur réelle, roues à part (r0 à r3),
# tout ce qui n'a pas d'image tient dans une seule matière : couleur et genre par sommet (alpha : 1 peinture, 0,8 mat, 0,6 chrome, 0,4 vitre, 0,2 phare, 0 feu arrière).
# Usage : python3 tools/art/ville_autos.py [noms…]
import bpy,json,struct,os,sys,re,numpy as np
from mathutils import Matrix
from PIL import Image
OUT='godot/assets/ville/autos'; os.makedirs(OUT,exist_ok=True); CR=json.load(open(OUT+'/../credits_autos.json')) if os.path.exists(OUT+'/../credits_autos.json') else {}
A={ # nom : modèle, longueur réelle (m), rotation, tri (boîte x0,x1 en unités d'origine), matière peinte
 'twingo':dict(l=3.43,r=180),'clio':dict(l=3.71),'205':dict(l=3.70,x=(-9,1.3),jantes='golf'),'206':dict(l=4.0,jantes='e46'),'208':dict(l=4.05,x=(-9,1.05)),'golf':dict(l=3.98),'500':dict(l=2.97,r=180,sans='Circle|Plane|Ground|floor|Cylinder.*Mat'),'mini':dict(l=3.7,r=180),
 'logan':dict(l=4.35,r=-90),'duster':dict(l=4.34,r=-90,peinture=[0.82, 0.498, 0.169]),'model3':dict(l=4.69,jantes='evoque'),'e30':dict(l=4.33,r=90),'e46':dict(l=4.47),'evoque':dict(l=4.37),'classeg':dict(l=4.66),'gta':dict(l=4.34),'a110':dict(l=3.85),'911':dict(l=4.16),'mustang':dict(l=4.80,jantes='911'),
 'r34':dict(de='gtr',l=4.60,x=(0,2.85),jantes='720s'),'gtr':dict(de='gtr',l=4.71,x=(2.85,9),jantes='720s'),'aventador':dict(l=4.80),'720s':dict(l=4.54,r=90),'one':dict(l=4.50),
 'police':dict(f='godot/assets/meubles/police.glb',l=4.7,r='auto'),'taxi':dict(f='godot/assets/meubles/taxi.glb',l=4.6,r='auto',plus=180),'ambulance':dict(f='godot/assets/meubles/ambulance.glb',l=5.6,r='auto',plus=180)}
def lin(c): c=np.clip(np.array(c,float),0,1); return np.where(c<=.0031308,c*12.92,1.055*c**(1/2.4)-.055)
def perce(z): # les passages de roue, peints en blanc pur dans l'image, deviennent des trous
    from scipy.ndimage import label,binary_dilation
    a=np.array(z); m=a[:,:,:3].min(2)>232; l,k=label(m); n_=np.bincount(l.ravel()); n_[0]=0; g=np.isin(l,np.where(n_>m.size*.003)[0]); print('  trous',g.mean().round(3)); a[:,:,3]=np.where(binary_dilation(g,iterations=2),0,255); return Image.fromarray(a,'RGBA')
def une(n,q):
    dos=d='/tmp/sk/v_'+q.get('de',n); f=q.get('f',d+'/scene.gltf'); bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f); bpy.context.view_layer.update()
    M=[o for o in bpy.data.objects if o.type=='MESH' and 'Icosphere' not in o.name and not('sans' in q and re.search(q['sans'],o.name))]
    P=[];N=[];U=[];K=[];W=[]; mats=[]
    for o in M:
        ev=o.evaluated_get(bpy.context.evaluated_depsgraph_get()); me=ev.to_mesh()
        me.calc_loop_triangles(); w=np.array(o.matrix_world); L=np.array([t.loops for t in me.loop_triangles]); 
        if not len(L): continue
        if np.linalg.det(w[:3,:3])<0: L=L[:,::-1]
        V=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',V); V=V.reshape(-1,3); li=np.empty(len(me.loops),int); me.loops.foreach_get('vertex_index',li); no=np.array([c.vector for c in me.corner_normals]); nm=np.linalg.inv(w[:3,:3]).T
        uv=np.zeros(len(li)*2); 
        if me.uv_layers: me.uv_layers[0].data.foreach_get('uv',uv)
        L=L.ravel(); P.append(V[li][L]@w[:3,:3].T+w[:3,3]); x=no[L]@nm.T; N.append(x/np.maximum(1e-9,np.linalg.norm(x,axis=1))[:,None]); ca=me.color_attributes; cv=np.ones(len(li)*4); (ca[0].data.foreach_get('color',cv) if len(ca) and ca[0].domain=='CORNER' else None); W.append(cv.reshape(-1,4)[L][:,:3]); U.append(uv.reshape(-1,2)[L]*[1,-1]+[0,1])
        ix=[]
        for m in (me.materials or [None]):
            if m not in mats: mats.append(m)
            ix.append(mats.index(m))
        K.append(np.array([ix[min(t.material_index,len(ix)-1)] for t in me.loop_triangles]))
    P,N,U,K,W=np.concatenate(P),np.concatenate(N),np.concatenate(U),np.concatenate(K),np.concatenate(W)
    if 'x' in q: c=P.reshape(-1,3,3).mean(1)[:,0]; g=(c>=q['x'][0])&(c<=q['x'][1]); s=np.repeat(g,3); P,N,U,K,W=P[s],N[s],U[s],K[g],W[s]
    r=q.get('r',0)
    if r=='auto': r=min(range(0,180,1),key=lambda d:np.ptp(P[::7,0]*np.cos(np.radians(d))-P[::7,1]*np.sin(np.radians(d))))+q.get('plus',0); print('  angle',n,r)
    a=np.radians(r); R=np.array([[np.cos(a),-np.sin(a),0],[np.sin(a),np.cos(a),0],[0,0,1]]); P=P@R.T; N=N@R.T
    P=P[:,[0,2,1]]*[1,1,-1]; N=N[:,[0,2,1]]*[1,1,-1]; lo,hi=P.min(0),P.max(0); s=q['l']/(hi-lo)[2]; P=(P-[(lo[0]+hi[0])/2,lo[1],(lo[2]+hi[2])/2])*s; t=(hi-lo)*s
    # genre de chaque matière
    J=json.load(open(f)) if f.endswith('gltf') else None; info=[]; ar=np.linalg.norm(np.cross(P[1::3]-P[::3],P[2::3]-P[::3]),axis=1)/2
    for k,m in enumerate(mats):
        nom=(m.name if m else '').lower(); c=[.5,.5,.5,1]; im=None; me=0; ro=.5; em=False; vc=False
        if m and m.use_nodes:
            for nd in m.node_tree.nodes:
                if nd.type=='BSDF_PRINCIPLED':
                    c=list(nd.inputs['Base Color'].default_value); c[3]=nd.inputs['Alpha'].default_value; me=nd.inputs['Metallic'].default_value; ro=nd.inputs['Roughness'].default_value; em=nd.inputs['Emission Strength'].default_value>0 and sum(nd.inputs['Emission Color'].default_value[:3])>.3 and not nd.inputs['Emission Color'].is_linked
                    li=nd.inputs['Base Color'].links
                    if li:
                        x=li[0].from_node
                        while x.type!='TEX_IMAGE' and any(i.links for i in x.inputs):
                            for i in x.inputs:
                                if i.type=='RGBA' and not i.links and x.type=='MIX' : c[:3]=list(i.default_value)[:3]
                            x=next(i.links[0].from_node for i in x.inputs if i.links)
                        vc=x.type in('VERTEX_COLOR','ATTRIBUTE')
                        if x.type=='TEX_IMAGE': im=x.image; c[:3]=[1,1,1] if not(m and 0) else c[:3]
        if m and im is None and m.use_nodes and not any(x.type=='BSDF_PRINCIPLED' for x in m.node_tree.nodes): im=next((x.image for x in m.node_tree.nodes if x.type=='TEX_IMAGE'),None); c=[1,1,1,1]
        rgb=lin(c[:3]); g=.8
        if re.search(r'glass|window|vitre|windshield|parebrise|verre|windo',nom) or c[3]<.92: g=.4
        if re.search(r'light|lamp|optic|phare|headl|stop|blink',nom): g=0. if (rgb[0]>.4 and rgb[1]<.35) or re.search('red|rear|tail|stop|back',nom) else .2
        elif me>.7 and ro<.4: g=.6
        info.append([nom,rgb,g,im,ar[K==k].sum(),vc])
    ca=[i for i,x in enumerate(info) if x[2] in(.8,.6)]; 
    def teinte(x):
        c=np.array(x[1])
        if x[5]: c=np.median(lin(W),0)
        if x[3]: w,h=x[3].size; px=np.empty(w*h*4,'f4'); x[3].pixels.foreach_get(px); c=px.reshape(-1,4)[::97,:3].mean(0)
        return .08+(c.max()-c.min())*1.5+.3*c.max()
    pe=max(ca,key=lambda i:info[i][4]*teinte(info[i]))
    if 'peint' in q: pe=next(i for i,x in enumerate(info) if q['peint'] in x[0])
    info[pe][2]=1.
    for x in info:
        if x[0]==info[pe][0]: x[2]=1.
    # morceaux séparés → roues
    key=np.unique(np.round(P*2000).astype(int),axis=0,return_inverse=True)[1].ravel().reshape(-1,3); par=np.arange(key.max()+1)
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    e=np.concatenate([key[:,[0,1]],key[:,[1,2]]]); lab=connected_components(coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),shape=(len(par),)*2),directed=False)[1][key[:,0]]
    Q=P.reshape(-1,3,3); nl=lab.max()+1; mi=np.full((nl,3),9e9); ma=-mi
    for i in range(3): np.minimum.at(mi,lab,Q[:,i]); np.maximum.at(ma,lab,Q[:,i])
    d=ma-mi; ce=(ma+mi)/2
    plat=(d[:,1]<.03)&(d[:,0]*d[:,2]>2.0)&(ma[:,1]<.25)
    if plat.any(): g=~plat[lab]; g3=np.repeat(g,3); P,N,U,W,K,lab,Q=P[g3],N[g3],U[g3],W[g3],K[g],lab[g],Q[g]; dy=P[:,1].min(); P[:,1]-=dy; mi[:,1]-=dy; ma[:,1]-=dy; ce=(ma+mi)/2; print('  sol retiré',n)
    if os.environ.get('DEBUG'): print([(np.round(d[i],2),np.round(ce[i],2)) for i in np.where((d[:,1]>.4)&(d[:,1]<1)&(mi[:,1]<.2))[0]][:14])
    pn=(d[:,1]>.45)&(d[:,1]<.86)&(abs(d[:,1]-d[:,2])<.10)&(d[:,0]<.64)&(mi[:,1]<.12)&(abs(ce[:,0])>t[0]*.25); roue=np.full(len(K),-1); C=[]
    for j in range(4):
        sx,sz=(1,-1)[j%2],(1,-1)[j//2]; s_=np.where(pn&(np.sign(ce[:,0])==sx)&(np.sign(ce[:,2])==sz))[0]
        if len(s_)==0: C=[]; break
        b=s_[np.argmax(d[s_,1])]; C.append((ce[b],d[b]))
    if len(C)==4:
        for j,(c0,d0) in enumerate(C):
            r=d0[1]/2+.015; ok=(np.hypot(ce[:,1]-c0[1],ce[:,2]-c0[2])<.09)&(np.maximum(d[:,1],d[:,2])<2*r)&(abs(ce[:,0]-c0[0])<.28)&(d[:,0]<.6)&(d[:,1]>0); 
            ok|=(mi[:,1]>c0[1]-r)&(ma[:,1]<c0[1]+r)&(mi[:,2]>c0[2]-r)&(ma[:,2]<c0[2]+r)&(np.hypot(np.maximum(abs(ma[:,1]-c0[1]),abs(mi[:,1]-c0[1])),0)<r)&(abs(ce[:,0]-c0[0])<.2)
            roue[ok[lab]]=j
        for j in (0,1):   # roues avant modélisées braquées : on reprend la roue arrière du même côté, droite
            if C[j][1][0]>1.4*C[j+2][1][0]:
                a3,b3=np.repeat(roue==j,3),np.repeat(roue==j+2,3); dl=np.array(C[j][0])-C[j+2][0]; dl[0]=0; Pn=P[b3]+dl; Nn,Un,Wn,Kn=N[b3],U[b3],W[b3],K[roue==j+2]; g=roue!=j
                P,N,U,W,K=np.concatenate([P[~a3],Pn]),np.concatenate([N[~a3],Nn]),np.concatenate([U[~a3],Un]),np.concatenate([W[~a3],Wn]),np.concatenate([K[g],Kn]); roue=np.concatenate([roue[g],np.full(len(Kn),j)]); C[j]=(np.array(C[j+2][0])+dl,C[j+2][1])
    if 'jantes' in q:
        mk=[i for i,x in enumerate(info) if x[0]=='material']; g=~np.isin(K,mk)&(roue<0)
        for c0,d0 in C: Z=P.reshape(-1,3,3)-np.array(c0); g&=~((np.hypot(Z[:,:,1],Z[:,:,2])<d0[1]/2*1.08)&(abs(Z[:,:,0])<.34)).all(1)      # les fausses roues d'origine
        g3=np.repeat(g,3); P,N,U,W,K,roue=P[g3],N[g3],U[g3],W[g3],K[g],roue[g]
    B=bytearray(); G=dict(asset=dict(version='2.0',generator='ville_autos.py'),scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],accessors=[],bufferViews=[],materials=[]); MT={}
    def acc(a,ty,ct,ci):
        while len(B)%4: B.append(0)
        G['bufferViews'].append(dict(buffer=0,byteOffset=len(B),byteLength=a.nbytes,target=ci)); B.extend(a.tobytes()); x=dict(bufferView=len(G['bufferViews'])-1,componentType=ct,count=len(a),type=ty)
        if ty=='VEC3': x['min']=[float(v) for v in a.min(0)]; x['max']=[float(v) for v in a.max(0)]
        G['accessors'].append(x); return len(G['accessors'])-1
    tex=[]
    for part in [-1]+(list(range(4)) if len(C)==4 else []):
        pr=[]; o=np.zeros(3) if part<0 else np.array(C[part][0]); gr={}
        for k,x in enumerate(info): gr.setdefault(x[3].name if x[3] else '',[]).append(k)
        for im,ks in gr.items():
            s=np.isin(K,ks)&(roue==part)
            if not s.any(): continue
            if im not in MT:
                MT[im]=len(MT); nomm=f'{n}_{len(tex)}' if im else 'plat'
                if im:
                    i=bpy.data.images[im]; w,h=i.size; px=np.empty(w*h*4,'f4'); i.pixels.foreach_get(px); px=px.reshape(h,w,4)[::-1]; z=Image.fromarray((px.clip(0,1)*255).astype('u1'),'RGBA'); z=perce(z) if 'jantes' in q else z.convert('RGB'); f_=min(1,1024/max(w,h)); z.resize((max(4,int(w*f_)//4*4),max(4,int(h*f_)//4*4)),Image.LANCZOS).save(f'{OUT}/{nomm}.webp',quality=90); tex.append(nomm)
                G['materials'].append(dict(name=nomm))
            s3=np.repeat(s,3); co=np.empty((s.sum(),4),'f4')
            kk=K[s]; 
            for k in ks: co[kk==k]=[*info[k][1],info[k][2]]
            co=np.repeat(co,3,0); vv=np.repeat(np.isin(kk,[k for k in ks if info[k][5]]),3); co[vv,:3]=lin(W[s3][vv])
            X=np.column_stack([P[s3]-o,N[s3],U[s3],co]).astype('f4'); u,iv=np.unique(np.round(X,4),axis=0,return_inverse=True); u=u.astype('f4')
            pr.append(dict(attributes=dict(POSITION=acc(u[:,:3].copy(),'VEC3',5126,34962),NORMAL=acc(u[:,3:6]/np.maximum(1e-6,np.linalg.norm(u[:,3:6],axis=1))[:,None],'VEC3',5126,34962),TEXCOORD_0=acc(u[:,6:8].copy(),'VEC2',5126,34962),COLOR_0=acc(u[:,8:].copy(),'VEC4',5126,34962)),indices=acc(iv.ravel().astype('u4'),'SCALAR',5125,34963),material=MT[im]))
        if not pr: continue
        G['meshes'].append(dict(name='caisse' if part<0 else f'r{part}',primitives=pr)); G['nodes'].append(dict(name='caisse' if part<0 else f'r{part}',mesh=len(G['meshes'])-1,translation=[float(v) for v in o])); G['scenes'][0]['nodes'].append(len(G['nodes'])-1)
    b0=info[pe][1]
    if info[pe][5]: q0=W[np.repeat(K==pe,3)]; sa=q0.max(1)-q0.min(1); b0=lin(np.median(q0[sa>=np.quantile(sa,.6)],0))
    if info[pe][3]:
        i=info[pe][3]; w,h=i.size; px=np.empty(w*h*4,'f4'); i.pixels.foreach_get(px); px=px.reshape(-1,4)[:,:3]; uvp=U[np.repeat(K==pe,3)]; xs=(np.mod(uvp[:,0],1)*(w-1)).astype(int); ys=((1-np.mod(uvp[:,1],1))*(h-1)).astype(int); ec=px[ys*w+xs]; sa=ec.max(1)-ec.min(1); ec=ec[(sa>=np.quantile(sa,.5))] ; b0=np.median(ec,0)
    b0=q.get('peinture',b0)   # relevée à la main quand la carrosserie n'est pas la couleur la plus fréquente
    G['asset']['extras']=dict(peinture=[round(float(v),3) for v in b0],taille=[round(float(v),2) for v in t],roues=len(C),jantes=q.get('jantes',''),centres=[[round(float(v),3) for v in c[0]] for c in C],rayon=round(float(C[0][1][1]/2),3) if C else .33)
    while len(B)%4: B.append(0)
    G['buffers']=[dict(byteLength=len(B))]; j=json.dumps(G).encode(); j+=b' '*(-len(j)%4); open(f'{OUT}/{n}.glb','wb').write(struct.pack('<4sII',b'glTF',2,28+len(j)+len(B))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(B),b'BIN\0')+bytes(B))
    if os.path.exists(dos+'/meta.json'): json.dump(json.load(open(dos+'/meta.json')),open(f'{OUT}/{n}.json','w'),ensure_ascii=False)
    print('AUTO',n,len(K),'tri',[round(float(v),2) for v in t],'roues',len(C),'peinture',info[pe][0],[round(float(v),2) for v in b0],'images',len(tex),flush=True)
for n in (sys.argv[1:] or A): 
    try: une(n,A[n])
    except Exception as e: import traceback; print('RATE',n,repr(e)[:200]); traceback.print_exc()
# tout rassembler : dimensions, roues et peinture dans godot/data/ville_autos.json, auteurs dans credits_autos.json
import glob; D={}; C={}
for f in sorted(glob.glob(OUT+'/*.glb')):
    b=open(f,'rb').read(); j=json.loads(b[20:20+struct.unpack('<I',b[12:16])[0]]); n=os.path.basename(f)[:-4]; D[n]=j['asset']['extras']; m=f[:-4]+'.json'
    if os.path.exists(m): C[n]=json.load(open(m))
json.dump(D,open('godot/data/ville_autos.json','w')); json.dump(C,open('godot/assets/ville/credits_autos.json','w'),ensure_ascii=False,indent=0)
