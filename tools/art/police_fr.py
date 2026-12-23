#!/usr/bin/env python3
# Voiture de police française à partir du modèle de Comrade1280 (CC BY 4.0) : carrosserie blanche, bandes bleu et rouge, « POLICE », « 17 », gyrophares bleus.
# python3 tools/art/police_fr.py <modèle d'origine .glb>  →  godot/assets/meubles/police.glb
import json,struct,io,sys,numpy as np
from PIL import Image,ImageDraw,ImageFont; from fontTools.ttLib import TTFont
b=open(sys.argv[1],'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); o=28+n; D=[]
for v in j['bufferViews']: D.append(bytes(b[o+v.get('byteOffset',0):][:v['byteLength']]))
ou=lambda k:Image.open(io.BytesIO(D[j['images'][k]['bufferView']]))
def met(k,im): f=io.BytesIO(); im.save(f,'WEBP',quality=90,exact=True); D[j['images'][k]['bufferView']]=f.getvalue()
A=np.array(ou(1).convert('RGB')).astype(float); m=[k for k in range(5) if ou(k).convert('RGB').resize((8,8)).getpixel((4,5))[2]<60 and k not in(0,1,4)]; R=np.array(ou(m[0]).convert('RGB').resize(A.shape[1::-1],0)).astype(float)
pe=(R[...,0]>200)&(R[...,1]<70)&(R[...,2]<60); g=A.mean(2); so=pe&(g<75); cl=pe&(g>=75); X=A.copy(); X[so]=(np.clip(150+g[so]*2.6,0,222))[:,None]*np.array((1,1,1.01)); X[cl]=np.clip(g[cl]*1.18,0,228)[:,None]
S=A.shape[0]/750; im=Image.fromarray(X.clip(0,255).astype('u1')); d=ImageDraw.Draw(im)
def band(x0,y0,x1,y1,c): d.rectangle([x0*S,y0*S,x1*S,y1*S],fill=c)
band(224,334,536,372,(18,44,120)); band(224,372,536,380,(190,24,30))
for x in range(228,536,26): d.polygon([(x*S,334*S),((x+9)*S,334*S),((x+19)*S,372*S),((x+10)*S,372*S)],fill=(150,24,30) if x%52<26 else (60,96,190))
X=np.array(im).astype(float); bl=(A[...,0]>90)&(A[...,1]<40)&(A[...,2]<40)&(np.indices(g.shape)[0]<110*S); X[bl]=(0,50,150); met(1,Image.fromarray(X.astype('u1')))
O=np.array(ou(0).convert('RGB')); h=O.shape[0]; z=O[:int(h*.17),int(h*.33):int(h*.66)]; O[:int(h*.17),int(h*.33):int(h*.66)]=z[...,::-1]; met(0,Image.fromarray(O))
q=TTFont('godot/assets/polices/barlow-semi-condensed-latin-700-normal.woff2'); q.flavor=None; f=io.BytesIO(); q.save(f)
def po(t): f.seek(0); return ImageFont.truetype(io.BytesIO(f.getvalue()),int(t))
E=ou(4).convert('RGBA'); T=Image.new('RGBA',E.size,(16,36,100,0)); d=ImageDraw.Draw(T); s=E.size[0]/750; H=E.size[1]
def mot(x,x0,x1,y0,y1,c):   # texte tenu dans un cadre (repère de la planche, à l'envers)
    p=po(200); w=p.getbbox(x); c_=Image.new('RGBA',(w[2]-w[0],w[3]-w[1]),c[:3]+(0,)); ImageDraw.Draw(c_).text((-w[0],-w[1]),x,font=p,fill=c); c_=c_.resize((int((x1-x0)*s),int((y1-y0)*s)),Image.LANCZOS).transpose(Image.FLIP_TOP_BOTTOM); T.alpha_composite(c_,(int(x0*s),int(y0*s)))
B=(14,32,96,255); mot('POLICE',137,612,220,272,B); mot('17',120,250,374,482,B); mot('SECOURS',78,328,498,524,B); mot('POLICE',145,605,614,702,B); mot('1701',448,690,400,480,B)
t=np.array(T); t[...,:3][t[...,3]==0]=(16,36,100); met(4,Image.fromarray(t))
B=bytearray()
for v,x in zip(j['bufferViews'],D):
    while len(B)%4: B.append(0)
    v['byteOffset']=len(B); v['byteLength']=len(x); B+=x
while len(B)%4: B.append(0)
j['buffers']=[{'byteLength':len(B)}]; J=json.dumps(j,separators=(',',':')).encode(); J+=b' '*(-len(J)%4)
open('godot/assets/meubles/police.glb','wb').write(struct.pack('<4sII',b'glTF',2,28+len(J)+len(B))+struct.pack('<I4s',len(J),b'JSON')+J+struct.pack('<I4s',len(B),b'BIN\0')+bytes(B)); im.save('/tmp/claude-0/s/178839725788/scratchpad/v.png')
