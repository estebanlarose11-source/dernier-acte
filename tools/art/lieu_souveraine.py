# La Banque Souveraine : un hall de neuf mètres, l'étage de la direction, et trois salles des coffres au sous-sol. Trois niveaux : -5, 0 et 4,6 (les mêmes que la Banque Centrale).
creux=lambda *a: boite('rien',*a,'creux'); bloc=lambda *a: boite('rien',*a[:6],a[6] if len(a)>6 and a[6]!='mur' else 'creux')      # les meubles et les colonnes arrêtent les gens, pas la lumière : leurs vraies formes font l'ombre
L=13.0; H=9.0; F=-17.0; Z=-31.0; B=-5.0; E=4.6; rs=np.random.default_rng(77)
TX['creme']=('platre',4,(.88,.80,.64)); TX['bleu_s']=('platre',4,(.10,.16,.26)); TX['blanc_s']=('platre',4,(.86,.87,.88)); TX['acier']=('blinde',2,(.80,.86,.95)); TX['ens_souveraine']=('ens_souveraine',1); TX['chrome']=(None,1,(.55,.57,.6)); TX['neon_t']=(None,1,(1,1,1)); TX['or']=(None,1,(.75,.50,.14))
M['etages']=[B,0,E]; M['employes']=[]; M['briques']=[]; M['seuils']=[dict(x0=5.6,z0=-31.4,x1=8.4,z1=-30.9,y=0),dict(x0=-3,z0=-.1,x1=3,z1=.3,y=0),dict(x0=-4,z0=-27.8,x1=-2.4,z1=-26.2,y=B)]
def mm(m,ax,c,a,b,y0,y1,trous=(),e=.12,cadre=True):
    """mur de y0 à y1 ; trous = [(centre, largeur, hauteur)]"""
    q=lambda u,v,w,x:boite(m,*((u,w,c-e,v,x,c+e) if ax=='x' else (c-e,w,u,c+e,x,v)),'mur') if v-u>.01 and x-w>.01 else None
    p=a
    for ce,l,h in sorted(trous): q(p,ce-l/2,y0,y1); q(ce-l/2,ce+l/2,y0+h,y1); p=ce+l/2; cadre and M['doors'].append(dict(axis=ax,c=c,ce=ce,w=l,h=h,y=y0,th=2*e))
    q(p,b,y0,y1)
def zo(n,x0,z0,x1,z1,l,y,h=4): M['zones'].append(dict(n=n,x0=x0,z0=z0,x1=x1,z1=z1,y=y,l=l,h=h))
def emp(x,y,z,r,an,mod): M['employes'].append([x,y,z,r,an,mod])
def brique(x,y,z,r=0,g='c'): M['briques'].append([round(x,3),round(y,3),round(z,3),round(r,3),g])
def bureau(x,z,r,y=0,ecran=True,L_=1.6,m='comptoir'):
    k0=compte(0); cube(0,m,-L_/2,.72,-.38,L_/2,.77,.38); [cube(0,m,a-.03,0,-.36,a+.03,.72,.36,'d') for a in(-L_/2+.05,L_/2-.05)]; cube(0,m,-L_/2+.08,.25,.30,L_/2-.08,.72,.33); Repere(0,x,y,z,r).fin(k0)
    c,s=math.cos(r),math.sin(r); w,d=abs(c)*L_/2+abs(s)*.38,abs(s)*L_/2+abs(c)*.38; bloc(x-w,y,z-d,x+w,y+.77,z+d); q=lambda a,b:(x+a*c+b*s,z-a*s+b*c)
    if ecran: a=q(-.25,.05); M['props'].append(dict(k='pc',x=a[0],y=y+.77,z=a[1],r=r+pi))
    a=q(.45,0); M['props'].append(dict(k='papiers',x=a[0],y=y+.77,z=a[1],r=r+.3)); a=q(0,-.85); M['props'].append(dict(k='chaise',x=a[0],y=y,z=a[1],r=r)); return q
# ───── sols et plafonds
sol('marbre',-L,F,L,0); sol('parquet',-L,Z,-3,F); sol('moquette',-3,-19.0,L,F); sol('moquette',-3,-21.5,4.4,-19.0); sol('moquette',11.4,-21.5,L,-19.0); sol('beton',-3,Z,L,-21.5)
sol('moquette',-L,-17.0,L,-14.4,E); sol('marbre',-L,-14.4,-11.0,-11.9,E); sol('parquet',-L,Z,L,-17.0,E)
sol('coffre_sol',-L,-34,-3.2,-17,B); sol('coffre_sol',-3.2,-30,4.5,-17,B); sol('coffre_sol',4.5,-34,L,-21.5,B); sol('coffre_sol',-3.2,-37,4.5,-30,B)
plaf('creme',-L,F,L,0,H); plaf('plafond',-L,-17.0,L,-14.4,4.25); plaf('plafond',-L,-14.4,-11.0,-11.9,4.25); plaf('plafond',-L,Z,L,-17,4.25); plaf('plafond',-L,Z,L,-17,8.0)
plaf('beton_plafond',-L,-34,-3.2,-17,-.7); plaf('beton_plafond',-3.2,-37,4.4,-17,-.7); plaf('beton_plafond',4.4,-37,L,-21.5,-.7)
# ───── murs du hall et des étages
for s in(-1,1): mm('marbre_mur','z',s*(L+.15),F,0,0,H,e=.15); mm('creme','z',s*(L+.15),Z-.3,F,0,H,e=.15)
mm('marbre_mur','x',-17.0,-L,L,0,4.25,[(-8.0,1.6,2.3),(-.6,1.6,2.3)]); mm('creme','x',-17.0,-L,L,E,H,[(-8.6,1.6,2.3),(0,1.8,2.4),(8.4,1.6,2.3)]); mur('brique','x',Z-.15,-L-.3,L+.3,H,[(7.0,2.4,0,2.6)],cadre=False)
mm('blanc_s','z',-3.0,Z,-17.1,0,4.25,[(-20.3,1.4,2.2)]); mm('blanc_s','x',-21.5,-3,L,0,4.25,[(1.0,1.6,2.3)])
mm('creme','z',-4.0,Z,-17.1,E,8.0); mm('creme','z',4.0,Z,-17.1,E,8.0)
# façade : quatre grandes baies et la porte
mur('pierre','x',.15,-L-.3,L+.3,H+.2,[(-10.0,3.0,.9,7.0),(-5.4,3.0,.9,7.0),(0,3.0,0,4.2),(5.4,3.0,.9,7.0),(10.0,3.0,.9,7.0)],cadre=False)
for c in(-10.0,-5.4,5.4,10.0):
    boite('verre',c-1.5,.9,.12,c+1.5,7.0,.16,'verre'); [fini('laiton',x-.035,.9,.08,x+.035,7.0,.20) for x in(c-1.46,c-.5,c+.5,c+1.46)]; [fini('laiton',c-1.5,y-.035,.08,c+1.5,y+.035,.20) for y in(.94,2.9,4.9,6.96)]; fini('marbre_blanc',c-1.7,.78,-.12,c+1.7,.9,.30)
for x in(-1.52,1.52): fini('laiton',x-.05,0,-.05,x+.05,4.2,.35)
fini('laiton',-1.57,4.14,-.05,1.57,4.24,.35); boite('verre',-1.5,2.9,.12,1.5,4.14,.16,'verre'); fini('laiton',-1.5,2.84,.08,1.5,2.92,.2); [(boite('verre',s*1.46-.02,0,-1.2,s*1.46+.02,2.8,0,'verre'),fini('laiton',s*1.45-.03,1.0,-1.1,s*1.45+.03,1.7,-1.05)) for s in(-1,1)]
# ───── le hall : dallage à motif, colonnes, corniche, caissons
for x0,x1,z0,z1 in((-6.6,6.6,-11.4,-11.1),(-6.6,6.6,-2.5,-2.2),(-6.6,-6.3,-11.1,-2.5),(6.3,6.6,-11.1,-2.5)): fini('plateau',x0,.0,z0,x1,.004,z1,'d')
a_=np.linspace(0,2*pi,49); [quad(0,'plateau' if i%2 else 'marbre_blanc',[(0,.005,-6.8),(2.1*cos(a_[i]),.005,-6.8+2.1*sin(a_[i])),(2.1*cos(a_[i+.5].item() if 0 else (a_[i]+a_[i+1])/2),.005,-6.8+2.1*sin((a_[i]+a_[i+1])/2)),(2.1*cos(a_[i+1]),.005,-6.8+2.1*sin(a_[i+1]))][::-1]) for i in range(48)]
for z in(-2.0,-6.2,-10.4):
    for x in(-7.6,7.6): colonne(0,x,z); bloc(x-.6,0,z-.6,x+.6,H,z+.6,'mur')
CO=[(0,-.62),(.06,-.62),(.07,-.5),(.18,-.40),(.20,-.25),(.34,-.12),(.40,0)]
for A,Q in(((-L,H,0),(-L,H,F)),((L,H,F),(L,H,0)),((L,H,0),(-L,H,0)),((-L,H,F),(L,H,F))): moulure(0,'marbre_blanc',A,Q,CO)
for x in np.arange(-10.4,10.5,2.6): fini('creme',x-.14,H-.22,F,x+.14,H,0,'u')
for z in(-14.2,-11.6,-9.0,-6.4,-3.8,-1.2): fini('creme',-L,H-.22,z-.14,L,H,z+.14,'u')
for x in(-3.9,0-1.3,1.3,3.9):
    for z in(-10.3,-7.7,-5.1,-2.5): dalle(x,H-.05,z,1.9,1.7,150,(1,.93,.80))
for x in(-10.4+1.3,10.4-1.3):
    for z in(-7.7,-2.5): dalle(x,H-.05,z,1.6,1.5,90,(1,.93,.80))
for x in(-7.6,7.6):
    for z in(-4.1,-8.3): lueur(x,3.0,z,60,(1,.78,.50),.08); 
for z in(-4.1,-8.3):
    for s in(-1,1): applique(0,s*(L-.02),2.7,z,-s,0)
# lustres
for z in(-6.8,):
    tube(0,'laiton',[(0,H-.2,z),(0,6.5,z)],.02,6)
    for r_,y,n in((1.5,6.1,18),(1.0,6.45,12),(.5,6.8,6)):
        t=np.linspace(0,2*pi,41); tube(0,'laiton',[(r_*cos(q),y,z+r_*sin(q)) for q in t],.025,6)
        for i in range(n): q=2*pi*i/n; tour(0,'globe',(r_*cos(q),y+.10,z+r_*sin(q)),[(0,-.07),(.045,-.04),(.055,0),(.04,.05),(0,.07)],8); tube(0,'laiton',[(r_*cos(q),y,z+r_*sin(q)),(r_*.9*cos(q),y+.35 if r_>.5 else 6.9,z+r_*.9*sin(q))],.008,4)
    lueur(0,5.9,z,420,(1,.82,.56),.35)
# ───── les guichets : un long comptoir de marbre à droite, vitres, postes de travail
def guichet(x,z1,z2):
    fini('marbre_mur',x,0,z1,x+.7,1.02,z2,'d'); fini('plateau',x-.10,1.02,z1-.08,x+.80,1.08,z2+.08); fini('laiton',x-.02,.08,z1,x,.16,z2); fini('laiton',x-.02,.86,z1,x,.90,z2); bloc(x-.05,0,z1-.05,x+.75,1.08,z2+.05)
    for i,z in enumerate(np.arange(z1+1.1,z2,2.2)):
        fini('laiton',x+.28,1.08,z-1.10,x+.34,2.35,z-1.04); boite('verre',x+.29,1.35,z-1.04,x+.32,2.3,z+1.10,'verre'); fini('laiton',x+.27,2.3,z-1.10,x+.35,2.38,z+1.10)
        M['props'].append(dict(k='pc',x=x+.55,y=1.08,z=z+.25,r=-pi/2)); emp(x+1.25,0,z+.1,-pi/2,'table',['Business_Female_01','Business_Male_02','Business_Female_03','Business_Male_07','Business_Female_04'][i%5]); lueur(x+.5,2.2,z,16,(1,.86,.64),.05,False)
guichet(9.4,-13.4,-2.4); M['caisses']=[dict(x=9.95,y=1.08,z=-3.4,r=-pi/2)]
fini('boiserie',L-.10,0,-13.6,L,3.2,-1.0); fini('laiton',L-.12,3.2,-13.6,L,3.26,-1.0); [fini('laiton',L-.12,.0,z-.03,L,3.2,z+.03) for z in np.arange(-13.4,-1,1.55)]
fini('marbre_mur',9.4,0,-13.95,L,1.05,-13.75); bloc(9.4,0,-13.95,L,1.05,-13.75); fini('plateau',9.3,1.05,-14.0,L,1.1,-13.7)
# les conseillers, à gauche : trois bureaux ; l'attente au milieu, l'horloge, les plantes, les cordons
for i,z in enumerate((-3.2,-6.0,-8.8)):
    bureau(-10.6,z,pi/2,L_=1.7); emp(-11.45,0,z,pi/2,'table',['Business_Male_05','Business_Female_02','Business_Male_01'][i]); fini('boiserie',-L,0,z-1.3,-9.4,1.25,z-1.24); bloc(-L,0,z-1.3,-9.4,1.25,z-1.24); fini('laiton',-L,1.25,z-1.32,-9.38,1.29,z-1.22); M['props'].append(dict(k='chaise',x=-9.4,y=0,z=z,r=-pi/2)); lueur(-10.4,1.9,z,14,(1,.80,.55),.05,False)
for x,r in((-3.4,0),(3.4,pi)): bouquet('canape',x,-12.4 if 0 else -9.6,r); bloc(x-1.1,0,-10.1,x+1.1,.84,-9.1)
for x,z in((-12.4,-.7),(12.4,-.7),(-2.6,-.7),(2.6,-.7),(5.0,-13.8),(-2.4,-16.4)): bouquet('plante',x,z); bloc(x-.36,0,z-.36,x+.36,1.2,z+.36)
for z in(-4.0,-6.0,-8.0): poser('corde',7.0 if 0 else 6.0,0,z,0); bloc(5.9,0,z-1.0,6.1,.95,z+1.0)
fini('boiserie',-1.3,0,-13.2,1.3,1.06,-12.5,'d'); fini('plateau',-1.38,1.06,-13.28,1.38,1.11,-12.42); fini('laiton',-1.32,.1,-12.5,1.32,.16,-12.48); bloc(-1.35,0,-13.25,1.35,1.11,-12.45); M['props'].append(dict(k='pc',x=.3,y=1.11,z=-12.9,r=pi)); emp(0,0,-13.7,0,'table','Business_Female_04')
quad(0,'cadran',[(-.8,6.3,-16.86),(.8,6.3,-16.86),(.8,7.9,-16.86),(-.8,7.9,-16.86)],[(0,0),(1,0),(1,1),(0,1)]); t=np.linspace(0,2*pi,41); tube(0,'laiton',[(.84*cos(q),7.1+.84*sin(q),-16.85) for q in t],.06,8)
for x in(-5.2,5.2): quad(0,'etendard',[(x-.6,5.0+.6,-16.85),(x+.6,5.6,-16.85),(x+.6,8.4,-16.85),(x-.6,8.4,-16.85)],[(0,0),(1,0),(1,1),(0,1)])
# ───── le grand escalier et le balcon
M['ramps'].append(dict(x0=-11.0,x1=-3.4,z0=-14.4,z1=-11.9,y0=E,y1=0)); n=26
for i in range(n):
    a=-3.4-7.6*i/n; b=-3.4-7.6*(i+1)/n; h=E*(i+1)/n; fini('marbre_mur',b,0,-14.4,a,h,-11.9,'d'); fini('rouge',b-.0,h,-14.0,a+.005,h+.012,-12.3,'d'); fini('laiton',a-.02,h-.0,-14.0,a+.012,h+.02,-12.3)
for i in range(9): a=-3.4-7.6*i/9; b=a-7.6/9; h=E*i/9; h>.5 and bloc(b,0,-14.38,a,h-.12,-11.92,'mur')
fini('marbre_mur',-L,0,-14.4,-11.0,4.25,-11.9,'du'); bloc(-L,0,-14.4,-11.0,4.2,-11.9,'mur')
for z in(-11.98,):
    P=[(-3.4-7.6*u,E*u+1.0,z) for u in np.linspace(0,1,9)]; tube(0,'laiton',P,.035,8)
    for u in np.linspace(.02,.98,20): tube(0,'laiton',[(-3.4-7.6*u,E*u,z),(-3.4-7.6*u,E*u+1.0,z)],.014,5)
    for i in range(8): a=-3.4-7.6*i/8; b=a-7.6/8; creux(b,E*i/8,z-.05,a,E*(i+1)/8+1.0,z+.05)
fini('marbre_mur',-11.0,4.2,-14.52,L,E+.02,-14.36); fini('laiton',-11.0,4.3,-14.36,L,4.36,-14.33)
boite('laiton',-11.0,E,-14.52,L,E+1.0,-14.38,'verre'); boite('laiton',-L,E,-12.0,-11.0,E+1.0,-11.88,'verre')
for x in(-8,-3,2,7,12): fini('marbre_blanc',x-.14,3.7,-17,x+.14,4.25,-15.0); dalle(x-2.4 if x<12 else 9.6,4.22,-15.7,1.4,.24,30,(1,.90,.74))
[lueur(x,2.6,-16.2,24,(1,.80,.55),.05,False) for x in(-10.6,3.5,9)]
# ───── rez-de-chaussée, derrière : la salle de comptage
for z in(-20,-24,-28): dalle(-8,4.2,z,3.2,.5,95,(.95,.97,1))
for i,z in enumerate((-20.4,-23.2,-26.0)):
    fini('chrome',-10.6,.84,z-.55,-6.4,.90,z+.55); [fini('chrome',x-.03,0,q-.03,x+.03,.84,q+.03,'d') for x in(-10.5,-6.5) for q in(z-.48,z+.48)]; bloc(-10.6,0,z-.55,-6.4,.9,z+.55)
    for j in range(3): x=-10.0+j*1.5; fini('noir',x-.20,.90,z-.18,x+.20,1.12,z+.18); fini('neon_t',x-.10,1.12,z+.05,x+.10,1.125,z+.14); brique(x+.72,.90,z+.1,.1*j,'t'); emp(x,0,z-1.0 if i%2 else z+1.0,0 if i%2 else pi,'table',['Business_Female_02','Business_Male_03','Business_Female_04','Business_Male_06'][(i+j)%4]) if j!=1 else None
fini('zinc',-L+.02,.0,-30.6,-L+.7,2.1,-24.0); bloc(-L,0,-30.6,-L+.72,2.1,-24.0); [fini('chrome',-L+.70,y,-30.6+q*1.1,-L+.72,y+.58,-29.55+q*1.1) for q in range(6) for y in(.1,.74,1.38)]; surete(2,-4.4,Z+.45,0,type='mecanique'); [brique(-11.2+i*.9,.0,Z+.5,.2*i,'t') for i in range(4)]
# le couloir : garde, contrôle, descente vers les coffres
dalle(1,4.2,-18,4,.24,60,(1,.95,.88)); dalle(8,4.2,-18,4,.24,60,(1,.95,.88)); dalle(1,4.2,-20.4,1.6,.3,40,(1,.95,.88)); M['ramps'].append(dict(x0=4.4,x1=11.4,z0=-21.35,z1=-19.0,y0=B,y1=0)); n=28
for i in range(n): a=11.4-7.0*i/n; b=11.4-7.0*(i+1)/n; h=5.0*i/n; fini('granit',b,-h-.4,-21.38,a,-h,-19.0); fini('jaune',a-.05,-h,-21.3,a,-h+.004,-19.05)
fini('beton_mur',4.4,B,-21.55,L,0,-21.38,'ud'); fini('beton_mur',4.4,B,-19.0,L,0,-18.85,'ud'); fini('beton_mur',11.4,B,-21.4,11.55,0,-19,'ud'); boite('rien',4.4,B,-21.55,L,0,-21.36,'mur'); boite('rien',4.4,B,-18.98,L,-.3,-17,'mur'); boite('rien',11.5,B,-21.4,L,-.3,-19,'mur')
boite('laiton',4.3,0,-18.98,11.4,1.0,-18.86,'verre'); boite('laiton',4.28,0,-21.4,4.40,1.0,-18.98,'verre')
fini('noir',2.2,0,-17.95 if 0 else -21.3,3.9,1.05,-20.75,'d'); fini('plateau',2.1,1.05,-21.35,4.0,1.10,-20.7); bloc(2.1,0,-21.35,4.0,1.1,-20.7); M['props'].append(dict(k='pc',x=3.0,y=1.1,z=-21.0,r=pi)); lueur(8,-1.4,-20.2,70,(.85,.93,1),.08)
for x in(-2.0,-1.0 if 0 else -2.0): poser('plante',12.4,0,-17.6,0)
bloc(12.0,0,-18.0,12.8,1.2,-17.2)
# le quai des fourgons
for x in(1,8): dalle(x,4.2,-26,4.4,.4,110,(1,.97,.90))
for x,z in((-1.6,-23.2),(11.6,-23.2),(11.6,-25.0),(11.6,-26.8)): bouquet('palette',x,z,.1); bloc(x-.7,0,z-.7,x+.7,1.1,z+.7)
fini('jaune',4.6,.002,-30.9,4.7,.006,-22.2); fini('jaune',9.3,.002,-30.9,9.4,.006,-22.2); fini('zinc',-2.8,0,-30.7,-2.1,2.0,-26.2); bloc(-2.85,0,-30.7,-2.05,2.0,-26.2)
for x,z in((1.4,-30.2),(2.6,-30.2),(2.0,-29.3),(11.8,-29.2),(11.8,-30.3)): M['props'].append(dict(k='m:wooden_crate_01',x=x,y=0,z=z,r=.1)); bloc(x-.4,0,z-.4,x+.4,.7,z+.4)
M['gates']['arriere']=dict(x0=5.8,y0=0,z0=Z-.25,x1=8.2,y1=2.6,z1=Z-.05); emp(.6,0,-27.6,pi/2,'work','Construction_Male_02')
# ───── l'étage : crédits, direction, archives
for x in(-8.6,0,8.4): dalle(x,7.95,-21,3.0,.4,85,(1,.94,.84)); dalle(x,7.95,-27,3.0,.4,85,(1,.94,.84))
for i,(x,z,r) in enumerate(((-10.8,-20.6,pi/2),(-6.6,-20.6,-pi/2),(-10.8,-24.0,pi/2),(-6.6,-24.0,-pi/2),(-10.8,-27.4,pi/2),(-6.6,-27.4,-pi/2))):
    bureau(x,z,r,E); s=1 if r>0 else -1; (emp(x-.85*s,E,z,r,'table',['Business_Female_01','Business_Male_01','Business_Female_03','Business_Male_07'][i%4]) if i%2==0 or i==3 else None); fini('store_s' if 0 else 'bleu_s',x+.45*s-.02,E,z-.9,x+.45*s+.02,E+1.25,z+.9); bloc(x+.45*s-.03,E,z-.9,x+.45*s+.03,E+1.25,z+.9)
[poser('plante',x,E,z,0) for x,z in((-12.4,-17.7),(-4.6,-30.4),(3.4,-17.8),(-3.4,-30.4))]; [bloc(x-.36,E,z-.36,x+.36,E+1.2,z+.36) for x,z in((-12.4,-17.7),(-4.6,-30.4),(3.4,-17.8),(-3.4,-30.4))]
# le bureau de la directrice générale
fini('rouge',-2.6,E,-28.4,2.6,E+.012,-23.2,'d'); fini('laiton',-2.5,E+.012,-28.3,2.5,E+.014,-23.3,'d'); fini('rouge',-2.44,E+.014,-28.24,2.44,E+.016,-23.36,'d'); bureau(0,-26.6,0,E,L_=2.6); emp(0,E,-27.45,0,'table','Business_Female_02'); surete(3,-3.1,Z+.5,0,y=E,type='electronique')
k0=compte(0); OBJ['biblio'](0,L=3.0); Repere(0,1.9,E,-30.6,0).fin(k0); bloc(.35,E,-30.9,3.45,E+2.7,-30.3)
for i,(x,z,r) in enumerate(((-3.86,-22.0,pi/2),(3.86,-22.0,-pi/2),(3.86,-26.5,-pi/2))): M['butin'].append(dict(k='toile',x=x,y=E+1.75,z=z,r=r,i=[1,4,7][i])); lueur(x-.5*math.sin(-r),E+2.6,z,14,(1,.86,.66),.05,False)
for x,r in((-1.6,pi),(1.6,pi)): poser('fauteuil',x,E,-24.6,r); bloc(x-.45,E,-25.05,x+.45,E+.6,-24.15)
# archives, serveurs, enregistreur
for z in(-19.6,-21.4,-23.2): fini('zinc',6.0,E,z-.22,11.2,E+2.2,z+.22); bloc(6.0,E,z-.22,11.2,E+2.2,z+.22); [(fini('carton',x,E+y,z+.20,x+.34,E+y+.26,z+.235),fini('carton',x,E+y,z-.235,x+.34,E+y+.26,z-.20)) for x in np.arange(6.1,10.9,.44) for y in(.2,.75,1.3,1.8)]
for i in range(4): x=5.2+i*.95; fini('noir',x,E,-30.8,x+.8,E+2.1,-30.0); bloc(x,E,-30.8,x+.8,E+2.1,-30.0); [fini('neon_t' if (i+j)%3 else 'vert',x+.12+.09*(j%5),E+.4+.32*(j//5),-30.0,x+.16+.09*(j%5),E+.42+.32*(j//5),-29.995) for j in range(25)]
bureau(11.2,-26.6,-pi/2,E); emp(12.05,E,-26.6,-pi/2,'table','Business_Male_06'); surete(2,L-.42,-29.6,-pi/2,y=E,type='mecanique'); lueur(7,E+1.2,-29.2,14,(.3,.8,1),.05)
M['props'].append(dict(k='l_enregistreur',x=9.6,y=E+.77,z=-30.4,r=0)); fini('comptoir',9.1,E,-30.8,10.2,E+.77,-30.0,'d'); bloc(9.1,E,-30.8,10.2,E+.77,-30.0)
# ───── le sous-sol
mm('acier','z',-3.2,-34,-17,B,-.7,[(-27.0,1.6,2.3)],e=.2); mm('acier','z',4.5,-37,-21.5,B,-.7,[(-27.0,1.6,2.3)],e=.2); mm('beton_mur','x',-17.0,-L,4.5,B,-.7,e=.15); mm('beton_mur','z',-L-.15,-34,-17,B,-.7,e=.15); mm('beton_mur','z',L+.15,-34,-21.5,B,-.7,e=.15); mm('beton_mur','x',-34.0,-L,-3.2,B,-.7,e=.15); mm('beton_mur','x',-34.0,4.5,L,B,-.7,e=.15); mm('beton_mur','x',-37.0,-3.2,4.5,B,-.7,e=.15)
mm('acier','x',-24.0,-3.2,4.5,B,-.7,[(.65,1.5,2.3)],e=.2); mm('acier','x',-30.0,-3.2,4.5,B,-.7,[(.65,1.7,2.35)],e=.25)
M['gates']['chambre']=dict(x0=-.1,y0=B,z0=-24.12,x1=1.4,y1=B+2.3,z1=-23.88); M['points']['chambre']=[.65,B,-23.2,pi]; M['gates']['haute']=dict(x0=-.2,y0=B,z0=-30.15,x1=1.5,y1=B+2.35,z1=-29.85); M['points']['haute']=[.65,B,-29.0,pi]
fini('chrome',-.35,B+2.35,-29.74,1.65,B+2.5,-29.66); [fini('jaune',x,B+.0,-29.74,x+.12,B+2.35,-29.70) for x in(-.35,1.53)]
for x,z,w,d in((.6,-20.5,2.4,.3),(.6,-25.6,2.4,.3),(.6,-28.4,2.4,.3),(-8,-20,3.0,.4),(-8,-25.5,3.0,.4),(-8,-31,3.0,.4),(8.8,-24.5,3.0,.4),(8.8,-29.0,3.0,.4),(8.8,-32.6,3.0,.4),(.6,-32.5,3.0,.4),(.6,-35.6,3.0,.4)): dalle(x,-.76,z,w,d,80,(.86,.94,1))
fini('noir',-2.9,B,-21.6,-1.5,B+1.05,-20.9,'d'); fini('plateau',-3.0,B+1.05,-21.7,-1.4,B+1.10,-20.8); bloc(-3.0,B,-21.7,-1.4,B+1.1,-20.8); M['props'].append(dict(k='pc',x=-2.2,y=B+1.1,z=-21.2,r=0))
# salle A : les coffres des clients, du sol au plafond
for x0,x1,z in((-L+.02,-L+.5,None),): fini('metal',x0,B,-33.8,x1,B+2.6,-17.3); bloc(x0,B,-33.8,x1,B+2.6,-17.3); [fini('chrome',x1,B+.12+j*.40,-33.6+i*.62,x1+.015,B+.48+j*.40,-33.05+i*.62) for i in range(26) for j in range(6)]; [fini('laiton',x1+.015,B+.28+j*.40,-33.2+i*.62,x1+.03,B+.33+j*.40,-33.15+i*.62) for i in range(26) for j in range(6)]
surete(3,-4.1,-19.6,-pi/2,y=B,type='mecanique'); surete(3,-4.1,-22.0,-pi/2,y=B,type='electronique'); surete(3,-4.1,-31.6,-pi/2,y=B,type='mecanique'); fini('comptoir',-9.6,B+.72,-27.8,-7.0,B+.78,-26.4); fini('noir',-9.4,B,-27.6,-7.2,B+.72,-26.6,'d'); bloc(-9.6,B,-27.8,-7.0,B+.78,-26.4)
for i,k in enumerate(('collier_rubis','diamants','montre_or','pieces_or','bague_emeraude','diamants')): M['butin'].append(dict(k=k,x=-9.3+i*.42,y=B+.78,z=-27.1+.25*(i%2),r=.3*i))
# salle B : la réserve des billets, sur palettes et rayonnages
for z in(-23.2,-26.0 if 0 else -30.6):
    fini('zinc',6.6,B+.55,z-.45,11.6,B+.60,z+.45); fini('zinc',6.6,B+1.25,z-.45,11.6,B+1.30,z+.45); [fini('zinc',x-.03,B,q-.03,x+.03,B+2.0,q+.03,'d') for x in(6.6,9.1,11.6) for q in(z-.42,z+.42)]; creux(6.6,B,z-.45,11.6,B+2.0,z+.45)
    for y in(.0,.60,1.30):
        for i in range(5): brique(7.1+i*1.0,B+y+.01,z+(.12 if i%2 else -.12),.06*(i%3-1),'b')
for x in(6.6,8.8,11.0):
    [fini('comptoir',x-.6,B+.10,-27.1+q,x+.6,B+.13,-26.96+q) for q in(-.5,-.17,.17,.5)]; [fini('comptoir',x+q-.05,B,-27.6,x+q+.05,B+.10,-26.5) for q in(-.52,0,.52)]; creux(x-.62,B,-27.62,x+.62,B+.9,-26.46)
    for y in(0,1,2):
        for i in range(4): brique(x-.27+.54*(i%2),B+.14+y*.20,-27.3+.52*(i//2),.04*((i+y)%3-1),'b')
surete(3,L-.5,-32.4,-pi/2,y=B,type='electronique')
# salle C : la grande réserve
fini('or',-3.0,B+.0,-36.8,4.3,B+.02,-30.3,'d') if 0 else None
for x in(-2.2,3.5): fini('acier',x-.55,B,-36.6,x+.55,B+.55,-31.2,'d'); bloc(x-.55,B,-36.6,x+.55,B+.55,-31.2); [M['butin'].append(dict(k='lingot',x=round(x-.25+.25*(i%3),3),y=round(B+.56+.085*(i//15),3),z=round(-36.1+(i//3%5)*1.0,3),r=pi/2 if 0 else 0)) for i in range(15)]
for i in range(8): brique(-.35+.55*(i%4),B+.01+.19*(i//4),-36.3,.05*(i%3-1),'c')
surete(3,-.2,-34.2 if 0 else -36.45,0,y=B,type='electronique') if 0 else None
fini('laiton',-3.18,B+2.4,-36.9,4.48,B+2.46,-36.84); lueur(.6,B+2.0,-34,60,(1,.80,.46),.1)
# ───── caméras, rue, façade à colonnes, ruelle
cam(-L+.3,5.4,-.5,2.3); cam(L-.3,5.4,-.5,-2.3); cam(L-.3,3.4,-16.6,-.8); cam(-2.6,3.6,-17.4,1.9); cam(-L+.4,3.6,-30.4,.8); cam(-3.0,-1.3,-17.5,2.4); cam(-3.6,-1.3,-33.6,-.8); cam(12.6,-1.3,-33.6,-.8); cam(3.6,E+2.9,-30.6,-.6)
rue(0,0); fini('pierre',-L-.5,H+.2,-.2,L+.5,H+1.4,.75); fini('marbre_blanc',-L-.7,H+1.4,-.3,L+.7,H+1.75,1.0); fini('marbre_blanc',-L-.55,H-.02,-.1,L+.55,H+.22,.85); fini('noir',-5.4,H+.36,.76,5.4,H+1.26,.80); panneau('ens_souveraine',-5.2,5.2,H+.42,H+1.21,.81) 
quad(0,'pierre',[(-6,H+1.75,.7),(6,H+1.75,.7),(0.01,H+3.6,.7),(-.01,H+3.6,.7)]); fini('marbre_blanc',-6.3,H+1.7,.1,6.3,H+1.85,.95)
for x in(-12.6,-7.7,-3.0,3.0,7.7,12.6): tour(0,'marbre_blanc',(x,0,.72),[(0,0),(.46,0),(.46,.22),(.38,.30),(.34,.5),(.30,H-.9),(.36,H-.7),(.46,H-.55),(.46,H-.1),(0,H-.1)],24); bloc(x-.40,0,.35,x+.40,H,1.1); lueur(x,.35,1.45,60,(1,.80,.52),.05)
fini('immeuble',-L-.3,H+1.75,Z-.3,L+.3,18,.1,'d'); [bouquet('plante',x,1.3) for x in(-1.9,1.9)]; [bloc(x-.36,0,.94,x+.36,1.2,1.66) for x in(-1.9,1.9)]
for x0,x1,h in((-26,-L-.5,15),(L+.5,26,20)): fini('pierre',x0,0,Z-.3,x1,4,.25,'d'); fini('immeuble',x0,4,Z-.3,x1,h,.25,'d'); fini('pierre',x0,4,.2,x1,4.25,.45); bloc(x0,0,Z-.3,x1,4,.25,'mur')
z0=Z-.3; sol('asphalte',-26,z0-5.7,26,z0); [fini('brique',a,0,z0-6.3,b,h,z0-5.7,'d') for a,b,h in((-26,-6,9),(-6,8,12),(8,26,8))]; limite(-26,z0-6.1,26,z0-5.7); limite(-14.6,z0-5.7,-14.2,z0); limite(14.2,z0-5.7,14.6,z0); limite(-14.6,z0,-14.2,z0+.4) if 0 else None
meuble('poubelle',-4.2,z0-.55,pi,0,(.8,1.15,.9)); meuble('poubelle',-2.9,z0-.55,pi,0,(.8,1.15,.9)); lueur(7,3.1,z0-.5,260,(1,.72,.42),.10); tour(0,'globe',(7,3.15,z0-.15),[(0,-.08),(.08,0),(0,.08)],10)
for x in(-10.5,1): lueur(x,3.6,z0-5.3,330,(1,.70,.40),.10); tour(0,'globe',(x,3.6,z0-5.55),[(0,-.1),(.08,0),(0,.1)],10)
# ───── zones, points
zo('Banque Souveraine',-L,F,L,0,'magasin',0,H); zo('Salle de comptage',-L,Z,-3,F,'reserve',0); zo('Couloir du personnel',-3,-21.5,L,F,'reserve',0); zo('Quai des fourgons',-3,Z,L,-21.5,'reserve',0); zo('Balcon',-L,F,L,-11.9,'reserve',E); zo('Crédits',-L,Z,-4,F,'atelier',E); zo('Direction générale',-4,Z,4,F,'atelier',E); zo('Archives',4,Z,L,F,'atelier',E)
zo('Contrôle des coffres',-3.2,-24,4.5,-17,'reserve',B); zo('Couloir des coffres',-3.2,-30,4.5,-24,'coffre',B); zo('Coffres des clients',-L,-34,-3.2,-17,'coffre',B); zo('Réserve des billets',4.5,-34,L,-21.5,'coffre',B); zo('Grande réserve',-3.2,-37,4.5,-30,'coffre',B); zo('Ruelle',-14,-37.3,14,Z-.3,'ruelle',0)
M['links']=[dict(a=['rdc',-2.7,-13.15],b=['etage',-11.9,-13.15],ramp=0),dict(a=['rdc',12.2,-20.2],b=['sous',3.6,-20.2],ramp=1)]
pt('entree',0,2.4,pi); pt('dehors',3.6,3.2,pi); pt('arriere',7.0,z0-1.6,0); pt('porte',7.0,Z-.15,0); pt('caissier',10.7,-3.4,-pi/2); pt('devant',8.6,-3.4,pi/2); pt('bouton',10.9,-2.7,0); pt('garde',-3.0,-3.2,pi); pt('coffre',-5.4,-22,pi/2,B); pt('enregistreur',9.6,-29.5,pi,E); pt('alarme',-1.6,-17.8,pi)
pt('sortie_ruelle',-11.5,z0-2.8,-pi/2); pt('sortie_moto',1.4,z0-3.0,pi/2); pt('sortie_voiture',1.4,z0-3.0,pi/2); pt('sortie_rue',6.0,5.8,pi/2); pt('police1',-11,6,1.2); pt('police2',10,7,-1.2); pt('police3',-12.2,z0-3.2,pi/2); M['props'].append(dict(k='l_alarme',x=-1.6,y=1.25,z=-17.16,r=pi))
for q in((-4.6,-4.0),(3.0,-4.6),(4.6,-3.0),(-4.4,-8.0),(4.8,-7.4),(5.0,-10.8),(-1.2,-9.6),(8.4,-5.0),(8.4,-8.2),(8.4,-11.4),(-2.4,-11.4),(1.4,-3.0)): M['pnj'].append(list(q))
M['pnj']+=[[2.0,-15.7,E],[9.4,-15.7,E],[-5.0,-19.0,E]]
M['gardes']=[[2.9,0,-3.0,pi],[1.4,0,-18.0,-pi/2],[-1.0,B,-22.6,0],[3.0,E,-15.8,0]]
M['bornes']=[-15,z0-6.7,15,15]; M['deco']=dict(w=13.6,lot='produit',planche='produits',store=0,neon=[],zpol=8.6)
