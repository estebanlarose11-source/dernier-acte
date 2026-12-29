# Chapeaux et lunettes de la garde-robe (scripts/habits.gd) -> godot/assets/habits/tete.glb
# Origine = centre du visage (comme les masques), visage vers -y ici, donc +z dans le jeu. Matière « tissu » : reteinte par le jeu. Usage : python3 tools/art/chapeaux.py
import bpy,math,sys
import numpy as np
bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(n,c,r,m=0.,a=1.):
    x=bpy.data.materials.new(n); x.use_nodes=True; b=x.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(*c,1); b.inputs['Roughness'].default_value=r; b.inputs['Metallic'].default_value=m
    if a<1: b.inputs['Alpha'].default_value=a; x.blend_method='BLEND'
    return x
T=mat('tissu',(.8,.8,.8),.9); N=mat('bande',(.03,.03,.035),.7); F=mat('monture',(.02,.02,.025),.3); O=mat('dore',(.85,.62,.28),.25,1.); V=mat('verre',(.02,.022,.028),.06,.2,.88); C=mat('clair',(.35,.42,.46),.25,0.,.10)
def maille(n,P,Q,ms,idx=None,lisse=True,ep=0.):
    m=bpy.data.meshes.new(n); m.from_pydata([tuple(p) for p in P],[],Q); [m.materials.append(x) for x in ms]
    if idx is not None: m.polygons.foreach_set('material_index',idx)
    m.polygons.foreach_set('use_smooth',[lisse]*len(m.polygons)); m.update(); o=bpy.data.objects.new(n,m); bpy.context.scene.collection.objects.link(o)
    if ep: k=o.modifiers.new('e','SOLIDIFY'); k.thickness=ep; k.offset=1
    return o
def tour(rings,na=56,ferme=True):   # rings : liste de fonctions (a)->(x,y,z)
    P=[];Q=[]
    for r in rings: P+= [r(2*math.pi*i/na) for i in range(na)]
    for j in range(len(rings)-1):
        for i in range(na): k=(i+1)%na; Q.append((j*na+i,j*na+k,(j+1)*na+k,(j+1)*na+i))
    if ferme: P.append(np.mean(P[-na:],0)); Q+=[((len(rings)-1)*na+i,(len(rings)-1)*na+(i+1)%na,len(P)-1) for i in range(na)]
    return P,Q
# le crâne avec les cheveux : ellipse, centre un peu en arrière
RX,RA,RR,CY=.092,.104,.118,.022      # demi-largeur, avant, arrière, centre y
def ell(k,z,pl=0.):
    def f(a):
        s,c=math.sin(a),math.cos(a); return (RX*k*s, CY-(RA if c>0 else RR)*k*c, z+pl*c)
    return f
def joindre(n,L):
    bpy.ops.object.select_all(action='DESELECT'); dg=bpy.context.evaluated_depsgraph_get()
    for o in L:
        o.select_set(True); bpy.context.view_layer.objects.active=o
        for md in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=md.name) if len(o.modifiers) else None
    for o in L: o.select_set(True)
    bpy.context.view_layer.objects.active=L[0]; bpy.ops.object.join() if len(L)>1 else None; L[0].name=n; L[0].data.name=n; return L[0]
def dome(z0,z1,k0,n=11,plat=.0,pl=.0):
    R=[]
    for i in range(n):
        t=i/(n-1)*math.pi/2*.97; R.append(ell(k0*math.cos(t)**(.66 if plat else .82),z0+(z1-z0)*math.sin(t)**(1.),pl*math.cos(t)))
    return R
def visiere(z,lon,larg,cour,k,ep=.004):
    P=[];Q=[];na=26;nr=8
    for j in range(nr):
        u=j/(nr-1)
        for i in range(na):
            a=(-1+2*i/(na-1))*larg; x,y,_=ell(k,0)(a); w=math.cos(a/larg*math.pi/2)**.55; X=x*(1-.10*u); Y=y-lon*u*w; P.append((X,Y,z-.018*u*w-cour*(X/RX)**2*(.35+.65*u)))
    for j in range(nr-1):
        for i in range(na-1): Q.append((j*na+i,j*na+i+1,(j+1)*na+i+1,(j+1)*na+i))
    return maille('v',P,Q,[T],ep=ep)
def bouton(z,y=CY,r=.007): bpy.ops.mesh.primitive_uv_sphere_add(radius=r,location=(0,y,z),segments=14,ring_count=8); o=bpy.context.object; o.scale.z=.5; o.data.materials.append(T); o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons)); bpy.ops.object.transform_apply(); return o
Z=.066
# casquette : six pans, visière courbe
P,Q=tour(dome(Z-.006,.172,1.045,plat=1,pl=.014)); c=maille('c',P,Q,[T],ep=.003)
for v in c.data.vertices:            # les coutures des six pans
    a=math.atan2(v.co.x,-(v.co.y-CY)); d=abs((a/(math.pi/3)+.5)%1-.5); h=(v.co.z-Z)/.12; v.co.z-=.0025*max(0,1-d*14)*min(1,h*3)
P,Q=tour([ell(1.030,Z-.007,.014),ell(1.030,Z+.006,.014)],ferme=False); b=maille('b',P,Q,[T],ep=.003)
joindre('casquette',[c,b,visiere(Z+.011,.080,1.05,.014,1.05),bouton(.173)])
# bonnet à revers
R=dome(Z+.01,.184,1.045,pl=.016); P,Q=tour(R,na=168); c=maille('c',P,Q,[T],ep=.004)
P,Q=tour([ell(1.045,Z-.022,.016),ell(1.080,Z-.017,.016),ell(1.088,Z+.004,.016),ell(1.080,Z+.022,.016),ell(1.045,Z+.027,.016)],na=168,ferme=False); b=maille('b',P,Q,[T],ep=.003)
for o,n in ((c,.010),(b,.014)):
    for v in o.data.vertices: a=math.atan2(v.co.x,-(v.co.y-CY)); f=1+n*(abs(math.cos(a*21))-.6); v.co.x*=f; v.co.y=CY+(v.co.y-CY)*f
joindre('bonnet',[c,b])
# bob
P,Q=tour([ell(1.60,Z-.030,-.004),ell(1.52,Z-.024,-.003),ell(1.30,Z-.006),ell(1.09,Z+.010),ell(1.06,Z+.045),ell(1.00,Z+.085),ell(.95,Z+.100),ell(.6,Z+.106)]); c=maille('c',P,Q,[T],ep=.003); joindre('bob',[c])
# chapeau de feutre : bord relevé derrière, ruban, creux
R=[ell(1.75,Z+.004,-.016),ell(1.70,Z-.001,-.015),ell(1.40,Z-.004,-.010),ell(1.10,Z+.002),ell(1.06,Z+.012),ell(1.03,Z+.045),ell(.97,Z+.090),ell(.86,Z+.118),ell(.62,Z+.120),ell(.30,Z+.106)]; P,Q=tour(R); c=maille('c',P,Q,[T],ep=.003)
for v in c.data.vertices:
    if v.co.z>Z+.075 and v.co.y<CY: k=math.exp(-((abs(v.co.x)-.055)/.022)**2)*min(1,(v.co.z-Z-.075)/.04)*min(1,(CY-v.co.y)/.06); v.co.x*=1-.22*k; v.co.y+=.008*k
P,Q=tour([ell(1.085,Z+.007),ell(1.072,Z+.034)],ferme=False); b=maille('b',P,Q,[N],ep=.002); joindre('feutre',[c,b])
# béret
R=[ell(1.05,Z+.004),ell(1.06,Z+.016),ell(1.30,Z+.034),ell(1.40,Z+.050),ell(1.28,Z+.068),ell(.90,Z+.080),ell(.4,Z+.084)]; P,Q=tour(R); c=maille('c',P,Q,[T],ep=.003)
for v in c.data.vertices: h=max(0,v.co.z-Z-.02)/.06; v.co.x+=.020*h; v.co.z-=.45*max(0,v.co.x)*min(1,h)*.9
joindre('beret',[c])
# casque de chantier non : la tenue existe déjà. Bandana noué
P,Q=tour(dome(Z-.006,.180,1.045)); c=maille('c',P,Q,[T],ep=.002)
bpy.ops.mesh.primitive_uv_sphere_add(radius=.013,location=(0,CY+RR*1.06,Z),segments=12,ring_count=8); n=bpy.context.object; n.data.materials.append(T); L=[c,n]
for s in (-1,1): L.append(maille('q',[(0,CY+RR*1.06,Z),(s*.012,CY+RR*1.10,Z+.004),(s*.045,CY+RR*1.22,Z-.060),(s*.018,CY+RR*1.18,Z-.070)],[(0,1,2,3)],[T],ep=.002))
joindre('bandana',L)
# lunettes : verres devant les yeux, branches jusqu'aux oreilles. Les yeux : z = .032, x = ±.032, y = -.075
def lunettes(n,forme,mm,vv,ep,larg,haut,pont=.006,courbe=.10):
    L=[]
    for s in (-1,1):
        na=40; B=[]
        for i in range(na):
            a=2*math.pi*i/na; x,z=forme(math.cos(a),math.sin(a)); B.append((x*larg,z*haut))
        def pt(x,z,dy=0.): X=s*(.0325+x); return (X,-.092+courbe*0+4.6*(X*X)+dy+.10*max(0,-z)*0,.030+z)
        P=[pt(x,z) for x,z in B]+[pt(0,0)]; L.append(maille('v',P,[(i,(i+1)%na,na) for i in range(na)],[vv]))
        P=[];Q=[]
        for i in range(na):
            x,z=B[i]; l=math.hypot(x,z); nx,nz=x/l,z/l
            for (u,w) in ((0,-1),(1,-1),(1,1),(0,1)): P.append(pt(x+nx*ep*u,z+nz*ep*u,w*ep*.55))
        for i in range(na):
            for q in range(4): Q.append((i*4+q,i*4+(q+1)%4,((i+1)%na)*4+(q+1)%4,((i+1)%na)*4+q))
        L.append(maille('m',P,Q,[mm],lisse=False))
        x0=.0325+larg+ep*.6; y0=-.092+4.6*x0*x0; e=ep*.55; P=[];Q=[]; S=[(x0,y0,.036),(.080,-.040,.037),(.084,.018,.034),(.083,.046,.014)]
        for (x,y,z) in S: P+=[(s*(x-e),y,z-e*1.4),(s*(x+e),y,z-e*1.4),(s*(x+e),y,z+e*1.4),(s*(x-e),y,z+e*1.4)]
        for j in range(3):
            for q in range(4): Q.append((j*4+q,j*4+(q+1)%4,j*4+4+(q+1)%4,j*4+4+q))
        L.append(maille('b',P,Q,[mm],lisse=False))
    w=.0325-larg+.002; e=ep*.6; P=[];Q=[]
    for j in range(7):
        x=-w+2*w*j/6; y=-.094+4.6*x*x; z=.034+pont*(1-(x/w)**2); P+=[(x,y-e,z-e),(x,y+e,z-e),(x,y+e,z+e),(x,y-e,z+e)]
    for j in range(6):
        for q in range(4): Q.append((j*4+q,j*4+(q+1)%4,j*4+4+(q+1)%4,j*4+4+q))
    L.append(maille('p',P,Q,[mm],lisse=False)); joindre(n,L)
se=lambda e:(lambda c,s:(math.copysign(abs(c)**e,c),math.copysign(abs(s)**e,s)))
def avi(c,s): return (c*(1.-.10*max(0,-s))+.10*max(0,-s)*1, s*(1.0 if s>0 else 1.25)*(1-.0*c))
lunettes('soleil',se(.55),F,V,.0032,.0265,.0185); lunettes('aviateur',avi,O,V,.0013,.0275,.0200,.002); lunettes('rondes',se(1.),O,C,.0014,.0215,.0215); lunettes('vue',se(.5),F,C,.0026,.0255,.0165)
for o in bpy.context.scene.objects: o.select_set(True)
print([(o.name,len(o.data.polygons)) for o in bpy.context.scene.objects])
bpy.ops.export_scene.gltf(filepath='godot/assets/habits/tete.glb',export_format='GLB',export_yup=True,export_apply=True)
