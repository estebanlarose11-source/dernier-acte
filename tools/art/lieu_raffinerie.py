# La raffinerie Aurifère, zone industrielle : réception, bureaux, grand atelier d'orfèvres, fonderie, bijoux finis, matières, et tout au fond l'immense réserve d'or.
exec(open('tools/art/kit_grand.py').read())
TX['ens_aurifere']=('ens_aurifere',1); W=14.0; H=3.6; HA=6.2; rs=np.random.default_rng(33)
# ───── sols et plafonds
sol('marbre',-W,-8,4,0); sol('moquette',4,-8,W,0); sol('beton',-W,-26,W,-8); sol('carrelage',-W,-36,-4,-26); sol('granit',-4,-36,4,-26); sol('beton',4,-36,W,-26); sol('beton',4.3,-44,W,-36); sol('coffre_sol',-W,-58,4,-36)
plaf('plafond',-W,-8,W,0,H); plaf('beton_plafond',-W,-26,W,-8,HA); plaf('plafond',-W,-36,W,-26,H); plaf('beton_plafond',4.3,-44,W,-36,H+.6); plaf('beton_plafond',-W,-58,4.3,-36,4.4)
# ───── murs
for a,b in((-W-.3,-9.6),(-6.4,-1.5),(1.5,6.2),(11.6,W+.3)): mm('brique','x',.15,a,b,0,HA+.6,e=.15,cadre=False)
mm('brique','x',.15,-1.5,1.5,2.6,HA+.6,e=.15,cadre=False); [(mm('brique','x',.15,a,b,0,.9,e=.15,cadre=False),mm('brique','x',.15,a,b,2.7,HA+.6,e=.15,cadre=False),fini('zinc',a,.9,.10,b,.95,.2),[fini('zinc',x-.03,.9,.12,x+.03,2.7,.18) for x in np.linspace(a,b,5)],boite('rien',a,.9,.0,b,2.7,.3,'limite')) for a,b in((-9.6,-6.4),(6.2,11.6))]
for s in(-1,1): mm('brique','z',s*(W+.15),-44 if s>0 else -36,0,0,HA+.6,e=.15)
mm('blanc_s','z',4,-8,0,0,H,[(-3.4,1.4,2.3)]); mm('blanc_s','x',-8,-W,W,0,HA,[(-1.0,2.0,2.5),(9.0,1.5,2.3)])
mm('blanc_s','x',-26,-W,W,0,HA,[(-9.0,1.8,2.4),(0,2.2,2.6),(9.0,2.4,2.8)]); mm('blanc_s','z',-4,-36,-26,0,H,[(-31,1.6,2.3)]); mm('blanc_s','z',4,-36,-26,0,H,[(-31,1.8,2.4)])
mm('acier','x',-36,-W-.3,4.3,0,4.4,[(0,1.7,2.4)],e=.2); mm('blanc_s','x',-36,4.3,W+.3,0,4.2,[(9.0,2.6,2.8)])
mm('beton_mur','z',-W-.15,-58,-36,0,4.4,e=.15); mm('beton_mur','z',4.15,-58,-36.2,0,4.4,e=.15); mm('beton_mur','x',-58.15,-W-.3,4.3,0,4.4,e=.15); mm('acier','x',-42,-W,4,0,4.4,[(-4.0,2.0,2.5)],e=.25)
mur('brique','x',-44,4.3,W+.3,5.0,[(9.0,2.6,0,2.7)],e=.2,cadre=False)
# ───── la réception
fini('noyer',-10.2,0,-5.6,-5.8,1.06,-4.8,'d'); fini('plateau',-10.3,1.06,-5.7,-5.7,1.11,-4.7); fini('or',-10.2,.12,-4.8,-5.8,.16,-4.78); bloc(-10.25,0,-5.65,-5.75,1.11,-4.75); prop('pc',-7.2,1.11,-5.2,0); M['caisses']=[dict(x=-9.0,y=1.11,z=-5.15,r=0)]
panneau('ens_aurifere',-10.6,-5.4,2.4,3.0,-7.87); lueur(-8,2.95,-7.2,30,(1,.80,.50),.05)
for i,(x,k) in enumerate(((-12.6,'lingot'),(-3.4,'piece_rare'))): fini('noir',x-.35,0,-7.2,x+.35,1.0,-6.5,'d'); fini('velours',x-.3,1.0,-7.15,x+.3,1.03,-6.55); bloc(x-.35,0,-7.2,x+.35,1.03,-6.5); obj(k,x,1.04,-6.85,.3); lueur(x,2.5,-6.6,9,(1,.86,.62),.05,False)
bouquet('canape',-12.9,-2.4,pi/2); bloc(-13.5,0,-3.5,-12.4,.84,-1.3); bouquet('plante',-13.4,-.6); bloc(-13.76,0,-.96,-13.04,1.2,-.24); bouquet('plante',3.3,-7.2); bloc(2.94,0,-7.56,3.66,1.2,-6.84); prop('m:bistrot',-9.9,0,-2.0,0); bloc(-10.25,0,-2.35,-9.55,.75,-1.65)
for x in(-10,-4,1): dalle(x,H-.04,-3.8,2.4,.32,72,(1,.94,.84))
# ───── les bureaux
for i,(x,z,r) in enumerate(((6.4,-2.2,pi/2),(11.4,-2.2,-pi/2),(11.4,-5.8,-pi/2))): bureau(x,z,r,m='noyer'); s=1 if r>0 else -1; emp(x-.85*s,z,r,'table',['Business_Female_01','Business_Male_01','Business_Female_03'][i])
fini('zinc',4.2,0,-7.7,6.6,2.0,-7.2); bloc(4.2,0,-7.75,6.6,2.0,-7.2); [fini('chrome',4.28+i*.8,y,-7.2,4.94+i*.8,y+.42,-7.185) for i in range(3) for y in(.1,.56,1.02,1.48)]
for z in(-2.4,-5.8): dalle(9,H-.04,z,2.8,.32,72,(.98,.96,.92))
# ───── le grand atelier : établis d'orfèvres à gauche, machines au milieu, fonderie à droite
for i in range(3):
    for j,x in enumerate((-12.0,-8.2)):
        z=-11.2-4.6*i; fini('comptoir',x-1.3,.86,z-.5,x+1.3,.93,z+.5); [fini('comptoir',x+a*1.18-.05,0,z+b*.40-.05,x+a*1.18+.05,.86,z+b*.40+.05,'d') for a in(-1,1) for b in(-1,1)]; bloc(x-1.3,0,z-.5,x+1.3,.93,z+.5); fini('cuir',x-.35,.93,z-.3,x+.35,.94,z+.3)
        fini('zinc',x+.75,.93,z-.35,x+1.15,1.18,z-.05); fini('neon_t',x-.62,1.42,z-.12,x-.18,1.46,z+.02); fini('noir',x-.62,.93,z-.10,x-.58,1.42,z-.04); emp(x,z+.95,pi,'table',['Construction_Male_02','Business_Male_02','Business_Female_02','Business_Male_03','Business_Female_04','Construction_Male_07'][i*2+j])
        [brique(x+a,.93,z+.2,.3*a,g) for a,g in((-.9,'m'),(.3,'j'))];
fini('zinc',-5.2,0,-20.6,-2.6,.9,-19.4); bloc(-5.2,0,-20.6,-2.6,1.5,-19.4); M['machines']+= [dict(k='laminoir',x=-3.9,y=.9,z=-20.0,r=0)]; emp(-3.9,-18.8,pi,'work','Construction_Male_02')
fini('zinc',-5.0,0,-12.9,-2.8,.8,-11.7); bloc(-5.0,0,-12.9,-2.8,2.2,-11.7); M['machines']+= [dict(k='presse',x=-3.9,y=.8,z=-12.3,r=0)]; emp(-3.9,-11.1,pi,'work','Construction_Male_07')
fini('caoutchouc',-.6,.74,-24.0,.6,.80,-10.5); [fini('zinc',a-.05,0,z-.05,a+.05,.74,z+.05) for a in(-.55,.55) for z in(-23.7,-17.2,-10.8)]; bloc(-.65,0,-24.0,.65,.95,-10.5); M['machines']+= [dict(k='tapis',x=0,y=.80,z=-17.25,r=0,l=13.2)]
# la fonderie : deux fours, les moules, la hotte
for i,x in enumerate((5.8,10.4)):
    fini('brique',x-1.1,0,-24.9,x+1.1,1.9,-23.1,'d'); fini('zinc',x-1.2,1.9,-25.0,x+1.2,2.05,-23.0); fini('noir',x-.55,.75,-23.12,x+.55,1.45,-23.06); fini('feu',x-.45,.82,-23.07,x+.45,1.38,-23.04); bloc(x-1.2,0,-25.0,x+1.2,2.05,-23.0); fini('zinc',x-.35,2.05,-24.6,x+.35,HA,-23.9); lueur(x,1.2,-22.2,70,(1,.45,.12),.12); M['machines']+= [dict(k='four',x=x,y=1.1,z=-22.98,r=0)]
fini('zinc',4.6,.76,-20.6,12.6,.84,-19.2); [fini('zinc',x-.05,0,z-.05,x+.05,.76,z+.05,'d') for x in(4.8,8.6,12.4) for z in(-20.4,-19.4)]; bloc(4.6,0,-20.6,12.6,.9,-19.2)
for i in range(8): x=5.2+i*.95; fini('noir',x-.3,.84,-20.2,x+.3,.95,-19.6); fini('or' if i%3 else 'feu',x-.24,.94,-20.14,x+.24,.955,-19.66); i%2 or brique(x,.955,-19.9,0,'l')
emp(6.6,-18.6,pi,'work','Construction_Male_02'); emp(10.4,-18.6,pi,'work','Construction_Male_07'); emp(8.2,-21.6,0,'work','Construction_Male_02')
for x in(6.6,11.0): fini('zinc',x-.9,0,-13.4,x+.9,.8,-12.2); bloc(x-.9,0,-13.4,x+.9,1.6,-12.2); M['machines']+= [dict(k='polissoir',x=x,y=.8,z=-12.8,r=0)]; emp(x,-11.6,pi,'work','Business_Male_02' if x<9 else 'Business_Female_02'); brique(x-.7,.8,-12.5,.2,'j')
for x in(-10,-3.9,1.5,8.6): dalle(x,HA-.04,-12.5,3.0,.4,150,(1,.96,.88)); dalle(x,HA-.04,-19.5,3.0,.4,150,(1,.96,.88))
for x in(-6.2,3.2): [fini('zinc',x-.12,0,z-.12,x+.12,HA,z+.12,'d') for z in(-14.6,-21.4)]; [creux(x-.14,0,z-.14,x+.14,HA,z+.14) for z in(-14.6,-21.4)]; fini('zinc',x-.12,HA-.3,-25.9,x+.12,HA,-8.1)
fini('jaune',1.2,.002,-25.8,1.3,.006,-8.4); fini('jaune',-1.3,.002,-25.8,-1.2,.006,-8.4)
# ───── bijoux finis : contrôle, écrins
for i,x in enumerate((-11.6,-7.0)):
    fini('chrome',x-1.4,.84,-31.2,x+1.4,.90,-29.4); [fini('chrome',x+a*1.3-.04,0,z-.04,x+a*1.3+.04,.84,z+.04,'d') for a in(-1,1) for z in(-31.05,-29.55)]; fini('velours',x-1.3,.90,-31.1,x+1.3,.915,-29.5); bloc(x-1.4,0,-31.2,x+1.4,.92,-29.4); emp(x,-28.7,pi,'table',['Business_Female_03','Business_Male_07'][i])
    [brique(x-1.0+.5*j,.915,-30.7+.75*k,.4*j,'j') for j in range(5) for k in range(2)]
surete(2,-13.4,-34.4,pi/2,type='mecanique'); surete(3,-11.4,-35.4,0,type='electronique'); rayon_acier(-9.4,-4.8,-35.4,p=.35,H_=1.9,et=(.05,.62,1.25)); [obj(k,-9.0+i*.8,y+.01,-35.4,.3*i) for y in(.62,1.25) for i,k in enumerate(('montre_or','collier_rubis','bague_saphir','montre_or','bague_emeraude','collier'))]
for x in(-11.4,-6.6): dalle(x,H-.04,-29.2,2.4,.32,80,(1,.95,.88)); dalle(x,H-.04,-33.4,2.4,.32,70,(1,.95,.88))
# ───── les matières
for z in(-28.0,-33.6):
    rayon_acier(6.0,13.4,z,p=.40,H_=2.1,et=(.05,.70,1.40)); [brique(6.5+i*1.1,y+.01,z,.1*(i%3-1),'m') for y in(.70,1.40) for i in range(6)]
    [prop('m:plastic_crate_01',6.6+i*1.3,.05,z,.05*i) for i in range(5)]
for x,z in((12.9,-30.8),(12.2,-30.4),(12.9,-30.0)): prop('m:Barrel_01',x,0,z,x)
bloc(11.8,0,-31.2,13.4,1.0,-29.6); emp(8.6,-30.6,.4,'work','Construction_Male_07')
for z in(-29.6,-32.4): dalle(9,H-.04,z,2.6,.32,72,(.98,.98,.95)); dalle(0,H-.04,z,.4,1.8,60,(.95,.97,1))
# ───── le quai
for x,z in((5.4,-37.4),(5.4,-39.2),(12.9,-37.6),(12.9,-39.4)): bouquet('palette',x,z,.1); bloc(x-.7,0,z-.65,x+.7,1.1,z+.65)
for z in(-38,-42): dalle(9,4.14,z,2.6,.4,84,(1,.97,.9))
M['gates']['arriere']=dict(x0=7.7,y0=0,z0=-44.1,x1=10.3,y1=2.7,z1=-43.9)
# ───── la salle des coffres, puis l'immense réserve
M['gates']['chambre']=dict(x0=-.85,y0=0,z0=-36.12,x1=.85,y1=2.4,z1=-35.88); M['points']['chambre']=[0,0,-35.1,pi]; M['gates']['haute']=dict(x0=-5.0,y0=0,z0=-42.15,x1=-3.0,y1=2.5,z1=-41.85); M['points']['haute']=[-4.0,0,-41.0,pi]
fini('chrome',-5.2,2.5,-41.74,-2.8,2.66,-41.66); [fini('jaune',x,0,-41.74,x+.14,2.5,-41.70) for x in(-5.18,-2.96)]
surete(3,3.5,-39.4,-pi/2,type='mecanique'); surete(3,-12.6,-36.65,0,type='electronique'); surete(3,-10.8,-36.65,0,type='mecanique'); surete(2,-8.9,-36.6,0,type='mecanique'); fini('metal',-W+.02,0,-41.5,-W+.5,2.6,-38.0); bloc(-W,0,-41.5,-W+.52,2.6,-38.0); [fini('chrome',-W+.5,.12+j*.40,-41.4+i*.66,-W+.515,.48+j*.40,-40.8+i*.66) for i in range(5) for j in range(6)]
for x in(-10,-4,1): dalle(x,4.34,-39,2.2,.34,84,(.86,.94,1))
def palette_or(x,z,n=3):
    fini('comptoir',x-.6,.10,z-.55,x+.6,.13,z+.55); [fini('comptoir',x+q-.05,0,z-.54,x+q+.05,.10,z+.54) for q in(-.52,0,.52)]; creux(x-.62,0,z-.58,x+.62,.13+n*.09,z+.58)
    for k in range(n): [brique(x-.36+.36*i,.13+k*.082,z-.27+.54*j,0 if k%2 else .02,'l') for i in range(3) for j in range(2)]
for x in(-11.8,-8.6,-1.6,1.6):
    for z in(-45.0,-48.0): palette_or(x,z)
rayon_acier(-13.2,-6.4,-57.4,et=(.05,.62,1.25,1.85),H_=2.5); [brique(-12.8+i*.78,y+.01,-57.3,.1,'p' if y>1 else 'l') for y in(.62,1.25,1.85) for i in range(8)]
rayon_acier(-3.6,3.2,-57.4,et=(.05,.62,1.25,1.85),H_=2.5); [brique(-3.2+i*.78,y+.01,-57.3,.1,'p' if y<1 else 'l') for y in(.62,1.25,1.85) for i in range(8)]
fini('acier',-12.6,0,-53.4,-7.4,.72,-51.8,'d'); bloc(-12.6,0,-53.4,-7.4,.72,-51.8); [brique(-12.1+.62*i,.72,-52.9+.62*j,.0,'l') for i in range(8) for j in range(2)]
fini('noir',-2.6,0,-53.4,2.6,.86,-51.8,'d'); fini('velours',-2.7,.86,-53.5,2.7,.90,-51.7); bloc(-2.7,0,-53.5,2.7,.90,-51.7); [obj(k,-2.2+.62*i,.90,-52.6+.5*(i%2),.3*i) for i,k in enumerate(('piece_rare','diamants','bronze','piece_rare','collier_rubis','piece_rare','diamants','laiton_v'))]
surete(3,3.5,-50.2,-pi/2,type='electronique'); surete(3,-13.5,-50.2,pi/2,type='electronique')
for x in(-10.5,-4.8,1): dalle(x,4.34,-46.4,2.6,.4,100,(1,.94,.80)); dalle(x,4.34,-52,2.6,.4,100,(1,.94,.80)); dalle(x,4.34,-56,2.6,.4,70,(1,.94,.80))
lueur(-10,1.7,-50.6,26,(1,.74,.36),.1); lueur(0,1.7,-50.6,26,(1,.74,.36),.1)
M['documents']=[[6.4,.78,-2.4],[11.4,.78,-2.0],[11.4,.78,-5.5],[-7.9,1.12,-5.2],[-12.4,.95,-11.3],[-8.6,.95,-15.9],[-7.7,.95,-20.4],[-11.2,.92,-29.7],[12.0,.86,-19.6]]
cam(-W+.3,3.2,-.5,2.3); cam(3.7,3.2,-.4,-2.4); cam(-W+.3,5,-8.5,2.3); cam(W-.3,5,-25.5,-.8); cam(W-.3,5,-8.5,-2.4); cam(-4.3,3.2,-35.4,-.8); cam(3.7,3.9,-36.6,-2.4); cam(-W+.3,3.9,-57.6,.8); cam(W-.3,3.8,-36.6,-2.4)
# ───── la cour de derrière et la rue
sol('asphalte',4.3,-57,26,-44.2); fini('brique',4.3,4.4,-58.3,4.6,6.5,-44.2,'d'); fini('brique',4.3,0,-57.6,26,7,-57,'d'); fini('brique',W+.3,0,-44.2,26,6,-43.6,'d'); limite(4.3,-57.2,26,-56.9); limite(W+.3,-44.3,26,-44.0); limite(18.4,-57,18.8,-44.2)
fini('zinc',-W-.3,HA+.6,-36,W+.3,HA+.9,.3); fini('immeuble',-W-.3,4.4,-58.3,4.3,4.8,-36,'d'); meuble('poubelle',5.2,-45.6,pi/2,0,(.8,1.15,.9)); lueur(9,3.4,-44.8,260,(1,.72,.42),.10); tour(0,'globe',(9,3.45,-44.45),[(0,-.08),(.08,0),(0,.08)],10); lueur(15,4.2,-56.3,330,(1,.70,.40),.10)
rue(0,0); fini('noir',-6.5,3.55,.30,6.5,4.55,.36); panneau('ens_aurifere',-6.3,6.3,3.65,4.45,.37); [lueur(x,3.3,.9,26,(1,.80,.50),.05,False) for x in(-3,3)]; fini('zinc',-1.9,2.62,.3,1.9,2.74,1.5)
# ───── zones, points
zo('Raffinerie Aurifère',-W,-8,4,0,'magasin'); zo('Bureaux',4,-8,W,0,'atelier'); zo('Grand atelier',-W,-26,W,-8,'atelier',0,6.2); zo('Bijoux finis',-W,-36,-4,-26,'atelier'); zo('Sas des coffres',-4,-36,4,-26,'reserve'); zo('Matières',4,-36,W,-26,'reserve'); zo('Quai de chargement',4.3,-44,W,-36,'reserve'); zo('Salle des coffres',-W,-42,4,-36,'coffre'); zo('Réserve d’or',-W,-58,4,-42,'coffre'); zo('Cour de derrière',4.3,-58,18.6,-44.2,'ruelle'); zo('Devant la raffinerie',-26,0,26,12,'rue',0,12)
pt('entree',0,-.9,pi); pt('dehors',0,1.8,pi); pt('arriere',9.0,-45.6,0); pt('porte',9.0,-44.0,0); pt('caissier',-8.0,-6.3,0); pt('devant',-8,-4.0,pi); pt('bouton',-9.6,-6.4,0); pt('garde',2.4,-2.4,-pi/2); pt('coffre',-10.8,-38.2,pi); pt('enregistreur',5.4,-6.5,pi); pt('alarme',3.4,-9.2,pi/2)
pt('sortie_ruelle',16.6,-54.0,pi/2); pt('sortie_moto',12.4,-49.0,pi/2); pt('sortie_voiture',12.4,-49.0,pi/2); pt('sortie_rue',4,4.8,pi/2); pt('police1',-9,6,1.2); pt('police2',9,6.4,-1.2); pt('police3',17.4,-47,-pi/2); prop('l_alarme',3.85,1.25,-9.2,-pi/2); prop('l_enregistreur',5.4,2.0,-7.45,0)
for q in((-4.5,-2.4),(-11.0,-3.4),(-2.6,-5.6),(1.4,-6.2),(2.0,-10.4),(9.0,-9.8),(-6.4,-24.6),(2.6,-24.2),(-6.0,-9.4)): M['pnj'].append(list(q))
M['gardes']=[[0,0,-34.4,0],[9.0,0,-42.6,0],[2.4,0,-9.6,pi],[-5.0,0,-27.0,pi]]; M['seuils']+=[dict(x0=-1.6,z0=-.1,x1=1.6,z1=.4,y=0)]
M['bornes']=[-27,-59,27,13]; M['deco']=dict(lot='produit',planche='produits',store=0,neon=[],zpol=6.0,w=14.8)
