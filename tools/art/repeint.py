#!/usr/bin/env python3
# La couleur d'origine que ville_autos.py a mal reconnue sur cinq voitures (elles ne se laissaient pas repeindre). À passer après ville_autos.py, puis profils.py.
import json
F='godot/data/ville_autos.json'; J=json.load(open(F))
for n,c in {'720s':[.78,.24,.10],'aventador':[.97,.74,.02],'911':[.16,.27,.12],'model3':[.20,.50,.38],'205':[.75,.13,.13]}.items(): J[n]['peinture']=c
json.dump(J,open(F,'w'),ensure_ascii=False,separators=(',',':'))
