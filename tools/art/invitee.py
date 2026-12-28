# Donner le squelette du jeu à une personne bras tendus (T) : python3 -I tools/art/invitee.py <modele.glb> <reference.glb> <sortie.glb> <nom> cheville genou hanche epaule tete [sommets]
# Les cinq hauteurs se lisent sur le modèle, en mètres. Référence : godot/assets/persos/Rubis2.glb. Le modèle doit être adulte, habillé, et sa licence vérifiée.
import bpy,sys
import numpy as np
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
F,R,O,NOM=sys.argv[1:5]; H=[float(x) for x in sys.argv[5:10]]; NB=int(sys.argv[10]) if len(sys.argv)>10 else 14000
S=[.100,.499,.923,1.380,1.522]                      # les mêmes hauteurs sur le squelette du jeu
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=R)
A=next(o for o in bpy.data.objects if o.type=='ARMATURE'); C=bpy.data.objects['corps']
for o in list(bpy.data.objects):
    if o.name.startswith('Icosphere'): bpy.data.objects.remove(o)
for m in [m for m in C.modifiers if m.type!='ARMATURE']: C.modifiers.remove(m)
# la référence, bras à l'horizontale
bpy.context.view_layer.objects.active=A; aw=A.matrix_world.to_3x3().normalized()
for s,x in(('L',1),('R',-1)):
    for a,b in(('UpperArm','Forearm'),('Forearm','Hand')):
        bpy.context.view_layer.update(); p=A.pose.bones[f'Bip01 {s} {a}']; q=A.pose.bones[f'Bip01 {s} {b}']; d=(aw@(q.head-p.head)).normalized(); r=(aw.inverted()@d.rotation_difference(Vector((x,0,0))).to_matrix()@aw).to_4x4()
        p.matrix=Matrix.Translation(p.head)@r@Matrix.Translation(-p.head)@p.matrix
bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get(); e=C.evaluated_get(dg); me=e.to_mesh(); W=e.matrix_world
RV=np.array([W@v.co for v in me.vertices]); me.calc_loop_triangles(); RT=[tuple(t.vertices) for t in me.loop_triangles]; bvh=BVHTree.FromPolygons([Vector(v) for v in RV],RT)
names=[g.name for g in C.vertex_groups]; RW=np.zeros((len(RV),len(names)))
for v in C.data.vertices:
    for g in v.groups: RW[v.index,g.group]=g.weight
RW/=np.maximum(RW.sum(1,keepdims=True),1e-9)
AW=np.array(A.matrix_world); IA=np.linalg.inv(AW); M=np.array([AW@np.array(A.pose.bones[n].matrix)@np.linalg.inv(np.array(A.data.bones[n].matrix_local))@IA if n in A.pose.bones else np.eye(4) for n in names])
ep=[A.matrix_world@A.pose.bones[f'Bip01 L {n}'].head for n in('UpperArm','Forearm','Hand')]
# le modèle, en un seul morceau, allégé
avant=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=F); N=[o for o in bpy.data.objects if o not in avant and o.type=='MESH' and not o.name.startswith('Icosphere')]
for o in N: w=o.matrix_world.copy(); o.parent=None; o.data.transform(w); o.matrix_world=Matrix()
bpy.ops.object.select_all(action='DESELECT')
for o in N: o.select_set(True)
bpy.context.view_layer.objects.active=N[0]; bpy.ops.object.join(); P=bpy.context.object; P.name='invitee'
m=P.modifiers.new('w','WELD'); m.merge_threshold=.00002; bpy.ops.object.modifier_apply(modifier='w'); k=NB/len(P.data.vertices)
if k<1: m=P.modifiers.new('d','DECIMATE'); m.ratio=k; bpy.ops.object.modifier_apply(modifier='d')
V=np.array([v.co for v in P.data.vertices]); V[:,0]-=(V[:,0].max()+V[:,0].min())/2; V[:,2]-=V[:,2].min()
# mêmes hauteurs, puis même place en largeur et en profondeur, tranche par tranche
top=V[:,2].max(); V[:,2]=np.interp(V[:,2],[0]+H+[top],[0]+S+[S[4]+(top-H[4])*(S[3]-S[2])/(H[3]-H[2])])
Z=np.linspace(.10,1.50,57)
def coupe(Q,z,jambe):
    s=(abs(Q[:,2]-z)<.03)&(abs(Q[:,0])<.21); s&=(Q[:,0]>.004) if jambe else True; q=Q[s]
    return ((q[:,0].min()+q[:,0].max())/2,(q[:,1].min()+q[:,1].max())/2) if len(q)>5 else (0,0)
dx=[];dy=[]
for z in Z: a=coupe(RV,z,z<.80); b=coupe(V,z,z<.80); dx.append(a[0]-b[0] if z<.80 else 0); dy.append(a[1]-b[1])
l=lambda x:np.convolve(np.pad(x,3,'edge'),np.ones(7)/7,'valid'); dx,dy=l(np.array(dx)),l(np.array(dy)); z=V[:,2].copy(); cote=np.sign(V[:,0])*np.minimum(1,abs(V[:,0])/.03)
bras=np.clip((abs(V[:,0])-.13)/.06,0,1)*(z>1.2); V[:,0]+=np.interp(z,Z,dx)*cote; V[:,1]+=np.interp(z,Z,dy)*(1-bras)
B=(abs(V[:,0])>.24)&(z>1.2); b0=V[B&(abs(V[:,0])<.30)]; V[:,1]+=bras*(ep[0].y-b0[:,1].mean()); V[:,2]+=bras*(ep[0].z-b0[:,2].mean())
X=abs(V[B,0]); bout=X.max(); rb=abs(RV[RV[:,2]>1.2][:,0]).max(); V[B,0]=np.sign(V[B,0])*(.24+(X-.24)*(rb-.24)/(bout-.24))
# le poids de chaque os, lu sur la référence
W2=np.zeros((len(V),len(names)))
for i,v in enumerate(V):
    p,n,f,d=bvh.find_nearest(Vector(v)); T=RT[f]; D=np.array([1/max(1e-5,np.linalg.norm(RV[t]-np.array(p))) for t in T]); W2[i]=(RW[list(T)]*(D/D.sum())[:,None]).sum(0)
for j,n in enumerate(names):   # une jambe n'écoute pas l'autre, la tête tient d'un bloc
    if ' L ' in n: W2[V[:,0]<-.01,j]=0
    if ' R ' in n: W2[V[:,0]>.01,j]=0
t=np.clip((V[:,2]-1.50)/.05,0,1)*(abs(V[:,0])<.2); W2*=(1-t)[:,None]; W2[:,names.index('Bip01 Head')]+=t; W2/=np.maximum(W2.sum(1,keepdims=True),1e-9)
P.data.update(); ar=np.zeros((len(P.data.edges),2),int); P.data.edges.foreach_get('vertices',ar.reshape(-1)); 
for _ in range(4):
    s=np.zeros_like(W2); c=np.zeros(len(V)); np.add.at(s,ar[:,0],W2[ar[:,1]]); np.add.at(s,ar[:,1],W2[ar[:,0]]); np.add.at(c,ar[:,0],1); np.add.at(c,ar[:,1],1); W2=W2*.5+.5*s/np.maximum(c,1)[:,None]
o=np.argsort(-W2,1)[:,4:]; np.put_along_axis(W2,o,0,1); W2/=W2.sum(1,keepdims=True)
# rebaisser les bras : la pose de repos du jeu
K=np.linalg.inv(np.einsum('ij,jkl->ikl',W2,M)); V=np.einsum('ikl,il->ik',K,np.c_[V,np.ones(len(V))])[:,:3]
L=np.linalg.inv(np.array(C.matrix_world)); V=(np.c_[V,np.ones(len(V))]@L.T)[:,:3]
P.data.vertices.foreach_set('co',V.reshape(-1).astype(np.float32)); P.data.update()
if P.data.has_custom_normals: bpy.ops.mesh.customdata_custom_splitnormals_clear()
bpy.ops.object.shade_smooth()
for n in names: P.vertex_groups.new(name=n)
for i in range(len(V)):
    for j in np.nonzero(W2[i]>.002)[0]: P.vertex_groups[int(j)].add([i],float(W2[i,j]),'REPLACE')
for p in A.pose.bones: p.matrix_basis=Matrix()
par=C.parent; mi=C.matrix_parent_inverse.copy(); mb=C.matrix_basis.copy(); C.name='vieux'; bpy.data.objects.remove(C); P.parent=par; P.matrix_parent_inverse=mi; P.matrix_basis=mb; P.name='corps'; md=P.modifiers.new('a','ARMATURE'); md.object=A
for im in bpy.data.images:
    if im.size[0]>1024: im.scale(1024,1024)
for i,m in enumerate(P.data.materials): m.name=NOM if i==0 else f'{NOM}{i}'; m.use_backface_culling=False
bpy.ops.export_scene.gltf(filepath=O,export_format='GLB',export_animations=False,export_image_format='WEBP',export_image_quality=88,export_yup=True); print('sommets',len(V))
