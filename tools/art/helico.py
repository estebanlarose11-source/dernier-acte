"""L'hélicoptère (EC135) : retire les pilotes d'origine, allège, met à l'échelle (rotor de 10,2 m), avant vers +Z, sépare rotors et vitres.
python3 tools/art/helico.py <source.glb>  →  godot/assets/ville/helico/ec135.glb et ses images (rouge et blanc, gendarmerie, noir)"""
import bpy,sys,os,io,math
from mathutils import Matrix,Vector
src=os.path.abspath(sys.argv[1]); D=os.path.dirname(os.path.abspath(__file__))+'/../../godot/assets/ville/helico/'
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=src)
for a in list(bpy.data.actions): bpy.data.actions.remove(a)
M=[o for o in bpy.data.objects if o.type=='MESH']; E=0.1858
def mat(o): return o.data.materials[0].name if o.data.materials else ''
G=[o for o in M if mat(o).startswith('EC135')]
g=[o for o in G if 'Rotor_Mat' in mat(o)]; gr=max(g,key=lambda o:len(o.data.polygons)); pt=min(g,key=lambda o:len(o.data.polygons))
for o in G: w=o.matrix_world.copy(); o.parent=None; o.data=o.data.copy(); o.data.transform(w); o.matrix_world=Matrix()
for o in [o for o in bpy.data.objects if o not in G]: bpy.data.objects.remove(o)
def boite(o): P=[v.co for v in o.data.vertices]; return Vector([min(p[i] for p in P) for i in range(3)]),Vector([max(p[i] for p in P) for i in range(3)])
a,b=boite(gr); c=(a+b)/2; bas=min(boite(o)[0].z for o in G)
T=Matrix.Rotation(math.pi,4,'Z')@Matrix.Scale(E,4)@Matrix.Translation(Vector((-c.x,-c.y,-bas)))
for o in G: o.data.transform(T)
for o in G:
    n=mat(o); k={'EC135_CockpitButtons_Mat':0.16,'EC135_PilotSeat_Mat':0.22,'EC135_Body_Back_Mat':0.55,'EC135_Body_Outer_Mat':0.8}.get(n)
    if k: m=o.modifiers.new('d','DECIMATE'); m.ratio=k; bpy.context.view_layer.objects.active=o; bpy.ops.object.modifier_apply(modifier='d')
def joindre(L,n):
    bpy.ops.object.select_all(action='DESELECT')
    for o in L: o.select_set(True)
    bpy.context.view_layer.objects.active=L[0]; bpy.ops.object.join() if len(L)>1 else None; L[0].name=n; L[0].data.name=n; return L[0]
v=[o for o in G if 'Glass' in mat(o)]; reste=[o for o in G if o not in v+[gr,pt]]
P={'corps':joindre(reste,'corps'),'vitres':joindre(v,'vitres'),'rotor':gr,'anti':pt}; gr.name=gr.data.name='rotor'; pt.name=pt.data.name='anti'
for o in (gr,pt):
    a,b=boite(o); c=(a+b)/2
    if o==gr: c.x=c.y=0
    o.data.transform(Matrix.Translation(-c)); o.location=c
for m in bpy.data.materials:
    if m.name.startswith('EC135'):
        nt=m.node_tree; print(m.name,[(n.type,n.image.name) for n in nt.nodes if n.type=='TEX_IMAGE'])
for k,o in P.items(): a,b=boite(o); print(k,len(o.data.polygons),[round(x,2) for x in a],[round(x,2) for x in b],[round(x,2) for x in o.location],[m.name for m in o.data.materials])
bpy.ops.export_scene.gltf(filepath=D+'ec135.glb',export_format='GLB',export_image_format='WEBP',export_yup=True,export_animations=False)
print(os.path.getsize(D+'ec135.glb')/1e6)
# ───── les trois robes : on efface les inscriptions d'origine et on repeint
import json,struct,subprocess,numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
f=open(D+'ec135.glb','rb').read(); n=struct.unpack('<I',f[12:16])[0]; j=json.loads(f[20:20+n]); bb=f[28+n:]
def image(nom):
    m=[m for m in j['materials'] if m['name']==nom][0]; t=j['textures'][m['pbrMetallicRoughness']['baseColorTexture']['index']]; v=j['bufferViews'][j['images'][t['extensions']['EXT_texture_webp']['source']]['bufferView']]; o=v.get('byteOffset',0); return Image.open(io.BytesIO(bb[o:o+v['byteLength']])).convert('RGB')
ext=image('EC135_Body_Outer_Mat'); que=image('EC135_Body_Back_Mat'); J=(231,209,0)
d=ImageDraw.Draw(ext)
for q in [(236,100,350,196),(396,124,502,164),(424,164,480,204),(526,334,622,352),(546,414,654,442),(546,510,656,534),(530,597,626,612),(240,754,350,840),(424,748,480,800),(396,800,502,824)]: d.rectangle(q,fill=J)
for q in [[(578,190),(605,60),(690,95),(850,180),(905,215),(895,300),(850,338),(728,287),(700,245),(640,232)],[(566,800),(590,745),(690,695),(830,612),(925,705),(850,755),(740,815),(660,868),(600,865)]]: d.polygon(q,fill=J)
O=(255,59,0); d.polygon([(350,-1),(443,-1),(443,32),(350,42)],fill=O); d.rectangle((350,42,443,92),fill=J); d.polygon([(350,906),(443,916),(443,949),(350,938)],fill=O); d.rectangle((350,852,443,906),fill=J); d.rectangle((350,950,443,1010),fill=(0,0,0))
for x,y,r in [(94,152,22),(735,602,22)]:
    ImageDraw.Draw(que).ellipse((x-r,y-r,x+r,y+r),fill=J)
q=ImageDraw.Draw(que)
for r in [(738,205,792,262),(728,272,800,300),(412,344,462,396),(400,420,456,456)]: q.rectangle(r,fill=J)
for x,y in [(157,395),(672,850)]: q.ellipse((x-60,y-60,x+60,y+60),fill=(0,51,160))
def peint(im,base,bande):
    a=np.asarray(im).astype(float); s=a.max(2); sat=(s-a.min(2))/np.maximum(s,1); jaune=(sat>0.55)&(a[...,0]>1.02*a[...,1])&(a[...,1]>0.6*a[...,0]); rouge=(s>90)&(sat>0.6)&(a[...,1]<0.45*a[...,0]); bleu=(s>70)&(sat>0.5)&(a[...,2]>a[...,0]*1.4); o=a.copy()
    k=(s/231.0)[...,None]; o[jaune]=(np.array(base)*np.minimum(k,1.05))[jaune]; o[rouge]=(np.array(bande)*np.minimum(s/255.0,1)[...,None])[rouge]; o[bleu]=np.array(bande)*0.9; return Image.fromarray(np.clip(o,0,255).astype('uint8'))
P=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',150)
def mot(im,t,c,h):
    w=int(P.getlength(t))+20; m=Image.new('L',(w,190),0); ImageDraw.Draw(m).text((10,0),t,fill=255,font=P); m=m.crop(m.getbbox()); m=m.resize((int(m.width*h/m.height),h),Image.LANCZOS)
    for x,y,r,fl in [(742,196,-36,Image.FLIP_TOP_BOTTOM),(746,744,36,Image.FLIP_LEFT_RIGHT)]: g=m.transpose(fl).rotate(r,expand=True,resample=Image.BICUBIC); im.paste(c,(x-g.width//2,y-g.height//2),g)
for nom,base,bande,t,c,h in [('samu',(236,238,240),(196,18,24),'SAMU',(196,18,24),92),('gendarme',(24,44,92),(232,234,238),'GENDARMERIE',(236,238,242),52),('noir',(20,21,24),(186,140,58),'',None,1)]:
    e=peint(ext,base,bande)
    if t: mot(e,t,c,h)
    e.save(D+nom+'_corps.webp',quality=92); z=peint(que,base,bande); z.save(D+nom+'_queue.webp',quality=92)
    if '-v' in sys.argv: x=Image.new('RGB',(2048,1024)); x.paste(e,(0,0)); x.paste(z,(1024,0)); x.save('/tmp/he_%s.jpg'%nom)
