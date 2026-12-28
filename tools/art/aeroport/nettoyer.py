"""Aéroport de Zombieland (chapitre 2) : prépare une COPIE de travail du projet (jamais l'original) pour en sortir un
aéroport en service : ni sang, ni morts, ni gravats, vitres entières, lampes allumées.
Usage : python3 -I nettoyer.py <copie/godot>   puis   godot --headless --path <copie/godot> res://sortir.tscn"""
import sys, os, re
R = sys.argv[1]; A = os.path.join(R, "scripts/aero")
assert "estebanlarose11-source" not in os.path.abspath(R), "travailler sur une copie"
def r(f, *P):
    p = os.path.join(A, f); s = open(p).read()
    for a, b in P:
        assert a in s, (f, a[:80]); s = s.replace(a, b, 1)
    open(p, "w").write(s)
r("bati.gd", ("	var n := (c - a).cross(b - a)\n", '''	if m.begins_with("d_"): return
	m = {"lampe_eteinte": "lampe", "verre_sale": "verre", "beton_casse": "beton", "platre_use": "platre", "rouille": "acier"}.get(m, m)
	var n := (c - a).cross(b - a)
'''))
s = open(os.path.join(A, "monde.gd")).read()
def corps(nom, ajout):
    global s
    m = re.search(r"^func " + nom + r"\(.*?\) -> [\w\[\]]+:(.*)\n", s, re.M); assert m, nom
    tete, reste = m.group(0).rstrip("\n"), m.group(1)
    k = len(tete) - len(reste); s = s.replace(m.group(0), tete[:k] + "\n" + ajout + (("	" + reste.strip() + "\n") if reste.strip() and not reste.strip().startswith("#") else ""), 1)
corps("vitrage", "	casse = 0.0\n"); corps("eclats", "	return\n"); corps("neon", "	allumee = true; vit = 0.0\n"); corps("lampe", "	vit = 0.0\n")
corps("mort", "	return\n"); corps("bagages", "	return\n")
corps("o", '''	if id in ["rue/gravats", "ville/gravats", "rue/briques", "rue/debris", "rue/palette_usee", "rue/sac_sable", "ville/police_brulee", "ville/police_retournee", "ph/trashbag", "rue/cartons", "ph/old_tyre", "ph/barrel_stove"] or id.begins_with("camp/") or id.begins_with("butin/"): return
	if id == "aero/chaises" and absf(rx) > 0.5: return
''')
corps("texte", '	if s.begins_with("SUJET") or s.begins_with("VIVANTS") or s.begins_with("ILS NOUS") or s.begins_with("RÉSERVE ·"): s = ""\n')
# les voitures de ville : juste leur place (le jeu y gare les siennes, volables) ; les bancs : on s'y assoit
A0 = "	var k := \"%s|%d|%d|%s\" % [id, floori(x / 64.0), floori(z / 64.0), n.nom]\n"; assert A0 in s
s = s.replace(A0, '''	if id.begins_with("ville/") and id != "ville/bus" and AeroVehicule.T.has(id):
		if rx == 0.0 and rz == 0.0 and absf(yy - n.sol(x, z)) < 0.3 and n == dehors: vehicules.append({"id": id, "x": x, "z": z, "ry": ry})
		return
	if id in ["aero/banc3", "aero/chaises"]: assises.append([id, x, z, ry, yy, n.nom])
''' + A0, 1); s = s.replace("func vitrage(", "var assises := []\nfunc vitrage(", 1)
s = s.replace(', ["quetes", ', ', ["_quetes", ', 1); open(os.path.join(A, "monde.gd"), "w").write(s)
r("niveau.gd", ("	entrer()\n	# le bord", "	set_meta(\"murs\", murs.duplicate(true))\n	entrer()\n	# le bord"))
r("lieux/terminal.gd", ("ruine = k == 2", "ruine = false"))
h = open(os.path.join(A, "lieux/hotel.gd")).read(); h = re.sub(r'	M\.d\.boite_r\("drap", Vector3\(150.*\n', "", h); open(os.path.join(A, "lieux/hotel.gd"), "w").write(h)
r("lieux/dehors.gd", ("	_crash(); ", "	"))
t = open(os.path.join(A, "lieux/sol.gd")).read()
t = re.sub(r"	for a in \[\[-60, -655.*\n", "", t); t = re.sub(r'	M\.avion\("gros", 560, 752.*\n', "", t)
i = t.index("	for i in 46:"); j = t.index("func train("); t = t[:i] + "\n" + t[j:]
i = t.index("	# autour : la campagne"); j = t.index("# ----", i); t = t[:i] + "\n" + t[j:]
t = t.replace('"lampe_bleue" if M.alea.randf() < 0.7 else "lampe_eteinte"', '"lampe_bleue"').replace('"lampe" if M.alea.randf() < 0.55 and p[1] > 0 else "lampe_eteinte"', '"lampe"').replace("(x + 1000) / 200 % 4 == 1", "true")
open(os.path.join(A, "lieux/sol.gd"), "w").write(t)
m = open(os.path.join(A, "meubles.gd")).read()
m = m.replace("	var t: int = M.alea.randi() % 6\n", '	var t: int = M.alea.randi() % 5\n	if genre == "nid": return\n	if t == 1 and genre in ["arrivees", "hall", "embarquement"]: t = 3\n	if t == 3 and genre == "terrasse": t = 0\n', 1)
m = re.sub(r"^(static func eboulis\(.*?\) -> void:)(.*)$", r"\1\n	return\n	\2", m, count=1, flags=re.M); i = m.index("			for k in am: papier("); j = m.index("tache(M, [\"d_sang0\", \"d_sang1\", \"d_traine\"]", i); j = m.index("\n", j); m = m[:i] + "			pass" + m[j:]
m = m.replace('	match genre:\n		"arrivees":\n			if k % 5', '	if genre == "nid": return\n	match genre:\n		"arrivees":\n			if k % 5', 1)
open(os.path.join(A, "meubles.gd"), "w").write(m)
# sans écran, Godot ne garde pas les copies posées une à une : on les donne d'un seul bloc
k = open(os.path.join(R, "scripts/kit.gd")).read(); a0 = "	for i in xf.size():\n		mm.set_instance_transform(i, xf[i])\n"
if a0 in k: open(os.path.join(R, "scripts/kit.gd"), "w").write(k.replace(a0, "	var bl := PackedFloat32Array()\n	for t: Transform3D in xf: bl.append_array([t.basis.x.x, t.basis.y.x, t.basis.z.x, t.origin.x, t.basis.x.y, t.basis.y.y, t.basis.z.y, t.origin.y, t.basis.x.z, t.basis.y.z, t.basis.z.z, t.origin.z])\n	mm.buffer = bl\n"))
r("lieux/terminal.gd", ('["ANNULÉ" if i % 5 != 3 else "RETARDÉ", 9.0, R]', '[["À L’HEURE", "OUVERT", "À L’HEURE", "RETARDÉ", "ATTERRI"][i % 5], 9.0, R if i % 5 == 3 else Color("#7fd08a")]'))
ici = os.path.dirname(os.path.abspath(__file__))
open(os.path.join(R, "sortir.gd"), "w").write(open(os.path.join(ici, "sortir.gd")).read())
open(os.path.join(R, "sortir.tscn"), "w").write('[gd_scene format=3]\n[ext_resource type="Script" path="res://sortir.gd" id="1"]\n[node name="S" type="Node3D"]\nscript = ExtResource("1")\n')
print("prêt")
