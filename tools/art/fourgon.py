# Le fourgon blindé, modélisé ici de A à Z (mètres ; x gauche, y haut, z avant, comme dans le jeu) -> assets/ville/autos/fourgon.glb
# Une carrosserie creuse, deux portes arrière qui s'ouvrent (porte_g, porte_d) et l'argent à l'intérieur (butin). Les roues viennent de l'ambulance.
# Lancer depuis la racine : python3 -W ignore tools/art/fourgon.py
import bpy,bmesh,math,json,struct,numpy as np
from mathutils import Vector,Matrix
bpy.ops.wm.read_factory_settings(use_empty=True); col=bpy.context.scene.collection
# couleur, code de matière dans l'alpha : 1 peinture, .8 mat, .6 chrome, .4 vitre, .2 phare, 0 feu arrière
M={'gris':((.70,.715,.735),1),'bleu':((.075,.12,.22),1),'jaune':((.93,.66,.10),1),'noir':((.10,.10,.11),.8),'pneu':((.05,.05,.055),.8),'acier':((.62,.64,.66),.6),'sombre':((.27,.28,.30),.8),'dedans':((.42,.43,.44),.8),
   'vitre':((.03,.04,.05),.4),'phare':((1,1,1),.2),'feu':((.5,.02,.02),0),'orange':((.95,.42,.04),.8),'blanc':((.93,.93,.92),.8),'encre':((.09,.13,.23),.8),'toile':((.24,.25,.22),.8),'sac':((.55,.47,.33),.8),'caisse':((.12,.20,.34),.8),'billet':((.52,.62,.50),.8),'bande':((.88,.84,.72),.8),'rouge':((.70,.08,.06),.8)}
for k in M: bpy.data.materials.new(k)
cur=[]
def pose(bm,m,mat=None,bev=0,seg=2):
    if bev: bmesh.ops.bevel(bm,geom=bm.edges[:],offset=bev,segments=seg,affect='EDGES',profile=.6)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]); me=bpy.data.meshes.new('m'); bm.to_mesh(me); bm.free(); me.materials.append(bpy.data.materials[m]); o=bpy.data.objects.new('p',me); col.objects.link(o)
    if mat: me.transform(mat)
    cur.append(o); return o
def cu(m,sx,sy,sz,x,y,z,bev=.01,rx=0,ry=0,rz=0,seg=2):
    b=bmesh.new(); bmesh.ops.create_cube(b,size=1); bmesh.ops.scale(b,vec=(sx,sy,sz),verts=b.verts)
    return pose(b,m,Matrix.Translation((x,y,z))@Matrix.Rotation(ry,4,'Y')@Matrix.Rotation(rx,4,'X')@Matrix.Rotation(rz,4,'Z'),min(bev,min(sx,sy,sz)*.45),seg)
def cy(m,r,h,x,y,z,ax='y',n=20,r2=None,bev=0):
    b=bmesh.new(); bmesh.ops.create_cone(b,cap_ends=True,segments=n,radius1=r,radius2=r if r2 is None else r2,depth=h); R={'z':Matrix(),'x':Matrix.Rotation(math.pi/2,4,'Y'),'y':Matrix.Rotation(-math.pi/2,4,'X')}[ax]; return pose(b,m,Matrix.Translation((x,y,z))@R,bev)
def loft(m,S,bev=0,seg=3):      # S : tranches, chacune la même suite de points
    b=bmesh.new(); V=[[b.verts.new(p) for p in s] for s in S]; n=len(S[0])
    for i in range(len(S)-1):
        for j in range(n): b.faces.new((V[i][j],V[i][(j+1)%n],V[i+1][(j+1)%n],V[i+1][j]))
    b.faces.new(V[0]); b.faces.new(V[-1][::-1]); return pose(b,m,None,bev,seg)
def percer(o,*T):
    for t in T:
        cur.remove(t); d=o.modifiers.new('b','BOOLEAN'); d.object=t; d.operation='DIFFERENCE'; d.solver='EXACT'; bpy.context.view_layer.objects.active=o; bpy.ops.object.modifier_apply(modifier='b'); bpy.data.objects.remove(t)
def texte(m,t,h,x,y,z,cote,e=.004,gras=.0):      # cote : g (x+), d (x-), r arrière, a avant
    c=bpy.data.curves.new('t','FONT'); c.body=t; c.size=h; c.align_x='CENTER'; c.align_y='CENTER'; c.extrude=e; c.offset=gras; c.resolution_u=3; o=bpy.data.objects.new('t',c); col.objects.link(o); bpy.context.view_layer.update(); me=bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(o)
    X,N={'g':((0,0,-1),(1,0,0)),'d':((0,0,1),(-1,0,0)),'r':((-1,0,0),(0,0,-1)),'a':((1,0,0),(0,0,1))}[cote]; R=Matrix((X,(0,1,0),N)).transposed().to_4x4(); me.transform(Matrix.Translation((x,y,z))@R); me.materials.clear(); me.materials.append(bpy.data.materials[m]); q=bpy.data.objects.new('p',me); col.objects.link(q); cur.append(q)
def ecu(m,h,x,y,z,cote,e):       # le blason de la société
    P=[(-.42,.5),(0,.42),(.42,.5),(.42,.0),(.30,-.28),(0,-.55),(-.30,-.28),(-.42,0)]; b=bmesh.new(); f=[b.verts.new((p[0]*h,p[1]*h,k)) for k in(0,e) for p in P]; n=len(P)
    b.faces.new(f[:n]); b.faces.new(f[n:]); [b.faces.new((f[i],f[(i+1)%n],f[n+(i+1)%n],f[n+i])) for i in range(n)]
    X,N={'g':((0,0,-1),(1,0,0)),'d':((0,0,1),(-1,0,0)),'r':((-1,0,0),(0,0,-1)),'a':((1,0,0),(0,0,1))}[cote]; pose(b,m,Matrix.Translation((x,y,z))@Matrix((X,(0,1,0),N)).transposed().to_4x4())
def fini(n,origine=(0,0,0)):
    global cur
    for o in bpy.data.objects: o.select_set(False)
    for o in cur: o.select_set(True)
    bpy.context.view_layer.objects.active=cur[0]; bpy.ops.object.join(); o=bpy.context.object; o.name=n; o.data.transform(Matrix.Translation(-Vector(origine))); o['ici']=origine; cur=[]
    for p in o.data.polygons: p.use_smooth=True
    o.data.set_sharp_from_angle(angle=math.radians(32)); w=o.modifiers.new('w','WEIGHTED_NORMAL'); w.keep_sharp=True; bpy.ops.object.modifier_apply(modifier='w'); return o
AR=.385; ZR=-1.72; ZA=2.02; L=1.04; H0,H1=.62,2.72; Z0,Z1=-3.0,.98
passages=lambda:[cy('noir',.49,3,0,AR+.02,z,'x',40) for z in(ZR,ZA)]
# ── la caisse blindée, creuse
b=cu('gris',2*L,H1-H0,Z1-Z0,0,(H0+H1)/2,(Z0+Z1)/2,.075,seg=4); percer(b,cu('dedans',1.84,1.80,3.9,0,1.72,-1.27,0),*passages())
cu('dedans',1.86,.03,3.62,0,.835,-1.18,0); cu('dedans',.02,1.76,3.60,.915,1.72,-1.18,0); cu('dedans',.02,1.76,3.60,-.915,1.72,-1.18,0); cu('dedans',1.84,1.76,.02,0,1.72,.64,0); cu('blanc',1.84,.02,3.6,0,2.60,-1.18,0); cu('phare',.12,.012,1.2,0,2.588,-1.2,0)
# ── la cabine : un capot court et un pare-brise raide
Pf=[(.99,.50),(3.02,.50),(3.06,.74),(3.05,.98),(2.98,1.16),(2.42,1.40),(1.72,2.33),(1.52,2.46),(.99,2.50)]
def larg(y): return .985 if y<1.35 else .985-(y-1.35)*.115
c=loft('gris',[[(s*larg(y)*k,y,z-(.10*(1-k)/.12 if z>2.9 else 0)) for z,y in Pf] for s,k in((-1,.88),(-1,1),(1,1),(1,.88))][0:4],.035,3); percer(c,*passages())
# vitres épaisses, avec leur cadre boulonné
def vitre(P,ep=.02,cadre=.045,m='vitre',N=None):
    P=[Vector(p) for p in P]; n=N or (P[1]-P[0]).cross(P[2]-P[1]).normalized(); ce=sum(P,Vector())/len(P)
    for f,mm,e in((1,'noir',ep*.6),(1-cadre,m,ep)):
        Q=[ce+(p-ce)*f for p in P]; Q=[p+(ce-p).normalized()*(0 if f==1 else cadre*.5) for p in Q]; b=bmesh.new(); v=[b.verts.new(p-n*.02) for p in Q]+[b.verts.new(p+n*e) for p in Q]; k=len(P); b.faces.new(v[:k]); b.faces.new(v[k:]); [b.faces.new((v[i],v[(i+1)%k],v[k+(i+1)%k],v[k+i])) for i in range(k)]; pose(b,mm)
def pb(y): return 2.42+(1.40-y)*(.70/.93)
vitre([(.86,1.45,pb(1.45)),(.78,2.24,pb(2.24)),(-.78,2.24,pb(2.24)),(-.86,1.45,pb(1.45))],.022,.03,N=Vector((0,.70,.93)).normalized()); cu('noir',.05,1.0,.03,0,1.845,pb(1.845)+.012,.004,rx=-math.atan2(.70,.93))
for s in(-1,1):
    x=lambda y:s*(larg(y)+.004); vitre([(x(1.46),1.46,2.20),(x(2.10),2.10,1.74),(x(2.18),2.18,1.22),(x(1.46),1.46,1.22)],.016,.05,N=Vector((s,.115,0)).normalized())
    # portière : le joint, la poignée, les charnières, le marchepied, la fente de tir
    for z,y,sy,sz in((1.14,1.38,1.62,.014),(2.30,1.02,.78,.014)): cu('noir',.012,sy,sz,s*.984,y if z>2 else 1.42,z,0)
    cu('noir',.012,.014,1.16,s*.985,.66,1.72,0); cu('noir',.04,.05,.20,s*1.0,1.27,1.30,.012); cu('acier',.03,.09,.05,s*.995,1.28,2.27,.008); cu('acier',.03,.09,.05,s*.995,.86,2.27,.008); cu('noir',.20,.05,.80,s*.99,.45,1.35,.015); cy('acier',.05,.03,s*.995,1.06,1.45,'x',16,bev=.006); cy('noir',.028,.04,s*.996,1.06,1.45,'x',12)
    cu('noir',.10,.36,.20,s*1.19,1.70,2.12,.035); cu('vitre',.08,.30,.02,s*1.19,1.70,2.018,.004); cu('noir',.20,.035,.04,s*1.08,1.60,2.13,.01); cu('noir',.20,.035,.04,s*1.08,1.80,2.10,.01)
    # phares, clignotants, feux
    cu('phare',.33,.17,.10,s*.72,1.0,3.01,.035,rx=-.12); cu('noir',.38,.22,.06,s*.72,1.0,2.995,.04,rx=-.12); cu('orange',.07,.14,.09,s*.93,1.0,2.95,.02); cu('phare',.16,.07,.04,s*.70,.62,3.085,.02)
    for y,m in((1.12,'feu'),(.98,'orange'),(.86,'feu')): cu(m,.075,.12,.05,s*.985,y,-3.0,.015)
    cu('noir',.10,.46,.045,s*.985,.99,-2.99,.012)
    # jantes des passages de roue, bavettes, réservoir
    for z in(ZR,ZA):
        X=s*(L+.002 if z<0 else .987); b=bmesh.new(); n=26; V=[]
        for i in range(n+1):
            a=math.pi*(-.06+1.12*i/n); V.append([b.verts.new((X+dx*s,AR+.02+r*math.sin(a),z+r*math.cos(a))) for r,dx in((.48,-.05),(.48,.025),(.545,.018),(.545,-.05))])
        for i in range(n): [b.faces.new((V[i][k],V[i][(k+1)%4],V[i+1][(k+1)%4],V[i+1][k])) for k in range(4)]
        pose(b,'noir'); cu('noir',.30,.36,.012,s*.86,.36,z-.56,.003)
    cu('sombre',.34,.36,1.1,s*.80,.46,-.35,.05); cu('acier',.03,.03,1.75,s*1.045,.60,-.32,.01)
    # nervures et rivets des flancs, bande jaune, bande bleue
    for z in(-2.88,-1.02,.84): cu('gris',.03,1.86,.07,s*(L+.006),1.70,z,.010)
    for z in(-2.88,-1.02,.84):
        for k in range(10): cy('acier',.011,.014,s*(L+.026),.86+k*.187,z,'x',8)
    cu('gris',.03,.07,3.80,s*(L+.006),2.58,-1.02,.010)
    cote='g' if s>0 else 'd'; x=s*(L+.004)
    for z,w in((-1.95,1.74),(-.09,1.74)): cu('bleu',.012,.50,w,x,1.10,z,.002); cu('jaune',.014,.075,w,x,1.40,z,.002)
    texte('encre','VALGARDE',.33,x+s*.003,1.98,-1.95,cote,.005,.006); texte('encre','TRANSPORT DE FONDS',.115,x+s*.003,1.67,-1.95,cote,.004,.001); texte('jaune','0 800 47 12 12',.13,x+s*.009,1.10,-1.95,cote,.003,.001)
    ecu('bleu',.62,x,2.02,-.45,cote,.010); ecu('jaune',.53,x+s*.007,2.02,-.45,cote,.006); ecu('bleu',.45,x+s*.012,2.02,-.45,cote,.005); texte('blanc','V',.27,x+s*.018,2.01,-.45,cote,.003,.004)
    # hublot et fente de tir de la chambre forte
    vitre([(x,2.18,.42),(x,2.18,.06),(x,1.88,.06),(x,1.88,.42)],.018,.10,N=Vector((s,0,0))); cy('acier',.055,.03,s*(L+.008),1.66,.24,'x',16,bev=.006); cy('noir',.03,.04,s*(L+.010),1.66,.24,'x',12)
    cu('orange',.03,.05,.10,s*(L+.002),.72,-1.05,.01); cu('orange',.03,.05,.10,s*(L+.002),.72,.70,.01)
# la porte latérale du convoyeur, à droite (côté trottoir)
for z,y,sy,sz in((.02,1.62,1.72,.014),(.74,1.62,1.72,.014)): cu('noir',.012,sy,sz,-(L+.003),y,z,0)
cu('noir',.012,.014,.73,-(L+.003),2.48,.38,0); cu('noir',.05,.20,.05,-(L+.03),1.38,.66,.015); cu('acier',.02,.26,.16,-(L+.01),1.38,.62,.01)
# ── avant : pare-chocs, calandre, plaque ; toit : gyrophares, trappe, antennes ; dessous : châssis
cu('noir',2.0,.32,.30,0,.60,2.98,.07,seg=3); cu('noir',.92,.24,.06,0,1.0,3.045,.03,rx=-.10); [cu('sombre',.86,.018,.04,0,.92+i*.042,3.075-i*.004,.005) for i in range(5)]; cu('blanc',.52,.11,.012,0,.62,3.135,.003); cu('bleu',.045,.11,.014,-.238,.62,3.135,.002); cu('bleu',.045,.11,.014,.238,.62,3.135,.002); texte('noir','FH-218-VG',.078,0,.62,3.142,'a',.001)
ecu('jaune',.17,0,1.20,2.86,'a',.03); [cu('noir',1.0,.012,.02,0,1.335,2.50-i*.05+.06,.003,rx=-.38) for i in range(3)]
for s in(-1,1): cu('noir',.62,.02,.02,s*.36,1.44,2.43,.006,rx=0,rz=s*.06)      # essuie-glaces
for x in(-.62,.62): cu('noir',.30,.05,.16,x,2.50,1.36,.015); cy('orange',.075,.13,x,2.585,1.36,'y',18,.06,.012)
cu('sombre',.70,.06,.70,0,2.745,-.60,.02); cu('acier',.12,.04,.05,0,2.79,-.33,.01); cu('sombre',1.3,.10,.55,0,2.76,-2.0,.03); [cu('noir',1.1,.012,.03,0,2.815,-2.2+i*.08,.002) for i in range(6)]; cy('noir',.008,.75,.70,3.08,.60,'y',6,.004); cy('noir',.008,.45,-.70,2.95,.50,'y',6,.004)
cu('noir',1.7,.22,5.4,0,.50,-.05,.04); cu('noir',1.55,.50,2.0,0,.70,2.0,.03)
# ── arrière : seuil, marche, cadre, plaque, caméra
cu('sombre',2.06,.14,.34,0,.50,-3.08,.03); [cu('acier',1.5,.012,.03,0,.575,-3.20+i*.05,.004) for i in range(5)]; cu('blanc',.52,.11,.012,-.0,.665,-3.02,.003); cu('bleu',.045,.11,.014,-.238,.665,-3.02,.002); cu('bleu',.045,.11,.014,.238,.665,-3.02,.002); texte('noir','FH-218-VG',.078,0,.665,-3.028,'r',.001)
cu('noir',.14,.09,.10,0,2.70,-3.0,.02); cu('phare',.20,.06,.04,.60,2.66,-3.0,.01); cu('phare',.20,.06,.04,-.60,2.66,-3.0,.01)
# étagères de la chambre forte
for s in(-1,1):
    for y in(1.36,1.86): cu('acier',.42,.025,2.9,s*.70,y,-1.10,.004)
    for z in(-2.5,-1.1,.3): cu('acier',.03,1.72,.03,s*.50,1.70,z,.004)
fini('caisse')
# ── les deux portes arrière : charnière au bord, épaisses de 9 cm
for s,n in((1,'porte_g'),(-1,'porte_d')):
    X=lambda u:s*(.955-u)     # u : distance à la charnière
    b=cu('gris',.945,1.84,.09,X(.473),1.72,-3.0,.018); cu('dedans',.84,1.70,.03,X(.473),1.72,-2.945,.01)
    for y in(1.02,1.72,2.42): cy('acier',.028,.16,X(-.005),y,-3.055,'y',12,bev=.004); cu('acier',.22,.055,.014,X(.11),y,-3.05,.004)
    cu('bleu',.80,.40,.010,X(.473),1.12,-3.047,.002); cu('jaune',.80,.06,.012,X(.473),1.37,-3.047,.002)
    vitre([(X(.24),2.32,-3.045),(X(.24),2.02,-3.045),(X(.70),2.02,-3.045),(X(.70),2.32,-3.045)],.016,.10,N=Vector((0,0,-1)))
    # face intérieure : nervures, barres de verrouillage, bandes rouges et blanches
    for u in(.16,.80): cu('sombre',.05,1.60,.02,X(u),1.72,-2.925,.006)
    for y in(1.15,1.72,2.28): cu('sombre',.70,.05,.02,X(.48),y,-2.925,.006)
    cy('acier',.014,1.62,X(.48),1.72,-2.905,'y',10); cy('acier',.055,.03,X(.48),1.72,-2.905,'z',18,bev=.006); [cu('acier',.10,.05,.05,X(.88),y,-2.92,.008) for y in(1.30,1.72,2.14)]
    for i in range(9): cu('rouge' if i%2 else 'blanc',.088,.07,.008,X(.10+i*.093),.90,-2.926,.001)
    texte('blanc','VALGARDE' if s>0 else 'BLINDÉ',.13,X(.473),1.12,-3.053,'r',.003,.002)
    if s>0:       # la barre et la serrure à code sont sur la porte de gauche
        for y in(1.60,1.84): pass
        cy('acier',.020,1.66,X(.86),1.72,-3.075,'y',12); [cu('sombre',.09,.05,.06,X(.86),y,-3.065,.01) for y in(.94,1.45,1.98,2.50)]; cu('noir',.20,.30,.05,X(.62),1.68,-3.06,.015); [cu('acier',.026,.022,.012,X(.62)+(i%3-1)*.042,1.74-(i//3)*.036,-3.088,.003) for i in range(12)]; cu('feu',.10,.028,.012,X(.62),1.79,-3.088,.003); cy('acier',.052,.05,X(.62),1.50,-3.07,'z',18,bev=.006); cu('acier',.035,.22,.03,X(.62),1.43,-3.105,.010)
    else: cu('acier',.035,.26,.04,X(.86),1.60,-3.09,.012); cu('acier',.05,.05,.06,X(.86),1.70,-3.06,.01); cu('acier',.05,.05,.06,X(.86),1.50,-3.06,.01)
    fini(n,(s*.955,0,-3.0))
# ── l'argent : sacs scellés, caisses, liasses sous film
import random; random.seed(5)
def sac(x,y,z,k=1,m='sac'):
    b=bmesh.new(); bmesh.ops.create_icosphere(b,subdivisions=3,radius=1)
    for v in b.verts:
        p=v.co; a=max(0,p.y); f=1-.55*a**3; q=Vector((p.x*.17*f*(1+.10*math.sin(p.z*7+p.y*4)),(max(p.y,-.55)+.55)*.21,p.z*.20*f*(1+.08*math.sin(p.x*8)))); v.co=q*k
    pose(b,m,Matrix.Translation((x,y,z))@Matrix.Rotation(random.uniform(0,6),4,'Y')); cy('rouge',.045*k,.03*k,x,y+.315*k,z,'y',10); cy(m,.03*k,.09*k,x,y+.34*k,z,'y',10,.065*k)
def liasses(x,y,z,nx,ny,nz):
    for i in range(nx):
        for k in range(nz):
            h=.055*ny; X=x+(i-(nx-1)/2)*.175+random.uniform(-.004,.004); Zz=z+(k-(nz-1)/2)*.092; cu('billet',.162,h,.08,X,y+h/2,Zz,.006); cu('bande',.03,h+.004,.084,X,y+h/2,Zz,.002)
for s in(-1,1):
    for z in(-2.25,-1.80,-1.42,-.72,-.30,.10): sac(s*.70,1.375,z,random.uniform(.9,1.05),random.choice(['sac','toile','sac']))
    for z in(-2.2,-.75): cu('caisse',.36,.30,.62,s*.70,2.03,z,.02); cu('acier',.10,.05,.02,s*.505,2.06,z,.004,ry=math.pi/2)
    liasses(s*.70,1.875,-1.48,2,4,4)
    for z in(-2.3,-1.8,-.9): cu('caisse',.40,.40,.44,s*.70,1.06,z,.02); cu('jaune',.41,.05,.45,s*.70,1.16,z,.004)
for x,z in((-.18,-2.35),(.20,-2.05),(-.12,-1.62)): sac(x,.85,z,1.15,'toile' if x<0 else 'sac')
cu('sombre',.66,.10,.80,0,.90,-.75,.01); liasses(0,.95,-.75,3,7,7)
fini('butin')
# ── export : même format que les autres voitures
B=bytearray(); G=dict(asset=dict(version='2.0',generator='fourgon.py'),scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],accessors=[],bufferViews=[],materials=[dict(name='plat')])
def acc(a,ty,ct,ci):
    while len(B)%4: B.append(0)
    G['bufferViews'].append(dict(buffer=0,byteOffset=len(B),byteLength=a.nbytes,target=ci)); B.extend(a.tobytes()); x=dict(bufferView=len(G['bufferViews'])-1,componentType=ct,count=len(a),type=ty)
    if ty=='VEC3': x['min']=[float(v) for v in a.min(0)]; x['max']=[float(v) for v in a.max(0)]
    G['accessors'].append(x); return len(G['accessors'])-1
mi=np.full(3,9.);ma=-mi
for n in('caisse','porte_g','porte_d','butin'):
    o=bpy.data.objects[n]; me=o.data; me.calc_loop_triangles(); T=me.loop_triangles; nt=len(T); li=np.empty(nt*3,'i4'); T.foreach_get('loops',li); vi=np.empty(nt*3,'i4'); T.foreach_get('vertices',vi); mt=np.empty(nt,'i4'); T.foreach_get('material_index',mt)
    P=np.empty(len(me.vertices)*3,'f4'); me.vertices.foreach_get('co',P); P=P.reshape(-1,3)[vi]; N=np.array([c.vector[:] for c in me.corner_normals],'f4')[li]; C=np.array([[*M[m.name][0],M[m.name][1]] for m in me.materials],'f4')[np.repeat(mt,3)]
    if n=='caisse': mi,ma=P.min(0),P.max(0)
    X=np.round(np.column_stack([P,N,np.zeros((len(P),2),'f4'),C]),4).astype('f4'); u,iv=np.unique(X,axis=0,return_inverse=True); iv=iv.reshape(-1).astype('u4'); no=u[:,3:6]/np.maximum(1e-6,np.linalg.norm(u[:,3:6],axis=1))[:,None]
    G['meshes'].append(dict(name=n,primitives=[dict(attributes=dict(POSITION=acc(u[:,:3].copy(),'VEC3',5126,34962),NORMAL=acc(no.astype('f4'),'VEC3',5126,34962),TEXCOORD_0=acc(u[:,6:8].copy(),'VEC2',5126,34962),COLOR_0=acc(u[:,8:].copy(),'VEC4',5126,34962)),indices=acc(iv,'SCALAR',5125,34963),material=0)]))
    G['nodes'].append(dict(name=n,mesh=len(G['meshes'])-1,translation=[float(v) for v in o['ici']])); G['scenes'][0]['nodes'].append(len(G['nodes'])-1); print(n,nt,'triangles')
G['asset']['extras']=dict(peinture=[round(v,3) for v in M['gris'][0]],taille=[2.12,2.75,6.2],roues=4,jantes='ambulance',centres=[[.80,AR,ZA],[-.80,AR,ZA],[.78,AR,ZR],[-.78,AR,ZR]],rayon=AR)
while len(B)%4: B.append(0)
G['buffers']=[dict(byteLength=len(B))]; j=json.dumps(G).encode(); j+=b' '*(-len(j)%4); open('godot/assets/ville/autos/fourgon.glb','wb').write(struct.pack('<4sII',b'glTF',2,28+len(j)+len(B))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(B),b'BIN\0')+bytes(B))
D=json.load(open('godot/data/ville_autos.json')); D['fourgon']=G['asset']['extras']; json.dump(D,open('godot/data/ville_autos.json','w')); print(mi,ma,len(B)//1024,'Ko')
