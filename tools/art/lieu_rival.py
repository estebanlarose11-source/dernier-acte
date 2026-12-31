# Les repaires des trois bandes : même plan solide (entrée, grande salle, production, bureau du chef, réserve), trois vies différentes. LIEU : r_loups, r_freres, r_cercle.
exec(open('tools/art/kit_grand.py').read())
G=LIEU[2:]; W=11.0; H=3.6; HA=5.6 if G!='cercle' else 3.9; rs=np.random.default_rng({'loups':41,'freres':42,'cercle':43}[G]); ENS={'loups':'ens_loups','freres':'ens_fratrie','cercle':'ens_cercle'}[G]; TX[ENS]=(ENS,1)
MU={'loups':'beton_mur','freres':'creme','cercle':'noyer'}[G]; SO={'loups':'beton','freres':'carrelage','cercle':'moquette'}[G]; FA={'loups':'brique','freres':'pierre','cercle':'pierre'}[G]; BU={'loups':'comptoir','freres':'comptoir','cercle':'noyer'}[G]
HOM={'loups':('Male_Adult_13','Sports_Male_02','Male_Adult_10'),'freres':('Male_Adult_08','Male_Adult_02','Male_Adult_20'),'cercle':('Business_Male_02','Business_Male_05','Business_Male_02')}[G]
# ───── sols, plafonds, murs
sol('marbre' if G=='cercle' else SO,-W,-8,W,0); sol(SO,-W,-24,W,-8); sol('beton' if G!='cercle' else 'parquet',-W,-34,4,-24); sol('coffre_sol',-W,-44,4,-34)
plaf('plafond' if G!='loups' else 'beton_plafond',-W,-8,W,0,H); plaf('plafond' if G=='cercle' else 'beton_plafond',-W,-24,W,-8,HA); plaf('beton_plafond',-W,-44,4.3,-24,H)
mm(FA,'x',.15,-W-.3,W+.3,0,HA+.5,[(0,1.8,2.5)],e=.15,cadre=False)
for s in(-1,1): mm(MU,'z',s*(W+.15),-24,0,0,HA,e=.15)
mm(MU,'x',-8,-W,W,0,HA,[(-4.0,1.6,2.4),(6.0,1.5,2.3)]); mm('blanc_s' if G!='cercle' else MU,'x',-24,-W-.3,4.3,0,HA,[(0,1.6,2.4)],e=.15); mur('brique','x',-24,4.3,W+.3,HA+.3,[(8.0,2.4,0,2.6)],e=.2,cadre=False)
mm('beton_mur','z',-W-.15,-44,-24,0,H,e=.15); mm('beton_mur','z',4.15,-44,-24.2,0,H,e=.15); mm('beton_mur','x',-44.15,-W-.3,4.3,0,H,e=.15); mm('acier','x',-34,-W,4,0,H,[(0,1.7,2.4)],e=.25); mm('blanc_s','z',-2.6,-33.8,-24,0,H,[(-29.0,1.5,2.3)])
# ───── l'entrée
if G=='loups':
    fini('comptoir',-9.2,0,-5.4,-5.4,1.02,-4.7,'d'); fini('zinc',-9.3,1.02,-5.5,-5.3,1.06,-4.6); bloc(-9.3,0,-5.5,-5.3,1.06,-4.6); prop('m:banc_attente',6.0,0,-1.0,pi); bloc(5.0,0,-1.4,7.0,.8,-.6); prop('m:frigo_boisson',10.4,0,-3.0,-pi/2); bloc(10.0,0,-3.5,W,1.9,-2.5); prop('m:casier',10.6,0,-5.6,-pi/2); bloc(10.3,0,-6.65,W,1.9,-4.6)
    fini('liege',-10.98,1.2,-3.4,-10.94,2.3,-1.4)
if G=='freres':
    fini('comptoir',-9.2,0,-5.4,-5.4,1.02,-4.7,'d'); fini('plateau',-9.3,1.02,-5.5,-5.3,1.07,-4.6); bloc(-9.3,0,-5.5,-5.3,1.07,-4.6)
    for i,x in enumerate((3.2,5.2,7.2,9.2)):   # des dalles de marbre en exposition, et deux vraies sculptures
        k0=compte(0); cube(0,('marbre','plateau','marbre_mur','pierre')[i],-.7,.12,-.05,.7,2.0,.05); cube(0,'comptoir',-.75,0,-.25,.75,.12,.25,'d'); Repere(0,x,0,-6.9,.12*(i%2)).fin(k0); bloc(x-.8,0,-7.2,x+.8,2.0,-6.6)
    prop('m:gothic_statue',9.6,0,-1.6,-pi/2); bloc(9.1,0,-2.1,10.1,2,-1.1); fini('marbre_blanc',-10.6,0,-1.6,-9.8,.9,-.8,'d'); bloc(-10.6,0,-1.6,-9.8,.9,-.8); prop('m:lion_head',-10.2,.9,-1.2,pi/2)
if G=='cercle':
    fini('noyer',-9.6,0,-5.4,-5.0,1.06,-4.7,'d'); fini('plateau',-9.7,1.06,-5.5,-4.9,1.11,-4.6); fini('laiton',-9.6,.14,-4.7,-5.0,.18,-4.68); bloc(-9.7,0,-5.5,-4.9,1.11,-4.6); fini('noyer',-10.2,0,-7.8,-5.2,2.4,-7.5,'d')
    for y in(1.2,1.65,2.1):
        fini('laiton',-10.0,y-.02,-7.5,-5.4,y,-7.3)
        for i in range(14): prop('m:champagne' if i%3 else 'm:verre_v',-9.8+i*.33,y,-7.4,i)
    for x in(3.6,8.0): bouquet('canape',x,-1.0,pi); bloc(x-1.1,0,-1.5,x+1.1,.84,-.5); fini('plateau',x-.6,.40,-3.0,x+.6,.44,-2.2); [fini('laiton',x+a*.5-.02,0,z-.02,x+a*.5+.02,.40,z+.02) for a in(-1,1) for z in(-2.9,-2.3)]; bloc(x-.6,0,-3.0,x+.6,.44,-2.2)
    fini('tapis',-1.2,0,-7.6,1.2,.012,-.4) ; bouquet('plante',10.3,-7.2); bloc(9.94,0,-7.56,10.66,1.2,-6.84); obj('toile',W-.05,1.75,-4.4,-pi/2,i=5)
CX={'loups':-7.3,'freres':-7.3,'cercle':-7.3}[G]; M['caisses']=[dict(x=CX-.9,y=1.06 if G!='cercle' else 1.11,z=-5.05,r=0)]; prop('pc',CX+.8,1.06 if G!='cercle' else 1.11,-5.05,0)
panneau(ENS,-2.6,2.6,2.75,3.35,-7.87)
for x in(-7,0,7): dalle(x,H-.04,-3.8,2.0,.30,64,(1,.90,.72) if G=='cercle' else (1,.97,.92))
# ───── la grande salle
if G=='loups':
    for z in(-11.0,-14.6,-18.2):
        rayon_acier(-10.0,-3.2,z,p=.5,H_=3.2,et=(.05,1.15,2.25)); [prop('m:wooden_crate_0%d'%(1+i%2),x,1.15 if i<4 else 2.25,z,.1*(i%3-1)) for i,x in enumerate((-9.2,-7.4,-5.6,-3.9,-8.4,-4.8))]; [brique(-9.4+i*1.45,.05,z,.1*(i%3-1),'h' if i%2 else 'd') for i in range(5)]
    for x,z in((3.0,-11.0),(3.0,-13.4),(5.4,-11.0)): bouquet('palette',x,z,.1); bloc(x-.7,0,z-.65,x+.7,1.1,z+.65)
    prop('m:Barrel_01',10.2,0,-9.2,0); prop('m:barrel_03',10.3,0,-10.1,1); bloc(9.8,0,-10.5,W,1.0,-8.8)
    fini('comptoir',2.4,.76,-20.4,5.6,.82,-19.2); [fini('comptoir',x-.05,0,z-.05,x+.05,.76,z+.05,'d') for x in(2.6,5.4) for z in(-20.2,-19.4)]; bloc(2.4,0,-20.4,5.6,.82,-19.2); [brique(2.8+.7*i,.82,-19.8,.2*i,g) for i,g in enumerate('dhdt')]
    TRA=[(-6.6,-12.8,0,'work'),(-6.0,-16.4,pi,'work'),(3.4,-18.5,pi,'table'),(4.6,-21.2,0,'table'),(4.6,-12.4,-1.2,'phone')]
if G=='freres':
    for i,z in enumerate((-11.2,-15.6)):   # les scies à marbre
        fini('zinc',-9.6,0,z-.9,-5.8,.72,z+.9); fini(('marbre','plateau')[i],-9.3,.72,z-.7,-6.4,.80,z+.7); fini('jaune',-7.9,.8,z-1.05,-7.5,2.0,z-.85); fini('zinc',-7.95,1.75,z-1.0,-7.45,2.0,z+.6); bloc(-9.6,0,z-1.05,-5.8,1.4,z+.9); M['machines'].append(dict(k='polissoir',x=-7.7,y=.95,z=z+.1,r=pi/2))
    for i,x in enumerate((-9.6,-8.4,-7.2,-6.0)): k0=compte(0); cube(0,('marbre','pierre','plateau','marbre_mur')[i],-.06,.1,-1.1,.06,1.9,1.1); Repere(0,x,0,-21.4,0).fin(k0); bloc(x-.15,0,-22.5,x+.15,1.9,-20.3)
    for x,z in((3.6,-11.2),(6.4,-11.2)):
        fini('comptoir',x-1.0,.80,z-.5,x+1.0,.87,z+.5); [fini('comptoir',x+a*.9-.05,0,z+b*.4-.05,x+a*.9+.05,.80,z+b*.4+.05,'d') for a in(-1,1) for b in(-1,1)]; bloc(x-1.0,0,z-.5,x+1.0,.87,z+.5); brique(x-.5,.87,z,.2,'d'); brique(x+.4,.87,z,.4,'h')
    for x,z in((9.6,-15.0),(9.6,-17.2)): bouquet('palette',x,z,.1); bloc(x-.7,0,z-.65,x+.7,1.1,z+.65)
    prop('m:buste_m',1.8,0,-21.8,0); bloc(1.4,0,-22.2,2.2,.8,-21.4)
    rayon_acier(3.0,6.0,-20.6,p=.4,et=(.05,.7,1.4)); [brique(3.5+i*1.0,y+.01,-20.6,.1*i,g) for y,g in((.05,'h'),(.7,'d'),(1.4,'h')) for i in range(3)]
    TRA=[(-7.8,-12.9,pi,'work'),(-7.8,-17.4,pi,'work'),(3.6,-10.2,pi,'table'),(6.4,-10.2,pi,'table'),(4.4,-19.6,pi,'work')]
if G=='cercle':
    for x,z,k in((-6.6,-12.4,'m:poker_t'),(-6.6,-18.6,'m:poker_r')): prop(k,x,0,z,0); bloc(x-1.3,0,z-.8,x+1.3,.8,z+.8); lueur(x,2.4,z,26,(1,.80,.50),.08); [prop('m:bar_chair_round_01',x+1.0*math.cos(a),0,z+1.25*math.sin(a),-a) for a in(.8,2.3)]
    for i,(x,z) in enumerate(((3.0,-12.0),(3.0,-18.4),(8.6,-12.0))): bureau(x,z,0,m='noyer')
    [fini('laiton',x-.03,0,-8.2,x+.03,HA,-8.1) for x in(-10.9,10.9)]; fini('tapis',-9.4,0,-21.6,-3.8,.012,-9.8); bouquet('plante',-10.3,-22.8); bloc(-10.66,0,-23.16,-9.94,1.2,-22.44)
    obj('toile',-W+.05,1.75,-15.5,pi/2,i=2); obj('toile',W-.05,1.75,-16.0,-pi/2,i=10); obj('bronze',3.6,.78,-18.3,.5); obj('vase',9.0,.78,-11.9,0)
    [brique(x+a,.78,z+.1,.3*a,g) for (x,z),a,g in(((3.0,-12.0),-.5,'t'),((3.0,-18.4),-.55,'t'),((8.6,-12.0),-.5,'d'))]
    TRA=[(3.0,-12.85,0,'table'),(3.0,-19.25,0,'table'),(8.6,-12.85,0,'table'),(-6.6,-13.7,0,'talk'),(-6.0,-17.2,pi,'phone')]
for i,(x,z,r,an) in enumerate(TRA): emp(x,z,r,an,HOM[i%3])
for x in(-7,1,7.6): dalle(x,HA-.04,-12.5,2.4,.34,120 if G!='cercle' else 74,(1,.96,.88) if G!='cercle' else (1,.86,.62)); dalle(x,HA-.04,-19.5,2.4,.34,120 if G!='cercle' else 74,(1,.96,.88) if G!='cercle' else (1,.86,.62))
M['gates']['arriere']=dict(x0=6.8,y0=0,z0=-24.1,x1=9.2,y1=2.6,z1=-23.9)
# ───── derrière la grille : la production d'un côté, le bureau du chef de l'autre
M['gates']['chambre']=dict(x0=-.8,y0=0,z0=-24.12,x1=.8,y1=2.4,z1=-23.88); M['points']['chambre']=[0,0,-23.1,pi]
for i,z in enumerate((-26.4,-30.8)):
    fini('chrome',-9.8,.84,z-.55,-4.6,.90,z+.55); [fini('chrome',x-.03,0,q-.03,x+.03,.84,q+.03,'d') for x in(-9.6,-4.8) for q in(z-.45,z+.45)]; bloc(-9.8,0,z-.55,-4.6,.9,z+.55); [brique(-9.3+.9*j,.90,z+.12*(j%2),.3*j,'dh'[(i+j)%2]) for j in range(5)]
    prop('m:labo_kit' if i==0 else 'm:presse',-5.2,.90,z,0); emp(-7.8+i*1.2,z+1.0,pi,'table',HOM[i]); 
rayon_acier(-10.0,-4.0,-33.3,p=.3,et=(.05,.7,1.35)); [brique(-9.6+i*1.0,y+.01,-33.3,.1*i,'hd'[i%2]) for y in(.05,.7,1.35) for i in range(6)]
for z in(-26.4,-30.8): dalle(-7.2,H-.04,z,3.0,.4,84,(.92,.97,1)); dalle(.8,H-.04,z,1.6,.4,54,(1,.90,.74))
bureau(1.6,-31.6,0,L_=2.0,m=BU); emp(1.6,-32.45,0,'table',HOM[2]); surete(2,3.5,-26.4,-pi/2,type='mecanique'); fini('tapis',-1.0,0,-33.2,3.6,.012,-28.6) if G=='cercle' else None
for k,a in(('montre_or',.55),('bague_saphir',.8)): obj(k,1.6+a,.78,-31.6,.3)
# ───── la réserve
M['gates']['haute']=dict(x0=-.85,y0=0,z0=-34.15,x1=.85,y1=2.4,z1=-33.85); M['points']['haute']=[0,0,-33.0,pi]; fini('chrome',-1.05,2.4,-33.74,1.05,2.55,-33.66); [fini('jaune',x,0,-33.74,x+.14,2.4,-33.70) for x in(-1.03,.89)]
for x,z in((-9.6,-37.0),(-7.4,-37.0),(-9.6,-39.4)): palette_billets(x,z,0,'b',2)
rayon_acier(-10.4,-4.6,-43.4); [brique(-10.0+i*.92,y+.01,-43.35,.05*(i%3-1),'c' if y>.5 else 'd') for y in(.05,.60,1.30) for i in range(6)]
rayon_acier(-3.4,2.4,-43.4); [brique(-3.0+i*.92,y+.01,-43.35,.05*(i%3-1),'c' if y>1 else 'h') for y in(.05,.60,1.30) for i in range(6)]
surete(3,3.5,-37.2,-pi/2,type='electronique'); surete(3,3.5,-40.2,-pi/2,type='mecanique')
fini('noir',-4.6,0,-39.8,-1.6,.86,-38.6,'d'); fini('velours',-4.7,.86,-39.9,-1.5,.90,-38.5); bloc(-4.7,0,-39.9,-1.5,.90,-38.5); [obj(k,-4.2+.55*i,.90,-39.2,.3*i) for i,k in enumerate({'loups':('montre','montre_or','collier','pieces_or','katana'),'freres':('montre_or','bague','collier_rubis','elephant','pieces_or'),'cercle':('diamants','collier_rubis','lingot','piece_rare','diamants')}[G])]
for x in(-8,-1,2.4): dalle(x,H-.04,-36.6,1.8,.34,72,(.9,.95,1)); dalle(x,H-.04,-41.2,1.8,.34,72,(.9,.95,1))
# ───── papiers, caméras, cour
M['documents']=[[-7.0,1.12,-4.95],[4.0,.89,-19.6] if G=='loups' else ([3.8,.88,-11.0] if G=='freres' else [2.6,.79,-11.9]),[-8.0,.91,-26.2],[-6.2,.91,-30.6],[1.1,.79,-31.5]]
cam(-W+.3,3.2,-.5,2.3); cam(W-.3,3.2,-7.4,-.8); cam(-W+.3,HA-.5,-8.5,2.3); cam(W-.3,HA-.5,-23.4,-.8); cam(3.7,3.2,-24.6,-2.4); cam(-W+.3,3.2,-43.6,.8)
sol('asphalte',4.3,-38,24,-24.2); fini(FA,4.3,H,-44.3,4.6,6.0,-24.2,'d'); fini('brique',4.3,0,-38.6,24,7,-38,'d'); fini('brique',W+.3,0,-24.2,24,6,-23.6,'d'); limite(4.3,-38.2,24,-37.9); limite(W+.3,-24.3,24,-24.0); limite(17.4,-38,17.8,-24.2)
fini('zinc',-W-.3,HA+.5,-24.3,W+.3,HA+.8,.3); fini('immeuble',-W-.3,H,-44.3,4.3,H+.4,-24.3,'d'); meuble('poubelle',5.2,-25.7,pi/2,0,(.8,1.15,.9)); lueur(8,3.4,-24.8,240,(1,.72,.42),.10); tour(0,'globe',(8,3.45,-24.45),[(0,-.08),(.08,0),(0,.08)],10); lueur(13.6,4.2,-37.3,300,(1,.70,.40),.10)
rue(0,0); fini('noir',-5.0,3.3,.30,5.0,4.2,.36); panneau(ENS,-4.8,4.8,3.4,4.1,.37); [lueur(x,3.0,.9,24,(1,.80,.50),.05,False) for x in(-2.4,2.4)]
N_={'loups':('Transports du Canal','Entrepôt des Loups'),'freres':('Marbrerie Fratrie & Fils','Atelier de la Fratrie'),'cercle':('Le Cercle, club privé','Salons du Cercle')}[G]
zo(N_[0],-W,-8,W,0,'magasin'); zo(N_[1],-W,-24,W,-8,'atelier',0,HA); zo('Atelier du fond',-W,-34,-2.6,-24,'reserve'); zo('Bureau du chef',-2.6,-34,4,-24,'reserve'); zo('Leur réserve',-W,-44,4,-34,'coffre'); zo('Cour de derrière',4.3,-39,17.6,-24.2,'ruelle'); zo('La rue',-24,0,24,12,'rue',0,12)
pt('entree',0,-.9,pi); pt('dehors',0,1.8,pi); pt('arriere',8.0,-25.6,0); pt('porte',8.0,-24.0,0); pt('caissier',CX,-6.3,0); pt('devant',CX,-3.9,pi); pt('bouton',CX-2.4 if G!='cercle' else -10.2,-6.4,0); pt('garde',2.2,-6.6,-pi/2) ; pt('coffre',-5.6,-41.4,0); pt('enregistreur',3.4,-29.0,pi/2); pt('alarme',10.2,-8.9,pi/2)
pt('sortie_ruelle',15.6,-35.0,pi/2); pt('sortie_moto',11.4,-29.6,pi/2); pt('sortie_voiture',11.4,-29.6,pi/2); pt('sortie_rue',4,4.8,pi/2); pt('police1',-9,6,1.2); pt('police2',9,6.4,-1.2); pt('police3',16.2,-27.6,-pi/2); prop('l_alarme',W-.16,1.25,-8.9,-pi/2); fini('zinc',3.6,1.0,-29.4,3.98,1.04,-28.6); prop('l_enregistreur',3.78,1.04,-29.0,-pi/2)
for q in((-2.0,-2.6),(2.0,-4.6),(-3.4,-6.2),(1.0,-10.4),(8.4,-14.4),(.4,-16.4),(8.6,-20.0)): M['pnj'].append(list(q))
M['gardes']=[[0,0,-22.6,0],[8.0,0,-22.4,0],[-2.2,0,-10.0,0],[7.6,0,-9.6,pi]]; M['seuils']+=[dict(x0=-1.0,z0=-.1,x1=1.0,z1=.4,y=0)]
M['bornes']=[-25,-45,25,13]; M['deco']=dict(lot='produit',planche='produits',store=0,neon=[],zpol=6.0,w=11.8)
