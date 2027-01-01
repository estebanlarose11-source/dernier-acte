#!/usr/bin/env python3
# Le scénario, « L'héritage » : les scènes parlées, les missions et le film du début → godot/data/scenes.json. Usage : python3 tools/art/scenes.py, puis voix_actes.py pour les voix. Toute l'histoire, acte par acte : docs/HISTOIRE.md.
# habits {clé: code de tenue} : ce que quelqu'un porte pour cette scène seulement.
# Une scène : ou (lieu de la ville, « geole », « sommet »), h (heure), mus, gens {clé: [x, z, vers qui ou degrés]} (x le long de la façade, z vers la rue), autos [[modèle, x, z, degrés, couleur]],
# plans [[cadre, sur qui, qui parle, phrase, {j: comment c'est joué (pour la voix), an: {clé: geste}, va: {clé: [x, z]}, d: secondes, si: condition}]]. Cadres : large, gros, epaule, haut, dos, face, loin, bas.
# On parle au joueur, homme ou femme : jamais d'adjectif accordé. Des phrases de tous les jours, courtes, avec des hésitations : c'est ce qui rend la voix humaine.
import json
P,T,A='Pixel','Toi','Aldo'; FA,TA,BO,LO,GA='Falco','Tarek','Le Borgne','Un Loup','Le gardien'; SA,SO,VA,KE,LI,FE,CO='Sacha','Madame Sorel','Vasseur','Keller','Lina','Fennec','Le comptable'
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
# ═════════════ ACTE 2 : LES QUAIS
'b1a':dict(ou='cafe',h=10,mus='planque',gens={'pixel':[.9,1.7,'moi'],'falco':[2.5,2.3,'moi'],'moi':[-5.0,1.9,'pixel']},plans=[
 ['haut','pixel','','',dict(d=2.8,va={'moi':[-.7,1.9]})],
 ['epaule','pixel',P,'C’est arrivé ce matin. Papier épais, bord noir… C’est du travail soigné, hein.',dict(j='dry, ironic, hiding her worry',an={'pixel':'donne'})],
 ['gros','pixel',P,'« Les Loups du Canal ont la tristesse de vous annoncer vos obsèques. Vendredi, à six heures. Sur les quais. »',dict(j='reading a card aloud, mock solemn voice, slowly')],
 ['gros','falco',FA,'Y a une faute à « obsèques ».',dict(j='deadpan, leaning over to read')],
 ['gros','moi',T,'Vendredi. Ça nous laisse combien de temps ?',dict(j='calm, unimpressed')],
 ['epaule','pixel',P,'Assez. Le Borgne, c’est pas ses gars qui le tiennent debout. C’est le port. Tout ce qui entre à Valmère passe par lui.',dict(j='serious, explaining, sure of herself')],
 ['gros','pixel',P,'Aux docks, ils notent tout dans un registre. Ce qui arrive, et pour qui. Trouve-le-moi.',dict(j='lower, complicit, precise')],
 ['large','falco',FA,'Et moi, je commande des fleurs ? Non mais… au cas où.',dict(j='half joking, half worried')]]),
'b1b':dict(ou='planque',h=21,mus='infiltration',gens={'pixel':[.4,1.9,'moi'],'falco':[2.2,2.3,'moi'],'moi':[-1.4,2.5,'pixel']},plans=[
 ['bas','pixel',P,'Café, pneus, téléphones… Ah. Ça, c’est pas pareil. Un petit colis, tous les mois. Toujours le même.',dict(j='reading a register, muttering, then suddenly interested',an={'pixel':'ecoute'})],
 ['gros','moi',T,'Y a quoi, dedans ?',dict(j='direct, low')],
 ['gros','pixel',P,'Des cigares. De Cuba. Une boîte coûte plus cher que ta Twingo.',dict(j='surprised, slowly realising')],
 ['gros','falco',FA,'Le bout de cigare… Par terre, au garage.',dict(j='voice dropping, pale, shaken')],
 ['epaule','moi',T,'Et la boîte, elle est pour qui ?',dict(j='very low, intense')],
 ['gros','pixel',P,'Pas de nom. Juste une ligne, à la main : « Le Borgne livre en personne. »',dict(j='frustrated, reading the last line slowly')],
 ['large','moi',T,'Alors lui, il sait.',dict(j='quiet, decided')]]),
'b2a':dict(ou='bar',h=23,mus='infiltration',gens={'falco':[1.0,1.9,'moi'],'moi':[-.9,2.1,'falco']},autos=[['twingo2',-5.2,5.8,90,'']],plans=[
 ['large','falco',FA,'Une heure qu’on attend. J’ai froid, j’ai faim, et j’ai mal au genou. Ton père, au moins, il apportait des sandwichs.',dict(j='grumbling, comic, rubbing his hands')],
 ['gros','moi',T,'Raconte-moi. L’œil du Borgne.',dict(j='quiet, out of the blue')],
 ['epaule','falco',FA,'Quatre-vingt-quatorze. Un bar, près du canal. Un type sort un couteau pour ton père… et le Borgne se met devant.',dict(j='lowering his voice, slow, reliving the scene')],
 ['gros','falco',FA,'Ton père a payé l’hôpital. Il a envoyé des fleurs. Mais il y est jamais allé. Jamais. Il savait pas quoi dire, tu comprends ?',dict(j='ashamed for his friend, sad')],
 ['gros','moi',T,'Merci, par exemple.',dict(j='dry, bitter')],
 ['epaule','falco',FA,'Ouais… Bah voilà. Trente ans après, on en est là.',dict(j='long sigh, resigned')],
 ['gros','falco',FA,'Tiens, regarde. Leur camion blanc, il sort du bar. Suis-le, mais de loin, hein ! De loin !',dict(j='suddenly excited, whispering loudly')]]),
'b2b':dict(ou='r_loups',h=1,mus='infiltration',gens={'tarek':[1.2,1.8,'moi'],'falco':[2.8,2.4,'moi'],'moi':[-5.0,2.3,'tarek']},plans=[
 ['bas','tarek',TA,'Psst ! C’est moi ! Tirez pas, c’est moi !',dict(j='loud whisper, panicking',va={'moi':[-.7,2.3]},an={'tarek':'levemains'})],
 ['gros','falco',FA,'Personne a d’arme, andouille.',dict(j='whispering, exasperated')],
 ['epaule','tarek',TA,'J’ai suivi un de leurs gars. À vélo. L’entrepôt, c’est là. Des étagères jusqu’au plafond, et un coffre, mais… un coffre comme une armoire !',dict(j='very excited, whispering fast, proud of himself')],
 ['gros','moi',T,'T’as fait ça tout seul ?',dict(j='surprised, a little impressed')],
 ['gros','tarek',TA,'Bah ouais. J’ai eu tellement peur que j’ai oublié de freiner. J’ai plus de vélo.',dict(j='proud then sheepish')],
 ['large','falco',FA,'Faudra lui racheter un vélo.',dict(j='dry, tender underneath')]]),
'b3a':dict(ou='planque',h=19,mus='planque',gens={'pixel':[.4,1.9,'moi'],'tarek':[2.2,2.4,'moi'],'moi':[-1.4,2.5,'pixel']},plans=[
 ['bas','pixel',P,'Bon. L’entrepôt des Loups. Une seule grille, et des gars qui appelleront pas la police. Ils appelleront leurs cousins.',dict(j='businesslike, a smile in the voice')],
 ['gros','tarek',TA,'Ils ont beaucoup de cousins.',dict(j='worried, very sincere')],
 ['epaule','pixel',P,'On prend l’argent, on prend la marchandise. Vendredi, à son enterrement, il aura plus que son chapeau.',dict(j='playful, confident')],
 ['gros','moi',T,'Et le coffre. C’est le coffre qui m’intéresse.',dict(j='calm, focused')]]),
'b3b':dict(ou='planque',h=3,mus='infiltration',gens={'pixel':[.4,1.9,'moi'],'falco':[2.2,2.3,'moi'],'moi':[-1.4,2.5,'pixel']},plans=[
 ['bas','falco',FA,'J’ai compté deux fois. Non, trois fois. Ils ont plus rien ! Plus rien du tout !',dict(j='breathless, delighted, laughing')],
 ['gros','pixel',P,'Attends. Y avait ça, tout au fond du coffre. Dans un mouchoir.',dict(j='suddenly soft, intrigued',an={'pixel':'donne'})],
 ['gros','moi',T,'C’est l’écriture de mon père.',dict(j='breath caught, whispering')],
 ['epaule','pixel',P,'« Pour le Borgne. » Et elle est encore fermée. Il l’a jamais écoutée.',dict(j='reading, moved, puzzled')],
 ['gros','falco',FA,'Il l’a gardée dans son coffre, et il l’a jamais écoutée… Le con. Oh, le con.',dict(j='very moved, shaking his head, tender insult')],
 ['large','pixel',P,'On fait quoi ? On l’écoute ?',dict(j='hesitating, whispering')]]),
'b4a':dict(ou='port',h=6,mus='siege',gens={'borgne':[1.4,2.4,'moi'],'loup':[3.2,1.6,'moi'],'moi':[-6.0,2.8,'borgne']},autos=[['classeg',6.2,5.8,90,'0c0d10']],plans=[
 ['haut','borgne','','',dict(d=3.4,va={'moi':[-1.0,2.6]})],
 ['gros','borgne',BO,'À l’heure. Ton père, lui, arrivait toujours en retard.',dict(j='calm, hoarse, tired, almost friendly')],
 ['gros','borgne',BO,'Je t’ai dit que je t’attendrais debout. Je suis debout.',dict(j='grave, dignified, respectful',si='merci')],
 ['gros','borgne',BO,'Tu m’as donné un ordre, devant les miens. Ça, tu vois, ça se paye.',dict(j='icy, quiet rage',si='defi')],
 ['gros','moi',T,'Les cigares. Tu les livres à qui ?',dict(j='cold, straight')],
 ['epaule','borgne',BO,'Ah… T’as lu le registre. Gagne d’abord. On parlera après.',dict(j='amused, almost proud, then hard')],
 ['gros','loup',LO,'On y va, patron ?',dict(j='impatient, heavy')]]),
'b4b':dict(ou='port',h=6.4,mus='planque',gens={'borgne':[1.0,2.2,'moi'],'moi':[-.9,2.4,'borgne'],'loup':[3.8,1.2,200]},autos=[['classeg',6.2,5.8,90,'0c0d10']],plans=[
 ['bas','borgne',BO,'Ça va… Ça va. J’ai passé l’âge. Vas-y. Finis.',dict(j='out of breath, in pain, beaten, resigned',an={'loup':'assis_sol'})],
 ['gros','moi',T,'Je suis pas là pour ça. Tiens. C’était à toi.',dict(j='quiet, gentle but firm',an={'loup':'assis_sol','moi':'donne'})],
 ['gros','borgne',BO,'… J’ai jamais pu. Je me disais, si c’est un ordre, je le tue. Si c’est pas un ordre… c’est pire.',dict(j='voice breaking, hoarse, very quiet, confession',an={'loup':'assis_sol'})],
 ['large','borgne',A,'C’est Aldo. Bon. J’ai recommencé cinq fois, cette cassette. Je suis pas doué.',dict(j='awkward, clearing his throat, shy',an={'loup':'assis_sol'})],
 ['gros','borgne',A,'L’œil, c’était pour moi, ce couteau. J’y pense tous les matins, quand je me rase. Tous les matins, depuis trente ans.',dict(j='ashamed, slow, sincere',an={'loup':'assis_sol','borgne':'honte'})],
 ['gros','borgne',A,'Alors voilà. Merci, mon frère. C’est tout. C’est pas grand-chose… c’est tout.',dict(j='throat tight, very soft, holding back tears',d=9.0,an={'loup':'assis_sol','borgne':'honte'})],
 ['epaule','borgne',BO,'La nuit de sa mort, on m’a appelé. À deux heures. Pour me dire : le Vieux est mort, viens, on partage.',dict(j='broken, then slowly serious',an={'loup':'assis_sol'})],
 ['gros','moi',T,'L’accident, c’était à trois heures.',dict(j='frozen, realising')],
 ['gros','borgne',BO,'Je sais. J’ai compris le lendemain. J’ai cru à une blague, j’ai raccroché, et je me suis rendormi. J’aurais pu l’appeler, lui.',dict(j='deep shame, whispering')],
 ['gros','moi',T,'Qui t’a appelé ?',dict(j='very low, intense')],
 ['epaule','borgne',BO,'Sacha. Et les cigares… je les pose à la porte du casino. Chez Madame Sorel.',dict(j='tired, giving everything up')]]),
'b4c':dict(ou='port',h=6.7,mus='planque',gens={'borgne':[1.0,2.2,'moi'],'moi':[-.9,2.4,'borgne'],'falco':[-9.0,3.4,'borgne']},autos=[['twingo2',-9.0,6.0,90,'']],plans=[
 ['gros','borgne',BO,'Travailler avec toi… Il rirait bien, le Vieux. D’accord. Mais je veux une chaise. J’ai mal au dos.',dict(j='moved, gruff, a first little smile',si='borgne_la')],
 ['gros','borgne',BO,'Le train. Ouais… J’ai une sœur, à la mer. Je lui ai pas parlé depuis dix ans. C’est peut-être le moment.',dict(j='tired, relieved, hesitant',si='borgne_part')],
 ['large','falco',FA,'Hé, le Borgne. T’as une sale tête.',dict(j='calling from afar, gruff, affectionate',va={'falco':[-2.6,2.9]})],
 ['gros','borgne',BO,'Falco. Toi, t’as jamais eu besoin de te battre pour ça.',dict(j='dry, an old friend’s teasing')],
 ['gros','falco',FA,'Il en a appelé aucun, hein ? Aucun des quatre l’a prévenu.',dict(j='low, hurt, understanding')],
 ['gros','moi',T,'On va leur demander pourquoi. Un par un.',dict(j='very calm, determined')],
 ['loin','moi','','',dict(d=4.0)]]),
# ═════════════ ACTE 3 : LES CITÉS
'c1a':dict(ou='kebab',h=19,mus='percee',gens={'sacha':[1.0,1.8,'moi'],'tarek':[-2.4,2.5,'sacha'],'moi':[-5.6,2.2,'sacha']},autos=[['208',5.8,5.8,90,'8b8f94']],plans=[
 ['haut','sacha','','',dict(d=2.8,va={'moi':[-.9,2.1]})],
 ['epaule','sacha',SA,'Ah, voilà la famille ! Assieds-toi, mange. T’as vu comment on est maigre, en sortant de là-bas ?',dict(j='loud, charming, playful host')],
 ['gros','moi',T,'T’as appelé le Borgne à deux heures. Mon père est mort à trois.',dict(j='cold, no small talk')],
 ['gros','sacha',SA,'… Moi, je t’offre à manger, et toi tu me parles de ça. Devant les petits. C’est pas poli.',dict(j='smile fading, suddenly ice cold, soft')],
 ['gros','tarek',TA,'Allô ? … Maman ? Maman, parle plus fort, je t’entends pas !',dict(j='on the phone, suddenly panicking',an={'tarek':'phone'})],
 ['epaule','tarek',TA,'C’est son cœur. Elle est tombée. L’ambulance… ils disent qu’ils montent plus ici, le soir !',dict(j='voice cracking, terrified, close to tears',an={'tarek':'panic'})],
 ['gros','sacha',SA,'Ils montent plus, non. Depuis deux ans. Allez, bouge ! Je fais ouvrir la route, toi tu conduis !',dict(j='urgent, commanding, all charm gone')]]),
'c1b':dict(ou='hopital',h=23,mus='planque',gens={'sacha':[1.0,2.0,'moi'],'tarek':[2.8,1.4,'sacha'],'moi':[-.9,2.2,'sacha']},plans=[
 ['bas','tarek',TA,'Ils l’ont prise tout de suite. Ils ont dit, dix minutes de plus et… et voilà. Merci. Merci, merci.',dict(j='exhausted, crying with relief, out of breath')],
 ['gros','sacha',SA,'Va la voir. Dis-lui que Sacha l’embrasse. Et qu’elle me doit toujours un couscous.',dict(j='gentle, warm, joking to help him',va={'tarek':[2.6,.2]})],
 ['epaule','sacha',SA,'Tu pouvais partir. T’étais venu pour ma tête, et t’as porté une dame dans l’escalier.',dict(j='quiet, surprised, looking at the player differently')],
 ['gros','moi',T,'Ta tête, elle attendra.',dict(j='tired, dry, half smile')],
 ['gros','sacha',SA,'Ton père aurait répondu pareil. Bon. Je te dirai ce que je sais. Mais pas gratuitement. Ici, d’abord, on rend service.',dict(j='amused, then serious, making a deal')]]),
'c2a':dict(ou='c_sport',h=16,mus='planque',gens={'sacha':[1.0,1.9,'moi'],'moi':[-.9,2.1,'sacha']},plans=[
 ['large','sacha',SA,'Tu vois la tour, là-bas ? Douze étages. Huit qui doivent de l’argent au Crédit du Pont.',dict(j='calm, serious, pointing far away')],
 ['gros','sacha',SA,'Tu empruntes cent, tu rends trois cents. Et quand t’as plus rien, il prend l’alliance. Il a un tiroir plein d’alliances, ce type.',dict(j='disgusted, controlled anger')],
 ['gros','moi',T,'Et toi, tu le laisses faire ?',dict(j='direct, provocative')],
 ['epaule','sacha',SA,'Si je touche à lui, c’est vingt voitures de police dans la cité le lendemain. Toi… toi, personne t’attend.',dict(j='frustrated, then sly, persuasive')],
 ['gros','sacha',SA,'Vide-lui son coffre. Et ramène-moi le cahier. C’est le cahier, le plus important.',dict(j='low, intense')]]),
'c2b':dict(ou='kebab',h=23,mus='planque',gens={'sacha':[1.0,1.8,'moi'],'tarek':[2.8,2.3,'moi'],'moi':[-.9,2.1,'sacha']},plans=[
 ['bas','sacha',SA,'Monsieur Ferreira, quatrième étage… Madame Diallo… La petite du huitième. Ah, même le curé !',dict(j='turning pages, reading names, amazed then laughing')],
 ['gros','tarek',TA,'Y a ma mère. Page douze.',dict(j='very quiet, ashamed',an={'tarek':'honte'})],
 ['gros','sacha',SA,'Cent quarante familles. Avec ce cahier, tu peux leur prendre ce que tu veux. Ou alors… j’ai un briquet.',dict(j='slow, testing the player, watching closely')]]),
'c3a':dict(ou='geole',h=9,mus='infiltration',gens={'sacha':[1.4,4.6,'moi'],'moi':[-5.0,6.0,'sacha']},autos=[['208',6.0,9.0,90,'8b8f94']],plans=[
 ['haut','sacha','','',dict(d=3.0,va={'moi':[-.6,5.0]})],
 ['epaule','sacha',SA,'T’as brûlé le cahier. Les gens m’en parlent encore. Alors je vais te montrer quelque chose.',dict(j='respectful, warm, grave',si='brule')],
 ['epaule','sacha',SA,'T’as gardé le cahier. Bon. Moi, j’oublie pas, mais je tiens parole. Regarde.',dict(j='cold, disappointed, honest',si='garde')],
 ['gros','sacha',SA,'Mon petit frère est là-dedans. Ilan. Dix-sept ans. Il devait sortir ce matin. Il devait déjà sortir le mois dernier.',dict(j='throat tight, hiding his pain, looking away')],
 ['gros','moi',T,'Qui le garde ?',dict(j='soft, already knowing')],
 ['gros','sacha',SA,'Vasseur. Tant que le petit est dedans, moi, je me tais. Voilà pourquoi je me tais.',dict(j='ashamed, furious, whispering')],
 ['epaule','sacha',SA,'Son avocat a un papier qui prouve qu’il a rien fait. Il le garde dans son bureau. Il a trop peur pour le sortir.',dict(j='bitter, urgent')]]),
'c3b':dict(ou='cafe',h=21,mus='infiltration',gens={'keller':[1.0,1.8,'moi'],'moi':[-5.0,2.0,'keller']},autos=[['golf',5.8,5.8,90,'23272e']],plans=[
 ['haut','keller','','',dict(d=2.8,va={'moi':[-.9,2.0]})],
 ['gros','keller',KE,'Keller. Police. Gardez vos mains où je les vois, et donnez-moi ce papier.',dict(j='dry, quick, professional')],
 ['gros','moi',T,'Vous allez en faire quoi ?',dict(j='wary, calm')],
 ['epaule','keller',KE,'Mon métier. Un gamin est en prison pour rien, il sort demain. Ne me remerciez pas, ce n’est pas pour vous.',dict(j='cold, reading, then quietly angry at the injustice')],
 ['gros','keller',KE,'… Vous lui ressemblez. C’est pénible.',dict(j='caught off guard, softer, annoyed at herself')],
 ['gros','moi',T,'Vous connaissiez mon père ?',dict(j='surprised, low')],
 ['gros','keller',KE,'Non. J’avais rendez-vous avec lui. Au col, à trois heures du matin. Il n’est jamais arrivé en haut.',dict(j='slow, heavy, a regret she never told anyone')],
 ['large','keller',KE,'Il devait m’apporter quelque chose. Quelqu’un l’a su. Bonne nuit.',dict(j='closing up again, leaving, tense',va={'keller':[5.0,2.6]})]]),
'c4a':dict(ou='sommet',h=6.2,mus='planque',gens={'sacha':[1.0,3.0,'moi'],'moi':[-1.0,3.0,'sacha']},plans=[
 ['haut','sacha','','',dict(d=3.4)],
 ['gros','sacha',SA,'Le petit est rentré. Il a mangé quatre assiettes. Ma mère pleurait dans la cuisine, pour pas qu’on la voie.',dict(j='deeply moved, smiling, quiet')],
 ['gros','sacha',SA,'C’est là, en bas. Le troisième virage. Je viens, des fois.',dict(j='sombre, pointing down, guilty')],
 ['gros','moi',T,'Dis-moi.',dict(j='barely a whisper')],
 ['epaule','sacha',SA,'À minuit et demi, Madame Sorel m’a téléphoné. Elle a dit : cette nuit, Aldo ne rentrera pas. Préparez-vous.',dict(j='slow confession, each word costs him')],
 ['gros','sacha',SA,'J’ai tourné en rond longtemps. Et puis j’ai appelé le Borgne. Pour partager. J’avais le numéro de ton père, là, dans la main.',dict(j='disgusted with himself, voice shaking',an={'sacha':'honte'})],
 ['gros','moi',T,'Et tu l’as pas appelé.',dict(j='flat, hurt')],
 ['epaule','sacha',SA,'Non. Je me suis dit : si je parle, Ilan ne sort plus. Et après… après, j’ai pris ses rues. C’était facile. Trop facile.',dict(j='honest, broken, looking straight')],
 ['large','sacha',SA,'Fais ce que t’as à faire. Ici, y a pas de témoin.',dict(j='resigned, calm, offering himself')]]),
'c4b':dict(ou='sommet',h=6.5,mus='planque',gens={'sacha':[1.0,3.0,'moi'],'moi':[-1.0,3.0,'sacha']},plans=[
 ['gros','sacha',SA,'Ensemble… T’es malade. Tu sais que mes cousins vont vouloir t’inviter à tous les mariages ?',dict(j='stunned, then laughing through tears',si='sacha_la')],
 ['gros','sacha',SA,'Tes rues. D’accord. Je les rends. Mais tu viendras le dire toi-même aux petits qui vivent dessus.',dict(j='hard, wounded, dignified',si='sacha_part')],
 ['epaule','sacha',SA,'Tiens. Il me l’avait donnée la semaine d’avant. Je devais te l’apporter en prison. J’ai pas eu le courage.',dict(j='ashamed, gentle',an={'sacha':'donne'})],
 ['gros','moi',T,'Une cassette.',dict(j='whispering, emotion held back')],
 ['loin','moi','','',dict(d=4.0)]]),
'c4c':dict(ou='chez',h=22,mus='planque',gens={'moi':[1.4,3.0,10]},autos=[['twingo2',-4.4,5.6,90,'']],plans=[
 ['large','moi',A,'Alors c’est Sacha qui te l’a donnée. Je l’ai sorti d’une cave quand il avait douze ans. Il volait des yaourts.',dict(j='fond, chuckling softly')],
 ['gros','moi',A,'Écoute. Je suis fatigué. Trente ans que je tiens cette ville, et toi t’es en cage. C’est pas un échange, ça. C’est une arnaque.',dict(j='weary, bitter, tender')],
 ['dos','moi',A,'J’ai rencontré une dame. De la police, oui, rigole pas. Je lui donne mes papiers… et elle, elle te fait sortir.',dict(j='half embarrassed, hopeful, confiding')],
 ['gros','moi',A,'Tu vas me dire, ça se fait pas. Ben non. Mais t’avoir à table le dimanche… ça, ça se fait.',dict(j='very tender, smiling, moved')],
 ['gros','moi',T,'C’était pour moi… Il montait là-haut pour moi.',dict(j='stunned, voice breaking, to oneself')]]),
# ═════════════ ACTE 4 : LES NUITS
'd1a':dict(ou='tailleur',h=18,mus='planque',habits={'falco':'#0.0.0.0~noir.0.0~costume.0.0~derby.0.0~-~-~0'},gens={'pixel':[.9,1.8,'moi'],'falco':[2.6,2.0,'pixel'],'moi':[-1.0,2.1,'pixel']},plans=[
 ['bas','falco',FA,'Ça gratte. Ça serre. Et je peux plus lever les bras.',dict(j='miserable, squeezed in a suit, comic')],
 ['gros','pixel',P,'T’as pas besoin de lever les bras, Falco. Tu restes dans la voiture.',dict(j='amused, patient')],
 ['gros','falco',FA,'Alors pourquoi je suis en costume ?!',dict(j='outraged, sincere')],
 ['epaule','pixel',P,'Bon. Madame Sorel. Elle dit « vous » à tout le monde, et elle tutoie que les morts. Elle t’attend au casino. Tu l’écoutes, et tu signes rien.',dict(j='teasing then serious, giving advice')],
 ['gros','moi',T,'Elle a appelé Sacha à minuit et demi. Elle savait.',dict(j='cold, closed')],
 ['gros','pixel',P,'Je sais. Mais elle… elle l’aimait, ton père. Vas-y doucement.',dict(j='soft, a secret slipping out')]]),
'd1b':dict(ou='casino',h=22,mus='infiltration',gens={'sorel':[1.0,1.9,'moi'],'moi':[-5.6,2.3,'sorel']},autos=[['classeg',6.4,5.8,90,'14161a']],plans=[
 ['haut','sorel','','',dict(d=3.0,va={'moi':[-.9,2.1]})],
 ['gros','sorel',SO,'Ne dites rien. Vous avez ses mains. Il ne savait pas quoi en faire non plus.',dict(j='soft, slow, caught by a memory')],
 ['gros','moi',T,'Minuit et demi, Madame Sorel. Vous saviez.',dict(j='firm, quiet accusation')],
 ['epaule','sorel',SO,'Oui. Et un jour, je vous dirai tout. Mais on ne m’interroge pas sur un trottoir.',dict(j='calm, elegant, hiding fear')],
 ['gros','sorel',SO,'Quelqu’un me vole. Mon comptable, je crois. Il sort dans un instant, dans la voiture grise. Dites-moi où il va… et nous parlerons.',dict(j='confiding, precise, ironic')]]),
'd1c':dict(ou='c_resto',h=23,mus='siege',gens={'vasseur':[1.6,1.6,'comptable'],'comptable':[3.2,1.9,'vasseur'],'moi':[-8.0,3.4,'vasseur']},autos=[['evoque',7.0,5.8,90,'5a5d62']],plans=[
 ['loin','vasseur',CO,'Elle se doute de quelque chose, monsieur le commissaire ! Elle a demandé les carnets !',dict(j='whispering, terrified, too fast',an={'vasseur':'fume'})],
 ['gros','vasseur',VA,'Respirez, mon ami. Une femme qui se doute, ce n’est rien. C’est une femme qui parle qui m’ennuie.',dict(j='smooth, paternal, menacing calm',an={'vasseur':'fume'})],
 ['gros','vasseur',VA,'Vendredi, je suis nommé préfet. Après vendredi, plus personne ne posera de questions sur une vieille voiture.',dict(j='satisfied, savouring, slow',an={'vasseur':'fume'})],
 ['gros','comptable',CO,'Et l’enfant du Vieux ? On dit que les quais… que les cités…',dict(j='stammering, scared')],
 ['gros','vasseur',VA,'Un deuil, ça fait faire des bêtises. J’ai une cellule qui attend.',dict(j='soft little laugh, cruel',an={'vasseur':'fume'})],
 ['gros','moi','','',dict(d=2.6)],
 ['gros','moi',T,'Le cigare…',dict(j='breathing out, whispering, frozen with rage')]]),
'd2a':dict(ou='velvet',h=23,mus='percee',gens={'sorel':[1.0,1.9,'moi'],'moi':[-.9,2.1,'sorel']},plans=[
 ['large','sorel',SO,'Avec Vasseur. Chez moi, avec mes chiffres, à mes frais. C’est presque élégant.',dict(j='icy, humiliated, ironic')],
 ['gros','moi',T,'C’est à lui que vous donnez les cigares.',dict(j='low, certain')],
 ['epaule','sorel',SO,'Une boîte par mois, depuis dix ans. C’était le prix, pour que mes portes restent ouvertes.',dict(j='tired honesty, ashamed')],
 ['gros','sorel',SO,'Mon comptable part cette nuit, avec mes carnets, dans ma propre voiture. Ses amis la gardent devant le Néon.',dict(j='controlled anger, urgent')],
 ['gros','sorel',SO,'Ramenez-la. Et tâchez de ne pas tacher les sièges.',dict(j='dry, elegant humour')]]),
'd2b':dict(ou='casino',h=1,mus='planque',gens={'sorel':[1.0,1.9,'moi'],'moi':[-.9,2.1,'sorel']},autos=[['classeg',5.8,5.8,90,'14161a']],plans=[
 ['gros','sorel',SO,'Tout y est. Merci. Je ne dis pas ce mot souvent… c’est une maladie, dans cette ville.',dict(j='relieved, moved, self-mocking')],
 ['epaule','sorel',SO,'Regardez. Deux billets de bateau, pour le vingt-six. Aldo et moi.',dict(j='very soft, showing something precious',an={'sorel':'donne'})],
 ['gros','moi',T,'Il m’en a jamais parlé.',dict(j='taken aback, quiet')],
 ['gros','sorel',SO,'Il voulait d’abord que vous sortiez. Il disait : je ne pars pas sans dire au revoir. Il ne savait pas partir, Aldo.',dict(j='melancholic smile, close to tears, elegant')],
 ['gros','sorel',SO,'Dans les carnets, il y a un numéro de coffre, à la Maison Delorme. Un coffre à Vasseur. Vous savez ouvrir les coffres, n’est-ce pas ?',dict(j='pulling herself together, conspiratorial')]]),
'd3a':dict(ou='c_hotel',h=20,mus='planque',gens={'sorel':[1.0,1.9,'moi'],'falco':[3.0,2.4,'sorel'],'moi':[-.9,2.1,'sorel']},plans=[
 ['bas','sorel',SO,'La Maison Delorme. On y sert du thé, et l’on n’y prononce jamais un chiffre. C’est vulgaire.',dict(j='amused, describing, refined')],
 ['gros','falco',FA,'Moi, je dis rien, mais j’ai remis le costume, hein. Il gratte toujours.',dict(j='whispering aside, comic complaint')],
 ['epaule','sorel',SO,'Un policier qui loue un coffre chez les riches… c’est qu’il a peur de ce qu’il y met.',dict(j='thoughtful, sharp')],
 ['gros','moi',T,'On va voir de quoi il a peur.',dict(j='calm, resolute')]]),
'd3b':dict(ou='planque',h=3,mus='infiltration',gens={'pixel':[.4,1.9,'moi'],'falco':[2.2,2.3,'moi'],'moi':[-1.4,2.5,'pixel']},plans=[
 ['bas','falco',FA,'De l’argent, des montres… et un magnéto. Un flic qui garde un magnéto au coffre, moi ça me plaît pas.',dict(j='out of breath, suspicious')],
 ['gros','pixel',P,'Une écoute téléphonique. Datée… de la veille de l’accident. J’appuie ?',dict(j='professional, then hesitant')],
 ['large','pixel',P,'« Madame Keller ? Il sera au col, à trois heures. Il viendra seul, avec les papiers. »',dict(j='a recorded phone call, younger tone, lowered voice, secretive, businesslike')],
 ['gros','falco',FA,'Mais… c’est ta voix, ça.',dict(j='stunned, barely audible')],
 ['gros','pixel',P,'Oui.',dict(j='devastated, almost no sound',an={'pixel':'honte'})],
 ['gros','moi','','',dict(d=3.0)]]),
'd4a':dict(ou='casino',h=0.5,mus='siege',gens={'sorel':[1.0,1.9,'moi'],'moi':[-.9,2.1,'sorel']},plans=[
 ['gros','sorel',SO,'Minuit et demi. C’est l’heure. Asseyons-nous dans la vérité, puisqu’il le faut.',dict(j='grave, slow, elegant, afraid')],
 ['epaule','sorel',SO,'Ce soir-là, Vasseur dînait à ma table. Il a allumé son cigare, il a regardé sa montre, et il a dit : avant le jour, Hélène, vous serez riche.',dict(j='reliving it, cold horror, quiet')],
 ['gros','moi',T,'Et vous avez appelé Sacha.',dict(j='hard')],
 ['gros','sorel',SO,'D’abord, j’ai appelé Aldo. J’ai fait les quatre premiers chiffres… et j’ai pensé à mes maisons, à mes dettes, à ma peur. Et j’ai raccroché.',dict(j='breaking, whispering, tears in the voice',an={'sorel':'honte'})],
 ['gros','sorel',SO,'Il manquait six chiffres. J’y pense toutes les nuits. Six chiffres, et nous étions sur ce bateau.',dict(j='devastated, very quiet')],
 ['epaule','sorel',SO,'Voilà. Vous savez tout. Que voulez-vous de moi ?',dict(j='empty, dignified')]]),
'd4b':dict(ou='casino',h=0.8,mus='planque',gens={'sorel':[1.0,1.9,'moi'],'moi':[-.9,2.1,'sorel']},plans=[
 ['gros','sorel',SO,'Devant un juge. Moi, qui n’ai jamais témoigné que pour des mariages… Oui. Je le dirai. Je lui dois bien six chiffres.',dict(j='trembling, then brave, a fragile smile',si='sorel_la')],
 ['gros','sorel',SO,'Alors c’est fini, les nuits. Je prendrai le bateau toute seule. Il reste un billet, n’est-ce pas ?',dict(j='hurt, very dignified, soft',si='sorel_part')],
 ['epaule','sorel',SO,'Prenez ceci. Il me l’a confiée pour vous. Je l’ai écoutée, pardonnez-moi… j’avais besoin de sa voix.',dict(j='ashamed, tender',an={'sorel':'donne'})],
 ['large','sorel',SO,'Partez par-derrière. Vasseur sait que vous êtes là. Il sait toujours.',dict(j='suddenly tense, whispering')]]),
'd4c':dict(ou='planque',h=3,mus='planque',gens={'pixel':[.6,1.9,'moi'],'moi':[-1.2,2.3,'pixel']},plans=[
 ['large','pixel','','',dict(d=2.4,an={'pixel':'honte'})],
 ['gros','pixel',P,'Il m’avait dit de prendre une cabine. De jamais appeler d’ici. Il pleuvait, j’étais fatiguée… j’ai appelé d’ici.',dict(j='crying quietly, guilty, halting')],
 ['gros','pixel',P,'Je t’ai dit que je lui avais menti une fois. C’est celle-là. Il m’a demandé : t’as pris la cabine ? J’ai dit oui.',dict(j='voice breaking, the worst confession of her life')],
 ['epaule','moi',T,'C’est pas toi qui as coupé les freins.',dict(j='gentle, steady')],
 ['gros','pixel',P,'Si tu veux que je parte, je pars.',dict(j='tiny voice, scared of the answer')],
 ['gros','moi',T,'J’ai besoin de toi pour vendredi. Et pour après.',dict(j='warm, simple, affectionate')],
 ['gros','pixel',P,'… D’accord. D’accord. Bon, alors, on l’a, ce salaud ?',dict(j='sniffing, laughing through tears, finding her energy again')]]),
'd4d':dict(ou='chez',h=23,mus='planque',gens={'moi':[1.4,3.0,10]},plans=[
 ['large','moi',A,'Si c’est Hélène qui te donne celle-là… alors tu sais. J’ai jamais su t’en parler. J’avais l’air d’un gamin.',dict(j='shy, amused at himself, in love')],
 ['gros','moi',A,'Je leur en veux pas, tu sais. Aux quatre. Quand on fait peur aux gens pendant trente ans, faut pas s’étonner qu’ils se taisent.',dict(j='wise, slow, without anger')],
 ['dos','moi',A,'S’ils se taisent un jour… c’est moi qui leur ai appris.',dict(j='regretful, very low')],
 ['gros','moi',A,'Toi, essaie autre chose. Je sais pas quoi. Mais essaie.',dict(j='tender, hopeful, tired',d=7.5)]]),
# ═════════════ ACTE 5 : LA VILLE
'e1a':dict(ou='c_comptoir',h=15,mus='planque',gens={'fennec':[1.0,1.8,'moi'],'moi':[-5.0,2.1,'fennec']},plans=[
 ['haut','fennec','','',dict(d=2.8,va={'moi':[-.9,2.1]})],
 ['epaule','fennec',FE,'Huit ans dans la même cellule, et tu m’as jamais demandé pourquoi on m’avait mis avec toi.',dict(j='nervous, ashamed, trying to smile')],
 ['gros','moi',T,'Je te le demande.',dict(j='very calm, dangerous')],
 ['gros','fennec',FE,'Vasseur. Dix paquets de cigarettes par semaine, et il fallait que je raconte. Ce que tu disais. Ce que t’écrivait ton père.',dict(j='miserable, halting, sniffing',an={'fennec':'honte'})],
 ['gros','fennec',FE,'Je disais rien d’important ! Que tu ronflais, que tu lisais… Et puis un jour, j’ai dit : son père lui écrit qu’il va le sortir de là.',dict(j='pleading, then crushed')],
 ['gros','fennec',FE,'T’as été là quand je suis sorti. Je peux plus dormir, avec ça. Je vais le dire. À qui tu veux.',dict(j='grateful, determined, trembling',si='fennec_ami')],
 ['gros','fennec',FE,'Je te demande pas de me pardonner. Je vais le dire, c’est tout. À qui tu veux.',dict(j='sad, humble, determined',si='fennec_non')],
 ['large','fennec',FE,'Par contre, heu… y a une voiture de police, là. Depuis tout à l’heure.',dict(j='small scared voice, comic timing')]]),
'e1b':dict(ou='port',h=18,mus='planque',gens={'fennec':[1.0,2.2,'moi'],'moi':[-.9,2.3,'fennec']},plans=[
 ['bas','fennec',FE,'Oh là là… J’ai cru que j’allais vomir. Tu conduis toujours comme ça ?',dict(j='out of breath, shaky, half laughing')],
 ['gros','moi',T,'Reste là. Y a une péniche, un lit, et à manger. Tu bouges pas avant vendredi.',dict(j='firm, protective')],
 ['gros','fennec',FE,'Un lit… Avec une fenêtre ?',dict(j='hopeful, childlike')],
 ['gros','moi',T,'Deux.',dict(j='dry, kind')],
 ['epaule','fennec',FE,'Deux fenêtres… Ben dis donc.',dict(j='moved to tears, whispering, wonder')]]),
'e2a':dict(ou='c_tel',h=12,mus='percee',gens={'lina':[1.0,1.8,'moi'],'moi':[-.9,2.1,'lina']},plans=[
 ['bas','lina',LI,'C’est vous ? C’est vraiment vous ! Lina, La Gazette de Valmère. Deux ans que j’écris sur Vasseur, et deux ans qu’on me coupe l’article.',dict(j='excited, fast, shaking with energy')],
 ['gros','lina',LI,'J’ai des gens qui parlent. Une dame du casino, un ancien détenu… Mais sans preuve, demain, je suis au chômage.',dict(j='frustrated, sincere, breathless')],
 ['gros','moi',T,'Quel genre de preuve ?',dict(j='practical')],
 ['epaule','lina',LI,'Le premier rapport sur l’accident. Celui qui a disparu. L’expert m’a dit : Vasseur l’a mis dans son coffre de voiture, devant moi.',dict(j='lowering her voice, thrilled, conspiratorial')],
 ['gros','lina',LI,'Il est à l’hôtel Terminus. Une Porsche noire, garée devant. Moi, j’ai rien dit, hein.',dict(j='mischievous, innocent tone')]]),
'e2b':dict(ou='garage',h=23,mus='infiltration',gens={'falco':[.8,1.8,'moi'],'lina':[2.6,2.3,'falco'],'moi':[-1.2,2.3,'falco']},autos=[['911',-6.0,6.4,90,'101114']],plans=[
 ['bas','falco',FA,'Sous la roue de secours. Un sac de la police. Scellé, daté, signé. Il l’a gardé ! Il l’a gardé, cet imbécile !',dict(j='incredulous, excited, rummaging')],
 ['gros','lina',LI,'« Canalisation de frein coupée à la pince. Acte volontaire. » Oh mon Dieu. C’est écrit. C’est écrit noir sur blanc.',dict(j='reading, voice trembling with emotion')],
 ['gros','falco',FA,'Ils étaient neufs. Je te l’avais dit. Ils étaient neufs… C’était pas moi.',dict(j='breaking down, crying with relief',an={'falco':'honte'})],
 ['epaule','moi',T,'C’était pas toi, Falco. Ça a jamais été toi.',dict(j='very gentle, firm')],
 ['gros','lina',LI,'Pourquoi il ne l’a pas brûlé ?',dict(j='puzzled, whispering')],
 ['gros','falco',FA,'Un flic, ça jette jamais une preuve. Ça la range.',dict(j='sniffing, bitter wisdom')]]),
'e3a':dict(ou='c_pain',h=6,mus='infiltration',gens={'keller':[1.0,1.8,'moi'],'moi':[-5.0,2.1,'keller']},autos=[['golf',5.8,5.8,90,'23272e']],plans=[
 ['haut','keller','','',dict(d=2.8,va={'moi':[-.9,2.1]})],
 ['gros','keller',KE,'Un rapport, un détenu, une journaliste. C’est bien. Ce n’est pas assez. Il manque le pourquoi.',dict(j='tired, sharp, counting quickly')],
 ['epaule','keller',KE,'Ce que votre père m’apportait, ce n’était que des copies. Les vrais papiers sont à la Banque Centrale. Coffre quatre-vingt-quatorze.',dict(j='low, precise, intense')],
 ['gros','keller',KE,'Aucun juge ne me laissera l’ouvrir avant vendredi. Et il faut une clef. Une petite clef plate. Personne ne l’a jamais trouvée.',dict(j='frustrated, resigned')],
 ['gros','moi',T,'… À la prison. Ils m’ont rendu une montre, trois cents euros, et des clefs.',dict(j='slowly realising, almost laughing')],
 ['gros','moi',T,'Je croyais que c’était celle de la cave.',dict(j='stunned, whispering')],
 ['gros','keller',KE,'Vous l’avez dans la poche depuis le premier jour ?',dict(j='incredulous, first crack of a smile')],
 ['large','keller',KE,'Je suis de la police. Je ne vous ai donc rien demandé. Mais si ces papiers arrivaient sur mon bureau…',dict(j='careful, meaningful, looking away')]]),
'e4a':dict(ou='planque',h=22,mus='siege',gens={'moi':[-.65,2.2,'pixel'],'pixel':[.6,1.0,'moi'],'falco':[2.2,1.5,'moi'],'tarek':[-1.6,1.3,'moi'],'borgne':[3.7,2.3,'moi','borgne_la'],'sacha':[-3.2,2.2,'moi','sacha_la']},plans=[
 ['groupe','pixel',P,'La Banque Centrale de Valmère. Alors, non, personne l’a jamais fait. Oui, c’est de la folie. Voilà, c’est dit, on passe à la suite.',dict(j='nervous, funny, rallying the team',d=7.5)],
 ['gros','tarek',TA,'Moi, cette fois, je sais conduire. Falco m’a appris. Enfin… j’ai calé que deux fois.',dict(j='proud, nervous')],
 ['gros','borgne',BO,'J’ai toujours ma chaise, et un œil qui marche. Ça suffit pour tenir une porte.',dict(j='gruff, calm, loyal',si='borgne_la')],
 ['gros','sacha',SA,'La moitié des vigiles ont grandi en bas de chez moi. Ils vont avoir très sommeil, ce soir.',dict(j='charming, mischievous',si='sacha_la')],
 ['gros','falco',FA,'Je l’ai pas conduit, ce soir-là. Toi, je te conduis. Jusqu’au bout.',dict(j='deeply moved, solemn, simple')],
 ['gros','moi',T,'On prend ce qu’on veut. Mais le coffre quatre-vingt-quatorze, c’est moi qui l’ouvre.',dict(j='calm leader, quiet emotion')]]),
'e4b':dict(ou='planque',h=4,mus='planque',gens={'moi':[0,2.4,'pixel'],'pixel':[1.7,1.9,'moi'],'falco':[3.3,2.2,'moi']},plans=[
 ['bas','pixel',P,'Alors ? … Y avait quoi, dedans ?',dict(j='whispering, holding her breath')],
 ['gros','moi',T,'Des papiers. Une photo. Et une cassette.',dict(j='very quiet, moved')],
 ['large','moi',A,'Si t’entends ça, t’as ouvert mon coffre. Alors t’as fait tout le chemin. Assieds-toi, va. T’as bien mérité.',dict(j='proud, warm, tired',d=8.0)],
 ['gros','moi',A,'Tu cherchais un trésor ? Y en a pas. Les cahiers du petit, les loyers, le cœur de la mère de machin… tout est parti là-dedans.',dict(j='chuckling, unashamed, tender')],
 ['gros','falco',A,'Les papiers, c’est trente ans de Vasseur. Et trente ans de moi. Ça le fait tomber, et ça me salit. C’est normal. Faut payer, un jour.',dict(j='grave, honest, at peace')],
 ['dos','moi',A,'Maintenant, y a un fauteuil. Le mien. J’ai passé ma vie à croire qu’il fallait être dedans… Je me suis jamais demandé si on était bien, dehors.',dict(j='thoughtful, regretful, long pauses')],
 ['gros','moi',A,'Moi, j’ai choisi trop tard. Toi, t’as le temps. Allez… Je t’embrasse. Ça tourne encore, là ? Bon. Je t’embrasse quand même.',dict(j='overwhelmed with love, awkward, last words, soft laugh at the end',d=12.0)],
 ['gros','pixel',P,'… Il savait même pas éteindre ce truc.',dict(j='crying and laughing at the same time')]]),
'e5a':dict(ou='sommet',h=5.6,mus='siege',gens={'vasseur':[1.2,3.0,'moi'],'moi':[-6.0,4.2,'vasseur']},autos=[['police',7.0,7.0,60,'']],plans=[
 ['haut','vasseur','','',dict(d=3.6,va={'moi':[-1.0,3.1]},an={'vasseur':'fume'})],
 ['gros','vasseur',VA,'Vous êtes à l’heure. C’est bien. Votre père, lui, avait dix minutes de retard. Dix minutes de plus à vivre, au fond.',dict(j='calm, almost courteous, chilling',an={'vasseur':'fume'})],
 ['gros','moi',T,'Pourquoi ?',dict(j='one word, cold, restrained rage')],
 ['epaule','vasseur',VA,'Parce qu’il allait parler ! Trente ans, lui et moi, nous avons tenu cette ville. Et il voulait tout donner. Pour quoi ? Pour un dimanche en famille.',dict(j='losing his calm, bitter, incomprehension')],
 ['gros','vasseur',VA,'Je l’ai fait moi-même, oui. Avec une pince, et un cigare pour me donner du courage. J’ai gardé ses freins en mémoire… tous les jours.',dict(j='confession slipping out, tired, haunted')],
 ['gros','moi',T,'T’as entendu, Pixel ?',dict(j='quiet, into a phone',an={'moi':'phone'})],
 ['face','moi',P,'Chaque mot. Et Lina aussi. Et Keller aussi. Coucou, commissaire.',dict(j='on the phone, triumphant, sweetly ironic',an={'moi':'phone'})],
 ['gros','vasseur',VA,'… Vous ne redescendrez pas de cette montagne.',dict(j='white rage, whispering')]]),
'e5b':dict(ou='port',h=7.2,mus='planque',gens={'moi':[-.8,2.4,'pixel'],'pixel':[.9,2.4,'moi'],'falco':[3.0,3.0,'moi']},autos=[['twingo2',6.5,6.0,90,'']],plans=[
 ['haut','moi','','',dict(d=3.4)],
 ['gros','pixel',P,'Keller l’a cueilli en bas du col. Il a demandé un avocat, et un cendrier.',dict(j='exhausted, happy, ironic')],
 ['gros','falco',FA,'Trois heures dix. J’ai regardé ma montre quand ils ont fermé la portière. Trois heures dix, pile.',dict(j='very moved, solemn')],
 ['epaule','pixel',P,'Bon. La ville a plus de patron. Ce matin, tout le monde regarde le garage… et attend de voir ce que tu fais.',dict(j='serious, soft')],
 ['gros','pixel',P,'Il a laissé un fauteuil. Et il a laissé une porte. Alors ? Comment ça finit ?',dict(j='tender, open question')]]),
'f_fauteuil':dict(ou='planque',h=21,mus='final',gens={'moi':[0,2.2,0],'pixel':[2.0,1.6,'moi'],'falco':[3.6,2.0,'moi'],'tarek':[-2.0,1.8,'moi']},autos=[['720s',-7.5,6.0,90,'101114']],plans=[
 ['bas','moi','','',dict(d=3.0,an={'moi':'croise'})],
 ['gros','tarek',TA,'Alors, heu… on dit quoi, maintenant ? Patron ? Chef ?',dict(j='shy, impressed, clumsy')],
 ['gros','moi',T,'On dit bonjour. Et merci. À tout le monde. Tous les jours.',dict(j='calm, firm, a lesson learned')],
 ['gros','falco',FA,'Ça, il y avait jamais pensé, le Vieux.',dict(j='deeply touched, smiling')],
 ['dos','moi',P,'La ville est à toi. Fais attention. C’est comme ça qu’il a commencé, lui aussi.',dict(j='warm, a shadow of worry')],
 ['groupe','moi','','',dict(d=6.0)]]),
'f_arreter':dict(ou='port',h=7.5,mus='final',gens={'keller':[1.4,2.2,'moi'],'moi':[-.8,2.4,'keller'],'pixel':[-2.6,3.0,'keller'],'falco':[-4.2,3.2,'keller']},autos=[['twingo2',-6.5,6.0,90,'']],plans=[
 ['gros','moi',T,'Tout est là. Lui, mon père, et moi aussi, sans doute.',dict(j='peaceful, tired',an={'moi':'donne'})],
 ['gros','keller',KE,'… Je n’ai trouvé que les papiers de Vasseur. Le reste était illisible. Il a beaucoup plu, sur ce port.',dict(j='deadpan, a rare kindness')],
 ['epaule','keller',KE,'Votre père a eu son rendez-vous. Avec un peu de retard. Allez-y, avant que je redevienne policière.',dict(j='moved, hiding it behind dryness')],
 ['gros','falco',FA,'Et on va où, comme ça ?',dict(j='cheerful, a little lost')],
 ['gros','moi',T,'Où tu veux. C’est dimanche.',dict(j='light, free, smiling for the first time')],
 ['haut','moi','','',dict(d=6.5)]]),
'f_table':dict(ou='kebab',h=13,mus='final',gens={'sacha':[1.4,1.5,'moi'],'borgne':[2.45,2.0,'moi'],'sorel':[-.9,1.3,'moi'],'pixel':[-1.9,2.0,'moi'],'moi':[.35,2.9,'sacha']},plans=[
 ['groupe','sacha',SA,'Poussez-vous, poussez-vous ! Madame Sorel, chez nous, on mange avec les doigts !',dict(j='joyful, loud, family lunch',d=5.5)],
 ['gros','sorel',SO,'Cher ami, j’ai tenu des maisons où l’on mangeait avec bien pire.',dict(j='delicious irony, amused')],
 ['gros','borgne',BO,'On était cinq, à sa table. Et personne parlait.',dict(j='gruff, thoughtful')],
 ['gros','moi',T,'À celle-là, on parle. Même quand ça fait peur. Surtout quand ça fait peur.',dict(j='quiet authority, warm')],
 ['gros','pixel',P,'Et on téléphone d’une cabine !',dict(j='laughing at herself, tears in her eyes')],
 ['groupe','moi',A,'T’avoir à table, le dimanche… Ça, ça se fait.',dict(j='very tender, distant memory',d=7.0)]]),
}
# une mission : id, acte, n, qui (qui la donne), d (résumé), faut [étapes de Conseils à avoir faites avant], pas [[genre, …]], choix [[texte, dessous, clé, prix]], gain, ouvre (ce qui change après)
# genres : cine scène ; aller lieu mot ; faire étape mot [réponse qu'il faut avoir donnée] ; braquer lieu mot ; donner objet combien [réponse] ; prendre lieu mot secondes objet ; police étoiles mot ; battre bande combien lieu mot ;
#          suivre modèle couleur départ arrivée mot [à qui est la voiture] ; poursuivis bande combien mot ; deposer lieu mot ; chrono secondes lieu mot ; voler modèle couleur lieu mot ; livrer lieu mot ; banque mot ; choix ; fins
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
# ═════ acte 2 : les quais
dict(id='b1',acte=2,n='Le carton d’invitation',qui='pixel',d='Le Borgne t’invite à un enterrement. Le tien.',faut=['portable'],gain=6000,ouvre='Tu sais ce qui passe par le port : ton nom monte dans la zone industrielle',pas=[
 ['aller','cafe','Rejoins Pixel et Falco au Café du Marché'],['cine','b1a'],['prendre','port','Trouve le registre aux docks','Prendre le registre',6],['poursuivis','loups',2,'Ils t’ont vu : sème-les'],['aller','planque','Rapporte le registre au QG'],['cine','b1b']]),
dict(id='b2',acte=2,n='Le camion blanc',qui='falco',d='Falco a repéré un camion des Loups. Il mène tout droit à leur réserve.',faut=[],gain=8000,ouvre='Tu connais leur entrepôt, et tu as le camion',pas=[
 ['aller','bar','Retrouve Falco devant le bar Le Zinc'],['cine','b2a'],['suivre','traiteur','e6e6e2','bar','r_loups','Suis le camion des Loups : ni trop près, ni trop loin','Le camion des Loups'],['battre','loups',3,'r_loups','Le chauffeur n’est pas seul : règle ça'],['cine','b2b']]),
dict(id='b3',acte=2,n='L’entrepôt',qui='pixel',d='Tout ce que les Loups possèdent est derrière une seule grille.',faut=['decodeur'],gain=10000,ouvre='Les Loups n’ont plus de réserves',pas=[
 ['aller','planque','Prépare le coup avec Pixel, devant le QG'],['cine','b3a'],['braquer','r_loups','Braque l’entrepôt des Loups : plan des coups, au QG'],['aller','planque','Rentre au QG'],['cine','b3b'],['choix']],
 choix=[['Non. C’est à lui. Je la lui rends','Le Borgne ne l’oubliera pas','a',0],['On l’écoute. Je veux savoir','Puis tu la lui rendras','b',0]]),
dict(id='b4',acte=2,n='L’enterrement',qui='borgne',d='Six heures du matin, sur les quais. Le Borgne t’attend debout.',faut=[],gain=30000,ouvre='Les quais sont à toi, et les Loups ne t’attaquent plus',pas=[
 ['aller','port','Va aux docks : le Borgne t’attend'],['cine','b4a'],['battre','loups',5,'port','Bats le Borgne et ses hommes'],['cine','b4b'],['choix'],['cine','b4c']],
 choix=[['Reste sur les quais. Avec moi','Il garde tes affaires, et il sera là pour la fin','a',0],['Prends un train, ce soir','2 000 € pour recommencer ailleurs','b',2000]]),
# ═════ acte 3 : les cités
dict(id='c1',acte=3,n='Le roi des cités',qui='sacha',d='Sacha a appelé le Borgne une heure avant l’accident. Il te reçoit, à sa table.',faut=['nom1'],gain=12000,ouvre='Sacha accepte de te parler',pas=[
 ['aller','kebab','Va voir Sacha à l’Istanbul Grill'],['cine','c1a'],['chrono',130,'hopital','Vite ! La mère de Tarek est à l’arrière : fonce à l’hôpital'],['cine','c1b']]),
dict(id='c2',acte=3,n='Le cahier du prêteur',qui='sacha',d='Cent quarante familles doivent de l’argent au Crédit du Pont. Tout est dans un cahier.',faut=['nom2'],gain=15000,ouvre='Toute la cité parle de toi',pas=[
 ['aller','c_sport','Sacha t’attend devant le Titan Gym'],['cine','c2a'],['braquer','preteur','Braque le Crédit du Pont : plan des coups, au QG'],['aller','kebab','Ramène le cahier à Sacha'],['cine','c2b'],['choix']],
 choix=[['Donne-moi ton briquet','Plus personne ne doit rien. Tous les quartiers de Sacha t’écoutent','a',0],['Je le garde. Ça vaut de l’argent','25 000 €, et la cité s’en souviendra','b',-25000]]),
dict(id='c3',acte=3,n='Le petit frère',qui='sacha',d='Ilan a dix-sept ans. Il est en prison pour que son frère se taise.',faut=[],gain=10000,ouvre='Keller sait qui tu es, et son dossier sur toi recule',pas=[
 ['aller','geole','Rejoins Sacha devant la prison'],['cine','c3a'],['prendre','avocat','Trouve le papier chez Maître Ferrand','Fouiller le bureau',7],['police',3,'L’alarme ! Sème la police'],['aller','cafe','Une certaine Keller veut ce papier : va au Café du Marché'],['cine','c3b']]),
dict(id='c4',acte=3,n='Le troisième virage',qui='sacha',d='Là-haut, sur la route où ton père est mort, Sacha va tout dire.',faut=[],gain=40000,ouvre='Les cités et la Rive sud te sont acquises',pas=[
 ['aller','sommet','Monte au sommet du col : Sacha t’attend'],['cine','c4a'],['choix'],['cine','c4b'],['aller','chez','Rentre écouter la cassette'],['cine','c4c']],
 choix=[['On continue ensemble. Garde tes cités','La paix avec la Fratrie, contre un peu d’argent chaque matin','a',0],['Rends-moi les rues de mon père','Elles te reviennent, mais la Fratrie t’en voudra','b',0]]),
# ═════ acte 4 : les nuits
dict(id='d1',acte=4,n='Tenue correcte exigée',qui='sorel',d='Madame Sorel reçoit au casino. Elle savait tout, à minuit et demi.',faut=['entreprise'],gain=15000,ouvre='Madame Sorel t’ouvre ses portes',pas=[
 ['aller','tailleur','Retrouve Pixel et Falco chez Lison, le tailleur'],['cine','d1a'],['aller','casino','Va au casino : Madame Sorel t’attend'],['cine','d1b'],['suivre','evoque','5a5d62','casino','c_resto','Suis le comptable : ni trop près, ni trop loin','La voiture du comptable'],['cine','d1c']]),
dict(id='d2',acte=4,n='Les carnets',qui='sorel',d='Le comptable s’enfuit cette nuit avec tous les secrets de Madame Sorel.',faut=[],gain=25000,ouvre='On te connaît dans le quartier de la nuit',pas=[
 ['aller','velvet','Retrouve Madame Sorel devant le Velvet'],['cine','d2a'],['battre','cercle',4,'neon','Écarte les hommes du comptable'],['voler','classeg','14161a','neon','Prends la Mercedes et les carnets'],['poursuivis','cercle',2,'Ils te suivent : sème-les'],['livrer','casino','Ramène la voiture au casino'],['cine','d2b']]),
dict(id='d3',acte=4,n='Le coffre du commissaire',qui='sorel',d='Vasseur cache quelque chose dans la banque la plus discrète de la ville.',faut=['nom3'],gain=20000,ouvre='Tu tiens la première preuve contre Vasseur',pas=[
 ['aller','c_hotel','Madame Sorel t’attend à l’Hôtel Terminus'],['cine','d3a'],['braquer','delorme','Braque la Maison Delorme : plan des coups, au QG'],['aller','planque','Rentre au QG'],['cine','d3b']]),
dict(id='d4',acte=4,n='Minuit et demi',qui='sorel',d='Madame Sorel est prête à tout dire. Pixel, elle, ne répond plus.',faut=[],gain=60000,ouvre='Les nuits de Valmère sont de ton côté',pas=[
 ['aller','casino','Va voir Madame Sorel au casino'],['cine','d4a'],['choix'],['cine','d4b'],['police',4,'Les hommes de Vasseur : disparais'],['aller','planque','Pixel est au QG. Va la voir'],['cine','d4c'],['aller','chez','Rentre écouter la cassette'],['cine','d4d']],
 choix=[['Gardez vos nuits. Mais vous direz tout à un juge','La paix avec le Cercle, et un témoin','a',0],['Les nuits sont à moi, maintenant','Ses quartiers à portée, et le Cercle contre toi','b',0]]),
# ═════ acte 5 : la ville
dict(id='e1',acte=5,n='Celui d’à côté',qui='fennec',d='Ton ancien compagnon de cellule a quelque chose à avouer.',faut=[],gain=20000,ouvre='Un témoin est à l’abri',pas=[
 ['aller','c_comptoir','Fennec t’attend au Comptoir'],['cine','e1a'],['police',3,'C’est Fennec qu’ils veulent : sème-les'],['deposer','port','Cache Fennec aux docks'],['cine','e1b']]),
dict(id='e2',acte=5,n='La Porsche noire',qui='lina',d='Le vrai rapport sur l’accident dort dans la voiture de Vasseur.',faut=[],gain=30000,ouvre='La preuve des freins coupés',pas=[
 ['aller','c_tel','Une journaliste, Lina, t’attend devant Mobilis'],['cine','e2a'],['voler','911','101114','c_hotel','Vole la Porsche de Vasseur'],['police',4,'Toute la police te cherche : sème-la'],['livrer','garage','Amène la Porsche chez Mirko'],['cine','e2b']]),
dict(id='e3',acte=5,n='La petite clef plate',qui='keller',d='Il manque le pourquoi. Il est dans un coffre, à la Banque Centrale.',faut=[],gain=20000,ouvre='Tu as la clef du coffre de ton père',pas=[
 ['aller','c_pain','Keller t’attend devant la boulangerie Maison Levain'],['cine','e3a'],['choix']],
 choix=[['Ils arriveront sur votre bureau','Keller enquête deux fois moins sur toi','a',0],['C’est moi qui déciderai','Elle ne dit rien, mais elle note','b',0]]),
dict(id='e4',acte=5,n='Le coffre quatre-vingt-quatorze',qui='pixel',d='La Banque Centrale de Valmère. Tout le monde est là.',faut=['bijou','nom4'],gain=0,ouvre='Les papiers de ton père',pas=[
 ['aller','planque','Réunis tout le monde devant le QG'],['cine','e4a'],['braquer','banque','Braque la Banque Centrale : plan des coups, au QG'],['aller','planque','Rentre au QG'],['cine','e4b']]),
dict(id='e5',acte=5,n='L’aube',qui='vasseur',d='Vasseur veut les papiers. Il t’attend là où tout s’est joué.',faut=[],gain=250000,ouvre='Valmère',pas=[
 ['aller','sommet','Monte au sommet du col : Vasseur t’attend'],['cine','e5a'],['police',4,'Il a appelé tout le monde : redescends en vie'],['aller','port','Rejoins Pixel et Falco au port'],['cine','e5b'],['fins']]),
]
# une fin : clé, ce qu'on choisit, dessous, condition (Cinema.vrai), son nom, la phrase d'après
F=[['fauteuil','Je prends son fauteuil','Valmère est à toi. Tes quartiers rapportent le double','','Le fauteuil','Tu dis bonjour, et merci. Tous les jours.'],
 ['arreter','On donne tout à Keller','Vasseur paie, et la police oublie ton nom','','Dimanche','Trois semaines plus tard, la Twingo est revenue. La mer, ça va un temps.'],
 ['table','On refait une table, tous ensemble','Le Borgne, Sacha, Madame Sorel : la paix avec tout le monde','tous','La table','Cinq chaises, et cette fois, tout le monde parle.']]

if __name__=='__main__':
    for m in M:
        for p in m['pas']: assert p[0]!='cine' or p[1] in S,p
    for f in F: assert 'f_'+f[0] in S,f
    for k,s in S.items():
        for p in s['plans']: assert p[0] in ('large','gros','epaule','haut','dos','face','loin','bas','groupe') and p[1] in s['gens'] and (not p[3] or p[4].get('j')),(k,p)
    json.dump({'film':FILM,'scenes':S,'missions':M,'fins':F},open('godot/data/scenes.json','w'),ensure_ascii=False,indent=0); print(len(S),'scènes,',len(M),'missions,',sum(1 for s in S.values() for p in s['plans'] if p[3])+sum(1 for f in FILM if f[2]),'répliques')
