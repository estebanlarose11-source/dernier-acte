# Les phrases dites en ville, et qui les dit. Appelé par voix.py ; écrit aussi godot/data/paroles.json (phrase -> voix enregistrées).
import re,json
S='godot/scripts/'
F=['f1','f2']; H=['h1','h2']; T=F+H
# voix : (mélange, vitesse, radio) comme dans voix.py
R={'f1':({0:.6,3:.4},1.08,0),'f2':({1:.7,2:.3},1.04,0),'f3':({4:.5,3:.5},1.02,0),'h1':({5:.7,8:.3},1.08,0),'h2':({7:.6,9:.4},1.06,0),'h3':({8:.5,9:.5},1.06,0),'h4':({6:.5,7:.5},1.02,0),
 'Sacha':({6:.7,8:.3},.96,0),'Vasseur':({9:.6,6:.4},.94,0),'Madame Sorel':({4:.7,2:.3},.93,0),'Keller':({2:.8,3:.2},1.0,0),'Le Borgne':({9:.8,6:.2},.92,0),'Fennec':({7:.7,5:.3},1.08,0),'Lina':({3:.7,1:.3},1.08,0),'Tarek':({8:.7,5:.3},1.06,0),
 'Mirko':({9:.5,8:.5},1.0,0),'Basile':({6:.9,5:.1},.92,0),'Malik':({8:.8,7:.2},1.04,0),'Lison':({1:.6,4:.4},1.04,0),'Ferrand':({5:.5,6:.5},.98,0),'Le type du fond':({9:.9,5:.1},.90,0),'agent':({7:.5,9:.5},1.08,0),'agente':({2:.6,0:.4},1.08,0),'haut':({7:.5,9:.5},1.02,.9),
 'croupier':({5:.8,7:.2},.98,0),'vigile':({9:.7,6:.3},.96,0),'Doc':({6:.5,5:.5},.95,0),'Apolline':({0:.8,4:.2},1.04,0),'Hugo':({5:.6,8:.4},1.06,0),'horloger':({5:.6,6:.4},.94,0),'armurier':({6:.6,9:.4},.94,0),'Inès':({3:.5,0:.5},1.06,0),'Docteur Amrani':({5:.4,9:.6},.98,0),
 'Chef':({9:.4,7:.6},1.0,0),'Costa':({8:.6,6:.4},.95,0),'Nadia':({4:.6,3:.4},1.02,0),
 'Antenne':({0:.5,3:.5},1.12,.25),'Central':({7:.6,9:.4},1.14,.95),
 'Sandro':({9:.6,5:.4},.98,0),'Madame Irène':({2:.7,4:.3},.92,0),
 'Falco':({9:.6,8:.4},.98,0),'Pixel_la':({3:.8,0:.2},1.06,0),'Lina_tel':({3:.7,1:.3},1.08,.6),'Une voix':({9:.6,8:.4},.92,1),'Toi':({8:.6,5:.4},.98,0),'Toi_f':({2:.6,4:.4},.98,0)}
GENS={'sacha':'Sacha','vasseur':'Vasseur','sorel':'Madame Sorel','keller':'Keller','borgne':'Le Borgne','fennec':'Fennec','lina':'Lina','tarek':'Tarek'}
# fichier -> voix par défaut, puis exceptions (début de phrase -> voix) ; [] : personne ne la dit
FIC={'arene':(['vigile'],{'Finis':['h3','h1'],'Debout':['h3','f1'],'J’ai misé':['h2'],'Au foie':['h3'],'Trop tard':['h4']}),
 'bagarre':(T,{}),'contact':(['h3','h4'],{'Recule':['agent'],'Pas de contact':['agent'],'Encore une':['agent'],'Pardon':T,'Eh, faites':T,'Vous m’avez':T,'Ça va, je':T,'Oh, mon pied':T}),
 'bureaux':(['f3'],{'J’ai rendez':[]}),'gangs':(['h3','h4'],{}),'rixe':(['h3','h4'],{'On se sé':['agent'],'Contre le':['agent'],'Ça suffit':['agent'],'La proch':['agent']}),
 'jetons':(['croupier'],{'C’est lui':['vigile'],'Pas de po':['vigile'],'Le coffre':[]}),
 'jeu_ville':(['agent'],{'Pas avec':['Mirko'],'Je t’ai':['Pixel'],'Vole une':['Pixel'],'Et quand':['Pixel']}),
 'menu_ville':(['h4'],{'On n’aime':['Mirko'],'Dégagez.':[],'On ne se':['h3'],'Tu as du':['h3'],'Donne-moi':['h3'],'C’est bon…':['h3'],'T’es sér':['h3'],'D’accord. Mais':['horloger'],'Amène-moi':['Mirko'],'Excellent':['Hugo'],'Change de':['Lison'],'Vide ta':[],'Qu’est-ce que je te':['Le barman'],
   'Bonjour. Mon':['La pharmacienne'],'Bonjour. C’est':['La pharmacienne'],'Bonjour. Vous':['La vendeuse'],'Je n’ai pas de nom':['Le type du fond'],'Assieds-toi':['Malik'],'Moi, je ne':['Basile'],'Carte grise':['La conseillère'],'Je connais':['Ferrand'],'Moins vous':['Ferrand'],'Marché':['Monsieur Anselme'],'Tu n’as plus':['Monsieur Anselme'],
   'C’est trop':[],'Une autre':[],'Tu prop':[],'Tu as vu':[],'Bonne nuit':[],'Un moment':[],'J’avais bu':T,'Tout est en':T,'Tu connais la':T,'Dis, tu':T,'La petite':T,'Ici au':T,'Un jour':T,'Merci. V':T}),
 'nuit':(['vigile'],{'Tiens. Et':['f3','h1'],'Assieds':['h4','f3'],'T’as rien':['f1','h1']}),
 'pages_armes':(['armurier'],{}),'pages_casino':(['Le barman'],{'Bonsoir. On':['croupier'],'Videz':[]}),'pages_fosse':(['h4'],{'Voilà':['Doc'],'Je recouds':['Doc'],'Pas main':['Doc'],'Rien sans':['Doc']}),
 'pages_golf':(['Apolline'],{'Le directeur':['Le barman'],'Les membres':['Le barman'],'La nuit':['Le barman'],'Il joue':['Le barman'],'Qu’est':['Le barman'],'À votre':['Le barman'],'Un bon':['Hugo'],'Excellent':['Hugo'],'Six su':['Apolline'],'Le voit':['Apolline']}),
 'pages_montres':(['horloger'],{'Personne':[]}),'pages_nuits':(['f1','f2','f3','h1'],{'Moi je':['h3'],'Alors, on':T}),
 'pages_secours':(['agente'],{'Voilà. Et':['La pharmacienne'],'Il faut rég':['Inès'],'Tenez':['La pharmacienne'],'Non, il':['La pharmacienne'],'Assey':['Inès'],'Vous avez l':['Inès'],'C’est rec':['Docteur Amrani'],'Voyez':['Docteur Amrani'],'Une balle':['Docteur Amrani'],'Encore vous':['Docteur Amrani'],'On manque':['Chef'],'Tout est calme':['Chef'],'Quel dos':['Costa'],'Reviens':['Costa'],'De l’arg':['Costa'],'Ferme la':['Costa']}),
 'secours':(['h2'],{'Hé !':['agent'],'Vous n’avez':['Inès']}),
 'sorties':(['h2'],{'Une belle':['Malik'],'Prenez':['f1','h1'],'Demain, ch':['h3'],'J’ai mal':['h4'],'Banc et':['h3'],'Reviens dem':['Malik'],'Pas avec':['Basile'],'Il y a quel':['vigile'],'Arrêtez !':['vigile'],'Toi ? Deh':['h2','f2'],'Au vol':T}),
 'domaine':(['h3'],{}),'aerogare':(['f1','f2','h1'],{}),'mobile':(['Nadia'],{'Je ne rep':['Odette']}),'nuits':(['Nadia'],{}),'pages_garage':(['h3'],{})}
def net(x): return x.strip(' \u00a0')
def lire(f): return open(S+f+'.gd').read()
def paroles():
    L={}   # phrase -> voix
    def a(x,v):
        x=net(x)
        if '%' in x or len(x)<3 or x=='…' or not v: return
        for w in v:
            if w not in L.setdefault(x,[]): L[x].append(w)
    for f,(d,ex) in FIC.items():
        for x in re.findall(r'« ([^"«»%]+) »','\n'.join(re.findall(r'"([^"\n]*)"',re.sub(r'(?m)^\s*##.*$|\s# .*$','',lire(f))))):
            x=net(x); v=next((w for k,w in ex.items() if x.startswith(k)),d); a(x,v)
    t=lire('histoire'); s=t[t.index('const SCENES'):t.index('static func neuf')]
    for q,x in re.findall(r'\["(\w+)", "« ([^"]+) »"',s): a(x,[GENS[q]])
    for k,x in re.findall(r'"(\w+?)":[^\n]*?\br = "([^"]+)"',t):   # ce qu'ils répondent
        q={'ch0':'sacha','ch1':'vasseur','ch2':'sorel','ch3':'keller','ch4':'fennec'}.get(k[:3],re.sub(r'\d?[abc]$','',k)); a(x,[GENS[q]] if q in GENS else [])
    t=lire('taule'); [a(x,['h3','h4']) for x in re.findall(r'"mot": "([^"]+)"',t)]; [a(x,['h3','h4']) for x in ('Bien pesé, ça. On se reverra.','Ça passe.','Il manque la moitié du poids, là. Je m’en souviendrai.')]
    for x in re.findall(r'"mot": "([^"]+)"',lire('empire')): a(x,['h2'])
    t=lire('pages_armes'); t=t[t.index('const DIT'):]; t=t[:t.index('\n')]; [a(x,['armurier']) for x in re.findall(r': "([^"]+)"',t)]
    for x in re.findall(r'"w_\w+": \["[^"]+", "[^"]+", \d+, "([^"]+)"',lire('montres')): a(x,['horloger'])
    t=lire('menu_ville')
    for x in ('Bien. Tant que la paie tombe le matin.','Ça va. On fait aller.','Franchement ? J’ai connu mieux.','Ne me demande pas ça.'): assert x in t; a(x,T)
    t=lire('pages_nuits')
    for x in ('Je ne partirais pour rien au monde.','Ça va bien. Les clients sont corrects, la maison aussi.','On fait aller. Tu pourrais passer plus souvent.','On m’a proposé une place ailleurs. J’y réfléchis.','C’est ma dernière semaine, je crois.'): assert x in t; a(x,F+['f3','h1'])
    t=lire('nuits'); t=t[t.index('const DIT'):t.index('const AM ')]   # les gérants
    for w,u in re.findall(r'"(Sandro|Madame Irène)": \{(.*?)\]\}',t,re.S): [a(x,[w]) for x in re.findall(r'"([^"]{12,})"',u)]
    t=lire('trottoir')
    for m,x in re.findall(r'"((?:Business_)?(?:Female|Male)[^"]*)", \[\d+, \d+\], [-\d.]+, "« ([^"]+) »"',t): a(x,['f3' if 'Female' in m else 'h1'])
    for x in re.findall(r'« ([^"«»%]+) »',t):
        if net(x) not in L: a(x,['f3','h1'])
    t=lire('antenne'); t=t[t.index('const GENS'):]; t=t[:t.index('\nconst ')]; [a(x,['f1','f2','h1','h2']) for x in re.findall(r'"([^"\n]{8,})"',t)]
    t=lire('paroles'); r=t[t.index('const RUE'):t.index('const POLICE')]; p=t[t.index('const POLICE'):t.index('static var')]
    for l in r.split('\n'):
        k=re.match(r'\s*"(\w+)": ',l)
        if k: [a(x,['f1','h1'] if k[1] in('seul','duo','vol') else T) for x in re.findall(r'"([^"]{6,})"',l[k.end():])]
    for l in p.split('\n'):
        k=re.match(r'\s*"(\w+)": ',l)
        if k: [a(x,['haut'] if k[1]=='auto' else ['agent','agente']) for x in re.findall(r'"([^"]{6,})"',l[k.end():])]
    return L
if __name__=='__main__':
    L=paroles(); print(len(L),'phrases',sum(map(len,L.values())),'prises'); [print(v,x) for x,v in L.items()]
