#!/usr/bin/env python3
# Le scénario du mode histoire : les scènes parlées et les missions → godot/data/scenes.json. Usage : python3 tools/art/scenes.py, puis voix.py pour les voix.
# Une scène : ou (lieu de la ville, « geole », « sommet »), h (heure), mus, gens {clé: [x, z, vers qui ou degrés]} (x le long de la façade, z vers la rue), autos [[modèle, x, z, degrés, couleur]],
# plans [[cadre, sur qui, qui parle, phrase, {an: {clé: geste}, va: {clé: [x, z]}, d: secondes, si: condition}]]. Cadres : large, gros, epaule, haut, dos, face, loin, bas.
# On parle au joueur, homme ou femme : jamais d'adjectif accordé.
import json
P,T='Pixel','Toi'; FA,FE,VA,KE,SO,LI='Falco','Fennec','Vasseur','Keller','Madame Sorel','Lina'
S={
's1a':dict(ou='cafe',h=21,mus='infiltration',gens={'moi':[-5.5,1.7,'pixel'],'pixel':[1.0,1.7,'moi']},plans=[
 ['haut','pixel','','',dict(d=3.4,va={'moi':[-.35,1.7]})],
 ['epaule','pixel',P,'Huit ans. Tu as la même tête, avec la colère en plus.'],
 ['gros','moi',T,'Tu disais que c’était urgent.'],
 ['large','pixel',P,'La nuit de la Centrale, on était cinq à connaître le plan. Toi, moi, Falco, Fennec, et celle qui payait.'],
 ['gros','pixel',P,'À deux heures quatorze, quelqu’un a appelé la police. Pas un voisin. Pas une alarme. Quelqu’un du plan.'],
 ['gros','moi',T,'Qui ?'],
 ['epaule','pixel',P,'L’appel a été enregistré. Un archiviste a caché la bande dans le hangar des quais avant sa retraite. Va la chercher avant qu’on s’en souvienne.',dict(an={'pixel':'donne'})]]),
's1b':dict(ou='station',h=23,mus='infiltration',gens={'pixel':[.8,1.9,'moi'],'moi':[-.8,1.9,'pixel']},autos=[['golf',4.8,5.6,90,'3a3f46']],plans=[
 ['bas','pixel',P,'J’ai nettoyé la bande. Écoute.',dict(an={'pixel':'phone'})],
 ['large','moi','Une voix','Ils sont à l’intérieur. Cinq personnes. Ils passent par les égouts. Dépêchez-vous.',dict(an={'pixel':'phone','moi':'croise'})],
 ['gros','moi',T,'Je connais cette voix.'],
 ['gros','pixel',P,'Moi aussi. Mais elle est déformée. Il m’en faut d’autres pour comparer. Toutes les autres.'],
 ['epaule','pixel',P,'On commence par Falco. Enfin… si les Loups nous le laissent en vie.']]),
's2a':dict(ou='chez',h=17,mus='infiltration',gens={'moi':[0,2.0,20]},plans=[
 ['face','moi',P,'Falco doit vingt mille euros aux Loups. Ils le tiennent dans la cour du lavage, près du canal. Ils sont trois.',dict(an={'moi':'phone'})],
 ['gros','moi',T,'J’y vais.',dict(an={'moi':'phone'})]]),
's2b':dict(ou='c_lavage',h=19,mus='planque',gens={'falco':[1.0,2.0,'moi'],'moi':[-1.0,2.0,'falco'],'loup':[3.4,.9,200]},plans=[
 ['bas','falco',FA,'Tu aurais pu venir plus tôt. J’ai perdu une dent.',dict(an={'loup':'assis_sol','falco':'honte'})],
 ['gros','moi',T,'Où étais-tu, la nuit de la Centrale ?',dict(an={'loup':'assis_sol'})],
 ['epaule','falco',FA,'Au volant. Moteur chaud, comme prévu. J’ai vu les gyrophares avant d’entendre les sirènes.',dict(an={'loup':'assis_sol'})],
 ['gros','falco',FA,'J’ai attendu quatre minutes. Puis je suis parti. Je les compte encore, ces quatre minutes.',dict(an={'loup':'assis_sol'})],
 ['large','moi',T,'Monte. On a du travail.',dict(an={'loup':'assis_sol'})],
 ['gros','falco',FA,'Huit ans… et tu me dis « monte ». D’accord.',dict(an={'loup':'assis_sol'})]]),
's3a':dict(ou='avocat',h=16,mus='infiltration',gens={'moi':[0,2.2,15]},autos=[['golf',-5,5.6,90,'23272e']],plans=[
 ['dos','moi',P,'Keller a rouvert ton dossier le jour de ta sortie. Tous les jeudis, elle voit quelqu’un en cachette.',dict(an={'moi':'phone'})],
 ['face','moi',P,'C’est jeudi. Sa voiture grise vient de partir. Suis-la. De loin.',dict(an={'moi':'phone'})]]),
's3b':dict(ou='c_hotel',h=20,mus='infiltration',gens={'keller':[-.9,2.2,'vasseur'],'vasseur':[.9,2.2,'keller'],'moi':[7.5,14.2,200]},autos=[['golf',-6,5.6,90,'23272e'],['911',6,5.6,90,'101114']],plans=[
 ['dos','moi','','',dict(d=2.6,an={'moi':'phone'})],
 ['loin','keller',VA,'Laisse ce dossier où il est.'],
 ['gros','keller',KE,'Il manque une page. Celle de l’appel.'],
 ['gros','vasseur',VA,'Les vieux papiers, ça brûle, Keller. Les carrières aussi.'],
 ['epaule','keller',KE,'C’est une menace, commissaire ?'],
 ['gros','vasseur',VA,'C’est la météo.',dict(an={'vasseur':'croise'})],
 ['face','moi',T,'Pixel ? Vasseur a peur de cette page.',dict(an={'moi':'phone'})],
 ['face','moi',P,'Alors c’est que son nom est dessus.',dict(an={'moi':'phone'})]]),
's4a':dict(ou='geole',h=9,mus='planque',gens={'fennec':[0,1.0,'moi'],'moi':[1.2,9.0,'fennec']},autos=[['logan',-5.0,13,90,'5c6066']],plans=[
 ['haut','fennec','','',dict(d=3.6,va={'fennec':[.2,7.2]})],
 ['epaule','fennec',FE,'Tu es là. Tu avais dit que tu serais là.'],
 ['gros','moi',T,'J’ai dit beaucoup de choses, dans cette cellule.'],
 ['gros','fennec',FE,'Moi aussi. Et quelqu’un écoutait.'],
 ['large','fennec',FE,'Attends… Cette voiture, là-bas. Des hommes des Loups. Démarre. Démarre !',dict(an={'fennec':'panic'})]]),
's4b':dict(ou='c_comptoir',h=11,mus='planque',gens={'fennec':[.9,2.0,'moi'],'moi':[-.9,2.0,'fennec']},plans=[
 ['bas','fennec',FE,'Dedans, un flic venait me voir. Tous les mois. Il voulait savoir ce que tu racontais la nuit.'],
 ['gros','moi',T,'Quel flic ?'],
 ['gros','fennec',FE,'Un grand, avec une alliance trop serrée. Il m’apportait des cigarettes.'],
 ['epaule','moi',T,'Et toi, tu lui apportais quoi ?'],
 ['gros','fennec',FE,'Au début, des mensonges. À la fin… je n’avais plus de mensonges.',dict(an={'fennec':'honte'})]]),
's5a':dict(ou='c_resto',h=21,mus='planque',gens={'sorel':[.9,2.0,'moi'],'moi':[-5,2.0,'sorel']},autos=[['720s',5.5,5.6,90,'101114']],plans=[
 ['haut','sorel','','',dict(d=3.2,va={'moi':[-.9,2.0]})],
 ['epaule','sorel',SO,'Vous cherchez qui a payé la Centrale. Vous auriez pu demander poliment. C’est moi.'],
 ['gros','moi',T,'Vous nous avez vendus.'],
 ['gros','sorel',SO,'On ne vend pas ce qui n’a pas encore rapporté. J’ai perdu deux millions, cette nuit-là.',dict(an={'sorel':'croise'})],
 ['large','sorel',SO,'Mon carnet de l’époque est resté dans une voiture que Sacha m’a prise. Rapportez-le, et nous le lirons ensemble.']]),
's5b':dict(ou='c_resto',h=23,mus='infiltration',gens={'sorel':[.9,2.0,'moi'],'moi':[-.9,2.0,'sorel']},autos=[['classeg',-5,5.6,90,'14161a']],plans=[
 ['epaule','sorel',SO,'Page douze. Deux versements, la même semaine.'],
 ['gros','sorel',SO,'Le premier à Falco, pour le volant. Le second à un inspecteur, qui n’était pas encore commissaire.'],
 ['gros','moi',T,'Vasseur.'],
 ['large','sorel',SO,'Il devait fermer les yeux. Il a préféré les ouvrir, et devenir célèbre.']]),
's6a':dict(ou='chez',h=22,mus='percee',gens={'moi':[0,2.0,-20]},plans=[
 ['face','moi',LI,'C’est Lina. J’ai écrit sur Vasseur. Il y a deux hommes en bas de chez moi, et ils ne vendent pas des calendriers.',dict(an={'moi':'phone'})],
 ['gros','moi',T,'Enferme-toi. J’arrive.',dict(an={'moi':'phone'})]]),
's6b':dict(ou='port',h=1,mus='planque',gens={'lina':[.9,2.4,'moi'],'moi':[-.9,2.4,'lina']},plans=[
 ['large','lina',LI,'Mon article est mort. L’imprimerie a reçu un coup de fil.'],
 ['epaule','lina',LI,'J’ai gardé une copie. Avec une preuve, je publie. Sans preuve, je disparais.'],
 ['gros','moi',T,'Combien de temps ?'],
 ['gros','lina',LI,'Quelques jours. Après, ce sont eux qui écriront la fin.']]),
's7a':dict(ou='garage',h=20,mus='infiltration',gens={'pixel':[0,1.5,'moi'],'falco':[1.7,2.3,'moi'],'moi':[-1.2,2.6,'pixel']},plans=[
 ['large','pixel',P,'Vasseur garde la page dans le coffre de sa voiture. Une Porsche noire. Alarme, traceur, et lui jamais loin.'],
 ['gros','falco',FA,'Je connais ce modèle. J’en ai volé trois.',dict(an={'falco':'pouce'})],
 ['gros','pixel',P,'Toi, tu conduis. Falco, tu te tais.'],
 ['bas','moi',T,'Où est-elle ?'],
 ['epaule','pixel',P,'Devant le bureau de change. Dès que tu la touches, toute la ville le sait.']]),
's7b':dict(ou='garage',h=23,mus='infiltration',gens={'pixel':[.6,1.7,'moi'],'falco':[2.2,2.6,'moi'],'moi':[-1.2,2.4,'pixel']},autos=[['911',-6,6.4,90,'101114']],plans=[
 ['bas','pixel',P,'La page. « Appel reçu à deux heures quatorze. Cabine du quai numéro quatre. »',dict(an={'pixel':'ecoute'})],
 ['gros','falco','','',dict(d=2.6,an={'falco':'ecoute'})],
 ['gros','moi',T,'Le quai numéro quatre. C’est là que tu attendais, Falco.'],
 ['epaule','falco',FA,'Je peux expliquer.'],
 ['gros','falco',FA,'Pas ici. Au sommet, là où on allait avant. Cette nuit.',dict(an={'falco':'honte'})],
 ['large','pixel',P,'… C’était lui. Depuis le début.',dict(va={'falco':[8,2.6]})]]),
's8a':dict(ou='sommet',h=4.6,mus='siege',gens={'falco':[1.0,3.0,'moi'],'moi':[-1.2,-5.0,'falco']},plans=[
 ['haut','falco','','',dict(d=4.2,va={'moi':[-.8,2.6]})],
 ['gros','falco',FA,'Vasseur avait mon frère. Dix-sept ans, trois grammes dans la poche. Il m’a dit : un appel, et il rentre chez sa mère.'],
 ['epaule','falco',FA,'J’ai appelé. Puis j’ai attendu quatre minutes, pour que quelqu’un sorte. Personne n’est sorti.'],
 ['gros','moi',T,'Huit ans, Falco.'],
 ['gros','falco',FA,'Je les ai comptés, moi aussi.'],
 ['large','falco',FA,'Dis-moi ce que tu veux. Je ne courrai pas.',dict(an={'falco':'levemains'})]]),
's9a':dict(ou='tailleur',h=8,mus='infiltration',gens={'keller':[.9,2.0,'moi'],'moi':[-4.8,2.0,'keller']},autos=[['golf',5,5.6,90,'23272e']],plans=[
 ['haut','keller','','',dict(d=3.0,va={'moi':[-.9,2.0]})],
 ['epaule','keller',KE,'C’est vous qui me donnez rendez-vous, maintenant ?',dict(an={'keller':'croise'})],
 ['gros','moi',T,'J’ai une page qui vous manque.'],
 ['gros','keller',KE,'Vous savez ce qu’elle vaut ? Vingt ans de carrière. La sienne. Ou la mienne.'],
 ['large','keller',KE,'Alors. Qu’est-ce que vous voulez ?']]),
's9b':dict(ou='chez',h=22,mus='siege',gens={'pixel':[.9,1.8,'moi'],'moi':[-.9,1.8,'pixel']},plans=[
 ['bas','pixel',P,'Tout le commissariat est dehors. Vasseur a lâché ses chiens.'],
 ['gros','pixel',P,'Il ne reste qu’un endroit où il ne te cherchera pas.'],
 ['gros','moi',T,'Lequel ?'],
 ['large','pixel',P,'La Centrale. Même banque, même sous-sol. Sauf que cette fois, personne n’appellera.']]),
's10':dict(ou='chez',h=23,mus='siege',gens={'moi':[0,1.4,0],'pixel':[-1.6,1.7,10],'fennec':[1.5,1.7,-10],'falco':[2.9,1.4,-14,'pardon']},plans=[
 ['bas','moi',T,'Il y a huit ans, on est entrés à cinq. J’ai fait huit ans pour tout le monde.'],
 ['gros','fennec',FE,'Et là, on ressort comment ?'],
 ['gros','moi',T,'Par la grande porte.'],
 ['gros','falco',FA,'Moteur chaud. Et cette fois, je reste.',dict(si='pardon')],
 ['haut','moi',P,'Le coffre de la Centrale t’attend. Quand tu voudras.',dict(d=4.5)]]),
's11':dict(ou='port',h=6.2,mus='planque',gens={'moi':[-.8,2.4,'pixel'],'pixel':[.9,2.4,'moi']},plans=[
 ['haut','moi','','',dict(d=3.4)],
 ['epaule','pixel',P,'On l’a fait. Regarde tes mains, elles tremblent.'],
 ['gros','moi',T,'Ce n’est pas la peur.'],
 ['large','pixel',P,'Le bateau part dans dix minutes. Vasseur attend sur le quai, tout seul. Et Keller est au bout de la rue.'],
 ['gros','pixel',P,'Il n’y a plus que toi qui décides. Comment ça finit ?']]),
'f_bateau':dict(ou='port',h=6.6,mus='final',gens={'moi':[-.6,3.0,0],'pixel':[.6,3.0,0],'fennec':[2.0,2.6,0],'falco':[-2.0,2.6,0,'pardon']},plans=[
 ['dos','moi',P,'Tu ne te retournes pas ?'],
 ['face','moi',T,'J’ai regardé cette ville pendant huit ans, par une fenêtre grande comme un livre. Ça suffit.'],
 ['gros','fennec',FE,'Et là-bas, on fait quoi ?'],
 ['gros','moi',T,'Rien. On va apprendre.'],
 ['haut','moi','','',dict(d=6)]]),
'f_ville':dict(ou='c_hotel',h=22,mus='final',gens={'vasseur':[.9,2.0,'moi'],'moi':[-.9,2.0,'vasseur']},autos=[['720s',-6,5.6,90,'101114']],plans=[
 ['bas','moi','','',dict(d=2.4,an={'moi':'croise'})],
 ['gros','vasseur',VA,'Dis-moi ce que je dois faire.',dict(an={'vasseur':'ecoute'})],
 ['gros','moi',T,'La même chose qu’avant. Fermer les yeux.'],
 ['epaule','vasseur',VA,'Pour qui ?'],
 ['gros','moi',T,'Pour moi.'],
 ['haut','moi',P,'La ville est à toi. Fais attention : c’est comme ça qu’il a commencé, lui aussi.',dict(d=6)]]),
'f_verite':dict(ou='tailleur',h=7.2,mus='final',gens={'vasseur':[.2,1.7,'keller'],'keller':[1.5,2.0,'vasseur'],'lina':[4.4,3.0,'vasseur'],'moi':[-3.2,2.4,'vasseur']},autos=[['police',4.8,6.0,90,'']],plans=[
 ['large','keller',KE,'Commissaire Vasseur, vous êtes en état d’arrestation. Vous connaissez la suite, vous l’avez dite mille fois.',dict(an={'vasseur':'levemains','lina':'phone'})],
 ['gros','vasseur',VA,'Tu crois que ça va changer quelque chose, Keller ?',dict(an={'vasseur':'levemains','lina':'phone'})],
 ['gros','lina',LI,'Première page. Toute la première page.',dict(an={'vasseur':'levemains'})],
 ['gros','keller',KE,'Vous avez vingt-quatre heures. Après, je redeviens policière.',dict(an={'vasseur':'levemains','keller':'croise'})],
 ['dos','moi',T,'Deux heures quatorze. C’est fini.',dict(an={'vasseur':'levemains'})],
 ['haut','moi','','',dict(d=5,an={'vasseur':'levemains'})]]),
'f_livrer':dict(ou='geole',h=8,mus='final',gens={'moi':[3.6,9.0,'pixel'],'pixel':[0,6.4,'keller'],'fennec':[-1.4,6.8,'keller'],'keller':[-.2,4.2,'pixel']},autos=[['police',-6,13,90,'']],plans=[
 ['large','pixel',KE,'Pixel, Fennec. La porte est ouverte. Avancez.',dict(an={'pixel':'levemains','fennec':'levemains'})],
 ['gros','fennec',FE,'Tu avais dit que tu serais là. Tu es là. Bravo.',dict(an={'pixel':'levemains','fennec':'honte'})],
 ['gros','pixel',P,'Il était quelle heure, quand tu les as appelés ?',dict(an={'fennec':'honte'})],
 ['gros','moi','','',dict(d=2.4,an={'moi':'honte'})],
 ['gros','pixel',P,'Deux heures quatorze, je parie.'],
 ['haut','moi','','',dict(d=6,va={'pixel':[0,1.4],'fennec':[-1.2,1.6]})]]),
}
# une mission : ch, n, qui (qui la donne), d (résumé), pas [[genre, …]], choix [[texte, dessous, clé]], gain
# genres : cine scène ; aller lieu mot ; prendre lieu mot secondes objet ; police étoiles mot ; battre bande combien lieu mot ; suivre modèle couleur départ arrivée mot ; poursuivis bande combien mot ;
#          deposer lieu mot ; chrono secondes lieu mot ; voler modèle couleur lieu mot ; livrer lieu mot ; banque mot ; choix ; fins
M=[
dict(id='m1',n='Deux heures quatorze',qui='pixel',d='Quelqu’un t’a donné à la police il y a huit ans. L’appel a été enregistré.',gain=1500,pas=[
 ['aller','cafe','Rejoins Pixel au Café du Marché'],['cine','s1a'],['prendre','hangar','Trouve la bande dans le hangar des quais','Fouiller les archives',5],['police',2,'Quelqu’un surveillait : sème la police'],['aller','station','Pixel t’attend à la station-service'],['cine','s1b']]),
dict(id='m2',n='Ce qu’il reste de Falco',qui='falco',d='Ton ancien chauffeur doit vingt mille euros aux Loups. Ils le tiennent près du canal.',gain=2000,pas=[
 ['cine','s2a'],['aller','c_lavage','Va à la cour du lavage'],['battre','loups',3,'c_lavage','Débarrasse Falco des trois Loups'],['cine','s2b'],['choix']],
 choix=[['Je règle ta dette','2 000 €. Les Loups t’en veulent moins','a',2000],['Ils n’auront rien','Les Loups s’en souviendront','b',0]]),
dict(id='m3',n='La filature',qui='keller',d='Tous les jeudis, l’enquêtrice Keller voit quelqu’un en cachette.',gain=2500,pas=[
 ['aller','avocat','Va devant le cabinet d’avocat, en voiture'],['cine','s3a'],['suivre','golf','23272e','avocat','c_hotel','Suis la voiture grise de Keller : ni trop près, ni trop loin'],['cine','s3b']]),
dict(id='m4',n='Le codétenu',qui='fennec',d='Fennec sort de prison ce matin. Il a partagé ta cellule, et quelqu’un l’écoutait.',gain=3000,pas=[
 ['aller','geole','Va chercher Fennec à la porte de la prison'],['cine','s4a'],['poursuivis','loups',3,'Sème la voiture des Loups'],['deposer','c_comptoir','Dépose Fennec au Comptoir des Halles'],['cine','s4b'],['choix']],
 choix=[['Tu as tenu longtemps. C’est déjà beaucoup','Fennec ne l’oubliera pas','a',0],['Tu aurais dû me le dire','Il baisse les yeux','b',0]]),
dict(id='m5',n='Le carnet de Madame Sorel',qui='sorel',d='Celle qui a payé le coup de la Centrale veut bien parler. Contre un service.',gain=4000,pas=[
 ['aller','c_resto','Madame Sorel t’attend devant le restaurant'],['cine','s5a'],['battre','freres',3,'friperie','Reprends la voiture : la Fratrie la garde'],['voler','classeg','14161a','friperie','Prends la Mercedes noire'],['livrer','c_resto','Ramène la voiture à Madame Sorel'],['cine','s5b'],['choix']],
 choix=[['Gardez votre carnet','Elle apprécie l’élégance','a',0],['Je l’emporte','Une preuve de plus, une amie de moins','b',0]]),
dict(id='m6',n='La une',qui='lina',d='Une journaliste a écrit le nom de Vasseur. Deux hommes attendent en bas de chez elle.',gain=3500,pas=[
 ['cine','s6a'],['chrono',110,'telephonie','Rejoins Lina avant eux'],['police',3,'Ce sont des hommes de Vasseur : sème-les avec Lina'],['deposer','port','Conduis Lina au port'],['cine','s6b'],['choix']],
 choix=[['Tu auras ta preuve','Lina attend, et elle croit en toi','a',0],['Quitte la ville. Prends ça','1 000 €. Elle sera à l’abri','b',1000]]),
dict(id='m7',n='La voiture du commissaire',qui='pixel',d='La page qui manque au dossier est dans le coffre de Vasseur.',gain=6000,pas=[
 ['aller','garage','Retrouve Pixel et Falco chez Mirko'],['cine','s7a'],['voler','911','101114','change','Vole la Porsche noire de Vasseur'],['police',4,'Toute la ville le sait : sème-les'],['livrer','garage','Ramène la Porsche chez Mirko'],['cine','s7b']]),
dict(id='m8',n='Quatre minutes',qui='falco',d='Falco t’attend au sommet de la montagne. Tu sais déjà ce qu’il va dire.',gain=0,pas=[
 ['aller','sommet','Monte jusqu’au sommet'],['cine','s8a'],['choix']],
 choix=[['On était deux à être piégés','Falco reste. Il conduira pour toi','a',0],['Pars. Que je ne te revoie plus','Il quitte la ville cette nuit','b',0],['Tu vas le dire à Keller','L’enquête se tourne vers lui','c',0]]),
dict(id='m9',n='La page douze',qui='keller',d='Keller cherche cette page depuis huit ans. Vasseur aussi.',gain=5000,pas=[
 ['aller','tailleur','Keller t’attend devant chez le tailleur'],['cine','s9a'],['choix'],['police',4,'Vasseur vous a suivis : disparais'],['aller','chez','Rentre retrouver Pixel'],['cine','s9b']],
 choix=[['Prenez-la. Faites-le tomber','Keller te devra quelque chose','a',0],['Elle a un prix','40 000 €. Elle paie, et elle te méprise','b',-40000],['J’ai changé d’avis','Tu la gardes. Vasseur saura que tu l’as','c',0]]),
dict(id='m10',n='La Centrale',qui='pixel',d='Même banque, même sous-sol. Cette fois, personne n’appellera.',gain=0,pas=[
 ['cine','s10'],['banque','Braque la Banque Centrale, depuis le tableau du QG']]),
dict(id='m11',n='L’aube',qui='pixel',d='Le bateau part dans dix minutes. C’est toi qui choisis la fin.',gain=0,pas=[
 ['aller','port','Rejoins Pixel au port'],['cine','s11'],['fins']]),
]
F=[['bateau','On prend le bateau','Disparaître, tous ensemble','','Disparaître','Trois semaines plus tard, le bateau est revenu. La mer, ça va un temps.'],['ville','La ville est à moi','Tenir Vasseur, et prendre sa place','','Régner','Le commissaire t’appelle chaque matin, avant son café.'],['verite','Que tout le monde sache','La page en première page, Vasseur en prison','verite','La vérité','Vasseur a pris douze ans. Keller a gardé ton dossier, vide, sur son bureau.'],['livrer','Je vous donne les autres','Ta liberté contre la leur. Rien ne sera oublié','','Deux heures quatorze','Pixel est ressortie au bout d’un mois. Elle est revenue travailler. Elle ne t’en a jamais reparlé.']]
if __name__=='__main__':
    for m in M:
        for p in m['pas']: assert p[0]!='cine' or p[1] in S,p
    json.dump({'scenes':S,'missions':M,'fins':F},open('godot/data/scenes.json','w'),ensure_ascii=False,indent=0); print(len(S),'scènes,',len(M),'missions,',sum(1 for s in S.values() for p in s['plans'] if p[3]),'répliques')
