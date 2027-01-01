#!/usr/bin/env python3
# Le scénario, « L'héritage » : les scènes parlées, les missions et le film du début → godot/data/scenes.json. Usage : python3 tools/art/scenes.py, puis voix_actes.py pour les voix. Toute l'histoire, acte par acte : docs/HISTOIRE.md.
# Une scène : ou (lieu de la ville, « geole », « sommet »), h (heure), mus, gens {clé: [x, z, vers qui ou degrés]} (x le long de la façade, z vers la rue), autos [[modèle, x, z, degrés, couleur]],
# plans [[cadre, sur qui, qui parle, phrase, {j: comment c'est joué (pour la voix), an: {clé: geste}, va: {clé: [x, z]}, d: secondes, si: condition}]]. Cadres : large, gros, epaule, haut, dos, face, loin, bas.
# On parle au joueur, homme ou femme : jamais d'adjectif accordé. Des phrases de tous les jours, courtes, avec des hésitations : c'est ce qui rend la voix humaine.
import json
P,T,A='Pixel','Toi','Aldo'; FA,TA,BO,LO,GA='Falco','Tarek','Le Borgne','Un Loup','Le gardien'
# ───── la sortie de prison : [plan du film (sortie_prison.gd), qui, phrase, comment]
FILM=[
 [0,GA,'Signez là. Et là. La montre, les clefs, trois cents euros… Voilà. C’est tout ce qu’il y avait, hein.','bored, flat, routine, going through the motions'],
 [1,GA,'Votre père vous a laissé une voiture, sur le parking. Enfin… avant. Désolé, pour lui.','awkward, lowering his voice, a little embarrassed, sincere'],
 [2,'','',''],
 [3,A,'Bon… Ça tourne, là ? … Ouais. Ça tourne.','unsure, fumbling with a tape recorder, muttering to himself'],
 [8,A,'Si t’écoutes ça, c’est que t’es dehors. Et que moi… bah, j’y suis plus.','quiet, tired, tender, a sad little smile'],
 [9,A,'On a dû t’en raconter, sur moi. Le roi de Valmère. Pff… Un roi en Twingo, tu parles.','amused, self-mocking, small tired laugh'],
 [10,A,'On était cinq, à ma table. Moi, et quatre que je prenais pour ma famille. Le Borgne. Sacha. Madame Sorel. Et Vasseur, le flic.','grave, bitter, counting the names slowly'],
 [4,A,'Cette ville, je l’ai tenue trente ans. Ils vont se la partager avant que je sois froid.','low, cold anger held back'],
 [5,A,'Je te laisse pas grand-chose. Une voiture qui tousse, et un studio payé jusqu’à Noël.','apologetic, tender, half joking'],
 [6,A,'Mais y a d’autres cassettes. Cherche-les. Et va voir Pixel, au Café du Marché. Elle, elle m’a jamais menti.','serious, insistent, trusting'],
 [7,A,'Allez. Reprends-leur tout… ou barre-toi loin d’ici. Moi, les deux me vont.','very soft, emotional, letting go']]
S={
# ═════ 1. Le Café du Marché
'a1a':dict(ou='cafe',h=11,mus='planque',gens={'moi':[-5.5,1.7,'pixel'],'pixel':[1.0,1.7,'moi']},plans=[
 ['haut','pixel','','',dict(d=3.2,va={'moi':[-.35,1.7]})],
 ['epaule','pixel',P,'Oh non… C’est pas vrai. T’as ses yeux. Ça fait bizarre.',dict(j='moved, surprised, almost whispering, then a small nervous laugh')],
 ['gros','moi',T,'Pixel, c’est ça ? Il a dit que tu lui avais jamais menti.',dict(j='calm, careful, sizing her up')],
 ['gros','pixel',P,'Il a dit ça, lui ? … Bon. Une fois, peut-être. Pour son anniversaire.',dict(j='touched, then joking to hide it')],
 ['gros','moi',T,'Comment il est mort ?',dict(j='direct, low, cold')],
 ['epaule','pixel',P,'Sa voiture. Dans les virages du col, la nuit. Les freins. Enfin… c’est ce qu’il y a d’écrit sur le papier.',dict(j='slowly, painful, doubting')],
 ['gros','moi',T,'Et toi, t’y crois pas.',dict(j='quiet, understanding')],
 ['gros','pixel',P,'Moi, ce que je sais, c’est que le lendemain matin, ils étaient quatre dans son bureau. À se partager les clefs.',dict(j='contained anger, lowering her voice',an={'pixel':'croise'})],
 ['large','pixel',P,'Le Borgne a pris les quais. Sacha, les cités. Madame Sorel, les nuits. Et le commissaire a fermé l’enquête en trois jours.',dict(j='listing facts, dry and bitter')],
 ['gros','moi',T,'Alors je vais aller leur dire bonjour.',dict(j='icy calm')],
 ['epaule','pixel',P,'Avec quoi ? Trois cents balles et une Twingo ? T’arriverais même pas jusqu’au parking, hein.',dict(j='laughing, teasing, warm')],
 ['gros','pixel',P,'Non. On commence petit. Une maison vide, un sac, tu ressors, et je revends. Après… après, on leur dira bonjour.',dict(j='practical, complicit, a smile at the end')]]),
'a1b':dict(ou='chez',h=17,mus='planque',gens={'moi':[0,2.0,20]},plans=[
 ['face','moi',P,'Pas mal. Non mais vraiment, pas mal. Ton père, son premier coup, il est resté coincé dans la fenêtre.',dict(j='amused, laughing while she talks, on the phone',an={'moi':'phone'})],
 ['gros','moi',T,'Il me l’a jamais racontée, celle-là.',dict(j='half smile, a little sad',an={'moi':'phone'})],
 ['dos','moi',P,'Il racontait jamais rien. Bon, écoute. Il te faut un chauffeur. Falco. Il a conduit ton père pendant vingt ans.',dict(j='soft, then back to business, on the phone',an={'moi':'phone'})],
 ['gros','moi',T,'Et il est où, maintenant ?',dict(j='plain question',an={'moi':'phone'})],
 ['face','moi',P,'Au lavage, près du canal. Il… il lave les voitures des Loups. Vas-y doucement avec lui, d’accord ?',dict(j='hesitating, sad, gentle, on the phone',an={'moi':'phone'})]]),
# ═════ 2. Le chauffeur
'a2a':dict(ou='c_lavage',h=18,mus='infiltration',gens={'falco':[1.0,1.6,'loup'],'loup':[2.5,2.0,'falco'],'moi':[-5.0,2.6,'falco']},autos=[['e46',5.4,5.8,90,'1b1d22']],plans=[
 ['bas','loup',LO,'Tu vois ça ? C’est une trace, ça, Falco. Allez. Tu recommences tout.',dict(j='mocking, bullying, enjoying himself')],
 ['gros','falco',FA,'Ouais, ouais… je recommence.',dict(j='worn out, resigned, mumbling',an={'falco':'honte'})],
 ['large','falco',T,'Falco. Pose cette éponge.',dict(j='firm, calm, loud enough to be heard from afar',va={'moi':[-1.0,2.4]})],
 ['gros','falco',FA,'Oh, bordel… C’est pas possible. C’est toi ?',dict(j='stunned, voice breaking, joyful and scared')],
 ['gros','loup',LO,'C’est qui, ça ?',dict(j='aggressive, annoyed')],
 ['epaule','falco',FA,'Ça ? Ça, vois-tu… c’est des ennuis.',dict(j='low, slowly getting his pride back, amused')]]),
'a2b':dict(ou='c_lavage',h=19,mus='planque',gens={'falco':[1.0,2.0,'moi'],'moi':[-1.0,2.0,'falco'],'loup':[3.4,0.9,200]},plans=[
 ['bas','falco',FA,'Vingt ans sans me battre. Vingt ans ! Et toi, t’arrives… ça a pris cinq minutes.',dict(j='out of breath, laughing, complaining',an={'loup':'assis_sol'})],
 ['gros','moi',T,'Pourquoi tu laves leurs voitures ?',dict(j='soft but direct',an={'loup':'assis_sol'})],
 ['epaule','falco',FA,'Parce que ce soir-là, c’est moi qui devais conduire. J’avais quarante de fièvre. Il m’a dit : reste au lit, mon vieux.',dict(j='guilt, slow, throat tight',an={'loup':'assis_sol','falco':'honte'})],
 ['gros','falco',FA,'Et ses freins, je les avais changés le matin même. Ils étaient neufs, tu comprends ? … Neufs.',dict(j='trembling voice, insisting, close to tears',an={'loup':'assis_sol'})],
 ['gros','moi',T,'Qui est passé au garage, après toi ?',dict(j='low, intense',an={'loup':'assis_sol'})],
 ['large','falco',FA,'J’ai vu personne. Juste un bout de cigare, par terre. Un cher. Pas le genre des Loups.',dict(j='remembering, puzzled, serious',an={'loup':'assis_sol'})],
 ['gros','falco',FA,'Bon… Leur BMW, elle est devant la friperie. Je l’ai lavée ce matin, elle a le plein. Ce serait dommage, non ?',dict(j='mischievous, sly, warming up',an={'loup':'assis_sol'})]]),
'a2c':dict(ou='garage',h=21,mus='planque',gens={'falco':[1.0,1.8,'moi'],'moi':[-1.0,2.0,'falco']},autos=[['e46',5.0,6.2,90,'1b1d22']],plans=[
 ['large','falco',FA,'Mirko, il prend tout ce qui roule. Il pose jamais de questions. C’est pour ça qu’on l’aime bien.',dict(j='relaxed, chatty, fond')],
 ['gros','moi',T,'Reviens travailler avec moi.',dict(j='simple, sincere')],
 ['gros','falco',FA,'Moi ? J’ai mal au dos, j’y vois plus rien la nuit, et j’ai peur de tout…',dict(j='grumbling, listing his excuses, sighing')],
 ['epaule','falco',FA,'Évidemment que je reviens.',dict(j='moved, warm, whispering')]]),
# ═════ 3. Le coin des Halles
'a3a':dict(ou='epicerie',h=16,mus='planque',gens={'tarek':[1.0,1.9,'moi'],'moi':[-5.0,2.0,'tarek']},plans=[
 ['haut','tarek','','',dict(d=2.8,va={'moi':[-.8,2.0]})],
 ['epaule','tarek',TA,'Bonjour, vous cherchez quelque ch… Ah non. Non non non. Toi, t’es pas un client.',dict(j='salesman tone, then suddenly nervous and fast')],
 ['gros','moi',T,'C’était le coin de mon père, ici.',dict(j='quiet, looking around')],
 ['gros','tarek',TA,'Attends… Le Vieux ? T’es sérieux ? Mais il me payait mes cahiers, le Vieux ! Tous les ans, à la rentrée !',dict(j='amazed, excited, very happy, talking fast')],
 ['gros','moi',T,'Et maintenant, tu vends pour qui ?',dict(j='calm, patient')],
 ['epaule','tarek',TA,'Bah… les Loups. Ils me laissent dix pour cent. Et quand il pleut, cinq.',dict(j='embarrassed, mumbling',an={'tarek':'honte'})],
 ['gros','moi',T,'Pourquoi, quand il pleut ?',dict(j='puzzled, dry')],
 ['gros','tarek',TA,'J’ai demandé. J’ai pris une claque.',dict(j='deadpan, matter of fact')],
 ['large','tarek',TA,'Écoute, j’ai un peu de marchandise, là. Prends, essaie, tu verras comment ça marche. Ou alors… tu fais partir les Loups, et je me débrouille.',dict(j='hurried, hopeful, glancing around, lowering his voice')]]),
'a3b':dict(ou='epicerie',h=20,mus='infiltration',gens={'tarek':[1.0,1.9,'moi'],'moi':[-.8,2.0,'tarek'],'loup':[3.6,1.0,200]},plans=[
 ['bas','tarek',TA,'Ils vont le dire au Borgne. Ils vont lui dire, et il va venir, et moi j’suis mort !',dict(j='panicking, very fast, out of breath',an={'loup':'assis_sol','tarek':'panic'})],
 ['gros','moi',T,'Qu’il vienne.',dict(j='perfectly calm, low',an={'loup':'assis_sol'})],
 ['gros','tarek',TA,'T’es malade… Non mais t’es malade. T’es exactement comme lui, en fait.',dict(j='stunned, then slowly smiling, admiring',an={'loup':'assis_sol'})],
 ['epaule','tarek',TA,'Tiens. Il m’avait laissé ça. Il m’a dit : tu sauras à qui la donner. Franchement, j’avais pas compris.',dict(j='softer, shy, serious',an={'loup':'assis_sol','tarek':'donne'})],
 ['gros','moi',T,'Encore une cassette…',dict(j='breath held, moved, almost whispering',an={'loup':'assis_sol'})]]),
'a3c':dict(ou='chez',h=22,mus='planque',gens={'moi':[1.9,3.2,10]},autos=[['twingo2',-4.4,5.6,90,'']],plans=[
 ['large','moi',A,'Ah. T’as trouvé la deuxième. T’as la tête dure… Ça, ça vient de ta mère.',dict(j='warm, chuckling, proud')],
 ['gros','moi',A,'Y a un vieux garage, aux Halles, avec un rideau de fer tout rouillé. C’est là que j’ai commencé. J’avais vingt ans, et pas un rond.',dict(j='nostalgic, slow, remembering')],
 ['dos','moi',A,'J’ai jamais pu le vendre. Rachète-le. Un toit, c’est la première chose. Les gens, ça vient après.',dict(j='advising gently, serious')],
 ['gros','moi',A,'Et fais attention au Borgne. Son œil, il l’a perdu pour moi, en quatre-vingt-quatorze. Et moi… je lui ai jamais dit merci.',dict(j='ashamed, regretful, long pauses')],
 ['face','moi',A,'C’est comme ça qu’on se fait des ennemis, tu vois. Pas en faisant du mal. En oubliant de dire merci.',dict(j='very soft, wise, tired',d=9.5)]]),
# ═════ 4. Le rideau de fer
'a4a':dict(ou='planque',h=18,mus='planque',gens={'pixel':[.2,1.9,'moi'],'falco':[2.0,2.3,'moi'],'moi':[-1.6,2.6,'pixel']},plans=[
 ['large','pixel','','',dict(d=2.4)],
 ['gros','falco',FA,'Ah, ça sent toujours pareil. Le cambouis, et le mauvais café.',dict(j='deep breath in, happy, nostalgic')],
 ['epaule','pixel',P,'Alors : huit ans de poussière, l’électricité marche une heure sur deux, et y a un rat. J’adore.',dict(j='ironic, counting, then sincerely delighted')],
 ['gros','falco',FA,'Le rat, il était déjà là de mon temps.',dict(j='deadpan, serious')],
 ['gros','moi',T,'Il a commencé ici. Nous aussi.',dict(j='quiet, determined')],
 ['large','pixel',P,'Alors il nous faut un premier coup. Le Tabac du Port. Sur le papier, c’est un petit commerce. En vrai, c’est la tirelire du Borgne.',dict(j='businesslike, excited, a bit conspiratorial')],
 ['gros','pixel',P,'Et le plus beau, c’est qu’il pourra même pas porter plainte.',dict(j='delighted, barely holding back a laugh')]]),
'a4b':dict(ou='planque',h=22,mus='infiltration',gens={'pixel':[.2,1.9,'moi'],'falco':[2.0,2.3,'moi'],'moi':[-1.6,2.6,'pixel']},plans=[
 ['bas','falco',FA,'Oh là là… J’ai même pas eu le temps de finir ma cigarette !',dict(j='laughing, breathless, euphoric')],
 ['gros','pixel',P,'Attendez… Attendez. Y a un carnet, avec les billets.',dict(j='suddenly serious, reading, concentrated')],
 ['epaule','pixel',P,'C’est leurs comptes. Toute la semaine, tous les coins de la ville… Ils rassemblent tout dans un hangar, sur les quais.',dict(j='deciphering, growing excitement')],
 ['gros','falco',FA,'Oh non. Oh non non non. Je connais cette tête-là. Ton père avait la même.',dict(j='worried, whining, comic')],
 ['gros','moi',T,'Et ça part quand ?',dict(j='calm, a hint of a smile')]]),
# ═════ 5. La recette du Borgne
'a5a':dict(ou='hangar',h=22,mus='percee',gens={'falco':[1.2,2.6,'moi'],'tarek':[2.6,3.2,'moi'],'moi':[-1.0,3.0,'falco']},plans=[
 ['large','falco',FA,'Ils comptent là-dedans, tous les vendredis. Après, ça part dans un camion. Un camion de traiteur. Des malins.',dict(j='whispering, serious, sarcastic at the end')],
 ['gros','tarek',TA,'Moi, je reste dans la voiture, hein. Je garde la voiture.',dict(j='whispering, scared, pretending to be helpful')],
 ['gros','falco',FA,'Tu sais même pas conduire.',dict(j='whispering, annoyed')],
 ['gros','tarek',TA,'Bah justement. Elle bougera pas.',dict(j='whispering, innocent logic')],
 ['gros','moi',T,'Restez là. J’en ai pour cinq minutes.',dict(j='whispering, confident')]]),
'a5b':dict(ou='planque',h=2,mus='infiltration',gens={'pixel':[1.6,1.8,'borgne'],'falco':[3.0,2.2,'borgne'],'moi':[-.2,2.2,'borgne'],'borgne':[-8.5,3.4,'moi']},autos=[['classeg',-10.0,6.2,90,'0c0d10']],plans=[
 ['bas','pixel',P,'Quarante-deux mille ! Quarante-deux mille, en une nuit ! Non mais vous vous rendez compte ?',dict(j='ecstatic, laughing, counting money')],
 ['dos','moi',BO,'Non, non. Bougez pas. Je fais que passer.',dict(j='icy calm, polite, menacing, from behind',va={'borgne':[-2.6,2.9]},d=5.5)],
 ['epaule','borgne',BO,'Il se tenait pareil, ton père. Comme si rien n’était à personne, et que tout était à lui.',dict(j='slow, almost nostalgic, dangerous')],
 ['gros','moi',T,'Les freins. C’est toi ?',dict(j='cold, jaw tight')],
 ['gros','borgne',BO,'Moi ? … Non. Moi, j’aurais fait ça en face. Je lui devais au moins ça.',dict(j='offended, then quiet sincerity, hurt')],
 ['gros','borgne',BO,'Alors. On fait quoi, toi et moi ?',dict(j='soft, threatening, patient')]]),
'a5c':dict(ou='planque',h=2,mus='siege',gens={'pixel':[1.6,1.8,'moi'],'falco':[3.0,2.2,'borgne'],'moi':[-.2,2.2,'borgne'],'borgne':[-2.6,2.9,'moi']},autos=[['classeg',-10.0,6.2,90,'0c0d10']],plans=[
 ['gros','borgne',BO,'Merci… Trente ans que j’attends ce mot-là. Et c’est toi qui le dis. Pas lui.',dict(j='shaken, hoarse, very quiet, hiding emotion',si='merci')],
 ['gros','borgne',BO,'Ça change rien. Mais je t’attendrai debout.',dict(j='pulling himself together, grave, respectful',si='merci')],
 ['gros','borgne',BO,'Ah… Tu vois ? Là, tu parles comme lui. C’est exactement comme ça qu’il a fini.',dict(j='cold little laugh, cruel',si='defi')],
 ['large','borgne',BO,'Garde le camion. C’est un cadeau. Pour l’enterrement.',dict(j='calm, polite, deadly')],
 ['gros','moi',T,'Quel enterrement ?',dict(j='flat, unimpressed')],
 ['epaule','borgne',BO,'Le tien. T’as pas encore reçu le carton ?',dict(j='amused, whispering')],
 ['loin','moi','','',dict(d=4.5,va={'borgne':[-8.5,3.6]})],
 ['gros','pixel',P,'Il a pas menti. Pour les freins… il a pas menti.',dict(j='troubled, whispering, realizing something')],
 ['gros','moi',T,'Je sais. Alors, il en reste trois.',dict(j='very low, determined')]]),
}
# une mission : id, acte, n, qui (qui la donne), d (résumé), faut [étapes de Conseils à avoir faites avant], pas [[genre, …]], choix [[texte, dessous, clé, prix]], gain, ouvre (ce qui change après)
# genres : cine scène ; aller lieu mot ; faire étape mot [réponse qu'il faut avoir donnée] ; braquer lieu mot ; donner objet combien [réponse] ; prendre lieu mot secondes objet ; police étoiles mot ; battre bande combien lieu mot ;
#          suivre modèle couleur départ arrivée mot ; poursuivis bande combien mot ; deposer lieu mot ; chrono secondes lieu mot ; voler modèle couleur lieu mot ; livrer lieu mot ; banque mot ; choix ; fins
M=[
dict(id='a1',acte=1,n='Le Café du Marché',qui='pixel',d='Ton père a dit d’aller la voir. Elle t’attend en terrasse.',faut=[],gain=1500,ouvre='Pixel revend pour toi',pas=[
 ['aller','cafe','Retrouve Pixel au Café du Marché'],['cine','a1a'],['faire','maison','Vide une maison : tiens E devant une porte'],['faire','vendre','Revends ton butin : téléphone, page Revendre'],['cine','a1b']]),
dict(id='a2',acte=1,n='Le chauffeur',qui='falco',d='Falco a conduit ton père pendant vingt ans. Aujourd’hui, il lave les voitures des Loups.',faut=[],gain=1800,ouvre='Falco conduit pour toi, et Mirko rachète tes voitures',pas=[
 ['aller','c_lavage','Trouve Falco au lavage, près du canal'],['cine','a2a'],['battre','loups',2,'c_lavage','Débarrasse Falco des deux Loups'],['cine','a2b'],['voler','e46','1b1d22','friperie','Prends la BMW des Loups'],['livrer','garage','Amène-la chez Mirko'],['cine','a2c']]),
dict(id='a3',acte=1,n='Le coin des Halles',qui='tarek',d='Un gamin vend au coin de ton père. Pour quelqu’un d’autre.',faut=[],gain=2200,ouvre='Le coin des Halles est à nouveau le vôtre',pas=[
 ['aller','epicerie','Va voir qui tient le coin des Halles'],['cine','a3a'],['choix'],['donner','herbe',25,'a'],['faire','detail','Vends au coin des Halles : E quand un client approche','a'],['battre','loups',3,'epicerie','Les Loups arrivent : défends Tarek'],['cine','a3b'],['aller','chez','Rentre écouter la cassette'],['cine','a3c']],
 choix=[['Donne. Je vais voir comment ça marche','25 g d’herbe à vendre au coin','a',0],['Pas de ça pour moi. Je m’occupe des Loups','Tu passes tout de suite aux Loups','b',0]]),
dict(id='a4',acte=1,n='Le rideau de fer',qui='pixel',d='Le premier garage de ton père. Il est à toi, maintenant.',faut=['qg'],gain=2500,ouvre='Le QG : plan des coups, équipe, atelier',pas=[
 ['aller','planque','Retrouve les autres devant le QG'],['cine','a4a'],['braquer','tabac','Braque le Tabac du Port : plan des coups, au QG'],['aller','planque','Rentre au QG'],['cine','a4b']]),
dict(id='a5',acte=1,n='La recette du Borgne',qui='borgne',d='Tout l’argent des Loups passe par un seul hangar. Une seule nuit.',faut=['equipe'],gain=42000,ouvre='Fin de l’acte 1',pas=[
 ['aller','hangar','Rejoins Falco et Tarek au hangar des quais'],['cine','a5a'],['battre','loups',4,'hangar','Mets les gardes par terre'],['voler','traiteur','','hangar','Prends le camion'],['poursuivis','loups',2,'Ils te suivent : sème-les'],['livrer','planque','Ramène le camion au QG'],['cine','a5b'],['choix'],['cine','a5c']],
 choix=[['Il aurait dû te dire merci. Moi, je te le dis','Il ne s’y attend pas','a',0],['Rends les quais, et tu repars debout','Il n’aime pas les ordres','b',0]]),
]
F=[]     # les fins : elles arrivent avec l'acte 5
if __name__=='__main__':
    for m in M:
        for p in m['pas']: assert p[0]!='cine' or p[1] in S,p
    json.dump({'film':FILM,'scenes':S,'missions':M,'fins':F},open('godot/data/scenes.json','w'),ensure_ascii=False,indent=0); print(len(S),'scènes,',len(M),'missions,',sum(1 for s in S.values() for p in s['plans'] if p[3])+sum(1 for f in FILM if f[2]),'répliques')
