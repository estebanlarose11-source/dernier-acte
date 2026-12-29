# Galerie Montclar, le musée : grande salle, cabinet des antiquités, atelier de restauration, réserve blindée
creux=lambda *a: boite('rien',*a,'creux')      # on ne passe pas, mais la lumière entre
H=5.4; L=9.0; P=13.6; Z=-20.2
sol('marbre',-L,-P,L,0); sol('parquet',-L,Z,.2,-P); sol('coffre_sol',.2,Z,L,-P); plaf('plafond',-L,-P,L,0,H); plaf('plafond',-L,Z,.2,-P,H-1.8); plaf('beton_plafond',.2,Z,L,-P,H-1.8)
TX['vert_m']=('platre',4,(.10,.19,.16)); TX['rouge_m']=('platre',4,(.30,.045,.045)); TX['blanc_m']=('marbre',2.4,(.95,.94,.92))
mur('rouge_m','z',-L-.15,-P-.1,0,H); mur('platre','z',-L-.15,Z-.3,-P-.1,H); mur('rouge_m','z',L+.15,-P-.1,0,H); mur('blinde','z',L+.15,Z-.3,-P-.1,H)
mur('rouge_m','x',-P-.1,-L,L,H,[(-5.6,1.2,0,2.3)],e=.1); mur('blinde','z',.2,Z,-P-.2,H,[(-16.8,1.2,0,2.2)],e=.15); mur('brique','x',Z-.15,-L-.3,L+.3,H,[(-6.8,1.1,0,2.15)]); fini('blinde',.35,0,-P-.22,L,H-1.8,-P-.2,'d'); fini('blinde',.35,0,Z,L,H-1.8,Z+.03,'d')
mur('pierre','x',.15,-L-.3,L+.3,H,[(-5.4,2.4,1.0,3.8),(0,2.4,0,3.4),(5.4,2.4,1.0,3.8)],cadre=False)
for a,b in((-6.6,-4.2),(4.2,6.6)): boite('verre',a,1.0,.12,b,3.8,.16,'verre'); [fini('noir',x-.03,1.0,.08,x+.03,3.8,.20) for x in(a+.03,(a+b)/2,b-.03)]; fini('noir',a,2.9,.08,b,2.95,.20)
for x in(-1.22,1.22): fini('laiton',x-.04,0,-.04,x+.04,3.4,.34)
fini('laiton',-1.26,3.36,-.04,1.26,3.44,.34); [(boite('verre',s*1.18-.02,0,-.95,s*1.18+.02,2.7,0,'verre'),fini('laiton',s*1.17-.03,1.0,-.9,s*1.17+.03,1.6,-.85)) for s in(-1,1)]
zone('Galerie Montclar',-L,-P,L,0,'magasin',H); zone('Atelier de restauration',-L,Z,.2,-P,'atelier'); zone('Réserve des œuvres',.2,Z,L,-P,'coffre'); zone('Ruelle',-14,-26.4,14,Z-.3,'ruelle')
# ── cimaise, corniche, plinthe
CO=[(0,-.5),(.05,-.5),(.06,-.4),(.14,-.32),(.15,-.2),(.26,-.10),(.30,0)]
for A,B in(((-L,H,-P),(L,H,-P)),((-L,H,0),(-L,H,-P)),((L,H,-P),(L,H,0)),((L,H,0),(-L,H,0))): moulure(0,'marbre_blanc',A,B,CO)
for x0,x1,z0,z1 in((-L,-L+.03,-P,0),(L-.03,L,-P,0),(-L,-6.25,-P,-P+.03),(-4.95,L,-P,-P+.03)): fini('marbre_blanc',x0,0,z0,x1,.24,z1); fini('laiton',x0-.004,3.86,z0-.004,x1+.004,3.89,z1+.004)
# ── les cloisons du parcours : on tourne autour, des tableaux des deux côtés
def cloison(x0,z0,x1,z1,m='vert_m',h=3.5): boite(m,x0,0,z0,x1,h,z1,'mur'); fini('marbre_blanc',x0-.02,0,z0-.02,x1+.02,.16,z1+.02,'d'); fini('laiton',x0-.015,h,z0-.015,x1+.015,h+.05,z1+.015)
cloison(-2.4,-5.1,2.4,-4.8); cloison(-5.0,-9.9,-4.7,-6.6); cloison(4.7,-9.9,5.0,-6.6)
def toile(i,x,z,r,y=2.0): M['butin'].append(dict(k='toile',x=round(x,3),y=y,z=round(z,3),r=r,i=i%8)); lueur(x+.75*math.sin(r),3.75,z+.75*math.cos(r),30,(1,.88,.70),.05,False); fini('laiton',x-.03 if abs(math.sin(r))<.5 else x-.02,3.42,z-.02,x+.03,3.46,z+.03)
toile(0,-1.2,-4.77,0); toile(1,1.2,-4.77,0); toile(2,0,-5.13,pi); toile(3,-5.03,-8.25,-pi/2); toile(4,5.03,-8.25,pi/2); toile(5,-L+.03,-4.2,pi/2); toile(6,L-.03,-4.2,-pi/2); toile(7,-L+.03,-10.4,pi/2); toile(2,L-.03,-10.4,-pi/2); toile(5,-1.8,-P+.03,0); toile(0,1.8,-P+.03,0)
# ── socles éclairés
def socle(k,x,z,h=1.0,r=0,w=.5,vol=True,m='blanc_m',y=0):
    fini(m,x-w/2,0,z-w/2,x+w/2,h,z+w/2,'d'); fini('noir',x-w/2-.012,0,z-w/2-.012,x+w/2+.012,.05,z+w/2+.012); fini('laiton',x-.09,h-.22,z+w/2,x+.09,h-.14,z+w/2+.006); bloc(x-w/2,0,z-w/2,x+w/2,h,z+w/2); lueur(x,3.9,z+.35,44,(1,.92,.80),.05,False)
    M['butin' if vol else 'props'].append(dict(k=k,x=round(x,3),y=round(h+y,3),z=round(z,3),r=r))
socle('buste',-3.6,-2.4,1.15,.4); socle('vase',2.4,-3.9,1.05); socle('bronze',-6.7,-6.6,1.0,.6); socle('elephant',6.7,-6.6,1.0,-.6); socle('vase',-2.5,-9.6,1.05); socle('buste',2.5,-9.6,1.15,-.3); socle('baleine',0,-8.0,.95,.5,.62); socle('laiton_v',-7.6,-12.6,.9); socle('laiton_v',7.6,-12.6,.9)
# ── au milieu : la statue gothique, le canon, la maquette du trois-mâts, les lions
fini('granit',-.75,0,-3.55,.75,.35,-2.05,'d'); M['props'].append(dict(k='m:gothic_statue',x=0,y=.35,z=-2.8,r=0)); creux(-.75,0,-3.55,.75,2.2,-2.05); lueur(0,4.4,-1.8,80,(1,.90,.76),.06)
M['props']+=[dict(k='m:cannon_01',x=-7.4,y=0,z=-1.6,r=.5),dict(k='m:dutch_ship_medium',x=7.3,y=.92,z=-1.7,r=pi/2)]; bloc(-8.4,0,-2.6,-6.5,1.1,-.7)
fini('comptoir',6.75,0,-2.7,7.85,.92,-.7,'d'); boite('verre',6.75,.92,-2.7,7.85,2.35,-.7,'verre'); bloc(6.75,0,-2.7,7.85,2.35,-.7)
for x in(-3.2,3.2): M['props'].append(dict(k='m:lion_head',x=x,y=2.9,z=-P+.10,r=0))
# ── vitrines : armes anciennes, bijoux, monnaies
vitrine(-7.6,-8.2,2.2,pi/2,[('katana',-.5,.06),('katana',.55,-.06)]); vitrine(7.6,-8.2,2.2,-pi/2,[('collier_rubis',-.8,0),('collier',-.4,.05),('bague_emeraude',0,0),('collier_rubis',.4,.05),('bague_saphir',.8,0)])
vitrine(-3.4,-12.4,2.0,0,[(['pieces_or','montre_or','pieces_or'][i%3],-.75+.375*i,0) for i in range(5)]); vitrine(3.4,-12.4,2.0,0,[(['diamants','pieces_or','bague_saphir'][i%3],-.75+.375*i,0) for i in range(5)])
# ── l'accueil, près de l'entrée
fini('noir',2.6,0,-1.8,5.4,.96,-1.2,'d'); fini('plateau',2.54,.96,-1.86,5.46,1.01,-1.14); fini('laiton',2.6,.10,-1.82,5.4,.14,-1.8); bloc(2.55,0,-1.85,5.45,1.01,-1.15); M['caisses']=[dict(x=4.6,y=1.01,z=-1.5,r=pi)]; M['butin'].append(dict(k='terminal',x=3.9,y=1.01,z=-1.6,r=pi)); poser('lampe_bureau',3.0,1.01,-1.45,0,0); lueur(3.0,1.27,-1.5,12,(1,.76,.44),.05)
# ── bancs, cordons, plafonnier vitré
for x,z in((0,-6.7),(0,-11.2)): fini('comptoir',x-.95,.36,z-.24,x+.95,.44,z+.24); [fini('noir',x+a-.03,0,z-.2,x+a+.03,.36,z+.2) for a in(-.75,.75)]; bloc(x-.95,0,z-.24,x+.95,.44,z+.24)
for x in(-1.75,1.75):
    for z in(-1.8,-3.8): tour(0,'laiton',(x,0,z),[(0,0),(.16,0),(.16,.02),(.03,.05),(.022,.92),(.05,.95),(.04,1.0),(0,1.02)],14); bloc(x-.1,0,z-.1,x+.1,1,z+.1)
    tube(0,'rouge',[(x,.92-.22*math.sin(t*pi),-1.8-2.0*t) for t in np.linspace(0,1,9)],.018,6)
for x in(-4.6,4.6):
    for z in(-3.2,-7.0,-11.0): dalle(x,H-.04,z,2.6,2.2,62,(.96,.97,1))
dalle(0,H-.04,-6.0,2.6,7.0,120,(.96,.97,1)); [fini('noir',x-.04,H-.10,-9.6,x+.04,H-.03,-2.4) for x in(-1.35,-.45,.45,1.35)]; [fini('noir',-1.35,H-.10,z-.03,1.35,H-.03,z+.03) for z in np.arange(-9.5,-2.3,1.42)]
bouquet('plante',-L+.6,-P+.6) ; bloc(-L+.15,0,-P+.2,-L+1.0,1.2,-P+1.0)
# ── l'atelier de restauration : chevalets, établi, vidéo, coffre des petites pièces
dalle(-4.4,3.54,-17.0,2.4,.26,96,(1,.96,.88)); surete(2,-1.0,Z+.42,0,type='mecanique'); fini('bois',-L+.02,.86,-18.6,-L+.85,.92,-15.0); fini('comptoir',-L+.05,0,-18.55,-L+.80,.86,-15.05,'d'); bloc(-L,0,-18.6,-L+.85,.92,-15.0)
for z in(-17.8,-16.0): poser('lampe_bureau',-L+.35,.92,z,pi/2,0); lueur(-L+.45,1.18,z,12,(1,.80,.5),.04)
M['butin']+=[dict(k='elephant',x=-L+.42,y=.92,z=-17.0,r=pi/2),dict(k='vase',x=-L+.42,y=.92,z=-15.4,r=0),dict(k='bronze',x=-L+.45,y=.92,z=-18.3,r=pi/2)]
for x,z,r in((-3.2,-15.2,.5),(-4.6,-18.6,2.6)): [tube(0,'bois',[(x+a*math.cos(r),0,z-a*math.sin(r)),(x,2.0,z)],.022,6) for a in(-.4,.4)]; tube(0,'bois',[(x-.5*math.sin(r),0,z-.5*math.cos(r)),(x,1.9,z)],.02,6); creux(x-.3,0,z-.3,x+.3,1.9,z+.3)
M['butin']+=[dict(k='toile',x=-3.2+.10*math.sin(.5),y=1.45,z=-15.2+.10*math.cos(.5),r=.5,i=4),dict(k='toile',x=-4.6+.10*math.sin(2.6),y=1.45,z=-18.6+.10*math.cos(2.6),r=2.6,i=6)]
fini('comptoir',-3.7,.72,Z,-2.2,.77,Z+.8); [fini('comptoir',x,0,Z,x+.05,.72,Z+.8) for x in(-3.7,-2.25)]; creux(-3.7,0,Z,-2.2,.77,Z+.8); M['props']+=[dict(k='pc',x=-3.2,y=.77,z=Z+.3,r=0),dict(k='l_enregistreur',x=-2.5,y=.77,z=Z+.35,r=0),dict(k='chaise',x=-3.0,y=0,z=Z+1.4,r=.3),dict(k='l_alarme',x=-4.4,y=1.3,z=-P-.24,r=pi)]; pt('enregistreur',-2.5,Z+1.4,pi); M['points']['alarme']=[-4.4,0,-P-.9,0]
M['props']+=[dict(k='m:wooden_crate_01',x=-7.9,y=0,z=-14.6,r=.1),dict(k='m:wooden_crate_02',x=-.6,y=0,z=-14.5,r=-.1)]; bloc(-8.5,0,-15.0,-7.3,.7,-14.0); bloc(-1.1,0,-15.0,-.1,.7,-14.1)
# ── la réserve : coffres, rayonnages, caisses d'œuvres
dalle(4.6,3.54,-17.0,3.0,.5,64,(.84,.92,1)); surete(3,2.5,Z+.5,0,type='electronique'); surete(3,5.2,Z+.5,0,type='electronique'); surete(2,L-.42,-16.4,-pi/2,type='annexe')
for y in(.45,1.05,1.65): fini('zinc',1.0,y-.03,-P-.85,7.6,y,-P-.22)
for x in(1.02,3.2,5.4,7.58):
    for z in(-P-.83,-P-.25): fini('zinc',x-.02,0,z-.02,x+.02,2.1,z+.02,'d')
creux(1.0,0,-P-.85,7.6,2.1,-P-.2); KB=['vase','buste','bronze','lingot','elephant','laiton_v','katana','lingot','baleine']
for j,y in enumerate((.45,1.05,1.65)): M['butin']+=[dict(k=KB[(i*2+j*3)%9],x=round(1.55+i*1.1,3),y=y,z=-P-.52,r=pi+.2*(i%3-1)) for i in range(6) if j<2 or KB[(i*2+j*3)%9]!='buste']
M['props'].append(dict(k='m:treasure_chest',x=7.9,y=0,z=Z+.7,r=-.7)); bloc(7.4,0,Z+.2,8.5,.7,Z+1.2)
M['gates']['arriere']=dict(x0=-7.35,y0=0,z0=Z-.25,x1=-6.25,y1=2.15,z1=Z-.05); pt('porte',-6.8,Z-.15,0); M['gates']['chambre']=dict(x0=.05,y0=0,z0=-17.4,x1=.35,y1=2.2,z1=-16.2); M['points']['chambre']=[-.6,0,-16.8,pi/2]
cam(-L+.3,4.4,-.4,2.4); cam(L-.3,4.4,-P+.3,-.8); cam(-L+.3,4.4,-P+.3,.8); cam(-L+.3,3.3,Z+.4,.7); cam(.6,3.3,-P-.5,2.4)
# ── rue, façade à colonnes, voisins, ruelle
rue(0,0); fini('pierre',-L-.4,H-.2,-.0,L+.4,H+.9,.55); fini('marbre_blanc',-L-.5,H+.9,-.1,L+.5,H+1.1,.75); fini('noir',-4.4,H-.02,.56,4.4,H+.72,.60); panneau('ens_galerie',-4.3,4.3,H+.02,H+.68,.61); TX['ens_galerie']=('ens_galerie',1)
for x in(-8.2,-2.5,2.5,8.2): tour(0,'marbre_blanc',(x,0,.62),[(0,0),(.34,0),(.34,.18),(.27,.24),(.25,.4),(.22,H-.7),(.27,H-.55),(.34,H-.45),(.34,H-.2),(0,H-.2)],22); bloc(x-.3,0,.32,x+.3,H-.2,.92); lueur(x,.35,1.15,34,(1,.80,.52),.05)
fini('immeuble',-L-.3,H+.9,Z-.3,L+.3,15,.1,'d')
for x0,x1,h,m in((-26,-L-.4,15,'bleu'),(L+.4,26,22,'rouge')): fini('pierre',x0,0,Z-.3,x1,4,.25,'d'); fini('immeuble',x0,4,Z-.3,x1,h,.25,'d'); fini('pierre',x0,4,.2,x1,4.25,.45); bloc(x0,0,Z-.3,x1,4,.25,'mur')
z0=Z-.3; sol('asphalte',-26,z0-5.7,26,z0); [fini('brique',a,0,z0-6.3,b,h,z0-5.7,'d') for a,b,h in((-26,-6,9),(-6,8,12),(8,26,8))]; limite(-26,z0-6.1,26,z0-5.7); limite(-14.6,z0-5.7,-14.2,z0); limite(14.2,z0-5.7,14.6,z0); limite(-14.6,z0,-14.2,0); limite(14.2,z0,14.6,0)
meuble('poubelle',-4.2,z0-.55,pi,0,(.8,1.15,.9)); lueur(-6.8,2.55,z0-.45,240,(1,.68,.36),.10); tour(0,'globe',(-6.8,2.6,z0-.15),[(0,-.08),(.08,0),(0,.08)],10)
for x in(-10.5,8): lueur(x,3.6,z0-5.3,330,(1,.70,.40),.10); tour(0,'globe',(x,3.6,z0-5.55),[(0,-.1),(.08,0),(0,.1)],10)
pt('entree',0,2.4,pi); pt('dehors',3.2,3.0,pi); pt('arriere',-6.8,z0-1.4,0); pt('caissier',4.0,-.62,pi); pt('devant',4.0,-2.65,0); pt('bouton',3.2,-.62,pi); pt('garde',-2.7,-3.4,0); pt('coffre',2.5,-18.6,pi); pt('sortie_ruelle',-11.5,z0-2.8,-pi/2); pt('sortie_moto',-9.6,z0-3.0,pi/2); pt('sortie_voiture',3,z0-3.0,pi/2); pt('sortie_rue',6.0,5.8,pi/2); pt('police1',-11,6,1.2); pt('police2',10,7,-1.2); pt('police3',12.5,z0-3.2,-pi/2)
for x,z in((-3.8,-3.8),(4.4,-3.9),(-6.2,-5.4),(5.9,-10.8),(.9,-10.4),(-2.2,-7.4),(2.4,-7.6)): M['pnj'].append([x,z])
M['bornes']=[-15,z0-6.7,15,15]
