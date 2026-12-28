# Le QG : un ancien dépôt en béton et acier. La grande salle (tableau des affaires, table, équipe, Pixel), les deux ateliers derrière leurs vitres, la chambre forte, le salon des rendez-vous, le garage.
H=4.4; FROID=(.90,.95,1); CHAUD=(1,.80,.56); ROSE=(1,.36,.82); VIOLET=(.62,.30,1)
TX.update({'beton_sol':('beton_sol',3.2),'acier':(None,1,(.035,.038,.045)),'acier_b':(None,1,(.42,.45,.48)),'enduit':(None,1,(.50,.52,.54)),'graphite':(None,1,(.085,.092,.105)),'noyer':('bois',1.4),'dalle_mur':('beton',2.2)})
def creux(*a): boite('rien',*a,'creux')          # collision sans ombre calculée : meubles à pieds, niches éclairées
def cadre_lampe(g,x,y,z,w,d): e=.03; fini('acier',x-w-e,y-.06,z-d-e,x+w+e,y+.02,z-d); fini('acier',x-w-e,y-.06,z+d,x+w+e,y+.02,z+d+e); fini('acier',x-w-e,y-.06,z-d,x-w,y+.02,z+d); fini('acier',x+w,y-.06,z-d,x+w+e,y+.02,z+d)   # cadres de lampe noirs
# ── sols et plafonds
sol('beton_sol',-9,-6,5,6); sol('beton_sol',5,-6,13,6); sol('beton',7.4,6,11.8,9.5); sol('beton_sol',-20,-1,-9,1); sol('carrelage',-20,-6,-9,-1); sol('beton_sol',-20,1,-9,6); sol('coffre_sol',-9,6,-2.4,12); sol('coffre_sol',-1.8,6,5,12)
plaf('beton_plafond',-20,-6,13,6,H); plaf('beton_plafond',-9,6,5,12,3.3)
# ── murs
mur('beton_mur','x',-6.15,-20.3,13.3,H); mur('beton_mur','z',-20.15,-6,6,H); mur('beton_mur','z',13.15,-6,6,H); mur('beton_mur','x',6.15,-20.3,13.3,H,[(-6.6,1.9,0,2.5),(2.4,2.0,0,2.45),(9.6,4.0,0,3.05)],cadre=False)
mur('beton_mur','z',5,-6,6,H,[(1.9,4.4,0,3.2)],e=.18,cadre=False); mur('beton_mur','z',-9,-6,6,H,[(0,2.0,0,2.7),(3.6,4.4,.9,3.0)],e=.14,cadre=False)
mur('graphite','z',-9.15,6.3,12,3.3); mur('graphite','z',-2.1,6.3,12,3.3,e=.30); mur('dalle_mur','z',5.15,6.3,12,3.3); mur('graphite','x',12.15,-9.3,-2.1,3.3); mur('dalle_mur','x',12.15,-2.1,5.3,3.3)
zone('Le QG',-9,-6,5,6,'garage'); zone('Le garage',5,-6,13,6,'garage'); zone('La culture',-20,1,-9,6,'ruelle'); zone('Le labo',-20,-6,-9,-1,'coffre'); zone('Le couloir',-20,-1,-9,1,'garage'); zone('Le salon',-9,6,-2.4,12,'planque',3.3); zone('La chambre forte',-1.8,6,5,12,'coffre',3.3)
# encadrements d'acier noir des deux portes du sud
for c,l,h in((-6.6,1.9,2.5),(2.4,2.0,2.45)):
    for x in(c-l/2,c+l/2): fini('acier',x-.07,0,5.94,x+.07,h+.07,6.36)
    fini('acier',c-l/2-.07,h,5.94,c+l/2+.07,h+.09,6.36)
# ── les cloisons vitrées des ateliers : montants d'acier, verre, entrée au milieu
def vitrage(ax,c,a,b,h=2.9,trou=None):
    n=max(1,round((b-a)/1.3)); xs=[a+(b-a)*i/n for i in range(n+1)]; p=.035
    q=lambda m,u,v,w,x,e=p,t='':fini(m,*((u,w,c-e,v,x,c+e) if ax=='x' else (c-e,w,u,c+e,x,v)))
    for x in xs:
        if trou is None or not(trou[0]+.05<x<trou[1]-.05): q('acier',x-p,x+p,0,h)
    for y in(0,.92,h-.06): 
        for u,v in(((a,b),) if trou is None or y>2 else((a,trou[0]),(trou[1],b))): q('acier',u,v,y,y+.06)
    for u,v in(((a,b),) if trou is None else((a,trou[0]),(trou[1],b))):
        boite('verre',*((u,.05,c-.012,v,h-.05,c+.012) if ax=='x' else (c-.012,.05,u,c+.012,h-.05,v)),'mur')
    if trou: q('acier',trou[0],trou[1],2.35,2.41); boite('verre',*((trou[0],2.41,c-.012,trou[1],h-.05,c+.012) if ax=='x' else (c-.012,2.41,trou[0],c+.012,h-.05,trou[1])),'mur'); q('acier',trou[0]-.06,trou[0],0,h); q('acier',trou[1],trou[1]+.06,0,h)
vitrage('x',1.0,-20,-9.14,trou=(-13.1,-11.5)); vitrage('x',-1.0,-20,-9.14,trou=(-13.1,-11.5))
for z in(1.4,2.5,3.6,4.7,5.8): fini('acier',-9.05,.9,z-.03,-8.95,3.0,z+.03)
boite('verre',-9.012,.9,1.4,-8.988,3.0,5.8,'mur'); fini('acier',-9.16,.86,1.36,-8.84,.92,5.84); fini('acier',-9.16,2.98,1.36,-8.84,3.04,5.84)
# ── la charpente : fers noirs, chemins de câbles, gaines
for x in(-18,-15,-12,-7.2,-3.6,0,3.4,7,9.6,12.2): fini('acier',x-.09,H-.30,-6,x+.09,H,6,'u'); fini('acier',x-.18,H-.32,-6,x+.18,H-.28,6)
for z in(-4.4,4.4): tuyau([(-19.9,H-.62,z),(12.9,H-.62,z)],.17,'acier_b')
for z in(-4.4,4.4): [tour(0,'acier',(x,H-.62,z),[(.20,-.05),(.20,.05)],16,'x') for x in range(-18,13,3)]
fini('acier',-19.9,H-.86,-.25,12.9,H-.84,.25); [fini('acier',-19.9,H-.86,s,12.9,H-.78,s+.02) for s in(-.25,.23)]; [tube(0,'noir',[(-19.8,H-.82+.01*k,-.17+.085*k),(12.8,H-.82+.01*k,-.17+.085*k)],.022,5) for k in range(5)]
for z in(-5.86,5.86): tuyau([(-8.8,3.35,z),(4.7,3.35,z)],.045,'acier'); 
for x in(-8.7,4.62): fini('acier',x-.16,0,-5.98,x+.16,H-.3,-5.66,'d'); fini('acier',x-.16,0,5.66,x+.16,H-.3,5.98,'d'); bloc(x-.16,0,-5.98,x+.16,3,-5.66); bloc(x-.16,0,5.66,x+.16,3,5.98)
# plinthes noires, bande de sécurité au sol
for a,b in((-9,4.8),(5.2,13)): fini('acier',a,0,-6,b,.14,-5.97,'d')
for a,b in((-9,-7.6),(-5.6,1.35),(3.45,4.8),(5.2,7.5)): fini('acier',a,0,5.97,b,.14,6,'d')
[fini('jaune',x,0,s-.035,x+.7,.004,s+.035,'dns') for s in(-.86,.86) for x in np.arange(-19.6,-9.6,1.15)]
# ── lampes : longs tubes froids dans la salle, lampes chaudes au-dessus de la table
for x in(-6.4,-1.7,2.6):
    for z in(-1.6,2.6): dalle(x,3.72,z,.16,2.5,72,FROID); fini('acier',x-.13,3.74,z-1.3,x+.13,3.80,z+1.3); [tube(0,'noir',[(x,3.8,z+s),(x,H,z+s)],.006,4) for s in(-1.1,1.1)]
for z in(-3,2.6): dalle(9.6,3.62,z,2.2,.22,105,FROID)
for x in(-18,-14.3,-10.8): dalle(x,3.3,0,1.2,.14,40,FROID)
# ── au nord : le tableau des affaires (l'écran est posé par le jeu), entouré d'acier, et l'équipe
fini('acier',-4.75,.98,-5.99,1.35,3.42,-5.90); fini('graphite',-4.62,1.10,-5.90,1.22,3.30,-5.885); [lueur(x,3.62,-5.3,40,FROID,.05) for x in(-3.6,-1.7,.2)]; fini('acier_b',-4.75,.95,-5.92,1.35,.98,-5.86); fini('noyer',-4.6,.80,-5.99,1.2,.84,-5.62); [fini('acier',x-.02,.60,-5.98,x+.02,.80,-5.66) for x in(-4.3,-1.7,.9)]
tableau(0,(3.05,1.95,-5.98),(0,0,1),2.24,1.68,0,'tableau_equipe','acier',.07); lueur(3.05,3.2,-5.3,40,CHAUD,.05)
# ── à l'est : le plan des coups
tableau(0,(4.81,1.95,-2.95),(-1,0,0),3.6,1.8,0,'tableau_plan','acier',.07); [lueur(4.3,3.15,z,34,CHAUD,.05) for z in(-4.0,-1.9)]
# ── la grande table : plateau de noyer épais, pieds d'acier en X, carte de la ville
fini('noyer',-3.4,.80,-3.35,0,.88,-1.95); fini('acier',-3.3,.72,-3.25,-.1,.80,-2.05)
for x in(-2.9,-.5): [tube(0,'acier',[(x,0,-2.65+s*.55),(x,.76,-2.65-s*.55)],.045,6) for s in(-1,1)]
quad(0,'plan_ville',[(-2.9,.886,-2.15),(-1.1,.886,-2.15),(-1.1,.886,-3.13),(-2.9,.886,-3.13)],[(0,0),(1,0),(1,1),(0,1)]); creux(-3.4,0,-3.35,0,.88,-1.95)
for x in(-2.7,-.7): suspension(x,-2.65,H,1.75,120,CHAUD,.22,'acier')
M['props']+=[dict(k='papiers',x=-.62,y=.88,z=-2.35,r=.5),dict(k='l_gobelet',x=-3.15,y=.88,z=-2.3,r=0),dict(k='l_gobelet',x=-.32,y=.88,z=-3.0,r=1),dict(k='radio',x=-3.2,y=.88,z=-3.1,r=2.7),dict(k='m:billets_pile',x=-.62,y=.88,z=-2.95,r=.4),dict(k='m:colis',x=-.25,y=.88,z=-2.45,r=1.1)]
# ── le poste de Pixel (ses machines sont posées par le jeu)
fini('acier',-8.95,.72,-5.2,-8.1,.77,-1.2); fini('acier',-8.1,.72,-5.2,-6.6,.77,-4.5)
for x,z in((-8.8,-1.27),(-8.17,-1.27),(-8.5,-5.1),(-6.68,-5.1),(-6.68,-4.58),(-8.17,-3.2)): fini('acier_b',x-.03,0,z-.03,x+.03,.72,z+.03,'du')
creux(-8.95,0,-5.2,-8.1,.77,-1.2); creux(-8.1,0,-5.2,-6.6,.77,-4.5); fini('acier',-8.99,1.0,-4.9,-8.96,2.55,-1.4); lueur(-8.55,1.6,-3.2,40,(.40,.66,1),.3); lueur(-8.2,.35,-3.0,5,(.5,.25,1),.2,False); M['props']+=[dict(k='l_gobelet',x=-8.25,y=.77,z=-1.5,r=0)]
# ── le vestiaire : étagères d'acier (les masques sont posés par le jeu), malle
fini('graphite',-5.42,.05,5.80,-2.08,2.2,5.94); lueur(-3.75,2.5,5.0,40,CHAUD,.05); fini('acier',-5.45,2.18,5.42,-2.05,2.24,5.96)
fini('acier',-.02-1.2,.74,5.35,.1,.80,5.95); [fini('acier',x-.03,0,z-.03,x+.03,.74,z+.03,'du') for x in(-1.14,.04) for z in(5.42,5.9)]; fini('graphite',-1.15,.40,5.42,-.62,.74,5.95); creux(-1.22,0,5.35,.1,.8,5.95)
poser('lampe_bureau',-.95,.80,5.72,pi,0); lueur(-.95,1.05,5.62,26,CHAUD,.05); M['props']+=[dict(k='l_telephone',x=-.42,y=.80,z=5.62,r=pi),dict(k='l_carnet',x=-.12,y=.80,z=5.55,r=.3)]
# ── le coin comptage : table d'inox, billets, balance, chaises ; colis filmés sur palettes ; casiers
fini('acier_b',-6.2,.74,1.9,-4.0,.78,2.9); [fini('acier',x-.03,0,z-.03,x+.03,.74,z+.03,'du') for x in(-6.1,-4.1) for z in(2.0,2.8)]; creux(-6.2,0,1.9,-4.0,.78,2.9); creux(-7.0,0,2.2,-6.3,.5,2.8); suspension(-5.1,2.4,H,1.9,90,CHAUD,.22,'acier')
M['props']+=[dict(k='m:billets_tas',x=-5.75,y=.78,z=2.3,r=.3),dict(k='m:billets_pile',x=-5.2,y=.78,z=2.6,r=1.4),dict(k='m:billets_pile',x=-4.95,y=.78,z=2.15,r=.2),dict(k='m:billets_film',x=-4.45,y=.78,z=2.4,r=1.2),dict(k='m:billets_sac',x=-6.65,y=0,z=2.5,r=.8),dict(k='l_carnet',x=-5.4,y=.78,z=2.1,r=.4)]
for x in(-5.6,-4.6): tour(0,'noir',(x,.44,3.35),[(0,0),(.19,0),(.20,.03),(.18,.06),(0,.06)],20); tube(0,'acier_b',[(x,.02,3.35),(x,.44,3.35)],.025,8); tour(0,'acier',(x,0,3.35),[(0,0),(.20,0),(.19,.03),(0,.035)],20); creux(x-.2,0,3.15,x+.2,.5,3.55)
for x,z,n in((.9,3.0,3),(2.15,3.25,2)):   # palettes de colis prêts à partir
    [fini('bois',x-.55,y,z-.45+k*.21,x+.55,y+.025,z-.35+k*.21) for y in(.10,) for k in range(5)]; [fini('bois',x-.55+k*.5,0,z-.45,x-.45+k*.5,.10,z+.45) for k in range(3)]
    M['props']+=[dict(k='m:colis',x=round(x-.33+.33*(i%3),2),y=round(.125+.17*j,3),z=round(z-.25+.25*(i//3),2),r=.04*i) for j in range(n) for i in range(9)]; creux(x-.55,0,z-.45,x+.55,.7,z+.45)
fini('acier_b',3.75,1.25,5.80,4.35,2.15,5.96); fini('noir',3.80,1.30,5.785,4.30,2.10,5.80); tuyau([(4.05,2.15,5.88),(4.05,3.35,5.88)],.03,'acier_b'); fini('jaune',3.98,1.62,5.775,4.12,1.76,5.786)
# ── la culture : cinq rangées sous des rampes roses, eau, ventilateurs (les plants sont posés par le jeu)
for i in range(5):
    x=-18.6+i*1.95
    if -13.3<x<-11.3: x=-10.55 if i==4 else x
RANGS=[-18.7,-16.9,-15.1,-10.2]
for x in RANGS:
    fini('acier',x-.55,.34,1.75,x+.55,.40,5.55); [fini('acier',x+s-.02,0,z-.02,x+s+.02,.34,z+.02,'du') for s in(-.48,.48) for z in(1.85,3.65,5.45)]; creux(x-.55,0,1.75,x+.55,1.1,5.55)
    fini('acier',x-.24,2.62,1.8,x+.24,2.70,5.5); [tube(0,'noir',[(x+s,2.7,z),(x,3.2,z),(x,H,z)],.008,4) for s in(-.2,.2) for z in(2.2,5.1)]
    for z in(2.4,3.65,4.9): dalle(x,2.615,z,.34,1.0,34,ROSE)
    tube(0,'acier_b',[(x-.5,.46,1.8),(x-.5,.46,5.5)],.018,6)
for z in(2.4,4.8): tour(0,'acier',(-19.8,2.3,z),[(0,0),(.34,0),(.36,.05),(.34,.14),(.30,.14),(.30,.05),(0,.05)],24,'x')
for x,z in((-12.7,5.35),(-12.0,5.5)): tour(0,'bleu' if x<-12.3 else 'acier_b',(x,0,z),[(0,0),(.30,0),(.31,.04),(.31,1.05),(.28,1.12),(.10,1.12),(.10,1.20),(0,1.20)],22); bloc(x-.3,0,z-.3,x+.3,1.2,z+.3)
tuyau([(-12.7,1.2,5.35),(-12.7,3.0,5.7),(-19.6,3.0,5.7)],.03,'bleu'); lueur(-14.2,2.0,3.6,50,ROSE,.3); lueur(-10.6,2.0,3.2,34,ROSE,.3)
# ── le labo : carrelage, deux tables inox, hotte, étagères (lots et matériel posés par le jeu)
for a,b in((-20,-9.14),): fini('carrelage',a,0,-6,b,2.4,-5.965,'d')
fini('carrelage',-20,0,-6,-19.965,2.4,-1.05,'d'); fini('acier',-20,2.4,-5.99,-9.14,2.45,-5.95)
for x0,x1,z in((-19.0,-14.2,-3.25),(-10.9,-9.4,-3.25)):
    fini('acier_b',x0,.87,z-.45,x1,.91,z+.45); fini('acier_b',x0+.05,.26,z-.40,x1-.05,.29,z+.40); [fini('acier_b',x-.025,0,q-.025,x+.025,.87,q+.025,'du') for x in(x0+.06,x1-.06) for q in(z-.38,z+.38)]; creux(x0,0,z-.45,x1,.91,z+.45)
    dalle((x0+x1)/2,2.55,z,(x1-x0)*.8,.20,70 if x1-x0>3 else 40,FROID); fini('acier',x0+.2,2.57,z-.16,x1-.2,2.63,z+.16); [tube(0,'noir',[(x,2.6,z),(x,H,z)],.008,4) for x in(x0+.5,x1-.5)]
fini('acier_b',-19.4,.0,-5.95,-13.9,.88,-5.40); fini('acier',-19.4,.88,-5.95,-13.9,.92,-5.36); [fini('noir',x-.004,.08,-5.405,x+.004,.84,-5.395) for x in np.arange(-18.7,-14,.7)]; [fini('acier',x-.12,.74,-5.40,x+.12,.76,-5.37) for x in np.arange(-19.05,-14,.7)]; bloc(-19.4,0,-5.95,-13.9,.92,-5.36)
[fini('acier_b',-19.2,y,-5.95,-14.1,y+.025,-5.62) for y in(1.55,1.95)]; [lueur(x,1.5,-5.6,14,FROID,.05,False) for x in(-18,-15.5)]
fini('acier_b',-16.2,3.0,-5.9,-14.8,3.5,-5.0); tuyau([(-15.5,3.5,-5.45),(-15.5,H,-5.45)],.18,'acier_b')
# ── au bout du couloir : la réserve de marchandise
[fini('acier',x-.03,0,z-.03,x+.03,2.7,z+.03) for x in(-19.9,-19.35) for z in(-.9,.9)]; [fini('acier',-19.95,y,-.92,-19.32,y+.04,.92) for y in(.12,.72,1.32,1.92,2.52)]; creux(-19.98,0,-.95,-19.3,2.7,.95); lueur(-18.9,3.0,0,30,FROID,.05,False)
# ── la chambre forte : béton, casiers, présentoirs éclairés, coffres (posés par le jeu)
fini('blinde',.62,2.35,11.2,4.78,2.43,12.0); [fini('acier',x-.05,0,11.2,x+.05,2.43,12.0,'du') for x in(.65,2.70,4.75)]; fini('beton_mur',.70,0,11.3,4.70,.06,12.0,'d'); M['surs']+=[dict(k='argent',x=1.68,y=.06,z=11.58,r=pi),dict(k='bijoux',x=3.72,y=.06,z=11.66,r=pi)]; creux(.70,0,11.25,4.70,2.4,12.0); [lueur(x,2.30,11.0,44,(1,.9,.75),.05) for x in(1.68,3.72)]
for i in range(9):   # casiers de banque sur le mur de gauche
    for j in range(5): z=7.0+i*.5; y=.25+j*.42; fini('acier_b',-1.78,y,z,-1.60,y+.39,z+.47); fini('laiton',-1.60,y+.17,z+.18,-1.585,y+.21,z+.29)
bloc(-1.8,0,7.0,-1.58,2.4,11.5); fini('acier',-1.8,.12,6.95,-1.58,.25,11.52); fini('acier',-1.8,2.35,6.95,-1.56,2.42,11.52)
for z in(7.55,8.85):   # deux îlots vitrés pour les bijoux et les montres
    fini('graphite',.7,.0,z-.36,2.9,.92,z+.36,'d'); fini('laiton',.68,.90,z-.38,2.92,.94,z+.38); fini('velours',.74,.94,z-.32,2.86,.955,z+.32,'d'); boite('verre',.72,.95,z-.34,2.88,1.24,z-.33,'meuble'); boite('verre',.72,.95,z+.33,2.88,1.24,z+.34,'meuble'); boite('verre',.72,1.24,z-.34,2.88,1.25,z+.34,'meuble'); creux(.7,0,z-.36,2.9,1.25,z+.36); lueur(1.8,1.9,z,40,(1,.92,.80),.05); fini('acier',.9,2.30,z-.05,2.7,2.34,z+.05); [tube(0,'noir',[(x,2.34,z),(x,3.3,z)],.007,4) for x in(1.1,2.5)]
dalle(1.6,3.24,7.0,2.6,.14,46,FROID)
fini('acier',4.35,0,6.9,4.95,.10,10.6); [fini('acier',4.35,y,6.9,4.95,y+.03,10.6) for y in(.75,1.40,2.05)]; [fini('acier',x-.02,0,z-.02,x+.02,2.1,z+.02) for x in(4.37,4.93) for z in(6.92,8.75,10.58)]; creux(4.33,0,6.88,4.98,2.1,10.62)
# ── le salon des rendez-vous : cuir, noyer, lumière basse
fini('noyer',-9.0,.0,6.32,-8.96,2.6,12,'d'); [fini('acier',-8.97,0,z-.012,-8.945,2.6,z+.012) for z in np.arange(6.9,12,.62)]; fini('noyer',-9,.0,11.96,-2.4,2.6,12,'d'); [fini('acier',x-.012,0,11.945,x+.012,2.6,11.97) for x in np.arange(-8.4,-2.4,.62)]
fini('velours',-8.0,0,7.6,-3.6,.014,11.2,'d'); fini('laiton',-7.9,.013,7.7,-3.7,.016,7.73,'dns'); fini('laiton',-7.9,.013,11.07,-3.7,.016,11.10,'dns'); bouquet('canape',-8.3,9.3,pi/2,L=2.6); bloc(-8.8,0,8.0,-7.85,.5,10.6); bloc(-8.8,0,8.0,-8.5,.84,10.6); bouquet('canape',-5.7,11.35,pi,L=2.6); bloc(-7.0,0,10.9,-4.4,.5,11.8); bloc(-7.0,0,11.55,-4.4,.84,11.8); bouquet('fauteuil',-4.4,8.2,-pi/2-.5); bloc(-4.85,0,7.7,-3.95,.5,8.7)
fini('noyer',-6.75,.36,8.5,-5.55,.42,10.1); [fini('laiton',x-.02,0,z-.02,x+.02,.36,z+.02,'du') for x in(-6.68,-5.62) for z in(8.57,10.03)]; creux(-6.75,0,8.5,-5.55,.42,10.1); M['props']+=[dict(k='l_bouteille',x=-6.3,y=.42,z=9.0,r=0),dict(k='l_gobelet',x=-6.0,y=.42,z=9.3,r=0),dict(k='l_gobelet',x=-6.45,y=.42,z=9.55,r=0),dict(k='l_carnet',x=-5.85,y=.42,z=8.8,r=.3)]
suspension(-6.15,9.3,3.3,1.25,190,CHAUD,.30,'noir'); [lueur(x,2.9,z,34,CHAUD,.05) for x,z in((-8.2,8.4),(-8.2,10.6),(-5.7,11.3),(-3.4,7.4))]; dalle(-5.7,3.26,7.2,2.4,.10,26,CHAUD)
fini('noyer',-2.98,0,8.9,-2.42,1.05,11.5,'d'); fini('marbre_noir' if 'marbre_noir' in TX else 'plateau',-3.06,1.05,8.8,-2.40,1.10,11.6); bloc(-3.06,0,8.8,-2.4,1.1,11.6); [fini('laiton',-2.99,.12,z,-2.975,.98,z+.02) for z in np.arange(9.1,11.5,.4)]; [fini('noyer',-2.66,y,9.0,-2.42,y+.03,11.4) for y in(1.55,1.95,2.35)]; [lueur(-2.75,y+.33,10.2,10,CHAUD,.05,False) for y in(1.55,1.95)]
for y in(1.58,1.98): M['props']+=[dict(k='l_bouteille',x=-2.54,y=y,z=round(9.15+i*.27,2),r=i*.7) for i in range(8)]
[fini('violet',-9+.05,2.62,z,-8.93,2.65,z+.6) for z in()]; lueur(-8.4,2.9,7.2,16,VIOLET,.2); lueur(-3.3,2.9,11.4,16,VIOLET,.2); bouquet('plante',-8.3,6.95); bloc(-8.6,0,6.7,-8.0,1.2,7.3); bouquet('plante',-8.4,11.5); bloc(-8.7,0,11.2,-8.1,1.2,11.8)
# ── le garage : rideau de fer, établi, armes, bidons
fini('rideau_fer',7.6,0,6.20,11.6,3.05,6.24,'du'); fini('acier',7.5,3.02,5.92,11.7,3.40,6.0); [fini('acier',x-.06,0,5.94,x+.06,3.05,6.0,'d') for x in(7.6,11.6)]; bloc(7.6,0,6.1,11.6,3.05,6.3,'mur'); limite(7.2,9.5,12,9.8)
[fini('jaune',x-.05,.0,-1.9,x+.05,.006,5.7,'dns') for x in(8.05,11.15)]
meuble('etabli',12.62,-1.4,-pi/2,0,(2.4,.95,.67)); meuble('vestiaire',7.0,-5.45,0,0,(1.48,1.85,.98)); meuble('extincteur',5.32,-4.6,pi/2,1.0); meuble('trousse',5.32,4.9,pi/2,1.4)
bouquet('futs',12.2,4.9); bloc(11.6,0,4.3,12.8,.9,5.5); bouquet('palette',6.15,4.95,.2); bloc(5.5,0,4.4,6.8,1.1,5.6); meuble('gaz',12.6,2.6); bloc(12.3,0,2.3,12.95,1.5,2.95)
fini('noir',9.0,.95,-5.99,12.4,2.6,-5.94); [fini('acier_b',9.0,y,-5.94,12.4,y+.02,-5.90) for y in(1.0,1.5,2.0,2.5)]; fini('acier_b',8.9,.80,-6,12.5,.86,-5.45); [fini('acier_b',x-.03,0,-5.52,x+.03,.8,-5.46,'du') for x in(8.95,10.7,12.45)]; creux(8.9,0,-6,12.5,.86,-5.45); meuble('caisse_armes',9.9,-5.6,pi/2,.06); meuble('caisse_armes',11.5,-5.62,pi/2,.06); lueur(10.7,2.9,-5.2,50,FROID,.05,False); fini('acier',9.4,2.95,-5.5,12.0,2.99,-5.3)
# ── les postes
pt('depart',-1.7,1.9,pi); pt('affaires',-1.7,-4.75,pi); pt('plan',3.7,-2.95,-pi/2); pt('equipe',3.05,-4.75,pi); pt('pixel',-7.4,-2.9,-pi/2); pt('telephone',-.42,4.7,0); pt('argent',1.68,10.75,0); pt('bijoux',3.72,10.75,0); pt('etabli',11.7,-1.4,pi/2); pt('armes',10.7,-4.8,pi); pt('voiture',9.6,2.0,0); pt('sortie',9.6,5.2,0); pt('tele',-2.6,4.8,0); pt('penderie',-3.75,4.75,0)
pt('herbe',-12.3,2.4,0); pt('cocaine',-16.4,-2.35,pi); pt('ecstasy',-11.5,-4.3,pi/2); pt('reserve',-18.7,0,-pi/2); pt('canape',-7.4,9.3,-pi/2); pt('rdv',-5.4,7.4,0)
pt('v1',-6.0,-.6,2.4); pt('v2',1.6,2.8,-2.0); pt('v3',3.6,4.4,-2.6); pt('v4',11.6,.6,-1.2); pt('v5',-6.8,3.2,1.6); pt('t1',-16.0,-4.45,0); pt('t2',-14.0,2.0,pi/2); pt('nadia',-3.7,9.6,-pi/2)
creux(3.9,0,4.55,5.0,2.6,5.95)          # la porte ronde de la chambre forte
M['bornes']=[-21,-7,14,13]
