#!/usr/bin/env python3
# Modèles de la ville et de l'intérieur des maisons : Sketchfab (/tmp/sk/<nom>/scene.gltf, meta.json) et Poly Haven (/tmp/ph/<nom>/scene.gltf)
# → godot/assets/ville/batiments.glb, meubles.glb + une image par matière. Alpha des images : 1 = plein, 0,75 = vitre (éclairée le soir), 0 = trou.
# (vitre : de 0,55 à 0,88 selon la fenêtre, pour que chacune s'allume séparément)
# Usage : python3 tools/art/ville_modeles.py bat|meubles|campagne
import bpy,json,struct,os,sys,re,numpy as np
from mathutils import Matrix,Vector
from PIL import Image
SK,PH,OUT='/tmp/sk','/tmp/ph','godot/assets/ville'; os.makedirs(OUT+'/tex',exist_ok=True)
Q=json.load(open('tools/art/ville_modeles.json'))
def images(d):
    """matière -> dict(c=RGBA, n=normale, r=rugosité, m=métal)"""
    g=json.load(open(d+'/scene.gltf')); I={}
    def im(t):
        if t is None: return None
        x=g['textures'][t['index']]; s=x.get('source',next(iter(x.get('extensions',{}).values()),{}).get('source')); return Image.open(d+'/'+g['images'][s]['uri'])
    for k,m in enumerate(g.get('materials',[])):
        p=m.get('pbrMetallicRoughness',{}); s=m.get('extensions',{}).get('KHR_materials_pbrSpecularGlossiness'); mo=m.get('alphaMode','OPAQUE'); vit=None; r,me=p.get('roughnessFactor',1.),p.get('metallicFactor',1.)
        if s: c=im(s.get('diffuseTexture')); f=s.get('diffuseFactor',[1]*4); q=im(s.get('specularGlossinessTexture')); r,me=.85,0.
        else: c=im(p.get('baseColorTexture')); f=p.get('baseColorFactor',[1]*4); q=None
        a=np.asarray(c.convert('RGBA')).astype(float) if c else np.full((8,8,4),255.); lin=(np.array(f[:3])**(1/2.2)); a=a.copy(); a[...,:3]*=lin
        if mo=='OPAQUE': a[...,3]=255
        elif c is None or f[3]<.98: a[...,3]=191 if re.search('glass|vitre|window|verre',m.get('name','').lower()) or f[3]<.98 else 255
        else: a[...,3]=np.where(a[...,3]<110,0,255)
        if q is not None: w=np.asarray(q.convert('RGB').resize((a.shape[1],a.shape[0]))).max(-1); a[...,3]=np.where((w>150)&(a[...,3]>200),191,a[...,3])
        e=im(m.get('emissiveTexture')) 
        if e is not None and max(m.get('emissiveFactor',[0]))>0: w=np.asarray(e.convert('L').resize((a.shape[1],a.shape[0]))); a[...,3]=np.where((w>40)&(a[...,3]>200),191,a[...,3])
        if re.search('glass|window|vitre',m.get('name','').lower()): a[...,3]=191
        t=im(p.get('metallicRoughnessTexture'))
        if t is not None: t=np.asarray(t.convert('RGB').resize((64,64))).astype(float)/255; r*=t[...,1].mean(); me*=t[...,2].mean()
        I[m.get('name',f'Material_{k}')]=dict(c=Image.fromarray(a.clip(0,255).astype('u1'),'RGBA'),n=im(m.get('normalTexture')),r=round(float(r),2),m=round(float(me),2) if t is not None or p.get('metallicFactor') is not None or s else 0.)
    return I
def propre(x):   # la réduction de l'image a mélangé les alphas : on les remet à 0, vitre ou plein
    a=np.asarray(x).copy(); q=a[...,3]; a[...,3]=np.where(q<96,0,np.where(q<224,191,255)); return vitres(Image.fromarray(a,'RGBA'))
def vitres(x):
    """chaque fenêtre (vitres proches regroupées) reçoit son numéro dans l'alpha"""
    from scipy import ndimage as nd
    a=np.asarray(x).copy(); m=a[...,3]==191
    if not m.any(): return x
    r=max(2,round(max(x.size)/110)); L,n=nd.label(nd.binary_dilation(m,iterations=r)); g=np.random.default_rng(3).integers(140,225,n+1); a[...,3]=np.where(m,g[L],a[...,3]); return Image.fromarray(a,'RGBA')
def lire(n,q):
    d=f"{SK if os.path.isdir(f'{SK}/{n}') else PH}/{q.get('de',n)}" if not q.get('de') else (f"{SK}/{q['de']}" if os.path.isdir(f"{SK}/{q['de']}") else f"{PH}/{q['de']}")
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=d+'/scene.gltf'); bpy.context.view_layer.update()
    M=[o for o in bpy.data.objects if o.type=='MESH' and not o.hide_get()]
    if 'garde' in q: M=[o for o in M if re.search(q['garde'],o.name)]
    if 'sans' in q: M=[o for o in M if not re.search(q['sans'],o.name)]
    for o in M: m=o.matrix_world.copy(); o.parent=None; o.data=o.data.copy(); o.data.transform(m); o.matrix_world=Matrix.Identity(4); (o.data.flip_normals() if m.determinant()<0 else None)
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in M]; bpy.context.view_layer.objects.active=M[0]
    for o in M:
        if o.data.shape_keys: o.shape_key_clear()
    if len(M)>1: bpy.ops.object.join()
    o=bpy.context.view_layer.objects.active; ('rx' in q) and o.data.transform(Matrix.Rotation(np.radians(q['rx']),4,'Y')); o.data.transform(Matrix.Rotation(np.radians(q.get('r',0)),4,'Z'))
    if 'boite' in q:   # un seul bâtiment d'un lot : on garde ce qui est dans x0,y0,x1,y1 (unités d'origine)
        import bmesh; b=bmesh.new(); b.from_mesh(o.data); x0,y0,x1,y1=q['boite']; bmesh.ops.delete(b,geom=[f for f in b.faces if not(x0<=f.calc_center_median().x<=x1 and y0<=f.calc_center_median().y<=y1)],context='FACES'); b.to_mesh(o.data); b.free()
    T=sum(len(p.vertices)-2 for p in o.data.polygons); mx=q.get('t',6000)
    if T>mx: k=o.modifiers.new('d','DECIMATE'); k.ratio=mx/T; bpy.ops.object.modifier_apply(modifier='d')
    me=o.data; me.calc_loop_triangles(); L=np.array([t.loops for t in me.loop_triangles]).ravel(); mi=np.array([t.material_index for t in me.loop_triangles])
    V=np.zeros(len(me.vertices)*3); me.vertices.foreach_get('co',V); V=V.reshape(-1,3); li=np.zeros(len(me.loops),int); me.loops.foreach_get('vertex_index',li); N=np.array([c.vector for c in me.corner_normals]) if len(me.corner_normals) else np.zeros((len(li),3))
    U=np.zeros(len(li)*2); 
    if me.uv_layers: me.uv_layers[0].data.foreach_get('uv',U)
    U=U.reshape(-1,2); P=V[li][L]; N=N[L]; U=U[L]; a,b=P.min(0),P.max(0); s=q.get('s',0) or (q['l']/(b-a)[0] if 'l' in q else (q['h']/(b-a)[2] if 'h' in q else 1.)); P=(P-[(a[0]+b[0])/2,a[1] if q.get('facade',1) else (a[1]+b[1])/2,a[2]])*s; P[:,2]-=q.get('bas',0)
    P=P[:,[0,2,1]]*[1,1,-1]; N=N[:,[0,2,1]]*[1,1,-1]; U=U*[1,-1]+[0,1]; noms=[re.sub(r'\.\d{3}$','',m.name) if m else '' for m in me.materials] or ['']
    I=images(d); noms=[m.name if m and m.name in I else n for m,n in zip(list(me.materials) or [None],noms)]   # deux matières « Bois.001 » et « Bois.002 » ne sont pas la même
    return P,N,U,mi,noms,I
def main(quoi):
    D={}; CR={}; MX={}; B=bytearray(); J=dict(asset=dict(version='2.0',generator='ville_modeles.py'),scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],accessors=[],bufferViews=[],materials=[]); MAT={}; cote=1024 if quoi=='bat' else 512
    def acc(a,ty,ct,ci):
        while len(B)%4: B.append(0)
        J['bufferViews'].append(dict(buffer=0,byteOffset=len(B),byteLength=a.nbytes,target=ci)); B.extend(a.tobytes()); d=dict(bufferView=len(J['bufferViews'])-1,componentType=ct,count=len(a),type=ty)
        if ty=='VEC3': d['min']=[float(x) for x in a.min(0)]; d['max']=[float(x) for x in a.max(0)]
        J['accessors'].append(d); return len(J['accessors'])-1
    for n,q in Q[quoi].items():
        if not any(os.path.exists(f'{r}/{q.get("de",n)}/scene.gltf') for r in(SK,PH)): print('ABSENT',n); continue
        P,N,U,mi,noms,I=lire(n,q); src=q.get('de',n); pr=[]
        CR[src]=json.load(open(f'{SK}/{src}/meta.json')) if os.path.exists(f'{SK}/{src}/meta.json') else dict(titre=src.replace('_',' '),auteur='Poly Haven',lic='CC0',url='https://polyhaven.com/a/'+src)
        for k in sorted(set(mi)):
            nm=noms[k] if k<len(noms) else noms[0]; e=I.get(nm) or next(iter(I.values())); j=sorted(I).index(nm) if nm in I else 0; c=f'{src}_{j}'
            if c not in MAT:
                x=e['c']; f=min(1,q.get('px',cote)/max(x.size)); x=x.resize((max(4,int(x.width*f)//4*4),max(4,int(x.height*f)//4*4)),Image.LANCZOS) if x.width>8 else x; x=propre(x); x.save(f'{OUT}/tex/{c}.webp',quality=90,exact=True); nn=0
                if e['n'] is not None: y=e['n'].convert('RGB'); y.resize(x.size if x.width>8 else (cote//2,cote//2),Image.LANCZOS).save(f'{OUT}/tex/{c}_n.webp',quality=90); nn=1
                MAT[c]=len(J['materials']); J['materials'].append(dict(name=c,doubleSided=bool(q.get('deux',0)),pbrMetallicRoughness=dict(roughnessFactor=min(1,e['r']),metallicFactor=min(1,e['m'])),extras=dict(n=nn))); MX[c]=dict(n=nn,r=min(1,e['r']),m=min(1,e['m']),trou=int((np.asarray(x.convert('RGBA'))[...,3]<96).mean()>.002))
            s=np.repeat(mi==k,3); X=np.column_stack([P[s],N[s],U[s]]).astype('f4'); u,iv=np.unique(np.round(X,4),axis=0,return_inverse=True); u=u.astype('f4'); nr=u[:,3:6]; nr/=np.maximum(1e-6,np.linalg.norm(nr,axis=1))[:,None]
            pr.append(dict(attributes=dict(POSITION=acc(u[:,:3].copy(),'VEC3',5126,34962),NORMAL=acc(nr.copy(),'VEC3',5126,34962),TEXCOORD_0=acc(u[:,6:].copy(),'VEC2',5126,34962)),indices=acc(iv.ravel().astype('u4'),'SCALAR',5125,34963),material=MAT[c]))
        J['meshes'].append(dict(name=n,primitives=pr)); J['nodes'].append(dict(name=n,mesh=len(J['meshes'])-1)); J['scenes'][0]['nodes'].append(len(J['nodes'])-1); D[n]=dict(t=[round(float(v),2) for v in P.max(0)-P.min(0)],**{k:q[k] for k in('porte','coin') if k in q}); print('OK',n,len(P)//3,'triangles',[round(float(v),1) for v in P.max(0)-P.min(0)],flush=True)
    D['_mat']=MX; json.dump(D,open('godot/data/ville_%s.json'%quoi,'w'),indent=0); json.dump(CR,open(f'{OUT}/credits_{quoi}.json','w'),ensure_ascii=False,indent=0)
    while len(B)%4: B.append(0)
    J['buffers']=[dict(byteLength=len(B))]; j=json.dumps(J).encode(); j+=b' '*(-len(j)%4)
    f=f"{OUT}/{'batiments' if quoi=='bat' else quoi}.glb"; open(f,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(j)+len(B))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(B),b'BIN\0')+bytes(B)); print(f,round(len(B)/1e6,1),'Mo')
if __name__=='__main__': main(sys.argv[1])
