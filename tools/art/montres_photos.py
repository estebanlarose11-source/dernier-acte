"""Les photos des montres pour les menus : chaque modèle fini, sur fond transparent.  python3 -W ignore tools/art/montres_photos.py [noms]"""
import bpy,sys,os,glob,numpy as np,mathutils as MU
from PIL import Image
R=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); E=R+'/godot/assets/montres/'; S=R+'/godot/assets/ui/montres/'; os.makedirs(S,exist_ok=True)
for n in sys.argv[1:] or [os.path.basename(f)[:-4] for f in sorted(glob.glob(E+'*.glb'))]:
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=E+n+'.glb'); s=bpy.context.scene; P=np.concatenate([np.array([o.matrix_world@v.co for v in o.data.vertices]) for o in s.objects if o.type=='MESH'])
    s.render.engine='CYCLES'; s.cycles.samples=40; s.cycles.use_denoising=False; s.render.resolution_x=s.render.resolution_y=440; s.render.film_transparent=True; s.view_settings.view_transform='Standard'
    W=bpy.data.worlds.new('w'); s.world=W; W.use_nodes=True; nt=W.node_tree; g=nt.nodes.new('ShaderNodeTexGradient'); t=nt.nodes.new('ShaderNodeTexCoord'); mp=nt.nodes.new('ShaderNodeMapping'); mp.inputs['Rotation'].default_value=(0,1.2,.6); r=nt.nodes.new('ShaderNodeValToRGB')
    r.color_ramp.elements[0].color=(.10,.11,.13,1); r.color_ramp.elements[1].color=(1.5,1.5,1.45,1); e=r.color_ramp.elements.new(.45); e.color=(.35,.36,.40,1); nt.links.new(t.outputs['Generated'],mp.inputs[0]); nt.links.new(mp.outputs[0],g.inputs[0]); nt.links.new(g.outputs[0],r.inputs[0]); nt.links.new(r.outputs[0],nt.nodes['Background'].inputs[0])
    c=MU.Vector((P.min(0)+P.max(0))/2); d=MU.Vector((.32,-1,.30)).normalized(); ra=float(np.linalg.norm(np.ptp(P,axis=0)))
    l=bpy.data.objects.new('l',bpy.data.lights.new('l','AREA')); l.data.energy=.9; l.data.size=.25; l.location=c+MU.Vector((-.2,-.35,.4)); l.rotation_euler=(c-l.location).to_track_quat('-Z','Y').to_euler(); s.collection.objects.link(l)
    cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; cam.data.clip_start=.001; cam.location=c+d*ra*2; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler()
    M=np.array(cam.rotation_euler.to_matrix().inverted()); q=(P-np.array(c))@M.T; cam.data.ortho_scale=float(max(np.abs(q[:,0]).max(),np.abs(q[:,1]).max())*2.08); f=f'/tmp/ph_{n}.png'; s.render.filepath=f; bpy.ops.render.render(write_still=True)
    Image.open(f).resize((300,300),Image.LANCZOS).save(S+n+'.webp',quality=88); os.remove(f); print('PHOTO',n,flush=True)
