# Le train postal, à quai en gare de Valmère : wagon-poste (tri), voiture de l'escorte, wagon blindé. Le quai est devant (z+), la voie de service derrière.
TX['livree']=('metal',1.6,(.035,.13,.10)); TX['livree2']=(None,1,(.60,.50,.30)); TX['lambris_w']=('boiserie',1.1); TX['paroi_w']=('platre',4,(.74,.68,.55)); TX['ens_train']=('ens_train',1); TX['ballast']=('beton',1.2,(.42,.39,.36)); TX['lino']=('lino',2.4); TX['chrome']=(None,1,(.55,.57,.6))
creux=lambda *a: boite('rien',*a,'creux')      # on ne passe pas, mais la lumière entre
W=13.6; Z=-3.5; H=2.62; XA,XB=-4.55,4.55      # le train va de -W à W ; cloisons entre les wagons en XA et XB
for m,a,b in(('comptoir',-W,XA),('moquette',XA,XB),('coffre_sol',XB,W)): sol(m,a,Z,b,0)
plaf('paroi_w',-W,Z,XB,0,H); plaf('beton_plafond',XB,Z,W,0,H)
def paroi(z,trous,face):
    """la caisse du wagon : tôle peinte dehors, boiserie et crème dedans ; face = +1 côté quay, -1 côté voie"""
    mur('livree','x',z,-W-.1,W+.1,H+.12,trous,e=.10,cadre=False); s=-face; zi=z+s*.10; p=-W
    for c,l,b0,b1 in sorted(trous)+[(W+9,18,0,9)]:
        for m,y0,y1 in(('lambris_w',0,.95),('livree2',.95,.985),('paroi_w',.985,H)):
            a,b=sorted((zi,zi+s*(.03 if m=='livree2' else .015)))
            if min(c-l/2,XB)-p>.01: fini(m,p,y0,a,min(c-l/2,XB),y1,b)
            if b0>y0 and c-l/2<XB and b0>.05 and min(b0,y1)>y0: fini(m,c-l/2,y0,a,min(c+l/2,XB),min(b0,y1),b)
            if y1>b1 and c-l/2<XB: fini(m,c-l/2,max(b1,y0),a,min(c+l/2,XB),y1,b)
        p=c+l/2
    zo=z+face*.10                                  # filets, bas de caisse, rivets
    for y,m,e in((.12,'livree2',.02),(2.42,'livree2',.02)):
        q=-W
        for c,l,b0,b1 in [t for t in sorted(trous) if t[2]<.05]+[(W,0,0,0)]: a,b=sorted((zo,zo+face*e)); fini(m,q,y,a,c-l/2,y+.05,b); q=c+l/2
F=[(x,1.25,1.05,2.05) for x in(-3.0,3.0)]+[(x,1.0,1.35,2.05) for x in(-11.6,-6.4)]
paroi(.10,F+[(0,1.15,0,2.12),(-9.0,1.7,0,2.12)],1); paroi(Z-.10,[(x,1.25,1.05,2.05) for x in(-2.6,.2,3.0)]+[(-7.6,1.1,0,2.12)],-1)
for z,l in((.10,F),(Z-.10,[(x,1.25,1.05,2.05) for x in(-2.6,.2,3.0)])):
    for c,w,b0,b1 in l: boite('verre',c-w/2,b0,z-.02,c+w/2,b1,z+.02,'verre'); [fini('chrome',*q) for q in((c-w/2-.05,b0-.05,z-.13,c+w/2+.05,b0,z+.13),(c-w/2-.05,b1,z-.13,c+w/2+.05,b1+.05,z+.13),(c-w/2-.05,b0,z-.13,c-w/2,b1,z+.13),(c+w/2,b0,z-.13,c+w/2+.05,b1,z+.13),(c-w/2,b0+.62,z-.03,c+w/2,b0+.65,z+.03))]
fini('blinde',-9.85,0,.02,-8.15,2.12,.08); bloc(-9.85,0,-.05,-8.15,2.12,.16,'mur'); [fini('zinc',-9.7+i*.36,.2,.08,-9.62+i*.36,1.95,.11) for i in range(5)]   # la grande porte du wagon-poste reste fermée
for x in(-.62,.62): fini('livree2',x-.045,0,-.02,x+.045,2.16,.24)
fini('livree2',-.66,2.12,-.02,.66,2.18,.24)
for x in(-W-.1,W+.1): mur('livree','z',x,Z-.2,.2,H+.12,e=.10); 
fini('lambris_w',-W,0,Z,-W+.015,.95,0); fini('paroi_w',-W,.95,Z,-W+.015,H,0)
mur('lambris_w','z',XA,Z,0,H,[(-1.0,1.1,0,2.05)],e=.07); mur('blinde','z',XB,Z,0,H,[(-1.75,1.2,0,2.2)],e=.12); fini('blinde',XB+.12,0,Z,W,H,Z+.02); fini('blinde',XB+.12,0,-.02,W,H,0); fini('blinde',W-.02,0,Z,W,H,0)
# le toit bombé, ses évents, le soufflet entre les voitures
for a,b in((-W-.15,XA-.15),(XA+.15,XB-.15),(XB+.15,W+.15)):
    n=8; pr=[(.24+(Z-.48)*i/n,H+.10+.62*math.sin(pi*i/n)**.7) for i in range(n+1)]
    for (z0,y0),(z1,y1) in zip(pr,pr[1:]): quad(0,'zinc',[(a,y0,z0),(b,y0,z0),(b,y1,z1),(a,y1,z1)])
    for x in(a,b): s=1 if x==b else -1; [quad(0,'livree',[(x,H,z0),(x,H,z1),(x,y1,z1),(x,y0,z0)][::s]) for (z0,y0),(z1,y1) in zip(pr,pr[1:])]
    for x in np.arange(a+1.6,b-1,2.4): tour(0,'zinc',(x,H+.68,Z/2),[(.0,.24),(.17,.22),(.19,.14),(.12,.12),(.12,0)],14)
for x in(XA,XB): fini('noir',x-.15,0,Z-.05,x+.15,H+.5,Z+.0); fini('noir',x-.15,.0,.0,x+.15,H+.5,.05); fini('noir',x-.15,H+.12,Z,x+.15,H+.5,.05)
for x in(-11.0,0.0,9.0): panneau('ens_train',x-1.9,x+1.9,2.18,2.40,.215)
zone('Wagon-poste',-W,Z,XA,0,'magasin'); zone('Voiture de l’escorte',XA,Z,XB,0,'magasin'); zone('Wagon blindé',XB,Z,W,0,'coffre'); zone('Voie de service',-14,-10.2,14,Z-.2,'ruelle')
# ── wagon-poste : casiers de tri, sacs, table
def tri(x0,x1,z):
    fini('comptoir',x0,.80,z,x1,.84,z+.52); fini('comptoir',x0,0,z,x1,.80,z+.03); [fini('comptoir',x-.015,0,z,x+.015,.8,z+.50) for x in np.linspace(x0+.02,x1-.02,4)]; creux(x0,0,z,x1,2.2,z+.52)
    fini('comptoir',x0,.84,z,x1,2.2,z+.02); r=np.random.default_rng(4)
    for y in np.arange(.92,2.21,.255): fini('comptoir',x0,y-.012,z,x1,y,z+.30)
    for x in np.arange(x0,x1+.01,(x1-x0)/round((x1-x0)/.30)): fini('comptoir',x-.008,.90,z,x+.008,2.2,z+.30)
    for x in np.arange(x0+.03,x1-.2,(x1-x0)/round((x1-x0)/.30)):
        for y in np.arange(.92,2.0,.255):
            if r.random()<.75: h=.03+.12*r.random(); fini(('blanc','liege','blanc')[int(r.integers(3))],x+.01,y,z+.06,x+.24,y+h,z+.27)
tri(-13.45,-8.35,Z+.02); M['butin']+=[dict(k='recommande',x=round(-13.0+i*.78,3),y=.84,z=Z+.40,r=.2*(i%3-1)) for i in range(6)]
fini('comptoir',-6.65,.0,Z+.02,-5.0,.78,Z+.62,'d'); fini('plateau',-6.7,.78,Z+.02,-4.95,.82,Z+.66); bloc(-6.7,0,Z,-4.95,.82,Z+.66); M['caisses']=[dict(x=-5.5,y=.82,z=Z+.33,r=0)]; M['butin'].append(dict(k='terminal',x=-6.1,y=.82,z=Z+.36,r=0))
for i in range(6): x=-13.1+i*.55; M['butin'].append(dict(k='sac_postal',x=x,y=0,z=-.42-.07*(i%2),r=.5*i))
for i in range(3): M['butin'].append(dict(k='sac_postal',x=-8.1+i*.55,y=0,z=-.42,r=1.1*i))
M['props'].append(dict(k='m:wooden_crate_02',x=-5.95,y=0,z=-.32,r=1.571)); bloc(-6.5,0,-.6,-5.4,.46,-.02)
# ── voiture de l'escorte : banquettes face à face, tables, bar
for x in(-2.6,3.0):
    for s in(-1,1): X=x+s*.98; coussin(0,'cuir',X-.27,.30,Z+.06,X+.27,.50,Z+1.42); a,b=sorted((X+s*.17,X+s*.33)); coussin(0,'cuir',a,.46,Z+.06,b,1.22,Z+1.42); fini('comptoir',X-.27,0,Z+.08,X+.27,.31,Z+1.40,'d'); creux(X-.33,0,Z,X+.33,1.2,Z+1.45)
    fini('comptoir',x-.32,.70,Z+.04,x+.32,.74,Z+1.15); fini('laiton',x-.33,.695,Z+.04,x+.33,.71,Z+1.16); fini('comptoir',x-.04,0,Z+.5,x+.04,.7,Z+.58); creux(x-.32,0,Z,x+.32,.74,Z+1.15); poser('lampe_bureau',x,.74,Z+.25,0,0); lueur(x,1.02,Z+.35,16,(1,.74,.42),.05)
M['butin']+=[dict(k='grand_cru',x=-2.72,y=.74,z=Z+.75,r=0),dict(k='montre_or',x=-2.42,y=.74,z=Z+.95,r=.4),dict(k='ordinateur',x=3.0,y=.74,z=Z+.75,r=pi),dict(k='mobile',x=3.18,y=.74,z=Z+1.0,r=.3)]
fini('comptoir',-4.4,1.98,-.36,-3.75,2.02,0) ; [fini('laiton',XA+.2,2.12,z-.012,XB-.2,2.145,z+.012) for z in(Z+.30,Z+.18)]; fini('livree2',XA+.2,2.10,Z,XB-.2,2.12,Z+.32); [fini(m,x,2.15,Z+.03,x+w,2.15+h,Z+.30) for x,w,h,m in((-3.4,.55,.28,'cuir'),(-1.9,.42,.24,'rouge'),(1.5,.62,.30,'comptoir'),(3.2,.5,.26,'bleu'))]
# ── wagon blindé : coffres, étagère de lingots, grille
surete(3,6.2,Z+.44,0,type='mecanique'); surete(3,8.5,Z+.44,0,type='electronique'); surete(2,W-.36,-1.75,-pi/2,type='annexe')
for y in(.42,.98,1.54): fini('zinc',9.9,y-.03,Z+.02,12.7,y,Z+.50)
for x in(9.92,11.3,12.68): fini('zinc',x-.02,0,Z+.02,x+.02,2.0,Z+.06,'d'); fini('zinc',x-.02,0,Z+.46,x+.02,2.0,Z+.50,'d')
creux(9.9,0,Z,12.7,2.0,Z+.5); M['butin']+=[dict(k='lingot',x=round(10.15+.23*i,3),y=.42,z=Z+.26,r=pi/2) for i in range(10)]+[dict(k='devises',x=round(10.15+.30*i,3),y=.98,z=Z+.26,r=0) for i in range(8)]+[dict(k='pieces_or',x=round(10.2+.42*i,3),y=1.54,z=Z+.26,r=0) for i in range(6)]
M['butin']+=[dict(k='sac_billets',x=round(5.6+i*.95,3),y=0,z=-.45,r=.4*i) for i in range(4)]; fini('zinc',10.2,.0,-.62,12.4,.55,-.06,'d'); bloc(10.2,0,-.62,12.4,.55,-.06); M['butin']+=[dict(k='lingot',x=round(10.5+.25*i,3),y=.55,z=-.34,r=pi/2) for i in range(7)]
M['gates']['chambre']=dict(x0=XB-.15,y0=0,z0=-2.35,x1=XB+.15,y1=2.2,z1=-1.15); M['points']['chambre']=[XB-.75,0,-1.75,pi/2]; M['gates']['arriere']=dict(x0=-8.15,y0=0,z0=Z-.18,x1=-7.05,y1=2.12,z1=Z-.02); pt('porte',-7.6,Z-.1,0)
M['props']+=[dict(k='l_enregistreur',x=-5.2,y=.82,z=Z+.36,r=0),dict(k='l_alarme',x=-7.0+.45,y=1.3,z=Z+.03,r=0)]; pt('enregistreur',-5.2,Z+1.35,pi); M['points']['alarme']=[-6.55,0,Z+1.35,pi]
for x in(-12.0,-9.2,-6.2): dalle(x,H-.04,Z/2,1.3,.22,34,(1,.90,.72))
for x in(-2.6,.2,3.0): dalle(x,H-.04,Z/2-.1,.7,.22,20,(1,.80,.55))
for x in(6.6,9.2,11.8): dalle(x,H-.04,Z/2,1.2,.2,30,(.84,.92,1))
cam(-13.4,2.35,-.25,2.3); cam(4.3,2.35,-.25,-2.2); cam(4.8,2.35,-.3,2.2)
# ── le quai : dalles, bande jaune, marquise sur poteaux de fonte, bancs, horloge, chariot
sol('granit',-26,.2,26,5.6); fini('bande',-26,.0,.55,26,.006,.67,'dns'); sol('asphalte',-26,5.6,26,11.5); sol('granit',-26,11.5,26,14.9); fini('pierre',-26,0,5.5,26,.05,5.7,'d')
quad(0,'zinc',[(-15,3.75,5.6),(15,3.75,5.6),(15,3.30,.75),(-15,3.30,.75)]); quad(0,'boiserie',[(-15,3.27,.75),(15,3.27,.75),(15,3.72,5.6),(-15,3.72,5.6)]); fini('livree',-15,3.60,5.55,15,3.95,5.65); fini('livree',-15,3.15,.70,15,3.36,.80)
for x in np.arange(-15,15.1,.5): fini('livree2',x-.09,2.98,.72,x+.09,3.16,.76)
for x in(-12.5,-7.5,-2.5,2.5,7.5,12.5):
    tour(0,'livree',(x,0,4.4),[(0,0),(.20,0),(.20,.10),(.13,.20),(.10,.45),(.085,2.6),(.14,2.72),(.10,2.8),(.09,3.5),(0,3.6)],18); bloc(x-.15,0,4.25,x+.15,3,4.55); [tube(0,'livree',[(x,2.75,4.4),(x,3.2,4.4+s*.35),(x,3.42,4.4+s*1.0)],.03,6) for s in(-1,1)]
for x in(-10,-5,0,5,10): suspension(x,2.6,3.42,.55,150,(1,.80,.54),.22,'livree')
for x in(-10.2,-4.6,9.8): M['props'].append(dict(k='m:painted_wooden_bench',x=x,y=0,z=5.0,r=pi)); bloc(x-.9,0,4.72,x+.9,.8,5.3)
tour(0,'noir',(5.0,2.55,4.4),[(0,-.10),(.34,-.10),(.34,.10),(0,.10)],30,'z'); tour(0,'blanc',(5.0,2.55,4.4),[(0,-.115),(.30,-.115),(.30,.115),(0,.115)],30,'z'); [fini('noir',4.988,2.55,4.4+s*.12-.003,5.012,2.77,4.4+s*.12+.003) for s in(-1,1)]; [fini('noir',5.0,2.54,4.4+s*.12-.003,5.16,2.565,4.4+s*.12+.003) for s in(-1,1)]
for i,(x,z,k) in enumerate(((6.9,2.9,'m:wooden_crate_01'),(7.7,3.2,'m:wooden_crate_02'),(-13.0,3.0,'m:wooden_crate_01'),(12.0,1.9,'m:plastic_crate_01'))): M['props'].append(dict(k=k,x=x,y=0,z=z,r=.3*i)); bloc(x-.42,0,z-.42,x+.42,.6,z+.42)
# ── la locomotive en tête, d'autres voitures derrière, les rails, la voie de service et la gare d'en face
z0=Z-.2; sol('ballast',-34,-6.0,34,z0); sol('asphalte',-26,-10.2,26,-6.0); fini('pierre',-26,0,-6.15,26,.04,-5.95,'d')
for z in(-4.35,-5.45): fini('metal',-34,.0,z-.035,34,.13,z+.035,'d')
for x in np.arange(-33.5,34,.62): fini('comptoir',x-.12,.0,-5.9,x+.12,.035,-3.95,'d')
M['props']+=[dict(k='m:loco',x=-22.6,y=-.55,z=Z/2,r=pi/2),dict(k='m:wagon',x=21.9,y=-.55,z=Z/2,r=pi/2)]
for x in(-26,-18,17.5,25): lueur(x,5.2,2.2,190,(1,.80,.58),.12); lueur(x,3.6,-6.2,120,(1,.74,.48),.12)
for a,b in((-26,-13.9),(13.9,26)): sol('ballast',a,z0,b,.2); bloc(a,0,z0,b,3,.2,'mur')
limite(-26,14.9,26,15.4); limite(-14.6,-10.2,-14.2,15); limite(14.2,-10.2,14.6,15); limite(-26,-10.6,26,-10.2)
fini('brique',-34,0,-10.7,34,3.2,-10.3); fini('pierre',-34,3.2,-10.8,34,3.35,-10.2); [fini('pierre',x-.2,0,-10.32,x+.2,3.2,-10.2) for x in np.arange(-32,33,4)]
for x in(-10.5,-1.0,9.0): lueur(x,3.7,-9.9,300,(1,.70,.40),.10); tour(0,'globe',(x,3.7,-10.15),[(0,-.1),(.08,0),(0,.1)],10)
for x0,x1,h in((-26,-13,16),(-12.6,1.5,22),(2,14,19),(14.5,26,25)): immeuble(x0,15,x1,25,h)
for x0,x1,h in((-34,-15,12),(-14,6,17),(7,30,14)): fini('immeuble',x0,0,-24,x1,h,-17,'d')
for x in(-10,10): lueur(x,3.95,9.0,150,(1,.66,.34),.12)
pt('entree',0,1.6,pi); pt('dehors',2.6,2.6,pi); pt('arriere',-7.6,Z-1.2,0); pt('caissier',-5.8,Z+1.15,0); pt('devant',-5.9,-1.15,pi); pt('bouton',-5.1,Z+1.15,0); pt('garde',3.4,-1.25,-pi/2); pt('coffre',6.2,Z+1.75,pi); pt('sortie_ruelle',-11.5,-7.9,-pi/2); pt('sortie_moto',-9.6,-8.2,pi/2); pt('sortie_voiture',4,-7.4,pi/2); pt('sortie_rue',6.0,7.2,pi/2); pt('police1',-11,8,1.2); pt('police2',10,8.6,-1.2); pt('police3',12.5,-8.2,-pi/2)
for x,z in((-10.4,-1.3),(-3.6,-.9),(1.0,-1.5),(-1.0,-1.2),(-12.2,-1.5)): M['pnj'].append([x,z])
M['bornes']=[-15,-11.2,15,15]; M['deco']=dict(lot='produit',planche='produits',store=0,neon=[],zpol=8.6,rue='gare')
