#!/usr/bin/env python3
# Voix jouées, avec de l'émotion : Chatterbox multilingue (Resemble AI, licence MIT, version ONNX). Le timbre vient d'une voix inventée (un mélange de Supertonic, voir voix.py) : aucune vraie personne n'est imitée.
# Modèles (non versionnés) : tools/voix/modeles/chatterbox (huggingface.co/onnx-community/chatterbox-multilingual-ONNX). Utilisé par voix.py ; essai : python3 tools/art/voix_jeu.py "texte" sortie.wav [émotion 0.3 à 1.0] [timbre.wav]
import sys,os,wave,numpy as np,onnxruntime as ort
C='tools/voix/modeles/chatterbox/'; SR=24000; DEB,FIN=6561,6562; _s={}
def ses(n):
    if n not in _s: o=ort.SessionOptions(); o.intra_op_num_threads=int(os.environ.get('FILS','4')); o.log_severity_level=3; _s[n]=ort.InferenceSession(C+'onnx/'+n+'.onnx',o,providers=['CPUExecutionProvider'])
    return _s[n]
_t=[None]; _v={}
def mots(x):
    if _t[0] is None: from tokenizers import Tokenizer; _t[0]=Tokenizer.from_file(C+'tokenizer.json')
    return np.array([_t[0].encode('[fr]'+x).ids],np.int64)
def timbre(cle,s):   # s : quelques secondes de la voix voulue, à 24 kHz
    if cle not in _v: _v[cle]=ses('speech_encoder').run(None,{'audio_values':s[None].astype(np.float32)})
    return _v[cle]
def parler(x,cle,s,emotion=.6,chaud=.75,graine=1,maxi=700):
    g=np.random.default_rng(graine); cond,pt,xv,pf=timbre(cle,s); ids=mots(x); emb=ses('embed_tokens'); lm=ses('language_model_q4')
    pos=np.where(ids>=DEB,0,np.arange(ids.shape[1])[None]-1); e=emb.run(None,{'input_ids':ids,'position_ids':pos.astype(np.int64),'exaggeration':np.array([emotion],np.float32)})[0]; e=np.concatenate([cond,e],1)
    P={f'past_key_values.{l}.{k}':np.zeros([1,16,0,64],np.float32) for l in range(30) for k in('key','value')}; K=list(P); n=e.shape[1]; T=[DEB]
    for i in range(maxi):
        lo,*pr=lm.run(None,dict(inputs_embeds=e,attention_mask=np.ones((1,n),np.int64),**P)); z=lo[0,-1].astype(np.float64); u=np.unique(T); z[u]=np.where(z[u]<0,z[u]*1.3,z[u]/1.3); z/=chaud; p=np.exp(z-z.max()); p/=p.sum(); p[p<p.max()*.06]=0; p/=p.sum(); t=int(g.choice(len(p),p=p)); T.append(t)
        if t==FIN: break
        e=emb.run(None,{'input_ids':np.array([[t]],np.int64),'position_ids':np.array([[i+1]],np.int64),'exaggeration':np.array([emotion],np.float32)})[0]; n+=1; P=dict(zip(K,pr))
    t=np.array([[q for q in T[1:] if q<DEB]],np.int64); w=ses('conditional_decoder').run(None,{'speech_tokens':np.concatenate([pt,t],1),'speaker_embeddings':xv,'speaker_features':pf})[0]; return np.squeeze(w).astype(np.float32),T[-1]==FIN
def ecrire(f,s,sr=SR):
    with wave.open(f,'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((np.clip(s,-1,1)*32000).astype(np.int16).tobytes())
def lire(f):
    import subprocess; return np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',f,'-ar',str(SR),'-ac','1','-f','f32le','-'],capture_output=True,check=True).stdout,np.float32)
if __name__=='__main__':
    import time; t0=time.time(); f=sys.argv[4] if len(sys.argv)>4 else C+'default_voice.wav'; s,ok=parler(sys.argv[1],f,lire(f),float(sys.argv[3]) if len(sys.argv)>3 else .6); ecrire(sys.argv[2],s); print('fini',ok,round(len(s)/SR,1),'s de voix en',round(time.time()-t0),'s')
