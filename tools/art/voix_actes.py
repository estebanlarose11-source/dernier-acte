#!/usr/bin/env python3
# Les voix de l'histoire, jouées comme par des acteurs. Aucune vraie personne n'est imitée : chaque voix est inventée d'après une description écrite, puis elle joue ses répliques avec l'indication « j » du scénario (scenes.py).
#   1. python voix_actes.py casting [nom …]   invente les voix (Qwen3-TTS 1.7B VoiceDesign, Alibaba, licence Apache 2.0) → <travail>/cast/<nom>_<prise>.wav ; la prise choisie est dans CHOIX.
#   2. python voix_actes.py jouer [nom …]     joue les répliques (VoxCPM2, OpenBMB, licence Apache 2.0), plusieurs prises, chacune réécoutée par Parakeet v3 (CC BY 4.0) ; la meilleure → godot/assets/voix/<empreinte>.ogg
#   3. python voix_actes.py controle          réécoute tout ce qui est dans le jeu
# Travail (modèles, prises ; hors du dépôt) : variable VOIX_TRAVAIL. Modèles : m/Qwen3-TTS-12Hz-1.7B-VoiceDesign, m/VoxCPM2 (huggingface.co), j/…parakeet… (github.com/k2-fsa/sherpa-onnx).
# Une prise ratée : effacer <travail>/prises/<fichier>.wav et relancer avec GRAINE=1000 (une autre façon de la dire).
# Une voix déjà dans le jeu, sans son casting : coller quelques-unes de ses répliques dans <travail>/cast/<nom>_1.wav, elle reste la même personne.
# Deux environnements Python : « qwen-tts » pour le casting ; « voxcpm » avec torch 2.11, sherpa-onnx, librosa, soundfile pour le jeu. Ce qui est fait n'est pas refait : effacer la prise pour recommencer.
import os,sys,json,re,hashlib,subprocess,unicodedata,difflib,time,glob
import numpy as np, soundfile as sf
ICI=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../..')); W=os.environ.get('VOIX_TRAVAIL',ICI+'/tools/voix/travail'); SORTIE=ICI+'/godot/assets/voix/'
N=' Native French speaker with a natural Parisian accent, recorded like a film actor, not like an announcer: uneven rhythm, real breaths, words slightly swallowed.'
VOIX={   # qui : description, phrase du casting
'Aldo':('A sixty-eight-year-old man. Very deep, gravelly voice worn by cigarettes, tired and tender. Speaks slowly and very close to the microphone, like a private confession.','Bon… Je sais pas trop comment on commence, ces trucs-là. Ta mère disait que j’parlais jamais. Elle avait raison, hein. Alors écoute, pour une fois.'),
'Pixel':('A thirty-year-old woman. Low, slightly husky, warm, quick and ironic voice, teasing an old friend, a smile in the voice.','Attends, attends… tu vas pas me dire que t’as rien prévu ? Non mais sérieux. Allez, viens, on va pas rester plantés là toute la nuit.'),
'Falco':('A fifty-two-year-old man. Rough, warm, low voice, a working-class driver, a bit breathless, gruff but kind.','Oh là là… j’ai plus l’âge pour ces conneries, moi. Vingt ans que je conduis, et c’est toujours pareil. On dort pas, on mange mal, et on recommence.'),
'Tarek':('A twenty-one-year-old young man from the suburbs. Light, fast, nervous voice, friendly and talkative, casual street speech.','Non mais attends, moi je fais juste mon truc, tranquille, j’embête personne. Tu vois ce que je veux dire ? J’ai ma mère à la maison, moi.'),
'Le Borgne':('A fifty-five-year-old man. Low, dry, threatening voice, icy calm, almost whispering, amused by the fear of others, slight rasp.','C’est drôle, tu vois. Tout le monde me dit que t’es quelqu’un de malin. Moi, je regarde… et je vois juste quelqu’un de très, très fatigué.'),
'Toi':('A thirty-two-year-old man. Medium-low, calm, guarded voice, a little hoarse, someone who does not talk much, tired after years in prison.','Ouais. J’ai eu le temps d’y penser, figure-toi. Huit ans, c’est long. Alors maintenant, tu m’expliques, et tu commences par le début.'),
'Toi_f':('A thirty-two-year-old woman. Low, calm, guarded voice, a little hoarse, someone who does not talk much, tired after years in prison.','Ouais. J’ai eu le temps d’y penser, figure-toi. Huit ans, c’est long. Alors maintenant, tu m’expliques, et tu commences par le début.'),
'Le gardien':('A forty-five-year-old prison guard. Bored, heavy, slightly nasal male voice, indifferent.','Bon, allez, signez là. Et là. La montre, les clefs, trois cents euros. Voilà. C’est tout ce qu’il y avait, hein, j’y peux rien.'),
'Un Loup':('A forty-year-old man, a heavy thug. Deep, thick, slow bass voice, quiet and mocking, chewing his words.','Hé, tu vas où, toi ? J’ai pas dit que t’avais fini, hein. Tu me regardes quand je te parle. Voilà. C’est bien.'),
'Sacha':('A thirty-eight-year-old man, charming gang leader from the suburbs. Bright, warm, quick tenor voice, a smile that hides a threat, playful then suddenly cold.','Assieds-toi, assieds-toi. Tu manges quoi ? Ici on parle pas le ventre vide, c’est ma mère qui disait ça. Et ma mère, mon ami, personne la contredit.'),
'Madame Sorel':('A sixty-year-old elegant woman, owner of night clubs. Low, velvety, slow voice, refined upper-class French, worn by late nights, ironic and melancholic.','Vous savez, à mon âge, on ne sort plus beaucoup. On reçoit. Et l’on apprend surtout une chose, c’est que les gens parlent trop, passé minuit.'),
'Vasseur':('A fifty-eight-year-old man, a police commissioner. Smooth, deep, well-educated baritone, paternal and condescending, very calm, a little tired.','Vous voyez, moi, j’ai toujours aimé cette ville. On me demande souvent pourquoi je travaille si tard. Mais enfin, il faut bien que quelqu’un s’en occupe, non ?'),
'Keller':('A forty-year-old woman, a police investigator. Dry, clear, alto voice, straight to the point, tense, controlled, very little warmth, short sentences.','Non. Je ne prends pas de café. J’ai dormi trois heures, j’ai huit dossiers sur mon bureau, et vous, vous me faites perdre mon temps. Alors, allez-y.'),
'Lina':('A twenty-eight-year-old woman, a journalist. Lively, bright, fast voice, curious, excited, slightly breathless, sincere.','Attendez, attendez, je note. Non mais c’est énorme, ce que vous me dites là. Vous vous rendez compte ? Ça fait deux ans que je cherche, moi, deux ans !'),
'Fennec':('A forty-five-year-old thin man just out of prison. High, scratchy, weak voice, nervous, apologetic, gentle, sniffing, sad humour.','Ça fait drôle, dehors, hein. Tout ce bruit. Moi, j’ai plus l’habitude. Je dors avec la lumière, encore. Enfin… tu sais ce que c’est, toi.'),
'Le comptable':('A fifty-year-old man, an accountant. Thin, nasal, fussy voice, scared, obsequious, speaking too fast.','Monsieur, je vous assure, tout est en ordre. Les chiffres sont justes, je les ai vérifiés deux fois. Trois fois, même. Je ne dors plus, moi, avec ces histoires.')}
CHOIX={}     # qui : numéro de la prise du casting gardée (1 si rien n'est dit)
PRISES=3; BON=.93      # prises au plus par phrase ; en dessous, les mots sont mal dits
slug=lambda w:re.sub(r'[^a-z_]','',''.join(c for c in unicodedata.normalize('NFD',w.lower().replace(' ','_')) if not unicodedata.combining(c)))
def repliques():   # [(voix, clé du fichier, phrase, comment, effet)] : effet = '' en face, 'tel' au téléphone, 'k7' sur la cassette
    J=json.load(open(ICI+'/godot/data/scenes.json')); L=[]
    for _,q,x,j in J['film']:
        if x: L.append((q,q,x,j,'k7' if q=='Aldo' else ''))
    DIT={'pixel':'Pixel'}
    for s in J['scenes'].values():
        for p in s['plans']:
            q,x=p[2],p[3]; o=p[4] if len(p)>4 else {}
            if not x: continue
            j=o.get('j','')
            if q=='Toi': L+=[('Toi','Toi',x,j,''),('Toi_f','Toi_f',x,j,'')]
            elif q=='Pixel': L.append(('Pixel','Pixel_la',x,j,'') if 'pixel' in s['gens'] else ('Pixel','Pixel',x,j,'tel'))
            else: L.append((q,q,x,j,'k7' if q=='Aldo' else ''))
    return L
cle=lambda w,x:hashlib.md5((w+'|'+x).encode()).hexdigest()[:12]
def casting(qui):
    import torch; from qwen_tts import Qwen3TTSModel; torch.set_num_threads(int(os.environ.get('COEURS','4'))); os.makedirs(W+'/cast',exist_ok=True)
    m=Qwen3TTSModel.from_pretrained(W+'/m/Qwen3-TTS-12Hz-1.7B-VoiceDesign',device_map='cpu',dtype=torch.bfloat16)
    for g in (1,2):
        for w,(d,x) in VOIX.items():
            f=f'{W}/cast/{slug(w)}_{g}.wav'
            if qui and w not in qui or os.path.exists(f): continue
            torch.manual_seed(g*7); s,sr=m.generate_voice_design(text=x,language='French',instruct=d+N,max_new_tokens=300); sf.write(f,s[0],sr); print(f,round(len(s[0])/sr,1),'s',flush=True)
_r=[None]
def ecoute(w):
    import sherpa_onnx as so
    if _r[0] is None: A=W+'/j/sherpa-onnx-nemo-parakeet-tdt-0.6b-v3-int8/'; _r[0]=so.OfflineRecognizer.from_transducer(encoder=A+'encoder.int8.onnx',decoder=A+'decoder.int8.onnx',joiner=A+'joiner.int8.onnx',tokens=A+'tokens.txt',model_type='nemo_transducer',num_threads=3)
    s=_r[0].create_stream(); s.accept_waveform(16000,np.concatenate([np.zeros(4000),w,np.zeros(6000)]).astype(np.float32)); _r[0].decode_stream(s); return s.result.text
NB={'300':'troiscents','94':'quatrevingtquatorze','20':'vingt','40':'quarante','42000':'quarantedeuxmille','10':'dix','30':'trente','1':'un','8':'huit','3':'trois','4':'quatre','5':'cinq','1000':'mille','2':'deux'}
def net(x):
    x=re.sub(r'(\d) (\d{3})',r'\1\2',x); x=re.sub(r'\d+',lambda m:NB.get(m[0],m[0]),x)
    return re.sub(r'[^a-z0-9]','',''.join(c for c in unicodedata.normalize('NFD',x.lower().replace('œ','oe').replace('%','pourcent')) if not unicodedata.combining(c)))
juste=lambda a,b:difflib.SequenceMatcher(None,net(a),net(b),autojunk=False).ratio()
def melodie(w):   # hauteur moyenne (Hz) et combien elle bouge (demi-tons)
    import librosa; f,_,_=librosa.pyin(w,fmin=55,fmax=450,sr=16000,frame_length=1024,hop_length=512); f=f[~np.isnan(f)]
    return (float(np.median(f)),float(np.std(12*np.log2(f/np.median(f))))) if len(f)>8 else (0.,0.)
def seize(s,sr): import librosa; return librosa.resample(s.astype(np.float32),orig_sr=sr,target_sr=16000)
def finir(src,dst,effet):   # silence coupé, volume égal, puis l'endroit : dehors, au téléphone, sur une cassette
    b='silenceremove=start_periods=1:start_threshold=-46dB:start_silence=0.06,areverse,silenceremove=start_periods=1:start_threshold=-46dB:start_silence=0.16,areverse'
    F={'':b+',highpass=f=70,aecho=0.9:0.5:23|41:0.07|0.04,loudnorm=I=-17:TP=-1.5:LRA=11',
       'tel':b+',highpass=f=330,lowpass=f=3300,acompressor=threshold=0.1:ratio=4:attack=4:release=90,loudnorm=I=-18:TP=-2',
       'k7':b+',highpass=f=90,lowpass=f=6800,vibrato=f=0.9:d=0.012,vibrato=f=7:d=0.006,acompressor=threshold=0.15:ratio=2.5:attack=8:release=140,loudnorm=I=-17:TP=-1.5'}[effet]
    if effet=='k7': a=['-filter_complex',f'[0:a]{F}[v];anoisesrc=c=pink:a=0.006:r=44100,highpass=f=1200[n];[v][n]amix=inputs=2:duration=first:normalize=0[o]','-map','[o]']
    else: a=['-af',F]
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',src,*a,'-ar','44100','-ac','1','-c:a','libvorbis','-q:a','5',dst],check=True)
POSER=not os.environ.get('SANS_POSER')      # SANS_POSER=1 : garder les prises dans le dossier de travail ; relancer sans pour les mettre dans le jeu
def jouer(qui):
    import torch; from voxcpm import VoxCPM; c=W+'/m/VoxCPM2/config.json'; q=open(c).read(); open(c,'w').write(q.replace('"max_length": 8192','"max_length": 768'))      # nos phrases sont courtes : quatre fois plus vite
    torch.set_num_threads(int(os.environ.get('COEURS','4'))); os.makedirs(W+'/prises',exist_ok=True); m=VoxCPM.from_pretrained(W+'/m/VoxCPM2',load_denoiser=False,optimize=False); sr=m.tts_model.sample_rate; ref={}
    L=[q for q in dict.fromkeys(repliques()) if not qui or q[0] in qui]
    for i,(w,k,x,j,e) in enumerate(L):
        d=SORTIE+cle(k,x)+'.ogg'; t=W+'/prises/'+cle(w,x+'|'+j)+'.wav'
        if os.path.exists(t): 
            if POSER and (not os.path.exists(d) or os.path.getmtime(d)<os.path.getmtime(t)): finir(t,d,e)
            continue
        if os.path.exists(d): continue      # déjà dans le jeu, sans sa prise : on n'y touche pas (effacer le .ogg pour la refaire)
        f=f'{W}/cast/{slug(w)}_{CHOIX.get(w,1)}.wav'
        if not os.path.exists(f): print('pas de voix pour',w,flush=True); continue
        if w not in ref: s,q=sf.read(f); ref[w]=melodie(seize(s,q))[0]
        best=None
        for p in range(PRISES):
            torch.manual_seed(100*p+7+i+int(os.environ.get('GRAINE','0'))); s=np.asarray(m.generate(text=f'({j}){x}' if j else x,reference_wav_path=f,cfg_value=2.0,inference_timesteps=10)).squeeze(); z=seize(s,sr); y=ecoute(z); a=juste(y,x); h,v=melodie(z)
            loin=abs(12*np.log2(h/ref[w])) if h and ref[w] else 12; n=min(a,BON)*10+min(v,4.5)*.25-max(0,loin-3)*.3
            if best is None or n>best[0]: best=(n,s,a,y,h,v)
            if a>=BON and loin<4.5: break
        sf.write(t,best[1],sr); POSER and finir(t,d,e); print(f'{i+1}/{len(L)} {w} {"" if best[2]>=BON else "À REVOIR "}{best[2]:.2f} {best[4]:.0f}Hz ±{best[5]:.1f} prise{p+1} {len(best[1])/sr:.1f}s | {x[:60]} | {best[3][:70]}',flush=True)
def controle(qui):
    for w,k,x,j,e in dict.fromkeys(repliques()):
        f=SORTIE+cle(k,x)+'.ogg'
        if not os.path.exists(f): print('MANQUE',k,x); continue
        s,q=sf.read(f); y=ecoute(seize(s,q)); a=juste(y,x)
        if a<.88: print(f'{a:.2f} {k} | {x} | {y}')
    print('fini')
if __name__=='__main__': {'casting':casting,'jouer':jouer,'controle':controle}[sys.argv[1]](sys.argv[2:])
