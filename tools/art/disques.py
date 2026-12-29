#!/usr/bin/env python3
# Les disques des boîtes : morceaux libres (Free Music Archive, licences CC BY 3.0 / 4.0), mis au même volume, tempo et premier battement mesurés -> assets/musique/d_*.ogg et data/disques.json
# python3 tools/art/disques.py <dossier des mp3 nommés lot_rang.mp3> ; les mp3 viennent du jeu de données benjamin-paine/free-music-archive-full (Hugging Face)
import sys,os,json,subprocess,numpy as np,concurrent.futures as cf
from scipy.signal import butter,sosfilt
G=os.path.dirname(os.path.abspath(__file__))+'/../../godot/'; D=sys.argv[1] if len(sys.argv)>1 else ''
# clé : lieu, fichier, titre, auteur, licence, tempo approché ; sans fichier : composé pour le jeu (boites.py), tempo exact
L={'frenchcore1':['techno','','Dans l’antre du roi','d’après Grieg','',200],'frenchcore2':['techno','','La lettre à Élise','d’après Beethoven','',195],'hardtechno':['techno','','Tôle froissée','Breakout','',155],'tekno':['techno','','Hangar 172','Breakout','',172],
 'd_acid':['techno','874_18','Acid','Remain','CC BY 4.0',140],'d_alert':['techno','874_19','Alert','Remain','CC BY 4.0',140],'d_timeup':['techno','549_66','Time Up','ENDRUDARK','CC BY 3.0',150],'d_armageddon':['techno','787_3','Armageddon','Synapsis','CC BY 4.0',134],'d_nightrave':['techno','315_73','Night Rave','Jason Shaw','CC BY 3.0',138],
 'd_mercedes':['rap','902_35','New Mercedes','Luce Lutu','CC BY 4.0',130],'d_wave':['rap','902_34','The Wave','Luce Lutu','CC BY 4.0',111],'d_diamonds':['rap','902_33','Them Diamonds','Luce Lutu','CC BY 4.0',114],'d_landing':['rap','771_73','Landing Gear','CuzOH','CC BY 4.0',78],'d_good':['rap','771_72','Good Enough','CuzOH','CC BY 4.0',88],'d_relax':['rap','600_65','Relax','Hi-Rez','CC BY 4.0',92],'d_plans':['rap','661_78','Big Plans (J. Glaze Remix)','Kellee Maize','CC BY 4.0',128],
 'canon':['club','','Canon','d’après Pachelbel','',124],'habanera':['club','','Habanera','d’après Bizet, Carmen','',126],'d_disco':['club','232_8','Disco High','UltraCat','CC BY 3.0',129],'d_yearbear':['club','649_68','YearBear','UncleBibby','CC BY 4.0',123],'d_heavin':['club','649_69','Heavin’ On Earth','UncleBibby','CC BY 4.0',120],'d_sprite':['club','880_25','Sprite','Michett','CC BY 3.0',130],'d_summer':['club','874_9','The Summer Is Gone','Mike B. Fort','CC BY 4.0',128]}
def lis(f,sr=11025): return np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',f,'-ac','1','-ar',str(sr),'-f','f32le','-'],capture_output=True).stdout,np.float32)
SUR={'d_heavin':120.0,'d_mercedes':130.0,'d_summer':128.2}      # tempo confirmé par ailleurs : on ne cherche que le premier battement
def battement(x,b0,sr=11025,h=55,sur=False):          # tempo au centième, et instant du premier battement
    lo=sosfilt(butter(4,140,'low',fs=sr,output='sos'),x); e=lambda y:np.log1p(200*np.sqrt((y[:len(y)//h*h].reshape(-1,h)**2).mean(1))); d=lambda y:np.maximum(0,np.diff(e(y),prepend=0)); o=d(lo)+.4*d(x); o-=o.mean(); t=np.arange(len(o))*h/sr; best=(0,b0,0)
    for b in ([b0] if sur else np.arange(b0-2.5,b0+2.5,.01)): c=(o*np.exp(-2j*np.pi*t*b/60)).sum(); best=max(best,(abs(c),b,(-np.angle(c)/(2*np.pi))%1*60/b),key=lambda q:q[0])
    return round(float(best[1]),2),round(float(best[2]),3)
def un(q):
    k,(lieu,f,ti,au,li,b0)=q; g=G+f'assets/musique/{k}.ogg'; dec=0.
    if f and D: subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f'{D}/{f}.mp3','-af','silenceremove=start_periods=1:start_threshold=-45dB,loudnorm=I=-13:TP=-1:LRA=9','-ar','44100','-ac','2','-map_metadata','-1','-c:a','libvorbis','-q:a','3',g],check=True)
    if f: b0,dec=battement(lis(g),SUR.get(k,b0),sur=k in SUR)
    return k,dict(lieu=lieu,t=ti,a=au,l=li,bpm=b0,dec=dec)
if __name__=='__main__':
    with cf.ThreadPoolExecutor(4) as X: R=dict(X.map(un,L.items()))
    U=json.load(open(os.path.dirname(os.path.abspath(__file__))+'/disques_urls.json')); [v.update(u=U.get(k,'')) for k,v in R.items()]
    json.dump(R,open(G+'data/disques.json','w'),ensure_ascii=False,indent=0); [print(k,v['lieu'],v['bpm'],v['dec']) for k,v in R.items()]
