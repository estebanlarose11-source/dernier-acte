# Personnage Meshy allégé (meshy_alleger.py) -> personnage du jeu : le squelette Rocketbox (42 os) est ajusté au corps, les poids viennent du modèle de base, et tout est ramené à la pose de repos.
# Usage : python3 meshy_perso.py allege.glb <modele de base, ex. Female_Adult_02> <nom de sortie> ; le corps doit être debout, bras écartés du corps, face à -Y ; « droit » à la fin quand de grands cheveux feraient pencher la tête.
import bpy,sys,os,time
import numpy as np
from mathutils import Matrix,Vector
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation as Ro
from scipy.optimize import least_squares
E,BASE,NOM=sys.argv[1:4]; R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../godot/assets/persos/'); t0=time.time()
bpy.ops.wm.read_factory_settings(use_empty=True)
def importe(f):
    a=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=f); return [o for o in bpy.data.objects if o not in a]
def pts(o): M=np.array(o.matrix_world); v=np.empty(len(o.data.vertices)*3); o.data.vertices.foreach_get('co',v); v=v.reshape(-1,3); return v@M[:3,:3].T+M[:3,3]
def nor(v,F): n=np.cross(v[F[:,1]]-v[F[:,0]],v[F[:,2]]-v[F[:,0]]); r=np.zeros_like(v); [np.add.at(r,F[:,k],n) for k in range(3)]; return r/np.maximum(np.linalg.norm(r,axis=1,keepdims=True),1e-12)
def tri(o): o.data.calc_loop_triangles(); f=np.empty(len(o.data.loop_triangles)*3,int); o.data.loop_triangles.foreach_get('vertices',f); return f.reshape(-1,3)
B=importe(R+BASE+'.glb'); arm=[o for o in B if o.type=='ARMATURE'][0]; bm=[o for o in B if o.name.startswith('corps')][0]
for o in B:
    if o not in (arm,bm): bpy.data.objects.remove(o)
os_=[b.name for b in arm.data.bones]; ix={n:i for i,n in enumerate(os_)}; par=[ix[b.parent.name] if b.parent else -1 for b in arm.data.bones]; AM=np.array(arm.matrix_world)
J=np.array([(arm.matrix_world@b.head_local)[:] for b in arm.data.bones]); bv=pts(bm); bf=tri(bm); W=np.zeros((len(bv),len(os_)))
for v in bm.data.vertices:
    for g in v.groups: W[v.index,ix[bm.vertex_groups[g.group].name]]=g.weight
W/=W.sum(1,keepdims=True)
X=[o for o in importe(E) if o.type=='MESH'][0]; xv=pts(X); xf=tri(X)
ech=(bv[:,2].max()-bv[:,2].min())/(xv[:,2].max()-xv[:,2].min()); xv=(xv-[np.median(xv[:,0]),0,xv[:,2].min()])*ech; xv[:,1]+=np.median(bv[:,1])-np.median(xv[:,1])
# ── ajuster : chaque articulation tourne, chaque membre a sa longueur, jusqu'à ce que le corps de base remplisse le nouveau
b=lambda n:ix['Bip01 '+n]
ANG=[('Pelvis',.4),('Spine',.25),('Spine1',.25),('Neck',.12),('Head',.08)]+[(c+n,r) for c in 'LR' for n,r in ((' Clavicle',.2),(' UpperArm',1.),(' Forearm',.8),(' Hand',.5),(' Thigh',.4),(' Calf',.4),(' Foot',.5))]
if 'droit' in sys.argv: ANG[:5]=[('Pelvis',.15),('Spine',.05),('Spine1',.05),('Neck',.008),('Head',.008)]   # cheveux volumineux : la tête reste droite
LON=['tronc','jambe','bras','epaule','hanche','tete']
def membre(i):
    n=os_[i]
    if 'Clavicle' in n or 'UpperArm' in n: return 3
    if 'Forearm' in n or 'Hand' in n or 'Finger' in n: return 2
    if 'Thigh' in n: return 4
    if 'Calf' in n or 'Foot' in n or 'Toe' in n: return 1
    if 'Head' in n: return 5
    return 0
mem=[membre(i) for i in range(len(os_))]; ordre=[]; 
def va(i): ordre.append(i); [va(k) for k in range(len(os_)) if par[k]==i]
va(par.index(-1)); NA=len(ANG)*3
def pose(p):
    S=np.exp(p[NA:NA+6]); T=p[NA+6:NA+9]; r={b(n):Ro.from_rotvec(p[3*k:3*k+3]).as_matrix() for k,(n,_) in enumerate(ANG)}
    G=[None]*len(os_); P=np.zeros((len(os_),3)); JR=np.zeros((len(os_),3))
    for i in ordre:
        q=par[i]
        if q<0: G[i]=r.get(i,np.eye(3)); P[i]=J[i]+T; JR[i]=J[i]
        else: d=(J[i]-J[q])*S[mem[i]]; P[i]=P[q]+G[q]@d; JR[i]=JR[q]+d; G[i]=G[q]@r[i] if i in r else G[q]
    return np.array(G),P,JR,S
# la grosseur des membres suit leur longueur, ce qui suffit pour l'ajustement
def corps(p,v,w): G,P,_,S=pose(p); s=S[mem]; return np.einsum('vi,iab,vib->va',w,G,(v[:,None]-J[None])*s[None,:,None])+w@P
rg=np.random.default_rng(1); k1=rg.permutation(len(bv))[:900]; k2=rg.permutation(len(xv))[:900]; ar=cKDTree(xv); xn=nor(xv,xf); bn=nor(bv,bf)
reg=np.concatenate([np.repeat([.035/r for _,r in ANG],3),np.r_[np.full(5,.12),.6 if 'droit' in sys.argv else .12],np.full(3,.05)])
def ecart(p):
    v=corps(p,bv,W); d1=xv[ar.query(v[k1])[1]]-v[k1]; d2=v[cKDTree(v).query(xv[k2])[1]]-xv[k2]
    return np.concatenate([d1.ravel(),d2.ravel(),p*reg])
mieux=None
for a in (.05,.35,.6):
    p=np.zeros(NA+9)
    for c,s in (('L ',1),('R ',-1)): p[3*[n for n,_ in ANG].index(c+'UpperArm')+1]=a*s
    q=least_squares(ecart,p,loss='soft_l1',f_scale=.03,max_nfev=14,diff_step=1e-3)
    if mieux is None or q.cost<mieux.cost: mieux=q
    print('bras %.2f : %.3f'%(a,q.cost),'%.0f s'%(time.time()-t0),flush=True)
q=least_squares(ecart,mieux.x,loss='soft_l1',f_scale=.02,max_nfev=25,diff_step=1e-3); p=q.x; G,P,JR,S=pose(p)
v=corps(p,bv,W); print('écart moyen %.1f mm'%(1000*np.median(ar.query(v)[0])),{n:round(float(s),2) for n,s in zip(LON,S)})
# ── poids : les voisins du corps de base dont la surface regarde du même côté
vn=nor(v,bf); D,K=cKDTree(v).query(xv,k=24); c=np.einsum('va,vka->vk',xn,vn[K]); w=np.maximum(c,0.02)**2/(D+.004)**2; w[np.arange(24)[None].repeat(len(w),0)>=24]=0
N=np.einsum('vk,vkb->vb',w,W[K]); N/=N.sum(1,keepdims=True)
# coudre les sommets au même endroit, puis lisser un peu le long de la surface
_,un=np.unique(np.round(xv,5),axis=0,return_inverse=True); un=un.ravel(); nu=un.max()+1; from scipy.sparse import coo_matrix,diags
A=np.concatenate([un[xf[:,[0,1]]],un[xf[:,[1,2]]],un[xf[:,[2,0]]]]); A=coo_matrix((np.ones(len(A)*2),(np.r_[A[:,0],A[:,1]],np.r_[A[:,1],A[:,0]])),shape=(nu,nu)).tocsr(); A.data[:]=1; A=diags(1/np.maximum(A.sum(1).A1,1))@A
# un pan de manteau tout près de la main ne la suit pas : pour l'avant-bras et la main, seuls comptent les points où l'on arrive par la peau, sans faire le tour par l'épaule
from scipy.sparse.csgraph import dijkstra
Vu=np.zeros((nu,3)); Vu[un]=xv; Lo=A.tocoo(); Lo=coo_matrix((np.maximum(np.linalg.norm(Vu[Lo.row]-Vu[Lo.col],axis=1),1e-6),(Lo.row,Lo.col)),shape=A.shape).tocsr()
for c in 'LR':
    B_=[i for i,n in enumerate(os_) if ' '+c+' ' in n and any(k in n for k in('Forearm','Hand','Finger'))]; wa=N[:,B_].sum(1); co=P[b(c+' Forearm')]; m_=wa>.6
    if not m_.any(): continue
    bout=ar.query(np.mean([P[i] for i in B_ if 'Finger' in os_[i] or os_[i].endswith(c+' Hand')],0))[1]; g=dijkstra(Lo,indices=un[bout])[un]; faux=(wa>.02)&(g>1.3*np.linalg.norm(xv-xv[bout],axis=1)+.12)&(g<1e9)
    if faux.any():
        ok=np.nonzero(W[:,B_].sum(1)<.05)[0]; D2,K2=cKDTree(v[ok]).query(xv[faux],k=8); w2=1/(D2+.01)**2; n2=np.einsum('vk,vkb->vb',w2,W[ok][K2]); N[faux]=n2/n2.sum(1,keepdims=True); print('pans détachés de la main',c,int(faux.sum()),'sur',int((wa>.02).sum()))
U=np.zeros((nu,len(os_))); np.add.at(U,un,N); U/=U.sum(1,keepdims=True)
for _ in range(4): U=.5*U+.5*(A@U)
o4=np.argsort(-U,1)[:,:4]; Z=np.zeros_like(U); np.put_along_axis(Z,o4,np.take_along_axis(U,o4,1),1); Z[Z<.01]=0; Z/=Z.sum(1,keepdims=True); N=Z[un]
# ── revenir à la pose de repos, avec les jambes à la longueur du jeu (les pieds touchent le sol dans toutes les animations)
M=np.einsum('vi,iab->vab',N,G); t=N@P-np.einsum('vi,iab,ib->va',N,G,JR); r=np.linalg.solve(M,(xv-t)[...,None])[...,0]
f=1/S[1]; bas=J[0]*0; r=(r-JR[ordre[0]])*f+J[ordre[0]]; JR=(JR-JR[ordre[0]])*f+J[ordre[0]]; print('sol',round(float(np.percentile(r[:,2],.2)),3),'haut',round(float(r[:,2].max()),3))
r[:,2]-=np.percentile(r[:,2],.2)*np.clip(1-r[:,2]/.25,0,1)      # les semelles à zéro
inv=np.linalg.inv(np.array(X.matrix_world)); X.data.vertices.foreach_set('co',(r@inv[:3,:3].T+inv[:3,3]).ravel()); X.data.update()
bpy.data.objects.remove(bm); bpy.context.view_layer.objects.active=arm; bpy.ops.object.mode_set(mode='EDIT'); Ai=arm.matrix_world.inverted()
for i,n in enumerate(os_): eb=arm.data.edit_bones[n]; m=eb.matrix.copy(); m.translation=Ai@Vector(JR[i]); eb.matrix=m
bpy.ops.object.mode_set(mode='OBJECT')
X.data.transform(X.matrix_world); X.matrix_world=Matrix.Identity(4); X.data.transform(Ai); X.parent=arm; X.matrix_parent_inverse=Matrix.Identity(4); X.name='corps'
X.vertex_groups.clear(); g=[X.vertex_groups.new(name=n) for n in os_]
for i in range(len(N)):
    for k in np.nonzero(N[i])[0]: g[k].add([i],float(N[i,k]),'REPLACE')
X.modifiers.new('s','ARMATURE').object=arm; X.data.polygons.foreach_set('use_smooth',[True]*len(X.data.polygons))
# matière : couleur et relief seulement, comme les autres personnages
mt=X.data.materials[0]; bs=[n for n in mt.node_tree.nodes if n.type=='BSDF_PRINCIPLED'][0]; nt=mt.node_tree
def img(s):
    if not s.is_linked: return None
    n=s.links[0].from_node
    while n.type!='TEX_IMAGE':
        l=[i for i in n.inputs if i.is_linked]
        if not l: return None
        n=l[0].links[0].from_node
    return n.image
ic,im=img(bs.inputs['Base Color']),img(bs.inputs['Normal'])
from PIL import Image as Pi
os.makedirs('/tmp/ch',exist_ok=True)
def ecris(i,f,t): w_,h_=i.size; a=np.array(i.pixels[:],np.float32).reshape(h_,w_,4)[::-1,:,:3]; Pi.fromarray(np.uint8(np.clip(a,0,1)*255+.5)).resize((t,t),Pi.LANCZOS).save(f)
ecris(ic,f'/tmp/ch/{NOM}_c.png',min(2048,ic.size[0]))
if im: ecris(im,f'/tmp/ch/{NOM}_n.png',min(1024,im.size[0]))
mt=bpy.data.materials.new('perso'); mt.use_nodes=True; nt=mt.node_tree; bs=nt.nodes['Principled BSDF']; a=nt.nodes.new('ShaderNodeTexImage'); a.image=bpy.data.images.load(f'/tmp/ch/{NOM}_c.png'); nt.links.new(a.outputs[0],bs.inputs['Base Color'])
if im: k=nt.nodes.new('ShaderNodeTexImage'); k.image=bpy.data.images.load(f'/tmp/ch/{NOM}_n.png'); k.image.colorspace_settings.name='Non-Color'; nm=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(k.outputs[0],nm.inputs[1]); nt.links.new(nm.outputs[0],bs.inputs['Normal'])
bs.inputs['Roughness'].default_value=.78; bs.inputs['Metallic'].default_value=0; X.data.materials.clear(); X.data.materials.append(mt)
for o in list(bpy.data.objects):
    if o not in (arm,X): bpy.data.objects.remove(o)
bpy.ops.export_scene.gltf(filepath=R+NOM+'.glb',export_animations=False,export_image_format='WEBP',export_image_quality=84,export_tangents=False)
print(NOM,len(xf),'triangles',os.path.getsize(R+NOM+'.glb')//1024,'Ko','%.0f s'%(time.time()-t0))
