# Le fourgon des pompiers, modélisé ici de A à Z (mètres ; x gauche, y haut, z avant) -> godot/assets/ville/autos/pompier.glb
# Les outils (cubes, cylindres, vitres, textes) et l'export viennent de fourgon.py. Lancer depuis la racine : python3 -W ignore tools/art/pompier.py
S=open('tools/art/fourgon.py').read(); i=S.index('AR=.385;'); exec(S[:i])
v0=S.index('def vitre('); exec(S[v0:S.index('def pb(')])
for k,q in {'rouge2':((.62,.022,.022),1),'fluo':((.86,.92,.08),.8),'alu':((.70,.72,.74),.6),'gyro':((.05,.16,.95),.2),'tuyau':((.80,.22,.05),.8)}.items():
    M[k]=q; bpy.data.materials.new(k)
AR=.47; ZA=2.35; ZR=-1.95; L=1.20; Z0,Z1=-3.75,1.02; Y0,Y1=.62,3.0
passages=lambda:[cy('noir',.60,3.2,0,AR+.03,z,'x',40) for z in(ZR,ZA)]
# ── la caisse arrière
b=cu('rouge2',2*L,Y1-Y0,Z1-Z0,0,(Y0+Y1)/2,(Z0+Z1)/2,.06,seg=3); percer(b,*passages())
# ── la cabine, à six places
P=[(Z1,.55),(3.62,.55),(3.70,.80),(3.69,1.30),(3.60,1.52),(3.30,2.62),(3.12,2.80),(Z1,2.84)]
la=lambda y:1.18 if y<1.5 else 1.18-(y-1.5)*.07
c=loft('rouge2',[[(s*la(y)*k,y,z-(.12 if k<1 and z>3 else 0)) for z,y in P] for s,k in((-1,.90),(-1,1),(1,1),(1,.90))],.035,3); percer(c,*passages())
pb=lambda y:3.60-(y-1.52)*(.30/1.10)
vitre([(1.02,1.60,pb(1.60)),(.95,2.52,pb(2.52)),(-.95,2.52,pb(2.52)),(-1.02,1.60,pb(1.60))],.02,.03,N=Vector((0,.26,.96)).normalized())
for s in(-1,1):
    x=lambda y:s*(la(y)+.004); N=Vector((s,.07,0)).normalized(); c='g' if s>0 else 'd'
    vitre([(x(1.58),1.58,3.36),(x(2.50),2.50,3.10),(x(2.50),2.50,2.46),(x(1.58),1.58,2.46)],.014,.05,N=N); vitre([(x(1.58),1.58,2.20),(x(2.50),2.50,2.20),(x(2.50),2.50,1.24),(x(1.58),1.58,1.24)],.014,.05,N=N)
    for z in(3.44,2.33,1.12): cu('noir',.012,1.9,.014,s*1.182,1.65,z,0)
    for z in(2.46,1.26): cu('noir',.05,.05,.22,s*1.195,1.40,z,.014)
    cu('noir',.22,.05,1.0,s*1.16,.50,1.65,.015); cu('alu',.22,.02,.95,s*1.17,.535,1.65,.004)
    cu('noir',.12,.46,.22,s*1.42,2.05,3.34,.04); cu('vitre',.09,.38,.02,s*1.42,2.05,3.225,.004); [cu('noir',.26,.035,.04,s*1.27,y,3.32,.01) for y in(1.90,2.20)]
    # bande blanche, bande fluo, textes
    cu('blanc',.012,.30,2.55,s*1.186,1.18,2.33,.002); cu('fluo',.014,.07,2.55,s*1.187,.97,2.33,.002); texte('rouge','18',.24,s*1.194,1.18,2.98,c,.004,.006); texte('encre','112',.17,s*1.194,1.18,1.55,c,.004,.003)
    # les coffres : trois rideaux d'alu et leurs poignées
    X=s*(L+.004)
    for z,w,y,h in((.42,1.05,1.62,1.50),(-1.95,1.62,2.02,.72),(-3.22,.86,1.62,1.50)):
        cu('noir',.012,h+.08,w+.08,X,y,z,.002); n=int(h/.062); [cu('alu',.022,.056,w,X,y-h/2+.031+k*.062,z,.012) for k in range(n)]; cu('noir',.04,.035,w*.5,X+s*.012,y-h/2+.10,z,.01)
    cu('blanc',.012,.20,.52,X,1.42,-.62,.002)
    z=-.62; cu('alu',.02,1.9,.08,X,1.8,z,.004); [cu('alu',.05,.03,.34,X+s*.02,1.0+k*.33,z,.006) for k in range(6)]     # l'échelle pour monter sur le toit
    texte('blanc','SAPEURS-POMPIERS',.20,X,2.72,-1.36,c,.004,.004); cu('fluo',.014,.07,4.65,X,.78 if s else 0,-1.36,.002) if False else None
    [cu('fluo' if k%2 else 'rouge',.014,.10,.30,X,.72,-3.55+k*.30,.002) for k in range(3)]; [cu('fluo' if k%2 else 'rouge',.014,.10,.30,X,.72,-.55+k*.30,.002) for k in range(5)]
    # phares, feux, clignotants
    cu('noir',.46,.24,.06,s*.84,1.02,3.69,.04); cu('phare',.20,.18,.08,s*.95,1.02,3.71,.03); cu('phare',.16,.14,.08,s*.74,1.02,3.71,.03); cu('orange',.05,.18,.08,s*1.10,1.02,3.66,.012); cu('gyro',.20,.07,.05,s*.55,1.34,3.70,.015)
    cu('noir',.14,.62,.05,s*1.10,1.10,Z0-.01,.012); [cu(m,.10,.14,.05,s*1.10,y,Z0-.025,.012) for y,m in((1.30,'feu'),(1.12,'orange'),(.94,'feu'))]
    for z in(ZR,ZA):
        XX=s*(L+.002 if z<0 else 1.18); b=bmesh.new(); n=26; V=[]
        for i in range(n+1):
            a=math.pi*(-.04+1.08*i/n); V.append([b.verts.new((XX+dx*s,AR+.03+r*math.sin(a),z+r*math.cos(a))) for r,dx in((.59,-.05),(.59,.03),(.66,.022),(.66,-.05))])
        for i in range(n): [b.faces.new((V[i][k],V[i][(k+1)%4],V[i+1][(k+1)%4],V[i+1][k])) for k in range(4)]
        pose(b,'noir'); cu('noir',.34,.42,.012,s*.98,.42,z-.68,.003)
    # le garde-corps du toit
    for z in(-3.6,-2.5,-1.4,-.3,.8): cy('alu',.018,.24,s*1.10,3.12,z,'y',8)
    cy('alu',.018,4.5,s*1.10,3.24,-1.4,'z',8)
    # rampes bleues
    cu('noir',.62,.06,.30,s*.72,2.86,2.80,.02); cu('gyro',.56,.13,.24,s*.72,2.95,2.80,.05); cu('gyro',.30,.11,.14,s*.98,3.06,-3.62,.04)
# ── l'avant : pare-chocs blanc, calandre, plaque, « POMPIERS » à l'envers pour les rétroviseurs
cu('blanc',2.36,.34,.30,0,.66,3.68,.06,seg=3); cu('noir',1.10,.40,.05,0,1.10,3.70,.03); [cu('alu',1.02,.02,.04,0,.94+k*.062,3.735,.006) for k in range(6)]; cu('blanc',.52,.11,.012,0,.62,3.835,.003); cu('bleu',.045,.11,.014,-.238,.62,3.835,.002); cu('bleu',.045,.11,.014,.238,.62,3.835,.002); texte('noir','SP-018-VL',.078,0,.62,3.842,'a',.001)
cu('blanc',1.9,.20,.012,0,1.44,3.655,.003,rx=-.25); texte('rouge','POMPIERS',.17,0,1.445,3.668,'a',.004,.004)
for s in(-1,1): cu('noir',.80,.022,.022,s*.46,1.62,3.60,.006,rz=s*.05)
# ── le toit : l'échelle à deux plans, la lance-canon, un coffre
for x in(-.62,-.16): cu('alu',.06,.10,4.7,x,3.20,-1.35,.01); cu('alu',.05,.08,4.4,x+(.05 if x<-.3 else -.05),3.31,-1.20,.01)
for k in range(15): cy('alu',.018,.46,-.39,3.20,-3.5+k*.31,'x',8); cy('alu',.016,.36,-.39,3.31,-3.25+k*.30,'x',8)
cu('noir',.70,.14,.10,-.39,3.10,-3.3,.02); cu('noir',.70,.14,.10,-.39,3.10,.5,.02)
cy('noir',.14,.10,.55,3.05,-.2,'y',18); cy('alu',.06,.30,.55,3.22,-.2,'y',14); cy('rouge',.055,.80,.55,3.40,.10,'z',14,.040); cy('noir',.075,.10,.55,3.40,.52,'z',14); cu('alu',.70,.30,1.4,.55,3.14,-2.2,.03)
# ── l'arrière : rideau, dévidoirs de tuyaux, plaque, chevrons
cu('noir',1.36,1.62,.02,0,1.90,Z0-.004,.002); [cu('alu',1.28,.056,.024,0,1.14+k*.062,Z0-.012,.012) for k in range(25)]; cu('noir',.7,.035,.05,0,1.20,Z0-.03,.01)
for s in(-1,1):
    cy('noir',.05,.36,s*.62,1.02,Z0-.30,'x',12); cy('rouge',.40,.03,s*.80,1.02,Z0-.30,'x',26); cy('rouge',.40,.03,s*.44,1.02,Z0-.30,'x',26); [cy('tuyau',.30-(k%2)*.02,.045,s*(.48+k*.045),1.02,Z0-.30,'x',22) for k in range(7)]
    [cu('fluo' if k%2 else 'rouge',.11,.24,.012,s*(.06+k*.13),.70,Z0-.008,.002,rz=s*.5) for k in range(8)]
cu('alu',2.3,.05,.42,0,.50,Z0-.16,.01); cu('blanc',.52,.11,.012,0,.60,Z0-.03,.003); texte('noir','SP-018-VL',.078,0,.60,Z0-.038,'r',.001); texte('blanc','112',.20,0,2.82,Z0-.004,'r',.004,.003)
cu('noir',1.9,.24,6.9,0,.52,-.05,.04); cu('noir',1.8,.6,2.0,0,.72,2.2,.03)
o=fini('caisse',(0,0,-.30)); o['ici']=(0,0,0); ZA+=.30; ZR+=.30      # recentré
e=S[S.index('# ── export'):]; e=e.replace("('caisse','porte_g','porte_d','butin')","('caisse',)").replace("M['gris'][0]","M['rouge2'][0]").replace('taille=[2.12,2.75,6.2]','taille=[2.42,3.0,8.2]').replace("centres=[[.80,AR,ZA],[-.80,AR,ZA],[.78,AR,ZR],[-.78,AR,ZR]]","centres=[[.98,AR,ZA],[-.98,AR,ZA],[.96,AR,ZR],[-.96,AR,ZR]]").replace("autos/fourgon.glb","autos/pompier.glb").replace("D['fourgon']","D['pompier']").replace('fourgon.py','pompier.py')
exec(e)
