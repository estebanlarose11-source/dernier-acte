"""Photos des menus : python3 tools/art/photos.py
/tmp/ph2 (outils/photos.gd : voitures, tenues t_…), /tmp/gc (--vueint) et /tmp/cap/f2 (--vueville=l_…) → godot/assets/ui/autos, tenues, lieux"""
import glob,os
from PIL import Image,ImageEnhance
S='/home/user/dernier-acte/godot/assets/ui/'
def coupe(i,w,h,cy=.5):
    r=w/h; W,H=i.size
    if W/H>r: n=int(H*r); i=i.crop(((W-n)//2,0,(W+n)//2,H))
    else: n=int(W/r); y=int((H-n)*cy); i=i.crop((0,y,W,y+n))
    return i.resize((w,h),Image.LANCZOS)
for d in('autos','tenues','lieux','gens','masques','armes'): os.makedirs(S+d,exist_ok=True)
for f in glob.glob('/tmp/ph2/*.png'):
    n=os.path.basename(f)[:-4]; i=Image.open(f).convert('RGB')
    if n.startswith('t_'): W,H=i.size; i=i.crop((W//2-int(H*.40),0,W//2+int(H*.40),H)); coupe(i,320,400).save(S+'tenues/%s.webp'%n[2:],quality=84)
    elif n[:2]=='g_': W,H=i.size; i=i.crop((int(W*.22),int(H*.06),int(W*.78),int(H*.81))); coupe(i,400,300).save(S+'gens/%s.webp'%n[2:],quality=84)
    elif n[:2]=='e_': W,H=i.size; i=i.crop((W//2-H//2,0,W//2+H//2,H)); coupe(i,220,220).save(S+'gens/%s.webp'%n,quality=80)
    elif n[:2]=='m_': W,H=i.size; i=i.crop((int(W*.10),0,int(W*.90),int(H*.80))); coupe(i,400,220).save(S+'masques/%s.webp'%n[2:],quality=84)
    elif n[:2]=='a_': ImageEnhance.Brightness(coupe(i,400,225)).enhance(1.45).save(S+'armes/%s.webp'%n[2:],quality=84)
    else: W,H=i.size; i=i.crop((int(W*.07),int(H*.07),int(W*.93),int(H*.93))); coupe(i,480,270).save(S+'autos/%s.webp'%n,quality=84)
# les entreprises : --vueint=soc-<clé> --jour, bande centrale, assets/ui/soc ; les visages : --photos=visages
L={'casino':'/tmp/gc/cas_tables','police':'/tmp/gc/ac_police','hopital':'/tmp/gc/ac_hopital','caserne':'/tmp/gc/ac_caserne','armurerie':'/tmp/gc/s_arme','montres':'/tmp/gc/s_montre','mode':'/tmp/gc/s_mode','coiffeur':'/tmp/gc/c_salon','resto':'/tmp/gc/kebab','sport':'/tmp/gc/sport','bar':'/tmp/gc/s_bar-0','pharmacie':'/tmp/gc/s_pharma-0','superette':'/tmp/gc/s_market-0','rubis':'/tmp/gc/ru_salle','fosse':'/tmp/gc/ca_deux','usine':'/tmp/gc/usine','parking':'/tmp/gc/park2','neon':'/tmp/gc/club_neon','velvet':'/tmp/gc/club_velvet','techno':'/tmp/gc/techno','dessous':'/tmp/gc/dess_b','golf':'/tmp/gc/gh_hall',
 'concession':'/tmp/cap/f2/l_concession','garage':'/tmp/cap/f2/l_garage','avocat':'/tmp/cap/f2/l_avocat','port':'/tmp/cap/f2/l_port','fourriere':'/tmp/cap/f2/l_fourriere','commerce':'/tmp/cap/f2/l_tabac','ville':'/tmp/cap/f2/haut','qg':'/tmp/qg/pl_salle','qg_affaires':'/tmp/qg/pl_affaires','qg_salon':'/tmp/qg/pl_salon','qg_labo':'/tmp/qg/pl_labo','qg_garage':'/tmp/qg/pl_garage','qg_coffre':'/tmp/qg/pl_coffre','qg_culture':'/tmp/qg/pl_culture2'}
for k in 'laverie boulangerie epicerie tabac friperie station pharmacie bar caviste telephonie preteur faubourg change agence boreale delorme bijouterie galerie yacht train banque'.split(): L['x_'+k]='/tmp/vit/%s_vitrine'%k if os.path.exists('/tmp/vit/%s_vitrine.png'%k) else '/tmp/cap/f2/l_'+k
for n,f in L.items():
    if not os.path.exists(f+'.png'): print('manque',n); continue
    i=coupe(Image.open(f+'.png').convert('RGB'),1000,340,.42); ImageEnhance.Contrast(i).enhance(1.06).save(S+'lieux/%s.webp'%n,quality=82)
