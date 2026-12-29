#!/usr/bin/env python3
# Voix du jeu : Supertonic 3 (Supertone, code MIT, modèle OpenRAIL-M) avec sherpa-onnx ; chaque phrase est réécoutée par Parakeet v3 (CC BY 4.0), on garde la meilleure prise.
# Lit tous les textes dits dans godot/scripts → godot/assets/voix/<empreinte>.ogg. Usage : python3 tools/art/voix.py [k n] (part k sur n) ; --tout refait tout ; --controle réécoute tout
# Modèles (non versionnés) dans tools/voix/modeles : supertonic-3 et parakeet-v3 (github.com/k2-fsa/sherpa-onnx, versions tts-models et asr-models).
import re,sys,os,json,hashlib,subprocess,struct,difflib,unicodedata; sys.path.insert(0,'tools/voix/modeles/lib'); import numpy as np, sherpa_onnx as so
from scipy.signal import butter,sosfilt
D='tools/voix/modeles/supertonic-3/'; A='tools/voix/modeles/parakeet-v3/'
# les 10 voix de base : 0 à 4 femmes (2 et 4 plus graves), 5 à 9 hommes (6 et 9 graves). qui : mélange de voix, vitesse, radio
R={'Commissaire Varga':({2:.75,4:.25},1.02,.5),'Pixel':({3:.8,0:.2},1.10,.3),'Velours':({4:1},.98,0),'Odette':({2:.45,1:.55},.93,.4),'Le Balcon':({1:.8,3:.2},1.10,1),'Radio':({0:1},1.10,1),
 'Le Metteur en scène':({5:.6,7:.4},1.02,0),'moi':({5:.5,7:.5},1.10,0),'Le Ténor':({6:.55,8:.45},.95,0),'Marteau':({9:1},1.02,0),'Enclume':({6:1},.96,0),'Ferraille':({8:.6,9:.4},1.08,0),'Le Machiniste':({7:.75,8:.25},1.08,.35),
 'Monsieur Anselme':({6:.5,5:.5},.92,.4),'Un vigile':({8:1},1.0,0),'police':({9:.6,7:.4},1.12,.55),'civil':({1:.5,0:.5},1.10,0),'recit':({6:.8,9:.2},.90,0),
 'Capitaine Morel':({4:.6,2:.4},1.04,.5),'Un otage':({1:.7,0:.3},1.08,0),'Le receveur':({6:.7,9:.3},.95,0),'La conseillère':({0:.7,3:.3},1.10,0),'Le banquier':({5:.6,6:.4},.95,0),'La directrice':({2:.6,4:.4},1.03,0),
 'Le caissier':({7:1},1.12,0),'Le joaillier':({5:1},1.05,0),'Le buraliste':({9:.7,8:.3},1.05,0),'Le pompiste':({8:.5,7:.5},1.08,0),'Le barman':({6:.6,9:.4},1.03,0),'Le caviste':({5:.7,9:.3},1.0,0),'Le vendeur':({7:.6,5:.4},1.15,0),'Le prêteur':({9:.5,6:.5},.97,0),'Le guichetier':({8:.7,5:.3},1.1,0),
 'La gérante':({4:.6,0:.4},1.05,0),'La boulangère':({1:1},1.05,0),'La vendeuse':({3:1},1.12,0),'La pharmacienne':({0:.6,2:.4},1.08,0)}
VAR={'civil':[({1:.5,0:.5},1.10),({4:1},1.05),({5:.6,8:.4},1.10),({3:1},1.12),({9:.5,5:.5},1.08)],'police':[({9:.6,7:.4},1.12),({8:.6,6:.4},1.12),({7:1},1.14),({4:.7,2:.3},1.10)]}   # les anonymes : une voix par phrase
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import paroles as PA; R.update(PA.R)   # les gens de la ville
# ceux qui jouent vraiment leur texte (voix_jeu.py) : émotion de 0.3 (posé) à 0.9 (à vif)
JOUES={'Sandro':.6,'Madame Irène':.5}
ESSAI="Bon, écoute-moi bien, parce que je ne vais pas le répéter deux fois. On a du travail, la nuit est longue, et je compte sur toi. Alors, qu'est-ce que tu en dis ?"
def melange(w,x):
    if w in VAR: q=VAR[w][int(hashlib.md5(x.encode()).hexdigest(),16)%len(VAR[w])]; return q[0],q[1],R[w][2]
    return R.get(w,R['Marteau'])
PATRONS=['Le caissier','Le joaillier']+[k for k in R if k in('Le buraliste','Le pompiste','Le barman','Le caviste','Le vendeur','Le prêteur','Le guichetier','La gérante','La boulangère','La vendeuse','La pharmacienne','Le receveur','La conseillère','Le banquier','La directrice')]
CRIS={'Monsieur Anselme':['Monsieur Anselme, bijoutier. J’aurais bien racheté ces bijoux… Qu’est-ce que tu me proposes ?','Monsieur Anselme, bijoutier. Rappelle-moi quand tu auras quelque chose qui brille.','Bon… Tu as l’œil. Je monte un peu.','Tu exagères. Pour la peine, je baisse.','Marché conclu. Mon coursier passe dans l’heure.'],'Odette':['Bon… Tu as l’œil. Je monte un peu.','Tu exagères. Pour la peine, je baisse.','Marché conclu. Mon coursier passe dans l’heure.'],'recit':['Un seul braquage. Neuf masques. Quarante-cinq minutes.','Une banque, trente-deux otages, soixante coffres. Et personne ne doit mourir.']}
def textes():
    b=open('godot/scripts/braquage.gd').read(); d=open('godot/scripts/donnees.gd').read(); L=set()
    for m in re.finditer(r'dit\(((?:"[^"]*"|[^,"])*?), (.*)',b):
        q=re.findall(r'"([^"]+)"',m[1]); q=[x for x in q if x in R]; r=m[2]; r=r[:r.find(')')] if False else r
        t=[x for x in re.findall(r'"([^"]{12,})"',r)]
        if not q: continue
        fin=re.match(r'\[|"',r); t=t if r.startswith('"Recon') or 'if' in r[:220] and len(t)>1 and ('if force' in r or r.startswith('"Reconn')) else t[:1]
        for w in q:
            for x in t:
                if '%d' in x: L|={(w,x.replace('%d',str(n))) for n in(45,22)}
                else: L.add((w,x))
    for m in re.finditer(r'"who": ?"([^"]+)", ?"txt": ?"([^"]+)"',d+b): L.add((m[1],m[2]))
    v=d[d.index('const RECO'):]; v=v[:v.index(']')]; L|={('Commissaire Varga',x) for x in re.findall(r'"([^"]+)"',v)}
    v=d[d.index('const VARGA'):]; v=v[:v.index(']')]; L|={('Commissaire Varga',x) for x in re.findall(r'"([^"]+)"',v)}
    v=d[d.index('const RIPOSTE'):]; v=v[:v.index(']')]; L|={('Commissaire Varga',x) for x in re.findall(r'"([^"]+)"',v)}
    v=open('godot/scripts/ouverture.gd').read(); v=v[v.index('const TEXTES'):]; v=v[:v.index('\n')]; L|={('recit',x) for x in re.findall(r'"([^"]+)"',v)}
    for f in ('casse','repaire','jeu','bureau','imprevus'):   # la planque et les petits lieux : toutes les phrases entre les parenthèses
        t=open(f'godot/scripts/{f}.gd').read()
        for m in re.finditer(r'\b(?:dit|dire)\((L\.patron|"[^"]+"), ',t):
            i=m.end(); n=1; j=i; g=False
            while n and j<len(t):
                c=t[j]; g=g!=(c=='"'); n+=0 if g else (c in '([')-(c in ')]'); j+=1
            for w in (PATRONS if m[1][0]=='L' else [m[1].strip('"')]): L|={(w,x) for x in re.findall(r'"([^"]{8,})"',t[i:j]) if '%' not in x and w in R}
    t=open('godot/scripts/pourparlers.gd').read(); q=t[t.index('const REPLIQUES'):]; q=q[:q.index(']')]; L|={('Capitaine Morel',x) for x in re.findall(r'"([^"]+)"',q)}   # la négociation des petits lieux
    for m in re.finditer(r'dit\((QUI|"Pixel"), (\[[^\]]+\]|"[^"]+")',t): L|={('Capitaine Morel' if m[1]=='QUI' else 'Pixel',x) for x in re.findall(r'"([^"]+)"',m[2])}
    for m in re.finditer(r'"who": "([^"]+)", "txt": "([^"]+)"',t): L.add((m[1],m[2]))
    L|={('Pixel',x) for x in re.findall(r'_pixel_dit\([\d.]+, "([^"]+)"',open('godot/scripts/jeu.gd').read())}
    v=open('godot/scripts/sons.gd').read(); v=v[v.index('const V := {'):]; v=v[:v.index('\n')]
    for m in re.finditer(r'"(\w+)": \[([^\]]+)\]',v): L|={({'dehors':'police'}.get(m[1],m[1]),x) for x in re.findall(r'"([^"]+)"',m[2])}
    for w in CRIS: L|={(w,x) for x in CRIS[w]}
    J=json.load(open('godot/data/scenes.json'))   # les cinématiques du mode histoire (scenes.py)
    for e in J['scenes'].values():
        ici={{'pixel':'Pixel','falco':'Falco','fennec':'Fennec','vasseur':'Vasseur','keller':'Keller','sorel':'Madame Sorel','lina':'Lina'}.get(k) for k in e['gens']}
        for q in e['plans']:
            if q[3]: L|={(w,q[3]) for w in (['Toi','Toi_f'] if q[2]=='Toi' else ['Pixel_la' if q[2]=='Pixel' and q[2] in ici else 'Lina_tel' if q[2]=='Lina' and q[2] not in ici else q[2]])}
    t=open('godot/scripts/antenne.gd').read()   # la radio, la radio de la police, ceux qui te reconnaissent
    def bloc(k): z=t[t.index('const '+k+' := '):]; z=z[:z.index('\nconst ')]; return [x for x in re.findall(r'"([^"\n]{10,})"',z)]
    for k in ('CASSE','SUITE','FAIT','ENTRE','CIEL'): L|={('Antenne',x) for x in bloc(k)}
    L|={('Central',x) for x in bloc('POSTE')}
    P=PA.paroles(); L|={(w,x) for x,v in P.items() for w in v}; open('godot/data/paroles.json','w').write(json.dumps(P,ensure_ascii=False,indent=0))
    return sorted(L)
nom=lambda w,x:hashlib.md5((w+'|'+x).encode()).hexdigest()[:12]
SR=44100; _t={}; _r=[None]
def voix(m):   # fichier de style d'un mélange de voix
    k=tuple(sorted(m.items()))
    if k not in _t:
        b=open(D+'voice.bin','rb').read(); n,a,b1,_,c,e=struct.unpack('<6q',b[:48]); v=np.frombuffer(b[48:],np.float32); z=a*b1; t=v[:n*z].reshape(n,z); p=v[n*z:].reshape(n,c*e)
        f=f'/tmp/voix_{hashlib.md5(repr(k).encode()).hexdigest()[:8]}.bin'; g=sum(m.values()); open(f,'wb').write(struct.pack('<6q',1,a,b1,1,c,e)+(sum(t[i]*q for i,q in m.items())/g).astype(np.float32).tobytes()+(sum(p[i]*q for i,q in m.items())/g).astype(np.float32).tobytes())
        _t.clear(); _t[k]=so.OfflineTts(so.OfflineTtsConfig(model=so.OfflineTtsModelConfig(supertonic=so.OfflineTtsSupertonicModelConfig(duration_predictor=D+'duration_predictor.int8.onnx',text_encoder=D+'text_encoder.int8.onnx',vector_estimator=D+'vector_estimator.int8.onnx',vocoder=D+'vocoder.int8.onnx',tts_json=D+'tts.json',unicode_indexer=D+'unicode_indexer.bin',voice_style=f),num_threads=2)))
    return _t[k]
def ecoute(s,sr):
    if _r[0] is None: _r[0]=so.OfflineRecognizer.from_transducer(encoder=A+'encoder.int8.onnx',decoder=A+'decoder.int8.onnx',joiner=A+'joiner.int8.onnx',tokens=A+'tokens.txt',model_type='nemo_transducer',num_threads=2)
    x=_r[0].create_stream(); x.accept_waveform(sr,np.concatenate([np.zeros(sr//4),s,np.zeros(sr//3)]).astype(np.float32)); _r[0].decode_stream(x); return x.result.text
NB={'vingt-cinq':'25','vingt-deux':'22','quarante-cinq':'45','trente-deux':'32','trente-huit':'38','quarante':'40','trente':'30','soixante':'60','cent quatre':'104','douze mille':'12000','cinq':'5','trois':'3','neuf':'9','deux':'2','deuxieme':'2eme'}
def net(x):
    x=unicodedata.normalize('NFD',x.lower()).encode('ascii','ignore').decode() if False else ''.join(c for c in unicodedata.normalize('NFD',x.lower().replace('œ','oe').replace('’',"'")) if not unicodedata.combining(c))
    for a,b in NB.items(): x=re.sub(r'\b'+a+r'\b',b,x)
    return re.sub(r'[^a-z0-9]+','',x)
U='zéro un deux trois quatre cinq six sept huit neuf dix onze douze treize quatorze quinze seize'.split()
def nb(n):   # un nombre en toutes lettres
    if n<17: return U[n]
    if n<20: return 'dix-'+U[n-10]
    if n<70: d,u=divmod(n,10); return ['vingt','trente','quarante','cinquante','soixante'][d-2]+('' if u==0 else ' et un' if u==1 else '-'+U[u])
    if n<80: return 'soixante-'+nb(n-60)
    if n<100: return 'quatre-vingt'+('s' if n==80 else '-'+nb(n-80))
    if n<1000: c,u=divmod(n,100); return ('' if c==1 else U[c]+' ')+'cent'+(' '+nb(u) if u else '')
    m,u=divmod(n,1000); return ('' if m==1 else nb(m)+' ')+'mille'+(' '+nb(u) if u else '')
def lettres(x): return re.sub(r'\d+',lambda m:nb(int(m[0])),re.sub(r'(\d+) ?h\b',r'\1 heures',re.sub(r'(?<=\d) (?=\d{3})','',x)))
def juste(x,y): return max(difflib.SequenceMatcher(None,net(a),net(b),autojunk=False).ratio() for a,b in((x,y),(lettres(x),lettres(y))))
def dit(x): return lettres(x.replace('’',"'").replace('…','...'))
def prise(w,x,i):
    if w in JOUES:
        import voix_jeu as J
        if w not in J._v:   # son timbre : le mélange inventé, lu une fois
            m,v,_=melange(w,x); g=so.GenerationConfig(); g.sid=0; g.num_steps=28; g.speed=v; g.silence_scale=.3; g.extra={'lang':'fr'}; a=voix(m).generate(ESSAI,g); t=np.array(a.samples,np.float32); n=int(len(t)*J.SR/SR); J.timbre(w,np.interp(np.arange(n)*SR/J.SR,np.arange(len(t)),f_bas(t)).astype(np.float32))
        z,_=J.parler(dit(x),w,None,JOUES[w]+[0,.1,-.1,0][i%4],[.7,.6,.75,.5][i%4],i+1); z=soxr_(z,J.SR); k=np.where(np.abs(z)>.012)[0]; return z[max(0,k[0]-1500):k[-1]+5000] if len(k) else z
    m,v,_=melange(w,x); g=so.GenerationConfig(); g.sid=0; g.num_steps=[20,16,24,28][i%4]; g.speed=v*[1,.97,1.03,.94][i%4]; g.silence_scale=.25; g.extra={'lang':'fr'}; a=voix(m).generate(dit(x),g); s=np.array(a.samples,np.float32)
    k=np.where(np.abs(s)>.012)[0]; return s[max(0,k[0]-1500):k[-1]+5000] if len(k) else s
def f_bas(s): return sosfilt(butter(8,11000,'low',fs=SR,output='sos'),s)
def soxr_(s,sr):   # 24 kHz vers 44,1 kHz
    from fractions import Fraction; from scipy.signal import resample_poly; q=Fraction(SR,sr); return resample_poly(s,q.numerator,q.denominator).astype(np.float32)
def mixer(s,rad,r):
    f=lambda b,t,o=2,z=None:sosfilt(butter(o,b,t,fs=SR,output='sos'),s if z is None else z); s=f(75,'high'); s=s+.18*f([2800,7000],'band')
    e=np.sqrt(f(12,'low',1,s**2).clip(0))+1e-4; s=s*(e/e.max()+.05)**-.28   # compression douce : les fins de phrase restent audibles
    if rad: z=f([300,3900],'band',3,s); z=np.tanh(z/np.abs(z).max()*3.2)*.5; z=z/np.sqrt((z**2).mean())*np.sqrt((s**2).mean()); s=s*(1-rad)+z*rad; s=s+r.normal(0,.0035*np.abs(s).max(),len(s))*rad
    a=np.abs(s); s=s/np.sqrt((s[a>.1*a.max()]**2).mean())*.155; s=np.where(np.abs(s)>.6,np.sign(s)*(.6+.38*np.tanh((np.abs(s)-.6)/.38)),s); n=1200; s[-n:]*=np.linspace(1,0,n); return np.concatenate([np.zeros(500),s,np.zeros(2500)])
if __name__=='__main__':
    O=[a for a in sys.argv[1:] if a[0]=='-']; N=[int(a) for a in sys.argv[1:] if a[0]!='-']; k,n=N if N else (0,1); L=textes(); L.sort(key=lambda q:repr(melange(*q)[0]))
    if k==0 and '--controle' not in O:   # les voix de phrases qui n'existent plus
        for f in set(os.listdir('godot/assets/voix'))-{nom(w,x)+e for w,x in L for e in('.ogg','.ogg.import')}: os.remove('godot/assets/voix/'+f)
    for w,x in L[k*len(L)//n:(k+1)*len(L)//n]:
        f=f'godot/assets/voix/{nom(w,x)}.ogg'
        if '--controle' in O: s=np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',f,'-ar','16000','-ac','1','-f','f32le','-'],capture_output=True).stdout,np.float32); y=ecoute(s,16000); q=juste(x,y); print(f'{q:.2f} {len(s)/16000:.1f}s {w} | {x}'+(f'  => {y}' if q<.97 else '')); continue
        if os.path.exists(f) and '--tout' not in O: continue
        best=None
        for i in range(4):
            s=prise(w,x,i); y=ecoute(s,SR); q=juste(x,y)
            if best is None or q>best[0]+.01: best=(q,s,y)
            if best[0]>.985: break
        print(f'{best[0]:.2f} {w} | {x}'+(f'  => {best[2]}' if best[0]<.97 else ''),flush=True); s=mixer(best[1].astype(np.float64),melange(w,x)[2],np.random.default_rng(1))
        subprocess.run(['ffmpeg','-y','-loglevel','error','-f','f32le','-ar',str(SR),'-ac','1','-i','-','-c:a','libvorbis','-q:a','4',f],input=s.astype(np.float32).tobytes(),check=True)
