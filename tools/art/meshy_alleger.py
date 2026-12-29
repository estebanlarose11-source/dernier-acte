# Personnage créé avec Meshy (1 million de triangles) -> modèle léger, prêt pour le squelette automatique.
# Usage : python3 meshy_alleger.py entree.glb sortie.glb [triangles]
import bpy,sys,time
e,s=sys.argv[1:3]; TRI=int(sys.argv[3]) if len(sys.argv)>3 else 14000; t0=time.time()
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=e)
M=[o for o in bpy.data.objects if o.type=='MESH']; bpy.ops.object.select_all(action='DESELECT')
for o in M: o.select_set(True)
o=bpy.context.view_layer.objects.active=M[0]
if len(M)>1: bpy.ops.object.join()
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.remove_doubles(threshold=1e-6); bpy.ops.object.mode_set(mode='OBJECT')
o.data.calc_loop_triangles(); n=len(o.data.loop_triangles)
# l'original garde ses couleurs ; une copie sans image est allégée, reçoit un nouveau dépliage, et on lui recuit couleur et relief (aucune couture visible)
H=o; o=H.copy(); o.data=H.data.copy(); bpy.context.collection.objects.link(o); bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
while o.data.uv_layers: o.data.uv_layers.remove(o.data.uv_layers[0])
for but in (TRI*6,TRI):                       # en deux fois : plus propre
    o.data.calc_loop_triangles(); m=o.modifiers.new('d','DECIMATE'); m.ratio=min(1,but/len(o.data.loop_triangles)); m.use_collapse_triangulate=True; bpy.ops.object.modifier_apply(modifier='d')
for p in o.data.polygons: p.use_smooth=True
for p in H.data.polygons: p.use_smooth=True
h=max(v.co.z for v in o.data.vertices)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.15,island_margin=0.0,area_weight=0.6,scale_to_bounds=False); bpy.ops.object.mode_set(mode='OBJECT')
uv=o.data.uv_layers.active.data                # le visage a droit à plus de points que le reste
for p in o.data.polygons:
    if p.center.z>h-0.30 and abs(p.center.x)<0.16:
        for l in p.loop_indices: uv[l].uv*=1.45
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT') if False else None; bpy.context.scene.tool_settings.use_uv_select_sync=True
bpy.ops.uv.pack_islands(margin=0.0018,rotate=True); bpy.ops.object.mode_set(mode='OBJECT')
mt=H.data.materials[0]; nt=mt.node_tree; bs=[k for k in nt.nodes if k.type=='BSDF_PRINCIPLED'][0]; src=bs.inputs['Base Color'].links[0].from_socket; out=[k for k in nt.nodes if k.type=='OUTPUT_MATERIAL'][0]
nw=bpy.data.materials.new('leger'); nw.use_nodes=True; o.data.materials.clear(); o.data.materials.append(nw); N=nw.node_tree; b2=N.nodes['Principled BSDF']
S=bpy.context.scene; S.render.engine='CYCLES'; S.cycles.device='CPU'; S.cycles.samples=1; S.render.threads_mode='FIXED'; S.render.threads=2; k=S.render.bake; k.use_selected_to_active=True; k.cage_extrusion=0.012; k.max_ray_distance=0.03; k.margin=12; k.margin_type='EXTEND'
bpy.ops.object.select_all(action='DESELECT'); H.select_set(True); o.select_set(True); bpy.context.view_layer.objects.active=o
def cuire(nom,t,typ):
    im=bpy.data.images.new(nom,t,t,float_buffer=False); im.colorspace_settings.name='sRGB' if typ=='EMIT' else 'Non-Color'; x=N.nodes.new('ShaderNodeTexImage'); x.image=im; N.nodes.active=x; bpy.ops.object.bake(type=typ); im.pack(); return x
r=cuire('n',1024,'NORMAL')
em=nt.nodes.new('ShaderNodeEmission'); nt.links.new(src,em.inputs[0]); nt.links.new(em.outputs[0],out.inputs['Surface']); c=cuire('c',2048,'EMIT')
N.links.new(c.outputs[0],b2.inputs['Base Color']); nm=N.nodes.new('ShaderNodeNormalMap'); N.links.new(r.outputs[0],nm.inputs[1]); N.links.new(nm.outputs[0],b2.inputs['Normal'])
bpy.data.objects.remove(H); o.data.calc_loop_triangles()
bpy.ops.export_scene.gltf(filepath=s,export_image_format='JPEG',export_image_quality=94)
print(n,'->',len(o.data.loop_triangles),'taille',[round(x,2) for x in o.dimensions],'%.0f s'%(time.time()-t0))
