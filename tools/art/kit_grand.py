# Ce que partagent les lieux des très gros coups (Grand) : à lire au début d'un lieu_<nom>.py par exec(open('tools/art/kit_grand.py').read())
creux=lambda *a: boite('rien',*a,'creux'); bloc=lambda *a: boite('rien',*a[:6],a[6] if len(a)>6 and a[6]!='mur' else 'creux')      # les meubles et les colonnes arrêtent les gens, pas la lumière : leurs vraies formes font l'ombre
TX['creme']=('platre',4,(.88,.80,.64)); TX['bleu_s']=('platre',4,(.10,.16,.26)); TX['blanc_s']=('platre',4,(.86,.87,.88)); TX['acier']=('blinde',2,(.80,.86,.95)); TX['chrome']=(None,1,(.55,.57,.6)); TX['neon_t']=(None,1,(1,1,1)); TX['or']=(None,1,(.75,.50,.14)); TX['nuitp']=('platre',4,(.13,.125,.13)); TX['noyer']=('bois',1.6,(.55,.42,.34)); TX['vert_s']=('platre',4,(.16,.26,.20)); TX['jeton_r']=(None,1,(.42,.03,.03)); TX['jeton_b']=(None,1,(.03,.08,.36)); TX['jeton_n']=(None,1,(.03,.03,.035)); TX['feu']=(None,1,(1,.42,.10))
M['employes']=[]; M['briques']=[]; M['seuils']=[]; M['documents']=[]; M['gardes']=[]; M['machines']=[]
def mm(m,ax,c,a,b,y0,y1,trous=(),e=.12,cadre=True):
    """mur de y0 à y1 ; trous = [(centre, largeur, hauteur)]"""
    q=lambda u,v,w,x:boite(m,*((u,w,c-e,v,x,c+e) if ax=='x' else (c-e,w,u,c+e,x,v)),'mur') if v-u>.01 and x-w>.01 else None
    p=a
    for ce,l,h in sorted(trous): q(p,ce-l/2,y0,y1); q(ce-l/2,ce+l/2,y0+h,y1); p=ce+l/2; cadre and M['doors'].append(dict(axis=ax,c=c,ce=ce,w=l,h=h,y=y0,th=2*e))
    q(p,b,y0,y1)
def zo(n,x0,z0,x1,z1,l,y=0,h=4): M['zones'].append(dict(n=n,x0=x0,z0=z0,x1=x1,z1=z1,y=y,l=l,h=h))
def emp(x,z,r,an,mod,y=0): M['employes'].append([x,y,z,r,an,mod])
def brique(x,y,z,r=0,g='c'): M['briques'].append([round(x,3),round(y,3),round(z,3),round(r,3),g])
def prop(k,x,y,z,r=0): M['props'].append(dict(k=k,x=x,y=y,z=z,r=r))
def obj(k,x,y,z,r=0,**kw): M['butin'].append(dict(k=k,x=round(x,3),y=round(y,3),z=round(z,3),r=round(r,3),**kw))
def bureau(x,z,r,y=0,ecran=True,L_=1.6,m='comptoir'):
    k0=compte(0); cube(0,m,-L_/2,.72,-.38,L_/2,.77,.38); [cube(0,m,a-.03,0,-.36,a+.03,.72,.36,'d') for a in(-L_/2+.05,L_/2-.05)]; cube(0,m,-L_/2+.08,.25,.30,L_/2-.08,.72,.33); Repere(0,x,y,z,r).fin(k0)
    c,s=math.cos(r),math.sin(r); w,d=abs(c)*L_/2+abs(s)*.38,abs(s)*L_/2+abs(c)*.38; bloc(x-w,y,z-d,x+w,y+.77,z+d); q=lambda a,b:(x+a*c+b*s,z-a*s+b*c)
    if ecran: a=q(-.25,.05); prop('pc',a[0],y+.77,a[1],r+pi)
    a=q(.45,0); prop('papiers',a[0],y+.77,a[1],r+.3); a=q(0,-.85); prop('chaise',a[0],y,a[1],r); return q
def palette_billets(x,z,y=0,g='b',et=3):
    [fini('comptoir',x-.6,y+.10,z-.64+q,x+.6,y+.13,z-.50+q) for q in(.07,.40,.74,1.07)]; [fini('comptoir',x+q-.05,y,z-.54,x+q+.05,y+.10,z+.54) for q in(-.52,0,.52)]; creux(x-.62,y,z-.58,x+.62,y+.14+et*.2,z+.58)
    for k in range(et):
        for i in range(4): brique(x-.27+.54*(i%2),y+.14+k*.20,z-.26+.52*(i//2),.04*((i+k)%3-1),g)
def rayon_acier(x0,x1,z,y=0,H_=2.0,et=(.05,.60,1.30),p=.45):
    for h in et: fini('zinc',x0,y+h-.05 if h>.06 else y+.0,z-p,x1,y+h,z+p)
    [fini('zinc',x-.03,y,q-.03,x+.03,y+H_,q+.03,'d') for x in(x0,(x0+x1)/2,x1) for q in(z-p+.03,z+p-.03)]; creux(x0,y,z-p,x1,y+H_,z+p)
def table_compter(x0,x1,z,n=3,g='t',y=0,mods=('Business_Female_02','Business_Male_03','Business_Female_04','Business_Male_06'),cote=1):
    fini('chrome',x0,y+.84,z-.55,x1,y+.90,z+.55); [fini('chrome',x-.03,y,q-.03,x+.03,y+.84,q+.03,'d') for x in(x0+.1,x1-.1) for q in(z-.48,z+.48)]; bloc(x0,y,z-.55,x1,y+.9,z+.55); pas=(x1-x0)/n
    for j in range(n): x=x0+pas*(j+.35); fini('noir',x-.20,y+.90,z-.18,x+.20,y+1.12,z+.18); fini('neon_t',x-.10,y+1.12,z+.05,x+.10,y+1.125,z+.14); brique(x+pas*.45,y+.90,z+.1,.1*j,g); emp(x,z+1.0*cote,pi if cote>0 else 0,'table',mods[j%len(mods)],y)
def jetons(x,y,z,n,h=.10):
    """piles de jetons, vraies formes"""
    for i in range(n): c=['jeton_r','jeton_b','jeton_n','or'][(i*7+int(x*10))%4]; q=h*(.5+.5*rs.random()); a,b=x+.055*(i%5),z+.055*(i//5); tour(0,c,(a,y,b),[(0,q),(.022,q),(.022,0)][::-1],8)
