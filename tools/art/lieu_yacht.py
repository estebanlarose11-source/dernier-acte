# Le yacht « Belle de Mai », cul à quai : pont arrière, grand salon, suite et bureau du propriétaire, plage avant, puis le môle.
TX['coque']=(None,1,(.70,.71,.72)); TX['teck']=('parquet',1.6,(1.25,1.05,.80)); TX['blanc_y']=(None,1,(.74,.74,.72)); TX['bleu_y']=(None,1,(.012,.03,.075)); TX['paroi_y']=('platre',4,(.86,.82,.74)); TX['ens_yacht']=('ens_yacht',1); TX['chrome']=(None,1,(.55,.57,.6)); TX['noyer_y']=('bois',1.6,(.55,.40,.32))
creux=lambda *a: boite('rien',*a,'creux')      # on ne passe pas, mais la lumière entre
L=3.9; H=2.75; ZA=-3.4; ZB=-10.9; ZC=-15.6; ZP=-21.6; M0=-22.9   # baie du salon, cloison, fin de la cabine, proue, môle
sol('teck',-L,ZA,L,-.55); sol('moquette',-L,ZB,L,ZA); sol('teck',-L,ZC,L,ZB); sol('teck',-L,ZP,L,ZC); plaf('blanc_y',-L,ZC,L,ZA,H)
def larg(z): return L+.18 if z>ZC else max(1.45,(L+.18)*(1-((ZC-z)/(ZC-ZP))**2.1*.86))
# ── la coque : bordé galbé, liston bleu, pont avant, pavois et main courante
zs=[-.55,-2,-5,-9,-13,ZC,-16.6,-17.6,-18.6,-19.6,-20.5,-21.1,ZP]
for s in(-1,1):
    for z0,z1 in zip(zs,zs[1:]):
        a,b=larg(z0),larg(z1)
        for m,y0,y1,k0,k1 in(('bleu_y',-1.15,-.72,.80,.88),('coque',-.72,.0,.88,1.0)):
            P_=[(s*a*k0,y0,z0),(s*b*k0,y0,z1),(s*b*k1,y1,z1),(s*a*k1,y1,z0)]; quad(0,m,P_ if s<0 else P_[::-1])
        P_=[(s*a,0,z0),(s*b,0,z1),(s*b,.12,z1),(s*a,.12,z0)]; quad(0,'chrome',P_ if s<0 else P_[::-1])
        if z0<=ZC+.01 or z0>ZA:   # pavois
            h=.34 if z0<=ZC+.01 else .55
            for e,sg in((0,1),(.09,-1)): Q_=[(s*(a-e),0,z0),(s*(b-e),0,z1),(s*(b-e),h,z1),(s*(a-e),h,z0)]; quad(0,'blanc_y',Q_ if (s<0)==(sg>0) else Q_[::-1])
            quad(0,'teck',[(s*a,h,z0),(s*b,h,z1),(s*(b-.09),h,z1),(s*(a-.09),h,z0)][::(1 if s>0 else -1)]); tube(0,'chrome',[(s*(a-.05),1.0,z0),(s*(b-.05),1.0,z1)],.02,6); tube(0,'chrome',[(s*(a-.05),h,z0),(s*(a-.05),1.0,z0)],.016,6)
            x0,x1=sorted((s*(min(a,b)-.12),s*(max(a,b)+.1))); bloc(x0,0,z1,x1,1.05,z0)
quad(0,'coque',[(-L-.18,-1.15,-.55),(L+.18,-1.15,-.55),(L+.18,0,-.55),(-L-.18,0,-.55)]); panneau('ens_yacht',-1.7,1.7,-.62,-.20,-.54)
for x0,x1 in((-L-.18,-1.1),(1.1,L+.18)): fini('blanc_y',x0,0,-.64,x1,.55,-.55); fini('teck',x0,.55,-.66,x1,.58,-.53); tube(0,'chrome',[(x0,1.0,-.6),(x1,1.0,-.6)],.02,6); bloc(x0,0,-.7,x1,1.05,-.5)
# ── passerelles, vers le quai et vers le môle
for z0,z1 in((-.6,.75),(M0-.3,ZP+.45)): fini('teck',-.95,-.05,z0,.95,.012,z1); sol('teck',-.95,z0,.95,z1); [(fini('chrome',s*.95-.02,-.06,z0,s*.95+.02,.02,z1),tube(0,'chrome',[(s*.95,.9,z0+.1),(s*.95,.9,z1-.1)],.016,6),[tube(0,'chrome',[(s*.95,0,z),(s*.95,.9,z)],.016,6) for z in(z0+.1,(z0+z1)/2,z1-.1)],bloc(s*1.0-.05,0,z0,s*1.0+.05,1,z1)) for s in(-1,1)]
# ── la superstructure : flancs vitrés, baie arrière, toit, passerelle haute, arceau radar
V=[(-4.9,2.0,.95,2.15),(-7.2,2.0,.95,2.15),(-9.5,1.9,.95,2.15),(-12.5,1.5,1.2,2.0),(-14.4,1.0,1.2,2.0)]
for s in(-1,1):
    mur('blanc_y','z',s*(L+.09),ZC-.2,ZA+.2,H+.1,V,e=.09,cadre=False)
    for c_,w,b0,b1 in V: boite('verre',s*(L+.09)-.015,b0,c_-w/2,s*(L+.09)+.015,b1,c_+w/2,'verre'); [fini('noir',s*(L+.09)-.11,y0,z0,s*(L+.09)+.11,y1,z1) for y0,z0,y1,z1 in((b0-.04,c_-w/2-.04,b0,c_+w/2+.04),(b1,c_-w/2-.04,b1+.04,c_+w/2+.04),(b0,c_-w/2-.04,b1,c_-w/2),(b0,c_+w/2,b1,c_+w/2+.04))]
    a,b=sorted((s*L,s*(L-.02))); fini('noyer_y',a,0,ZB+.1,b,.86,ZA); fini('laiton',a-.004,.86,ZB+.1,b+.004,.885,ZA)
    for z in(ZA-.18,-6.05,-8.35,ZB+.25): a,b=sorted((s*L,s*(L-.07))); fini('noyer_y',a,0,z-.11,b,H,z+.11); applique(0,s*(L-.07),1.75,z,-s,0,14)
mur('noir','x',ZA,-L,L,H,[(0,6.9,0,2.35)],e=.05,cadre=False)
for a,b in((-3.4,-1.0),(1.0,3.4)): boite('verre',a,0,ZA-.02,b,2.35,ZA+.02,'verre'); fini('chrome',(a if a>0 else b)-.03,0,ZA-.04,(a if a>0 else b)+.03,2.35,ZA+.04)
mur('noyer_y','x',ZB,-L,L,H,[(-1.6,1.0,0,2.1)],e=.07); mur('blanc_y','x',ZC-.09,-L-.1,L+.1,H+.1,[(0,1.24,0,2.1)],e=.09); fini('paroi_y',-L,0,ZC,-.66,H,ZC+.02); fini('paroi_y',.66,0,ZC,L,H,ZC+.02)
fini('blanc_y',-L-.35,H+.08,ZC-.7,L+.35,H+.30,-1.2,'d'); fini('blanc_y',-L-.35,H+.02,ZC-.7,L+.35,H+.08,ZA+.1,'u') if 0 else None; quad(0,'blanc_y',[(-L-.35,H+.08,ZA),(-L-.35,H+.08,-1.2),(L+.35,H+.08,-1.2),(L+.35,H+.08,ZA)]); fini('bleu_y',-L-.36,H+.15,ZC-.71,L+.36,H+.21,-1.19)
for x in(-3.6,3.6): tube(0,'chrome',[(x,.55,-1.4),(x,H+.1,-1.4)],.04,10); bloc(x-.08,0,-1.5,x+.08,2.8,-1.3)
fini('blanc_y',-2.9,H+.3,-14.2,2.9,H+1.35,-9.0,'d'); fini('noir',-2.92,H+.75,-14.24,2.92,H+1.2,-10.2); fini('blanc_y',-3.1,H+2.15,-13.6,3.1,H+2.28,-7.6); [tube(0,'blanc_y',[(s*2.7,H+.3,z),(s*2.8,H+2.2,z-.4)],.06,8) for s in(-1,1) for z in(-8.2,-12.9)]
tour(0,'blanc_y',(0,H+2.28,-10.6),[(0,0),(.22,0),(.14,.8),(.42,.85),(.42,1.05),(.25,1.2),(0,1.25)],20); tube(0,'chrome',[(.6,H+2.3,-11.2),(.6,H+4.6,-11.4)],.015,6)
# ── pont arrière : bain de soleil, table
for x in(-2.5,2.5): coussin(0,'blanc',x-1.0,.26,-2.35,x+1.0,.46,-1.55); fini('blanc_y',x-1.05,0,-2.4,x+1.05,.27,-1.5,'d'); creux(x-1.05,0,-2.4,x+1.05,.46,-1.5)
for x in(-2.4,0,2.4): dalle(x,H+.06,-2.3,.5,.2,20,(1,.80,.55))
# ── le salon : bar, canapés, vitrines, piano remplacé par une table de jeu
fini('noyer_y',1.75,0,-10.2,2.4,1.02,-7.6,'d'); fini('plateau',1.68,1.02,-10.26,2.46,1.07,-7.54); fini('laiton',1.73,.12,-10.1,1.75,.16,-7.7); bloc(1.7,0,-10.25,2.45,1.07,-7.55); M['caisses']=[dict(x=2.08,y=1.07,z=-9.6,r=-pi/2)]; M['butin']+=[dict(k='terminal',x=1.95,y=1.07,z=-9.1,r=-pi/2)]
for y in(1.05,1.45,1.85): fini('noyer_y',L-.34,y-.025,-10.3,L-.02,y,-8.45)
creux(L-.36,0,-10.3,L,2.0,-8.45); fini('noyer_y',L-.34,0,-10.3,L-.02,.92,-8.45,'d'); M['butin']+=[dict(k=('whisky','champagne','grand_cru')[(i+j)%3],x=L-.18,y=y,z=round(-10.12+.27*i,3),r=-pi/2) for j,y in enumerate((1.05,1.45,1.85)) for i in range(7)]
for z in(-8.2,-9.6): tour(0,'chrome',(1.25,0,z),[(0,0),(.2,0),(.2,.02),(.03,.04),(.03,.68),(0,.7)],16); tour(0,'cuir',(1.25,.68,z),[(0,0),(.19,0),(.20,.04),(.17,.09),(0,.10)],20); bloc(1.07,0,z-.18,1.43,.78,z+.18)
bouquet('canape',-2.95,-6.2,pi/2,L=2.6); creux(-3.45,0,-7.5,-2.5,.84,-4.9); bouquet('fauteuil',-.75,-5.0,-pi/2-.5); creux(-1.2,0,-5.45,-.3,.6,-4.55); bouquet('fauteuil',-.75,-7.3,-pi/2+.4); creux(-1.2,0,-7.75,-.3,.6,-6.85)
fini('plateau',-2.0,.36,-6.75,-1.2,.41,-5.65); fini('laiton',-1.95,0,-6.7,-1.25,.05,-5.7); fini('laiton',-1.63,.05,-6.25,-1.57,.36,-6.15); creux(-2.0,0,-6.75,-1.2,.41,-5.65); M['butin']+=[dict(k='champagne',x=-1.75,y=.41,z=-6.0,r=0),dict(k='cigares',x=-1.45,y=.41,z=-6.45,r=.3),dict(k='montre_or',x=-1.6,y=.41,z=-5.8,r=.2)]
vitrine(2.95,-5.2,2.0,-pi/2,[(('w','montre_or','bague_saphir','collier_rubis','montre_or','diamants')[1+i%5],-.75+.375*i,0) for i in range(5)],base='noyer_y'); vitrine(-2.9,-9.5,1.9,pi/2,[(('collier','bague_emeraude','montre_or','pieces_or')[i%4],-.7+.35*i,0) for i in range(5)],base='noyer_y')
M['butin']+=[dict(k='toile',x=1.2,y=1.72,z=ZB+.10,r=0,i=3),dict(k='toile',x=-3.0,y=1.72,z=ZB+.10,r=0,i=7)]
for x,z in((-1.6,-6.2),(1.2,-5.0),(.4,-9.0),(-1.8,-9.4),(2.1,-8.9)): dalle(x,H-.02,z,.5,.5,24,(1,.84,.62))
for s in(-1,1): fini('laiton',s*3.2-.01,H-.03,ZB+.2,s*3.2+.01,H-.005,ZA-.2)
# ── la suite du propriétaire et son bureau : coffres dans la boiserie
surete(3,-3.1,ZC+.45,0,type='electronique'); surete(2,L-.33,-12.2,-pi/2,type='mecanique'); surete(2,L-.33,-14.6,-pi/2,type='annexe')
fini('noyer_y',-L+.02,.0,-13.0,-L+.62,.74,-11.2,'d'); fini('cuir',-L+.0,.74,-13.05,-L+.68,.78,-11.15); bloc(-L,0,-13.05,-L+.68,.78,-11.15); poser('lampe_bureau',-L+.3,.78,-12.8,pi/2,0); lueur(-L+.4,1.04,-12.8,16,(1,.76,.44),.05); M['props']+=[dict(k='pc',x=-L+.3,y=.78,z=-12.1,r=pi/2),dict(k='chaise',x=-L+1.25,y=0,z=-12.1,r=pi/2+.3),dict(k='l_enregistreur',x=-L+.3,y=.78,z=-11.5,r=pi/2),dict(k='l_alarme',x=.1,y=1.3,z=ZB-.08,r=pi)]; pt('enregistreur',-L+1.25,-11.5,-pi/2); M['points']['alarme']=[.1,0,ZB-.75,0]
coussin(0,'blanc',.35,.22,-14.95,2.25,.52,-13.05); fini('noyer_y',.28,0,-15.05,2.32,.26,-13.0,'d'); fini('noyer_y',.28,.2,-15.12,2.32,1.05,-15.0); coussin(0,'bleu_y',.40,.46,-14.0,2.20,.56,-13.08); [coussin(0,'blanc',a,.50,-14.88,a+.75,.68,-14.48) for a in(.5,1.35)]; creux(.28,0,-15.12,2.32,.55,-13.0)
M['butin']+=[dict(k='sac_luxe',x=2.0,y=.56,z=-13.3,r=.4),dict(k='ordinateur',x=1.0,y=.56,z=-13.4,r=.2),dict(k='lingot',x=-L+.3,y=.78,z=-12.5,r=pi/2),dict(k='lingot',x=-L+.45,y=.78,z=-12.55,r=pi/2),dict(k='bronze',x=-1.0,y=1.02,z=ZC+.28,r=0),dict(k='toile',x=1.3,y=1.95,z=ZC+.03,r=0,i=1)]; fini('noyer_y',-1.35,0,ZC+.05,-.65,1.02,ZC+.5,'d'); bloc(-1.35,0,ZC,-.65,1.02,ZC+.5)
for x,z in((-2.4,-12.4),(1.3,-12.4),(-2.2,-14.4),(1.6,-14.6)): dalle(x,H-.02,z,.45,.45,24,(1,.86,.66))
zone('Pont arrière',-L,ZA,L,1.2,'rue'); zone('Belle de Mai, le salon',-L,ZB,L,ZA,'magasin'); zone('Suite du propriétaire',-L,ZC,L,ZB,'atelier'); zone('Plage avant',-14,-29,14,ZC,'ruelle')
# ── plage avant : taud de soleil, treuil
coussin(0,'blanc',-1.7,.18,-17.9,-.65,.36,-16.4); coussin(0,'blanc',.65,.18,-17.9,1.7,.36,-16.4); creux(-1.7,0,-17.9,-.65,.36,-16.4); creux(.65,0,-17.9,1.7,.36,-16.4)
for x in(-1.4,1.4): dalle(x,H+.02,ZC-.4,.3,.15,14,(1,.82,.58))
M['gates']['arriere']=dict(x0=-.62,y0=0,z0=ZC-.18,x1=.62,y1=2.1,z1=ZC); pt('porte',0,ZC-.09,0)
cam(-L+.2,2.45,ZA-.25,2.4); cam(L-.2,2.45,ZB+.2,-.8); cam(L-.2,2.45,ZB-.2,-2.3)
# ── l'eau, les voisins amarrés, le quai, le môle, la ville en face
sol('eau',-60,-60,60,.7,-1.05)
for x in(-7.0,7.4):
    for z in(-4,-13,-20): lueur(x,2.6,z,70,(1,.84,.66),.12)
M['props']+=[dict(k='m:yacht',x=-10.6,y=-1.55,z=-10.5,r=pi/2),dict(k='m:yacht',x=11.0,y=-1.55,z=-10.5,r=pi/2)]
fini('pierre',-26,-1.4,.5,26,0,.8,'d'); sol('granit',-26,.7,26,5.6); sol('asphalte',-26,5.6,26,11.5); sol('granit',-26,11.5,26,14.9); fini('pierre',-26,0,.55,-1.1,.16,.95,'d'); fini('pierre',1.1,0,.55,26,.16,.95,'d'); limite(-26,.2,-1.08,.75); limite(1.08,.2,26,.75)
for x in range(-24,25,6): fini('bande',x-1.2,.004,8.4,x+1.2,.008,8.55,'dns')
for x in(-11,-5.2,5.2,11): tour(0,'noir',(x,0,1.7),[(0,0),(.22,0),(.20,.06),(.13,.12),(.12,.42),(.22,.50),(.22,.56),(0,.60)],18); bloc(x-.2,0,1.5,x+.2,.6,1.9); tube(0,'blanc',[(x,.45,1.7),(x*.86,.05,.6),(x*.74 if abs(x)<8 else x,-.1,-.55)],.02,6)
for x in(-10,10): tour(0,'noir',(x,0,3.7),[(0,0),(.13,0),(.13,.12),(.07,.22),(.045,.4),(.04,3.3),(.06,3.35),(0,3.4)],14); tour(0,'globe',(x,3.40,3.7),[(0,0),(.09,.02),(.16,.18),(.17,.30),(.10,.42),(0,.45)],16); lueur(x,3.95,3.7,130,(1,.66,.34),.12); bloc(x-.12,0,3.58,x+.12,3,3.82)
sol('beton',-26,M0-5.9,26,M0); fini('pierre',-26,-1.4,M0-.02,26,.0,M0+.25,'d'); fini('pierre',-26,-1.4,M0-6.2,26,.35,M0-5.9,'d'); limite(-26,M0,-1.08,M0+.3); limite(1.08,M0,26,M0+.3); limite(-26,M0-6.2,26,M0-5.8); limite(-14.6,M0-6,-14.2,M0); limite(14.2,M0-6,14.6,M0); limite(-14.6,.7,-14.2,15); limite(14.2,.7,14.6,15); limite(-26,14.9,26,15.4)
for s in(-1,1): limite(*sorted((s*4.2,s*5.0))[:1],ZC,sorted((s*4.2,s*5.0))[1],-.5)
for x in(-10.5,0,9.0): lueur(x,3.6,M0-5.2,300,(1,.70,.40),.10); tour(0,'noir',(x,0,M0-5.5),[(0,0),(.12,0),(.06,.15),(.04,3.5),(0,3.5)],12); tour(0,'globe',(x,3.6,M0-5.5),[(0,-.14),(.13,0),(0,.14)],12); bloc(x-.12,0,M0-5.62,x+.12,3,M0-5.38)
for i,(x,k) in enumerate(((-6.4,'m:barrel_03'),(-5.7,'m:wooden_crate_01'),(6.8,'m:wooden_crate_02'))): M['props'].append(dict(k=k,x=x,y=0,z=M0-5.0,r=.4*i)); bloc(x-.4,0,M0-5.4,x+.4,.8,M0-4.6)
for x0,x1,h in((-26,-13,16),(-12.6,1.5,22),(2,14,19),(14.5,26,25)): immeuble(x0,15,x1,25,h)
for i,x in enumerate(range(-56,57,8)): h=7+(i*37%11); fini('immeuble',x,-1,-72,x+7.6,h,-64,'d')
pt('entree',0,-1.0,pi); pt('dehors',2.2,2.9,pi); pt('arriere',0,ZC-1.3,0); pt('caissier',2.95,-9.4,-pi/2); pt('devant',.75,-9.0,pi/2); pt('bouton',2.95,-8.6,-pi/2); pt('garde',1.3,-4.3,pi); pt('coffre',-3.1,ZC+1.75,pi); pt('sortie_ruelle',-11.5,M0-2.9,-pi/2); pt('sortie_moto',-9.6,M0-3.1,pi/2); pt('sortie_voiture',4,M0-2.4,pi/2); pt('sortie_rue',6.0,5.2,pi/2); pt('police1',-11,6.4,1.2); pt('police2',10,7,-1.2); pt('police3',12.5,M0-3.1,-pi/2)
for x,z in((.2,-6.0),(-1.7,-8.6),(1.0,-7.0),(.3,-9.9),(-.2,-3.95)): M['pnj'].append([x,z])
M['bornes']=[-15,M0-6.6,15,15]; M['deco']=dict(lot='produit',planche='produits',store=0,neon=[],zpol=8.6,rue='quai')
