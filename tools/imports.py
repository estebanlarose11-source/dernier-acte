# Réglages d'import Godot des nouvelles images : mêmes réglages (compression carte graphique) que celles de la banque.  python3 tools/imports.py
import glob,os
par=lambda f:open(f).read().split('[params]')[1]
D={'n':par('godot/assets/tex/bois_n.webp.import'),'c':par('godot/assets/tex/bois.webp.import'),'lum':par('godot/assets/decor/lum0.webp.import'),'dir':par('godot/assets/decor/dir0.webp.import')}
for f in glob.glob('godot/assets/tex/*.webp')+glob.glob('godot/assets/decor/*_lum.webp')+glob.glob('godot/assets/decor/*_dir.webp')+glob.glob('godot/assets/ville/tex/*.webp'):
    b=os.path.basename(f)[:-5]; k='lum' if b.endswith('_lum') else 'dir' if b.endswith('_dir') else 'n' if b.endswith('_n') else 'c'; q=f+'.import'
    if os.path.exists(q) and par(q)==D[k]: continue
    if os.path.exists(q) and '/ville/' not in f and not (b.endswith(('_n','_r')) and 'compress/mode=0' in open(q).read()) and not any(x in b for x in('_lum','_dir','parquet','brique_claire','carrelage','liege','rideau_fer','produits','affiches','tableau_','plan_ville','ens_','ecrans_pixel')): continue
    open(q,'w').write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://%s"\n\n[params]%s'%(f[6:],D[k])); print('import',b)
# images sorties des modèles (armes, masques, objets, personnages) : compressées elles aussi, 4 fois moins de mémoire vidéo
n=0
for f in glob.glob('godot/assets/armes/*.webp')+glob.glob('godot/assets/montres/*.webp')+glob.glob('godot/assets/decor/*.webp')+glob.glob('godot/assets/persos/*.webp')+glob.glob('godot/assets/persos/var/*.webp')+glob.glob('godot/assets/meubles/*.webp')+glob.glob('godot/assets/ville/autos/*.webp'):
    q=f+'.import'
    if not os.path.exists(q): continue
    s=open(q).read()
    if 'compress/mode=0' in s and not f.endswith(('_lum.webp','_dir.webp')): open(q,'w').write(s.replace('compress/mode=0','compress/mode=2').replace('mipmaps/generate=false','mipmaps/generate=true') if '/autos/' in f or '/montres/' in f else s.replace('compress/mode=0','compress/mode=2')); n+=1
print(n,'images de modèles compressées')
# le casino : compressé en haute qualité (dégradés des symboles), avec des tailles réduites pour les écrans vus de loin
for f in glob.glob('godot/assets/casino/*.webp'):
    q=f+'.import'
    if os.path.exists(q): s=open(q).read(); open(q,'w').write(s.replace('compress/mode=0','compress/mode=2').replace('compress/high_quality=false','compress/high_quality=true').replace('mipmaps/generate=false','mipmaps/generate=true'))
# les nuages : compressés en haute qualité, sans tailles réduites (le ciel est toujours vu à la même échelle)
q='godot/assets/tex/nuages.webp.import'
if os.path.exists(q): s=open(q).read(); open(q,'w').write(s.replace('compress/mode=0','compress/mode=2').replace('compress/high_quality=false','compress/high_quality=true'))
# les tags, affiches et traces de la ville, les hélicoptères : compressés, avec des tailles réduites (sinon ils pèsent quatre fois plus et scintillent de loin)
for f in glob.glob('godot/assets/ville/usure/*.webp')+glob.glob('godot/assets/ville/helico/*.webp'):
    q=f+'.import'
    if os.path.exists(q):
        s=open(q).read(); open(q,'w').write(s.replace('compress/mode=0','compress/mode=2').replace('mipmaps/generate=false','mipmaps/generate=true'))
