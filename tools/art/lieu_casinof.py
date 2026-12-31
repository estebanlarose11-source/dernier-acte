# Le Casino du Lac, étage 1 : la direction financière. L'ascenseur s'ouvre sur un petit hall ; derrière, les bureaux, le comptage, la réserve de jetons et la grande salle des coffres.
exec(open('tools/art/kit_grand.py').read())
TX['ens_casinof']=('ens_casinof',1); L=12.0; H=3.7; rs=np.random.default_rng(21); NO='nuitp'
# ───── sols et plafonds
sol('marbre',-5,-6,5,0); sol('moquette',-L,-16,-5,0); sol('moquette',5,-16,L,0); sol('moquette',-5,-16,5,-6); sol('moquette',-L,-18.5,L,-16); sol('beton',-L,-28,-3,-18.5); sol('beton',-3,-28,5.5,-18.5); sol('beton',5.5,-28,L,-18.5); sol('coffre_sol',-L,-42,4,-28)
plaf('plafond',-L,-28,L,0,H); plaf('beton_plafond',-L,-42,4,-28,H)
# ───── murs
mm(NO,'x',.15,-L-.3,L+.3,0,H,[(-3.0,1.3,2.3),(0,1.5,2.35),(3.0,1.3,2.3)],e=.15,cadre=False)
for s in(-1,1): mm(NO,'z',s*(L+.15),-28,0,0,H,e=.15)
mm('noyer','z',-5,-6,0,0,H,[(-3.2,1.3,2.3)]); mm('noyer','z',5,-6,0,0,H,[(-3.2,1.3,2.3)]); mm('noyer','x',-6,-5,5,0,H,[(3.6,1.4,2.3)])
mm(NO,'z',1.2,-16,-6,0,H,[(-9.2,1.5,2.3)]); mm(NO,'x',-16,-L,L,0,H,[(-6.6,1.5,2.3),(3.7,1.5,2.3),(9.6,1.4,2.3)])
mm('blanc_s','x',-18.5,-L,L,0,H,[(-7.0,1.4,2.3),(1.2,1.4,2.3),(8.7,1.6,2.4)]); mm('blanc_s','z',-3,-28,-18.5,0,H,[(-23,1.4,2.3)]); mm('blanc_s','z',5.5,-28,-18.5,0,H,[(-25.4,1.4,2.3)])
mm('acier','x',-28,-L-.3,4.2,0,H,[(-1.0,1.6,2.3)],e=.2); mur('brique','x',-28,4.2,L+.3,H+.3,[(9.0,2.4,0,2.6)],e=.2,cadre=False)
mm('beton_mur','z',-L-.15,-42,-28,0,H,e=.15); mm('beton_mur','z',4.15,-42,-28.2,0,H,e=.15); mm('beton_mur','x',-42.15,-L-.3,4.3,0,H,e=.15); mm('acier','x',-33,-L,4,0,H,[(-4.0,1.8,2.4)],e=.25)
# ───── le hall : trois ascenseurs, le comptoir de l'accueil
for x in(-3.0,0,3.0):
    w=.75 if x==0 else .65; h=2.35 if x==0 else 2.3; boite('rien',x-w,0,.0,x+w,h,.3,'limite') if x else None; fini('laiton',x-w-.09,0,-.03,x-w,h+.09,.02); fini('laiton',x+w,0,-.03,x+w+.09,h+.09,.02); fini('laiton',x-w-.09,h,-.03,x+w+.09,h+.09,.02)
    if x: fini('chrome',x-w,0,.02,x-.006,h,.05); fini('chrome',x+.006,0,.02,x+w,h,.05)
    fini('feu',x-.09,h+.16,-.02,x+.09,h+.26,.0)
sol('marbre',-1.3,0,1.3,2.0); plaf('plafond',-1.3,0,1.3,2.0,2.5); mm('chrome','z',-1.3,.3,2.0,0,2.5,e=.05); mm('chrome','z',1.3,.3,2.0,0,2.5,e=.05); mm('chrome','x',2.0,-1.35,1.35,0,2.5,e=.05); [fini('laiton',s*1.24-.015,.92,.4,s*1.24+.015,.97,1.9) for s in(-1,1)]; dalle(0,2.45,1.0,1.2,.5,26,(1,.92,.80)); M['seuils']+=[dict(x0=-.8,z0=-.2,x1=.8,z1=.6,y=0)]
fini('noyer',-1.6,0,-5.2,1.6,1.06,-4.5,'d'); fini('plateau',-1.7,1.06,-5.28,1.7,1.11,-4.42); fini('laiton',-1.62,.1,-4.5,1.62,.16,-4.48); bloc(-1.65,0,-5.25,1.65,1.11,-4.45); prop('pc',.4,1.11,-4.9,0); M['caisses']=[dict(x=-.9,y=1.11,z=-4.85,r=0)]
panneau('ens_casinof',-2.2,2.2,2.55,2.98,-5.86); lueur(0,2.9,-5.3,30,(1,.80,.52),.05)
for x in(-4.3,4.3): bouquet('plante',x,-.7); bloc(x-.36,0,-1.06,x+.36,1.2,-.34)
for x in(-2.4,0,2.4): dalle(x,H-.04,-3,.7,.7,70,(1,.88,.68))
# ───── à gauche : la direction financière, un grand plateau
for i,(x,z,r) in enumerate(((-10.2,-3.2,pi/2),(-7.0,-3.2,-pi/2),(-10.2,-7.4,pi/2),(-7.0,-7.4,-pi/2),(-10.2,-11.6,pi/2),(-7.0,-11.6,-pi/2),(-2.6,-9.4,pi/2),(-2.6,-13.2,pi/2))):
    bureau(x,z,r,m='noyer'); s=1 if r>0 else -1; (emp(x-.85*s,z,r,'table',['Business_Female_01','Business_Male_01','Business_Female_03','Business_Male_07','Business_Female_04','Business_Male_05'][i%6]) if i not in(3,7) else None); fini('vert_s',x+.45*s-.02,0,z-.9,x+.45*s+.02,1.25,z+.9); bloc(x+.45*s-.03,0,z-.9,x+.45*s+.03,1.25,z+.9)
for z in(-3,-7.4,-12): dalle(-8.6,H-.04,z,2.4,.32,96,(1,.92,.80))
for z in(-8.5,-13): dalle(-2,H-.04,z,2.4,.32,96,(1,.92,.80))
fini('zinc',-L+.02,0,-15.6,-L+.5,2.0,-13.6); bloc(-L,0,-15.6,-L+.52,2.0,-13.6); [fini('chrome',-L+.5,y,-15.55+q*.65,-L+.515,y+.42,-14.95+q*.65) for q in range(3) for y in(.1,.56,1.02,1.48)]
prop('m:fontaine',.6,0,-15.3,pi); bloc(.35,0,-15.55,.85,1.3,-15.05); bouquet('plante',-4.4,-6.7); bloc(-4.76,0,-7.06,-4.04,1.2,-6.34)
# ───── à droite : le bureau du directeur
fini('rouge',5.4,0,-14.6,10.6,.012,-8.2,'d'); fini('laiton',5.5,.012,-14.5,10.5,.014,-8.3,'d'); fini('nuit',5.56,.014,-14.44,10.44,.016,-8.36,'d'); bureau(8.6,-12.2,0,L_=2.6,m='noyer'); emp(8.6,-13.05,0,'table','Business_Male_06')
k0=compte(0); OBJ['biblio'](0,L=3.0); Repere(0,L-.34,0,-10.6,-pi/2).fin(k0); bloc(L-.62,0,-12.15,L,2.7,-9.05); surete(3,2.0,-15.4,0,type='electronique')
for x,r in((7.4,0),(9.8,0)): poser('fauteuil',x,0,-9.7,pi); bloc(x-.45,0,-10.15,x+.45,.6,-9.25)
for i,(x,z,r) in enumerate(((1.38,-12.6,pi/2),(L-.06,-5.0,-pi/2))): obj('toile',x,1.75,z,r,i=[3,9][i]); lueur(x+.5*(1 if r>0 else -1),2.7,z,12,(1,.86,.66),.05,False)
bouquet('canape',8.4,-.9,pi); bloc(7.3,0,-1.4,9.5,.84,-.4); fini('plateau',7.7,.38,-3.2,9.1,.43,-2.4); [fini('laiton',x-.02,0,z-.02,x+.02,.38,z+.02) for x in(7.8,9.0) for z in(-3.1,-2.5)]; bloc(7.7,0,-3.2,9.1,.43,-2.4); obj('bronze',8.4,.43,-2.8,.4); obj('whisky',8.9,.43,-2.6); 
for z in(-3,-11.5): dalle(8.4,H-.04,z,2.0,.32,104,(1,.88,.70))
bouquet('plante',11.4,-15.3); bloc(11.04,0,-15.66,11.76,1.2,-14.94)
# ───── le couloir du personnel
for x in(-8,-1,6): dalle(x,H-.04,-17.2,2.2,.24,46,(.98,.96,.92))
# ───── le comptage
for i,z in enumerate((-20.7,-23.4,-26.1)): table_compter(-11.0,-6.6,z,3,'t',0,('Business_Female_02','Business_Male_03','Business_Female_04'),-1 if i%2 else 1) if i!=1 else table_compter(-11.0,-6.6,z,2,'t')
for z in(-20.4,-24,-27.0): dalle(-7.6,H-.04,z,3.0,.4,88,(.95,.97,1))
surete(2,-3.55,-20.1,-pi/2,type='mecanique'); fini('zinc',-5.6,0,-27.75,-3.6,1.0,-27.1); bloc(-5.6,0,-27.75,-3.6,1.0,-27.1); [brique(-5.2+i*.62,1.0,-27.42,.1*i,'t') for i in range(3)]
# ───── la réserve de jetons
for z in(-20.4,-22.6):
    rayon_acier(-1.6,3.4,z,et=(.05,.62,1.18,1.72),p=.32)
    for y in(.05,.62,1.18):
        for j in range(8): x=-1.45+j*.60; fini('noir',x,y,z-.26,x+.52,y+.03,z+.26); jetons(x+.06,y+.03,z-.2,20,.20)
for i,(x,y,z) in enumerate(((-1.2,1.72,-20.4),(.2,1.72,-20.4),(1.6,1.72,-20.4),(-.5,1.72,-22.6),(.9,1.72,-22.6),(2.6,1.72,-22.6),(-.3,.90,-25.1),(.9,.90,-25.1),(2.1,.90,-25.1))): obj('jetons',x,y,z,.2*(i%3-1))
fini('chrome',-1.0,.84,-25.5,3.0,.90,-24.6); [fini('chrome',x-.03,0,z-.03,x+.03,.84,z+.03,'d') for x in(-.9,2.9) for z in(-25.4,-24.7)]; bloc(-1.0,0,-25.5,3.0,.9,-24.6); emp(.4,-26.1,0,'table','Business_Male_02'); emp(2.2,-26.1,0,'table','Business_Female_02'); [jetons(-.6+.9*i,.90,-24.95,15,.16) for i in range(4)]
for z in(-20,-24,-27): dalle(1.4,H-.04,z,2.6,.4,72,(1,.95,.86))
# ───── la sortie de service
for z in(-20.5,-25.5): dalle(8.8,H-.04,z,2.4,.4,64,(1,.97,.90))
for x,z in((6.4,-19.6),(11.3,-20.0),(11.3,-21.4)): bouquet('palette',x,z,.1); bloc(x-.7 if x<7 else 10.6,0,z-.6,x+.6 if x<7 else L,1.1,z+.6)
[prop('m:casier',11.7,0,-23.8-2.0*i,-pi/2) for i in range(2)]; bloc(11.45,0,-26.8,L,1.9,-22.8); emp(7.0,-21.8,pi/2,'work','Construction_Male_02')
M['gates']['arriere']=dict(x0=7.8,y0=0,z0=-28.1,x1=10.2,y1=2.6,z1=-27.9)
# ───── les coffres, puis la grande salle
M['gates']['chambre']=dict(x0=-1.8,y0=0,z0=-28.12,x1=-.2,y1=2.3,z1=-27.88); M['points']['chambre']=[-1.0,0,-27.1,pi]; M['gates']['haute']=dict(x0=-4.9,y0=0,z0=-33.15,x1=-3.1,y1=2.4,z1=-32.85); M['points']['haute']=[-4.0,0,-32.0,pi]
fini('chrome',-5.1,2.4,-32.74,-2.9,2.55,-32.66); [fini('jaune',x,0,-32.74,x+.14,2.4,-32.70) for x in(-5.08,-3.06)]
for x in(-9,-2,2): dalle(x,H-.04,-30.4,2.0,.3,70,(.86,.94,1))
surete(3,3.5,-31.4,-pi/2,type='mecanique'); surete(3,-10.4,-28.65,0,type='electronique'); surete(3,-8.6,-28.65,0,type='mecanique'); surete(2,-6.6,-28.6,0,type='mecanique')
fini('metal',-L+.02,0,-32.7,-L+.5,2.6,-29.3); bloc(-L,0,-32.7,-L+.52,2.6,-29.3); [fini('chrome',-L+.5,.12+j*.40,-32.6+i*.62,-L+.515,.48+j*.40,-32.05+i*.62) for i in range(5) for j in range(6)]
for x in(-8,-4,0): dalle(x,H-.04,-35.5,2.2,.4,90,(.9,.95,1)); dalle(x,H-.04,-39.5,2.2,.4,90,(.9,.95,1))
for x,z in((-10.4,-35.4),(-8.4,-35.4),(-10.4,-37.8),(-8.4,-37.8)): palette_billets(x,z)
rayon_acier(-6.4,-1.0,-41.4); [brique(-6.0+i*.92,y+.01,-41.35,.05*(i%3-1),'c') for y in(.05,.60,1.30) for i in range(6)]
rayon_acier(-11.6,-7.2,-41.4); [brique(-11.2+i*.92,y+.01,-41.35,.05*(i%3-1),'c') for y in(.05,.60,1.30) for i in range(5)]
fini('acier',1.6,0,-40.8,3.4,.62,-35.0,'d'); bloc(1.6,0,-40.8,3.4,.62,-35.0); [obj('lingot',2.0+.32*(i%3),.63,-40.2+(i//3)*.95) for i in range(12)]; [obj(k,3.05,.63,-39.9+.8*i,.3*i) for i,k in enumerate(('montre_or','diamants','collier_rubis','pieces_or','diamants','bague_saphir'))]
lueur(2.4,2.0,-38,30,(1,.80,.46),.08)
fini('noir',-4.6,0,-38.2,-2.0,.9,-37.0,'d'); fini('velours',-4.7,.9,-38.3,-1.9,.94,-36.9); bloc(-4.7,0,-38.3,-1.9,.94,-36.9); [brique(-4.2+.6*i,.94,-37.6,.1*i,'c') for i in range(4)]
# ───── les papiers à trouver : trois au hasard parmi eux
M['documents']=[[-9.75,.78,-3.2],[-7.45,.78,-7.4],[-9.75,.78,-11.6],[-2.15,.78,-9.4],[-2.15,.78,-13.2],[9.3,.78,-12.0],[8.0,.44,-2.7],[-6.9,.91,-20.7],[2.7,.91,-25.0],[-1.4,1.12,-4.8]]
# ───── caméras, cour de service, ruelle
cam(-L+.3,3.3,-.5,2.3); cam(4.7,3.3,-.4,-2.4); cam(L-.3,3.3,-15.6,-.8); cam(-L+.3,3.3,-18.9,2.3); cam(5.2,3.3,-27.6,-.8); cam(3.7,3.3,-28.6,-2.4); cam(-L+.3,3.3,-41.6,.8); cam(11.7,3.3,-18.8,-2.4)
sol('asphalte',4.3,-41.5,26,-28.2); fini('brique',4.3,H,-41.9,4.6,7.5,-28.2,'d'); fini('immeuble',-L-.3,H+.3,-42.3,4.3,14,.3,'d'); fini('immeuble',4.3,H+.3,-28.0,L+.3,14,.3,'d'); fini('brique',4.3,0,-42.1,26,9,-41.5,'d'); fini('brique',L+.3,0,-28.2,26,7,-27.6,'d')
limite(4.3,-41.7,26,-41.4); limite(L+.3,-28.3,26,-28.0); limite(17.8,-41.5,18.2,-28.2); meuble('poubelle',5.2,-29.6,pi/2,0,(.8,1.15,.9)); meuble('poubelle',5.2,-30.9,pi/2,0,(.8,1.15,.9)); lueur(9,3.3,-28.7,260,(1,.72,.42),.10); tour(0,'globe',(9,3.35,-28.35),[(0,-.08),(.08,0),(0,.08)],10); lueur(14,4.2,-40.8,330,(1,.70,.40),.10)
# ───── zones, points
zo('Direction du casino',-5,-6,5,0,'magasin'); zo('Direction financière',-L,-16,1.2,0,'atelier'); zo('Bureau du directeur',1.2,-16,L,0,'atelier'); zo('Couloir du personnel',-L,-18.5,L,-16,'reserve'); zo('Salle de comptage',-L,-28,-3,-18.5,'reserve'); zo('Réserve de jetons',-3,-28,5.5,-18.5,'reserve'); zo('Sortie de service',5.5,-28,L,-18.5,'reserve'); zo('Salle des coffres',-L,-33,4,-28,'coffre'); zo('Grande réserve',-L,-42,4,-33,'coffre'); zo('Cour de service',4.3,-42,18,-28.2,'ruelle')
pt('entree',0,-.8,pi); pt('dehors',0,1.1,pi); pt('arriere',9.0,-29.6,0); pt('porte',9.0,-28.0,0); pt('caissier',0,-5.55,0); pt('devant',0,-3.7,pi); pt('bouton',-1.2,-5.6,0); pt('garde',3.9,-2.0,-pi/2); pt('coffre',-8.6,-30.2,pi); pt('enregistreur',5.2,-14.4,pi); pt('alarme',-3.4,-17.2,pi/2)
pt('sortie_ruelle',15.6,-38.5,pi/2); pt('sortie_moto',12.0,-33.0,pi/2); pt('sortie_voiture',12.0,-33.0,pi/2); pt('sortie_rue',0,1.2,0); pt('police1',-.6,1.2,pi); pt('police2',.6,1.0,pi); pt('police3',16.4,-31,-pi/2); prop('l_alarme',-3.4,1.25,-18.34,0); prop('l_enregistreur',5.2,.77,-15.4,0); fini('noyer',4.9,0,-15.75,5.5,.77,-15.1,'d'); bloc(4.9,0,-15.8,5.5,.77,-15.1)
for q in((-3.2,-1.6),(2.6,-3.0),(-2.4,-3.2),(1.4,-1.6),(3.0,-9.0),(4.6,-11.0),(-4.0,-11.0),(-8.6,-14.4),(6.4,-6.6)): M['pnj'].append(list(q))
M['gardes']=[[2.0,0,-17.2,pi/2],[6.6,0,-24.0,pi],[-9.0,0,-17.2,pi/2],[-2.4,0,-26.8,0]]
M['bornes']=[-15,-43,19,4]; M['deco']=dict(lot='produit',planche='produits',store=0,neon=[],zpol=2.0,rue='dedans',w=20)
