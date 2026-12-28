"""Range les images dans les montres finies : noms courts et fixes, 512 points au plus sauf les cadrans.  python3 tools/art/montres_images.py"""
import json,struct,glob,io,os,re
from PIL import Image
for f in sorted(glob.glob('godot/assets/montres/*.glb')):
    d=open(f,'rb').read(); n=struct.unpack('<I',d[12:16])[0]; j=json.loads(d[20:20+n]); B=d[28+n:]; V=j['bufferViews']; grand=set()
    for m in j['materials']:
        x=m.get('pbrMetallicRoughness',{}).get('baseColorTexture')
        if x and re.search('cadran|dial|face|typo|logo|tablo|monday|28|ceramic|photo|tripo|master|attribute|tek|zen|marks|material_1$|material_7|material_10|gris|platine',m['name'],re.I): t=j['textures'][x['index']]; grand.add(t.get('source',t.get('extensions',{}).get('EXT_texture_webp',{}).get('source')))
    im={x['bufferView']:i for i,x in enumerate(j.get('images',[]))}; out=b''
    for k,v in enumerate(V):
        b=B[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']]
        if k in im:
            i=im[k]; p=Image.open(io.BytesIO(b)); mx=1024 if i in grand else 512; j['images'][i]['name']='t%d'%i
            if max(p.size)>mx: p=p.resize((max(1,p.size[0]*mx//max(p.size)),max(1,p.size[1]*mx//max(p.size))),Image.LANCZOS); q=io.BytesIO(); p.save(q,'WEBP',quality=88); b=q.getvalue(); j['images'][i]['mimeType']='image/webp'
        out+=b'\0'*(-len(out)%4); v['byteOffset']=len(out); v['byteLength']=len(b); out+=b
    out+=b'\0'*(-len(out)%4); j['buffers'][0]['byteLength']=len(out); s=json.dumps(j,separators=(',',':')).encode(); s+=b' '*(-len(s)%4)
    open(f,'wb').write(b'glTF'+struct.pack('<II',2,28+len(s)+len(out))+struct.pack('<I',len(s))+b'JSON'+s+struct.pack('<I',len(out))+b'BIN\0'+out); print(os.path.basename(f),len(d)//1024,'→',(28+len(s)+len(out))//1024,'Ko',len(im),'images')
