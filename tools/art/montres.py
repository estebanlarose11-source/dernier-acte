#!/usr/bin/env python3
# Les montres de la collection : modèles de Sketchfab (CC-BY, auteurs dans assets/montres/credits.json) redressés (cadran vers +z, midi en haut), allégés, mis à la vraie taille.
# Usage : python3 -W ignore tools/art/montres.py <dossier des modèles> [montre…] [--vue]     (un sous-dossier par modèle : scene.gltf et fiche.json)
import bpy,sys,os,json,math,re,numpy as np,mathutils as MU
ICI=os.path.dirname(os.path.abspath(__file__)); SOR=os.path.join(ICI,'../../godot/assets/montres')
OR=((.83,.55,.22),1,.18); OR_B=((.80,.52,.21),1,.32); ACIER=((.76,.78,.80),1,.14); ACIER_B=((.60,.62,.65),1,.30); ROSE=((.86,.50,.33),1,.18); ROSE_B=((.82,.47,.31),1,.32); NOIR=((.012,.012,.014),0,.32); CUIR=((.10,.045,.022),0,.62)
# d : matière(s) du cadran (pour l'orientation), tour : degrés à ajouter, jette : ce qu'on enlève, m : matières changées, o : ne garder que ces objets / pas ceux-là
M={
 "batgirl":   dict(w="6b75cd3a",boite=True,tri=60000,L=.150),
 "royaloak_b":dict(w="6ddfa6dc",boite=True,tri=50000,L=.170),
 "royaloak":  dict(w="6ddfa6dc",d="Charcoal_tapisserie",tour=-157,loin=2.4,tri=26000,jette="Charcoal_cushion|Leather|Ebony|Forest|Anthracite|Gold-stamped|Polished_brass"),
 "daydate":   dict(w="9ad3e4c9",d="tablo_rolex$",tour=180,tri=26000),
 "submariner":dict(w="0fde5c5f",n=(1,-1,0),u=(0,0,1),tri=22000),
 "deepsea":   dict(w="453ab314",d="material_1$",tour=155,tri=26000),
 "calatrava": dict(w="511b5eae",n=(0,0,1),u=(0,1,0),tri=22000,cad=dict(f="rond",nom="PATEK PHILIPPE",sous="GENEVE",fond=(14,15,18),enc=(232,226,206))),
 "aquanaut":  dict(w="80bc4534",n=(0,-1,0),u=(0,0,1),tri=26000,jette="beris_logo"),
 "breitling": dict(w="b910729e",n=(1,0,0),u=(0,0,1),tri=22000),
 "seamaster": dict(w="14121584",d="0.003922",tour=-115,tri=20000,larg=.046,sangle=((.012,.02,.03),.022)),
 "deville":   dict(w="3e329a67",n=(0,0,1),u=(0,1,0),tri=60000,plie=.030),
 "offshore":  dict(w="2e53321a",n=(0,0,1),u=(-1,0,0),tri=26000,jette="^Logo"),
 "pilote":    dict(w="bcb4491b",n=(0,0,1),u=(0,1,0),tri=22000,plie=.030),
 "tank":      dict(w="e728294f",n=(0,-1,0),u=(0,0,1),tri=18000,larg=.034,m={".":CUIR},cad=dict(f="rect",nom="Cartier",fond=(240,236,224),enc=(20,20,24),romain=True,aig=(25,50,120),dx=-.0022,dz=.0165,lx=.0117,lz=.0140,boitier=OR)),
 "hublot":    dict(w="fb5263e1",n=(0,0,1),u=(0,1,0),tri=20000,larg=.050,plie=.030),
 "presence":  dict(w="20643c80",n=(1,0,0),u=(0,0,1),tri=16000,larg=.041,plie=.030),
 "trace":     dict(w="50f52cd6",n=(0,0,1),u=(0,1,0),tri=24000,larg=.048,plie=.030),
 "snowflake": dict(w="88a72f69",n=(0,0,1),u=(0,1,0),tri=44000,cad=dict(f="rond",nom="Grand Seiko",sous="SPRING DRIVE",fond=(222,230,238),enc=(30,45,85),neige=True)),
 "carrera":   dict(w="a9435729",n=(0,-1,0),u=(0,0,1),tri=26000,larg=.050),
}
# les mêmes, en d'autres métaux
OR=((1,.70,.30),1,.22); ROSE=((.95,.56,.38),1,.22); ACIER=((.74,.76,.79),1,.24); ORB=((.92,.62,.26),1,.42)
def autre(n,m,**k): d=dict(M[n]); d['m']={**d.get('m',{}),**m}; d.update(k); return d
M['royaloak_or']=autre('royaloak',{'stainless|connector|fastener':ROSE})
M['daydate_or']=autre('daydate',{'silver|metal|logo':OR,'brush':ORB})
M['calatrava_or']=autre('calatrava',{'^Material':OR})
M['offshore'].update(gomme=(.0085,.0035,.0110),gm='White|material_0|Silver|[Gg]old')
M['offshore_acier']=autre('offshore',{'[Gg]old':ACIER})
if 'cad' in M['snowflake']: M['snowflake_bleu']=autre('snowflake',{},cad={**M['snowflake']['cad'],'fond':(28,52,96),'enc':(226,232,240)})
if 'cad' in M['tank']: M['tank_acier']=autre('tank',{},cad={**M['tank']['cad'],'boitier':ACIER})
def charge(src,w):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f'{src}/{w}/scene.gltf')
    O=[o for o in bpy.data.objects if o.type=='MESH']
    for o in O: o.data=o.data.copy()
    bpy.ops.object.select_all(action='DESELECT')
    for o in O:
        W=o.matrix_world.copy(); o.parent=None; o.data.transform(W); o.matrix_world=MU.Matrix(); 
        if W.determinant()<0: o.data.flip_normals()
        for m in list(o.modifiers): o.modifiers.remove(m)
        o.select_set(True)
    bpy.context.view_layer.objects.active=O[0]; bpy.ops.object.join(); o=bpy.context.object
    for x in list(bpy.data.objects):
        if x!=o: bpy.data.objects.remove(x)
    return o
def verre(m):
    if m is None or not m.use_nodes: return False
    b=next((n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None)
    if b is None: return False
    a=b.inputs['Alpha']; t=b.inputs.get('Transmission Weight')
    return (not a.is_linked and a.default_value<.5) or (t is not None and t.default_value>.5) or bool(re.search(r'glass|verre|sapphire|cyclops',m.name,re.I))
def coupe(o,garde):   # garder les faces dont la matière passe
    import bmesh
    b=bmesh.new(); b.from_mesh(o.data); ok=[garde(m.material) for m in o.material_slots]; bmesh.ops.delete(b,geom=[f for f in b.faces if not ok[f.material_index]],context='FACES'); b.to_mesh(o.data); b.free()
def sommets(o,mats=None):
    me=o.data; V=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',V); V=V.reshape(-1,3)
    if mats is None: return V
    ok=[bool(re.search(mats,s.material.name)) for s in o.material_slots]; i=sorted({v for p in me.polygons if ok[p.material_index] for v in p.vertices}); return V[i]
def redresse(o,c):
    V=sommets(o); D=sommets(o,c['d']) if 'd' in c else V
    if 'loin' in c:   # ce qui traîne loin du cadran (charnières, fermoir de la boîte)
        import bmesh
        ce=D.mean(0); r=np.linalg.norm(np.ptp(D,axis=0))/2*c['loin']; b=bmesh.new(); b.from_mesh(o.data); bmesh.ops.delete(b,geom=[v for v in b.verts if np.linalg.norm(np.array(v.co)-ce)>r],context='VERTS'); b.to_mesh(o.data); b.free(); V=sommets(o); D=sommets(o,c['d'])
    if 'n' in c: n=np.array(c['n'],float)
    else: q=D-D.mean(0); n=np.linalg.eigh(q.T@q)[1][:,0]; n*=1 if (D.mean(0)-(V.min(0)+V.max(0))/2)@n>0 else -1
    n=n*c.get('s',1)/np.linalg.norm(n); u=np.array(c['u'],float) if 'u' in c else None
    if u is None:   # le bracelet : la largeur la plus petite
        a=np.cross(n,[0,0,1] if abs(n[2])<.8 else [1,0,0]); a/=np.linalg.norm(a); b=np.cross(n,a); best=None
        for t in np.linspace(0,np.pi,361)[:-1]:
            k=a*np.cos(t)+b*np.sin(t); w=np.ptp(np.percentile(V@k,[2,98])); 
            if best is None or w<best[0]: best=(w,k)
        u=np.cross(n,best[1])
    u=u-n*(u@n); u/=np.linalg.norm(u); t=math.radians(c.get('tour',0)); u=u*math.cos(t)+np.cross(n,u)*math.sin(t)
    x=np.cross(u,n); R=MU.Matrix([list(x),list(-n),list(u)]).to_4x4(); o.data.transform(R); return o
def tailler(o,L=None,larg=None):
    V=sommets(o); lo,hi=V.min(0),V.max(0); k=(L/max(hi-lo)) if L else larg/(np.percentile(V[:,0],99.5)-np.percentile(V[:,0],.5)); o.data.transform(MU.Matrix.Translation(MU.Vector(-(lo+hi)/2))); o.data.transform(MU.Matrix.Scale(k,4))
def plier(o,R):   # un bracelet à plat, refermé en boucle
    import bmesh
    b=bmesh.new(); b.from_mesh(o.data)
    for i in range(60):
        z=.0225+i*.0025
        for g in (1,-1):
            if any(v.co.z*g>z for v in b.verts): bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=(0,0,z*g),plane_no=(0,0,1))
    b.to_mesh(o.data); b.free(); V=sommets(o); z=V[:,2]; z0=.021; s=np.maximum(np.abs(z)-z0,0); a=s/R; h=V[:,1]; y0=np.median(h[s>0]) if (s>0).any() else 0; t=h-y0; m=s>0
    V[m,1]=y0+R-(R-t[m])*np.cos(a[m])+0; V[m,2]=np.sign(z[m])*(z0+(R-t[m])*np.sin(a[m])*1.0); o.data.vertices.foreach_set('co',V.ravel()); o.data.update()
def sangler(o,coul,l):   # une boucle de caoutchouc pour une montre livrée sans bracelet
    P=[]; F=[]; n=40; S=[(-.5,0),(-.46,.0016),(.46,.0016),(.5,0),(.46,-.0012),(-.46,-.0012)]; k=len(S)
    for i in range(n+1):
        a=math.pi*i/n; c=(.0215*math.cos(a)*(1+.32*math.sin(a)),.052*math.sin(a)+.001); d=np.array([-math.sin(a)*.03,.052*math.cos(a)]); d/=np.linalg.norm(d); q=np.array([d[1],-d[0]])
        for x,h in S: P.append((x*l*(1-.18*math.sin(a)),c[1]-q[0]*h*-1 if False else c[1]+q[1]*-h,c[0]+q[0]*-h))
    for i in range(n):
        for j in range(k): F.append((i*k+j,i*k+(j+1)%k,(i+1)*k+(j+1)%k,(i+1)*k+j))
    me=bpy.data.meshes.new('s'); me.from_pydata(P,[],F); q=bpy.data.objects.new('s',me); bpy.context.collection.objects.link(q); m=bpy.data.materials.new('sangle'); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(*coul,1); b.inputs['Roughness'].default_value=.55; me.materials.append(m)
    bpy.ops.object.select_all(action='DESELECT'); q.select_set(True); o.select_set(True); bpy.context.view_layer.objects.active=q; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.normals_make_consistent(); bpy.ops.object.mode_set(mode='OBJECT'); bpy.context.view_layer.objects.active=o; bpy.ops.object.join()
def cadran(o,q,nom):   # un cadran dessiné ici, posé juste au-dessus de celui du modèle (les aiguilles d'origine restent devant)
    from PIL import Image,ImageDraw,ImageFont,ImageFilter
    import random; random.seed(4); N=1024; V=sommets(o); dg=bpy.context.evaluated_depsgraph_get(); dg.update(); e=o.evaluated_get(dg); haut=V[:,1].min()-.05
    def y(x,z): h=e.ray_cast(MU.Vector((x,haut,z)),MU.Vector((0,1,0))); return h[1].y if h[0] else None
    rect=q['f']=='rect'; dx,dz=q.get('dx',0),q.get('dz',0); y_=y; y=lambda x,z: y_(x+dx,z+dz); L=sorted(k for k in (y(r*math.cos(a),r*math.sin(a)) for r in (.006,.009,.012) for a in np.linspace(.1,6.2,23)) if k is not None); y0=float(np.median(L))
    r=.004
    while r<.022 and (lambda k:k is not None and abs(k-y0)<.0009)(np.median([y(r*math.cos(a),r*math.sin(a)) or 9 for a in np.linspace(0,6.2,15)])): r+=.0003
    r-=.0004; F=lambda t,g=False: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSerif%s.ttf'%('-Bold' if g else ''),t)
    im=Image.new('RGB',(N,N),q['fond']); d=ImageDraw.Draw(im); c=N/2; E=tuple(q['enc'])
    if q.get('neige'):
        for i in range(5200): x,z=random.randrange(N),random.randrange(N); k=random.randint(-9,9); f=tuple(max(0,min(255,v+k)) for v in q['fond']); w=random.randint(8,34); d.line((x,z,x+w,z+random.randint(-7,7)),fill=f,width=random.randint(2,6))
        im=im.filter(ImageFilter.GaussianBlur(1.4)); d=ImageDraw.Draw(im)
    for i in range(60):
        a=i*math.pi/30; u=(math.sin(a),-math.cos(a)); k=1/max(abs(u[0]),abs(u[1])) if rect else 1; R=c*.94*k
        if rect: d.line((c+u[0]*R*.70,c+u[1]*R*.70,c+u[0]*R*.74,c+u[1]*R*.74),fill=E,width=4)
        elif i%5: d.line((c+u[0]*R*.95,c+u[1]*R*.95,c+u[0]*R,c+u[1]*R),fill=E,width=4)
        if i%5==0:
            if q.get('romain'):
                t=['XII','I','II','III','IIII','V','VI','VII','VIII','IX','X','XI'][i//5]; f=F(86,True); b=d.textbbox((0,0),t,font=f); d.text((c+u[0]*R*.85-(b[0]+b[2])/2,c+u[1]*R*.85-(b[1]+b[3])/2),t,font=f,fill=E)
            else:
                w=26 if i%15==0 else 17; p=(-u[1],u[0]); d.polygon([(c+u[0]*R*g+p[0]*w*s/2,c+u[1]*R*g+p[1]*w*s/2) for g,s in ((.74,.7),(.74,-.7),(.93,-1),(.93,1))],fill=E)
    for t,z,g,b_ in ((q['nom'],.30,54 if len(q['nom'])<12 else 44,True),(q.get('sous',''),.645,28,False),('SWISS MADE' if 'Seiko' not in q['nom'] else 'JAPAN',.80,18,False)):
        if t: f=F(g,b_); b=d.textbbox((0,0),t,font=f); d.text((c-(b[0]+b[2])/2,N*z),t,font=f,fill=E)
    if 'aig' in q:
        for a,l,w in ((-math.pi/3,.44,26),(math.pi/3,.62,18)): u=(math.sin(a),-math.cos(a)); p=(-u[1],u[0]); d.polygon([(c-u[0]*40,c-u[1]*40),(c+p[0]*w,c+p[1]*w),(c+u[0]*c*l,c+u[1]*c*l),(c-p[0]*w,c-p[1]*w)],fill=q['aig'])
        d.ellipse((c-20,c-20,c+20,c+20),fill=q['aig'])
    f=f'/tmp/mo/cad_{nom}.png'; im.save(f); m=bpy.data.materials.new('cadran_'+nom); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; ti=nt.nodes.new('ShaderNodeTexImage'); ti.image=bpy.data.images.load(f); nt.links.new(ti.outputs[0],b.inputs['Base Color']); b.inputs['Roughness'].default_value=.28; b.inputs['Metallic'].default_value=.15
    if rect: yb,yh=y(0,-.011) or y0,y(0,.011) or y0
    if 'boitier' in q:   # un modèle d'une seule matière : la boîte en métal, le bracelet en cuir
        g=bpy.data.materials.new('boitier'); g.use_nodes=True; b2=g.node_tree.nodes['Principled BSDF']; (rgb,mt,ro)=q['boitier']; b2.inputs['Base Color'].default_value=(*rgb,1); b2.inputs['Metallic'].default_value=mt; b2.inputs['Roughness'].default_value=ro; o.data.materials.append(g); j=len(o.data.materials)-1
        for p in o.data.polygons:
            k=p.center
            if abs(k.z-dz)<(.0188 if abs(k.x-dx)>.0100 else .0149) and k.y<y0+.0095: p.material_index=j
    me=bpy.data.meshes.new('c'); n=48
    if rect: X=q.get('lx',.0118); Z=q.get('lz',.0152); P=[(dx+a*X,(yb+yh)/2+b_*(yh-yb)/2*Z/.011-.0004,dz+b_*Z) for a,b_ in ((-1,-1),(1,-1),(1,1),(-1,1))]; U=[(0,0),(1,0),(1,1),(0,1)]
    else: P=[(r*math.cos(a),y0-.0002,r*math.sin(a)) for a in np.linspace(0,2*math.pi,n+1)[:-1]]; U=[(.5+x/r/2,.5+z/r/2) for x,_,z in P]
    me.from_pydata(P,[],[tuple(range(len(P)))]); uv=me.uv_layers.new(name=o.data.uv_layers[0].name if o.data.uv_layers else 'UVMap')
    for l in me.loops: uv.data[l.index].uv=U[l.vertex_index]
    me.materials.append(m); k=bpy.data.objects.new('c',me); bpy.context.collection.objects.link(k); bpy.ops.object.select_all(action='DESELECT'); k.select_set(True); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.join(); print('  cadran',nom,'rayon',round(r,4),'y',round(y0,4))
def allege(o,tri):
    bpy.context.view_layer.objects.active=o; m=o.modifiers.new('t','TRIANGULATE'); bpy.ops.object.modifier_apply(modifier='t'); n=len(o.data.polygons)
    if n>tri: m=o.modifiers.new('d','DECIMATE'); m.ratio=tri/n; bpy.ops.object.modifier_apply(modifier='d')
    return n,len(o.data.polygons)
def matieres(o,c):
    for s in o.material_slots:
        m=s.material
        if m is None: continue
        b=next((n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None) if m.use_nodes else None
        if b is None: continue
        for k,(rgb,me,ro) in c.get('m',{}).items():
            if re.search(k,m.name):
                for x,v in (('Base Color',(*rgb,1)),('Metallic',me),('Roughness',ro)):
                    for l in list(b.inputs[x].links): m.node_tree.links.remove(l)
                    b.inputs[x].default_value=v
        m.use_backface_culling=False
    from PIL import Image
    for i in list(bpy.data.images):   # chaque image relue puis réécrite en PNG ordinaire : certaines ne se laissent pas emballer telles quelles
        if i.size[0]==0: continue
        w,h=i.size; A=np.empty(w*h*4,np.float32); i.pixels.foreach_get(A); im=Image.fromarray((np.clip(A.reshape(h,w,4)[::-1],0,1)*255).astype(np.uint8)); mx=c.get('img',1024)
        if max(w,h)>mx: im=im.resize((max(1,w*mx//max(w,h)),max(1,h*mx//max(w,h))),Image.LANCZOS)
        if im.getchannel('A').getextrema()[0]>250: im=im.convert('RGB')
        f=f'/tmp/mo/tx_{os.getpid()}_{abs(hash(i.name))}.png'; im.save(f); n=bpy.data.images.load(f); n.colorspace_settings.name=i.colorspace_settings.name; i.user_remap(n); n.pack(); os.remove(f)
def vue(o,nom):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=24; s.render.resolution_x=s.render.resolution_y=360; W=bpy.data.worlds.new('w'); s.world=W; W.use_nodes=True; nt=W.node_tree; g=nt.nodes.new('ShaderNodeTexGradient'); t=nt.nodes.new('ShaderNodeTexCoord'); r=nt.nodes.new('ShaderNodeValToRGB'); mp=nt.nodes.new('ShaderNodeMapping'); mp.inputs['Rotation'].default_value=(0,math.pi/2,.4); nt.links.new(t.outputs['Generated'],mp.inputs[0]); nt.links.new(mp.outputs[0],g.inputs[0]); nt.links.new(g.outputs[0],r.inputs[0]); nt.links.new(r.outputs[0],nt.nodes['Background'].inputs[0]); e=r.color_ramp.elements; e[0].color=(.05,.05,.06,1); e[1].color=(1.6,1.6,1.65,1)
    P=sommets(o); c=MU.Vector((P.min(0)+P.max(0))/2); r=float(np.linalg.norm(np.ptp(P,axis=0)))/2; cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=r*1.5; cam.data.clip_start=1e-4
    for i,d in enumerate([(0,-1,0),(.7,-1,.55)]): d=MU.Vector(d).normalized(); cam.location=c+d*r*3; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); s.render.filepath=f'/tmp/mo/s/{nom}_{i}.png'; bpy.ops.render.render(write_still=True)
def fait(src,nom,voir):
    c=M[nom]; o=charge(src,c['w'])
    if not c.get('boite'): coupe(o,lambda m: not verre(m) and not ('jette' in c and re.search(c['jette'],m.name)))
    else: coupe(o,lambda m: not verre(m))
    n=allege(o,c['tri'])
    if c.get('boite'): tailler(o,L=c['L'])
    else:
        redresse(o,c); tailler(o,larg=c.get('larg',.042))
        if 'plie' in c: plier(o,c['plie'])
        if 'sangle' in c: sangler(o,*c['sangle'])
        if 'plie' in c or 'sangle' in c: V=sommets(o); o.data.transform(MU.Matrix.Translation(MU.Vector(-(V.min(0)+V.max(0))/2)))
    matieres(o,c)
    if 'gomme' in c:   # un nom qui n'est pas celui de la montre
        import bmesh
        x,za,zb=c['gomme']; b=bmesh.new(); b.from_mesh(o.data); ix={i for i,k in enumerate(o.material_slots) if k.material and re.search(c['gm'],k.material.name)}; F=[f for f in b.faces if f.material_index in ix and abs(f.calc_center_median().x)<x and za<f.calc_center_median().z<zb]; print('  gomme',len(F)); bmesh.ops.delete(b,geom=F,context='FACES'); b.to_mesh(o.data); b.free()
    if 'cad' in c: cadran(o,c['cad'],nom)
    bpy.ops.object.material_slot_remove_unused(); print('MONTRE',nom,n,len(o.material_slots),[round(x,3) for x in o.dimensions],flush=True)
    if voir: vue(o,nom)
    else:
        bpy.ops.object.shade_auto_smooth(angle=math.radians(40)) if hasattr(bpy.ops.object,'shade_auto_smooth') else None
        o.name=nom; bpy.ops.export_scene.gltf(filepath=f'{SOR}/{nom}.glb',export_format='GLB',export_image_format='WEBP',export_image_quality=88,use_selection=False,export_cameras=False,export_lights=False,export_apply=True)
if __name__=='__main__':
    a=[x for x in sys.argv[2:] if not x.startswith('--')] or list(M); os.makedirs(SOR,exist_ok=True)
    for n in a: fait(sys.argv[1],n,'--vue' in sys.argv)
