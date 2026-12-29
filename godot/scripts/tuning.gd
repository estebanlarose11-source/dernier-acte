class_name Tuning extends RefCounted
## Le tuning : tout ce qu'on peut changer sur une voiture ou une moto. Les choix sont dans « tun » (voiture du garage et Auto), les nombres sont ici.
## Aucun niveau demandé : l'argent décide. Les pièces ajoutées (ailerons, jupes, échappements…) sont fabriquées sur la silhouette de chaque modèle (tools/art/profils.py).
# ───── la mécanique : [nom, ce que ça change, les trois étapes, prix de base]
const M := {
	"mot": ["Moteur", "Plus de vitesse de pointe et de meilleures reprises", ["Filtre et reprogrammation", "Arbres à cames", "Préparation course"], [600, 1800, 5000]],
	"turbo": ["Turbo", "Des accélérations bien plus fortes", ["Petit turbo", "Gros turbo", "Double turbo"], [1200, 3200, 8000]],
	"boite": ["Boîte de vitesses", "Des rapports plus courts, une meilleure pointe", ["Boîte sport", "Boîte courte", "Boîte séquentielle"], [700, 2000, 5200]],
	"frein": ["Freins", "Elle s’arrête plus court", ["Plaquettes sport", "Gros disques", "Disques en carbone"], [350, 1100, 3600]],
	"pneu": ["Pneus", "Elle colle à la route", ["Pneus sport", "Semi-lisses", "Pneus de course"], [300, 900, 2400]],
	"poids": ["Allègement", "Plus légère : plus vive partout", ["Sièges retirés", "Capot en carbone", "Tout en carbone"], [500, 1900, 6500]],
	"blinde": ["Blindage", "Encaisse les balles et les chocs, un peu plus lourde", ["Portières renforcées", "Vitres épaisses", "Blindage complet"], [1500, 5000, 16000]],
	"nitro": ["Nitro", "Une poussée quand tu appuies sur Maj", ["Une bouteille", "Deux bouteilles", "Kit de course"], [900, 2400, 6000]]}
# ───── l'allure : [nom, les choix, prix de base de chaque choix]
const A := {
	"fin": ["Finition de la peinture", ["Brillante", "Métallisée", "Mate", "Nacrée", "Chromée"], [0, 350, 500, 900, 2200]],
	"deco": ["Décoration", ["Aucune", "Double bande", "Bande décalée", "Toit d’une autre couleur", "Bas de caisse", "Éclairs sur les côtés", "Dégradé", "Camouflage"], [0, 250, 250, 300, 300, 400, 700, 800]],
	"ail": ["Aileron", ["Aucun", "Becquet", "Col de cygne", "Aileron course", "Double étage", "Très grand"], [0, 250, 600, 950, 1300, 1800]],
	"kit": ["Pare-chocs et jupes", ["D’origine", "Lame et jupes", "Kit large", "Kit course"], [0, 700, 1500, 2800]],
	"capot": ["Capot", ["D’origine", "Prise d’air", "Double prise d’air", "Compresseur"], [0, 350, 550, 2500]],
	"echap": ["Échappement", ["D’origine", "Double sortie", "Quatre sorties", "Une grosse sortie", "Sorties sur le côté"], [0, 300, 650, 380, 800]],
	"jan": ["Jantes", ["D’origine", "Japon", "Allemagne", "Angleterre", "Italie", "Amérique", "Berline", "Tout-terrain"], [0, 1100, 1300, 1900, 2200, 1000, 700, 900]],
	"cjan": ["Couleur des jantes", ["D’origine", "Noir", "Or", "Bronze", "Blanc", "Rouge", "Bleu"], [0, 150, 250, 220, 150, 180, 180]],
	"bas": ["Hauteur", ["D’origine", "Un peu plus basse", "Rabaissée", "Au ras du sol", "Surélevée"], [0, 250, 500, 900, 600]],
	"vit": ["Vitres", ["D’origine", "Miroir", "Bleutées", "Dorées", "Rouges"], [0, 250, 200, 300, 220]],
	"neon": ["Néons sous la voiture", ["Aucun", "Bleu", "Violet", "Rouge", "Vert", "Blanc", "Orange", "Rose"], [0, 400, 400, 400, 400, 400, 400, 400]]}
const A2 := {"ail": ["Arrière", ["D’origine", "Top case", "Dosseret", "Ailettes de course"], [0, 180, 220, 600]], "kit": ["Avant et côtés", ["D’origine", "Pare-brise", "Sacoches", "Pare-brise et sacoches"], [0, 200, 260, 420]],
	"echap": ["Échappement", ["D’origine", "Pot court", "Double pot", "Pot long chromé"], [0, 260, 480, 340]], "neon": ["Néons sous la moto", ["Aucun", "Bleu", "Violet", "Rouge", "Vert", "Blanc", "Orange", "Rose"], [0, 250, 250, 250, 250, 250, 250, 250]]}
const DECO2 := ["Aucune", "Double bande", "Bande décalée", "Le haut d’une autre couleur", "Le bas d’une autre couleur", "Éclairs sur les côtés", "Dégradé", "Camouflage"]
const JANTES := ["", "gtr", "911", "720s", "aventador", "police", "e46", "duster"]
const CJAN := ["", "0c0c0e", "c9992e", "7a5230", "e8e8e6", "a01512", "1d4f9e"]
const NEON := ["", "2a6bff", "8a2bff", "ff1d1d", "22ff55", "e8f0ff", "ff7a14", "ff3aa8"]
const PEINT := ["d8d8d6", "f4f1e6", "8b8f94", "3c4046", "0d0e10", "7d1414", "c0161a", "e2561a", "f0a818", "f2d51e", "a9d62a", "2f7a34", "0f3b32", "1f9aa0", "46b4e6", "2a5fd0", "14315e", "5a2a9a", "b03aa0", "f08ab8", "5b1f28", "6b4a2a", "a89c84", "c79a1c"]
const PRIX_PEINT := 150.0
## une réalisation toute faite, un seul clic : [nom, choix, couleur, deuxième couleur]
const TOUT := [
	["Rue discrète", {"fin": 1, "kit": 1, "bas": 1, "echap": 1, "cjan": 1}, "3c4046", "0d0e10"], ["Course", {"fin": 0, "deco": 1, "ail": 3, "kit": 3, "capot": 1, "echap": 1, "jan": 2, "bas": 2}, "c0161a", "f4f1e6"],
	["Nuit de Tokyo", {"fin": 3, "deco": 6, "ail": 4, "kit": 2, "capot": 2, "echap": 3, "jan": 1, "cjan": 2, "bas": 3, "neon": 2}, "5a2a9a", "1f9aa0"], ["Tout noir", {"fin": 2, "ail": 1, "kit": 1, "echap": 2, "cjan": 1, "bas": 2}, "0d0e10", "0d0e10"],
	["Parrain", {"fin": 1, "deco": 4, "echap": 1, "cjan": 2, "vit": 3, "bas": 1}, "14315e", "c79a1c"], ["Bling", {"fin": 4, "ail": 5, "kit": 2, "capot": 3, "echap": 2, "jan": 4, "cjan": 2, "vit": 1, "neon": 6, "bas": 2}, "c79a1c", "0d0e10"]]

static func moto(m: String) -> bool: return Auto.POSTE.has(m)
static func cles(m: String) -> Array: return ["fin", "deco", "ail", "kit", "echap", "cjan", "neon"] if moto(m) else A.keys()
static func fiche(k: String, m: String) -> Array:
	if not moto(m): return A[k]
	return [A.deco[0], DECO2, A.deco[2]] if k == "deco" else A2.get(k, A[k])
## plus la voiture est chère, plus les pièces le sont
static func cher(m: String) -> float: return clampf(pow(float(Auto.CAT[m][1]) / 9000.0, 0.45), 0.55, 7.0)
static func prix(k: String, i: int, m: String) -> float: return roundf(float(fiche(k, m)[2][i]) * cher(m) / 10.0) * 10.0
static func prix_mec(k: String, n: int, m: String) -> float: return roundf(float(M[k][3][n]) * cher(m) / 10.0) * 10.0
static func niv(q: Dictionary, k: String) -> int: return clampi(int(q.get("prep", 0) if k == "mot" else q.get("tun", {}).get(k, 0)), 0, 3)
static func choix(q: Dictionary, k: String) -> int: return clampi(int(q.get("tun", {}).get(k, 0)), 0, 99)
static func compris(m: String, X: Dictionary) -> Dictionary:   # ce qui existe sur ce modèle
	var r := {}
	for k in X: if k in cles(m): r[k] = mini(int(X[k]), fiche(k, m)[1].size() - 1)
	return r
## un choix en toutes lettres : « jantes or », « néons violets »
static func dire(k: String, i: int, m: String) -> String:
	var t: String = str(fiche(k, m)[1][i]).to_lower()
	match k:
		"fin": return "peinture " + t
		"jan": return "jantes " + ["", "japonaises", "allemandes", "anglaises", "italiennes", "américaines", "de berline", "tout-terrain"][i]
		"cjan": return "jantes couleur " + t
		"neon": return "néons " + t
		"vit": return "vitres " + ("miroir" if i == 1 else t)
		"bas": return "caisse " + t
		"echap": return "échappement " + t if i > 2 or moto(m) else t
	return t
static func prix_tout(i: int, m: String) -> float:
	var s := PRIX_PEINT * 2.0; var X := compris(m, TOUT[i][1])
	for k in X: s += prix(k, X[k], m)
	return roundf(s * 0.85 / 10.0) * 10.0
## ce que le tuning a coûté, pour la revente
static func valeur(q: Dictionary) -> float:
	var s := 0.0; var m: String = q.m
	for k in M: for n in niv(q, k): s += prix_mec(k, n, m)
	for k in cles(m): var i := choix(q, k); if i and i < fiche(k, m)[1].size(): s += prix(k, i, m)
	return s

# ───── sur la voiture
## tout poser d'un coup ; sans danger si on le rappelle
static func poser(a: Auto) -> void:
	var T: Dictionary = a.tun; var n := func(k: String) -> int: return clampi(int(T.get(k, 0)), 0, 9)
	var tu: int = mini(n.call("turbo"), 3); var bo: int = mini(n.call("boite"), 3); var po: int = mini(n.call("poids"), 3); var bl: int = mini(n.call("blinde"), 3); var ail: int = n.call("ail"); var ba: int = n.call("bas")
	a.kv = (1.0 + 0.04 * tu + 0.035 * bo) * (1.0 - 0.01 * bl); a.ka = (1.0 + 0.11 * tu + 0.07 * bo + 0.05 * po) * (1.0 - 0.04 * bl); a.kf = 1.0 + 0.16 * mini(n.call("frein"), 3)
	a.kh = 1.0 + 0.05 * mini(n.call("pneu"), 3) + 0.02 * po + (0.015 * ba if ba < 4 else -0.03) + (0.012 * mini(ail, 4)); a.kd = 1.0 - 0.24 * bl; a.nmax = float(mini(n.call("nitro"), 3))
	var c2 := Color(str(T.get("c2", "f4f1e6"))).srgb_to_linear(); var cj: int = mini(n.call("cjan"), CJAN.size() - 1)
	a.caisse.set_instance_shader_parameter("style", Vector4(n.call("fin"), n.call("deco"), n.call("vit"), 0)); a.caisse.set_instance_shader_parameter("deux", Vector4(c2.r, c2.g, c2.b, 1))
	var j := Color(CJAN[cj]).srgb_to_linear() if cj else Color.BLACK; for r in a.roues: r.set_instance_shader_parameter("style", Vector4(0, 0, 0, 1.0 if cj else 0.0)); r.set_instance_shader_parameter("deux", Vector4(j.r, j.g, j.b, 1))
	if is_instance_valid(a.extra) and a.extra: a.extra.queue_free()
	a.extra = null; a.sorties = []; _roues(a, mini(n.call("jan"), JANTES.size() - 1)); a.haut = [0.0, -0.035, -0.07, -0.105, 0.075][mini(ba, 4)] if not moto(a.modele) else 0.0; a.caisse.position.y = a.haut; a.assise = a.haut
	if not T.keys().any(func(k): return k in ["ail", "kit", "capot", "echap", "neon"] and int(T[k]) > 0): return
	a.extra = Node3D.new(); a.caisse.add_child(a.extra); var F := Forge.new(a)
	if moto(a.modele): F.moto(ail, n.call("kit"), n.call("echap"))
	else: F.aileron(ail); F.kit(n.call("kit")); F.capot(n.call("capot")); F.echap(n.call("echap"))
	F.neon(mini(n.call("neon"), NEON.size() - 1))
static func _roues(a: Auto, i: int) -> void:
	if moto(a.modele) or a.roues.size() < 4: return
	var Q := Auto.modeles(a.modele); var q := Auto.modeles(JANTES[i]) if i else Q; a.kroue = Q.r / q.r * float(q.get("k", 1.0)) if i else float(Q.get("k", 1.0))
	for k in 4: a.roues[k].mesh = q["r%d" % k]; a.roues[k].scale = Vector3.ONE * a.kroue

## l'atelier : fabrique les pièces sur la silhouette du modèle
class Forge:
	var a: Auto; var J: Dictionary; var T: Vector3; var H: Array; var W: Array; var B: Array; var nb := 0
	var pe: StandardMaterial3D; var ca: StandardMaterial3D; var ch: StandardMaterial3D; var no: StandardMaterial3D
	func _init(x: Auto) -> void:
		a = x; J = Auto.infos(a.modele); T = Auto.MOD[a.modele].t; H = J.haut; W = J.large; B = J.bas; nb = H.size()
		pe = StandardMaterial3D.new(); pe.albedo_color = a.coul; var f := int(a.tun.get("fin", 0)); pe.roughness = [0.22, 0.30, 0.75, 0.2, 0.06][f]; pe.metallic = [0.25, 0.6, 0.0, 0.4, 1.0][f]; pe.clearcoat_enabled = f != 2; pe.clearcoat = 0.9; pe.clearcoat_roughness = 0.06
		ca = StandardMaterial3D.new(); ca.albedo_color = Color(0.035, 0.036, 0.04); ca.roughness = 0.32; ca.metallic = 0.2; ca.clearcoat_enabled = true; ca.clearcoat = 0.7
		ch = StandardMaterial3D.new(); ch.albedo_color = Color(0.80, 0.81, 0.83); ch.metallic = 1.0; ch.roughness = 0.14; no = StandardMaterial3D.new(); no.albedo_color = Color(0.006, 0.006, 0.007); no.roughness = 0.95
	func zs(i: float) -> float: return ((i + 0.5) / nb - 0.5) * T.z
	func st(z: float) -> int: return clampi(int((z / T.z + 0.5) * nb), 0, nb - 1)
	func h(z: float) -> float: var x := clampf((z / T.z + 0.5) * nb - 0.5, 0, nb - 1.001); return lerpf(H[int(x)], H[int(x) + 1], fposmod(x, 1.0))
	func l(z: float) -> float: return W[st(z)]
	func pose(m: Mesh, p: Vector3, mt: Material, r := Vector3.ZERO) -> MeshInstance3D:
		var n := MeshInstance3D.new(); n.mesh = m; n.position = p; n.rotation = r; n.material_override = mt; n.visibility_range_end = 120.0; a.extra.add_child(n); return n
	func boite(s: Vector3, p: Vector3, mt: Material, r := Vector3.ZERO) -> MeshInstance3D: var m := BoxMesh.new(); m.size = s; return pose(m, p, mt, r)
	func tube(r: float, lg: float, p: Vector3, mt: Material, rot := Vector3(PI / 2, 0, 0), r2 := -1.0) -> MeshInstance3D: var m := CylinderMesh.new(); m.top_radius = r2 if r2 >= 0 else r; m.bottom_radius = r; m.height = lg; m.radial_segments = 20; m.rings = 1; return pose(m, p, mt, rot)
	## une aile : profil d'avion, étirée en largeur, les bouts qui tombent un peu
	func aile(w: float, corde: float, ep: float, chute: float) -> ArrayMesh:
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var N := 14; var K := 16
		for i in N + 1:
			var x := (float(i) / N * 2.0 - 1.0); var y := -chute * pow(absf(x), 3.0); var q := corde * (1.0 - 0.10 * x * x)
			for k in K + 1:
				var t := float(k) / K * TAU; var u := (1.0 - cos(t)) / 2.0; var e := ep * 2.6 * (0.6 * sqrt(u) - 0.25 * u - 0.35 * u * u) * (1.0 if t < PI else -0.55); s.set_smooth_group(0); s.add_vertex(Vector3(x * w / 2, y + e - 0.10 * corde * 4.0 * u * (1.0 - u), q * (0.5 - u)))
		for i in N: for k in K: var b := i * (K + 1) + k; for z in [b, b + 1, b + K + 1, b + 1, b + K + 2, b + K + 1]: s.add_index(z)
		s.generate_normals(); return s.commit()
	func aileron(k: int) -> void:
		if k <= 0: return
		# un coffre plat, ou un hayon : dans ce cas l'aileron prolonge le toit
		var ar := -T.z / 2; var pente := (h(ar + 0.50) - h(ar + 0.12)) / 0.38; var toit := 0.0; for x in H: toit = maxf(toit, x)
		var hay := pente > 0.42 or h(ar + 0.15) > toit * 0.86; var z := ar + 0.20
		if hay:
			for i in nb: if H[i] > toit * 0.955: z = zs(i); break
		var y := h(z + 0.03); var w := (l(ar + 0.4) if not hay else l(0.0) * 0.86) * 1.86; w = clampf(w, 1.05, 1.86)
		if k == 1: pose(aile(w * 0.94, 0.24, 0.035, 0.015), Vector3(0, y + 0.03, z - (0.10 if hay else 0.02)), pe, Vector3(-0.12, 0, 0)); boite(Vector3(w * 0.80, 0.035, 0.10), Vector3(0, y + 0.004, z + 0.02), pe); return
		var hh: float = [0, 0, 0.13, 0.19, 0.17, 0.31][k] * (0.62 if hay else 1.0); var zz := z - (0.12 if hay else 0.02); var c := 0.27 if k < 5 else 0.34; var mt: Material = pe if k == 2 else ca
		pose(aile(w, c, 0.04, 0.03 if k == 2 else 0.0), Vector3(0, y + hh, zz), mt, Vector3(-0.10, 0, 0))
		if k >= 4: pose(aile(w * 0.98, c * 0.62, 0.03, 0.0), Vector3(0, y + hh + 0.13, zz - 0.12), mt, Vector3(-0.32, 0, 0))
		for s in [-1.0, 1.0]:
			if k > 2: boite(Vector3(0.014, 0.17 if k < 4 else 0.27, c * 1.12), Vector3(s * w / 2, y + hh + (0.0 if k < 4 else 0.04), zz - 0.02), pe if k != 3 else ca)
			var px: float = s * w * (0.30 if k != 2 else 0.36); boite(Vector3(0.02, hh + 0.05, 0.13), Vector3(px, y + hh / 2 - 0.02, zz + 0.05), ca if k > 2 else pe, Vector3(0.22 if k > 2 else 0.0, 0, 0)); boite(Vector3(0.05, 0.012, 0.17), Vector3(px, h(zz + 0.08) + 0.004, zz + 0.08), ca)
	## une lame qui suit le bas de la carrosserie entre deux tranches
	func lame(Z: Array, dec: float, y: float, ep: float, mt: Material) -> void:
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var P := []
		for z in Z: P.append(Vector2(l(z) + dec, z))
		for i in P.size() - 1:
			var p: Vector2 = P[i]; var q: Vector2 = P[i + 1]
			for f in [[Vector3(-p.x, y, p.y), Vector3(-q.x, y, q.y), Vector3(q.x, y, q.y), Vector3(p.x, y, p.y)], [Vector3(p.x, y - ep, p.y), Vector3(q.x, y - ep, q.y), Vector3(-q.x, y - ep, q.y), Vector3(-p.x, y - ep, p.y)], [Vector3(p.x, y, p.y), Vector3(q.x, y, q.y), Vector3(q.x, y - ep, q.y), Vector3(p.x, y - ep, p.y)], [Vector3(-p.x, y - ep, p.y), Vector3(-q.x, y - ep, q.y), Vector3(-q.x, y, q.y), Vector3(-p.x, y, p.y)]]: for g in [0, 1, 2, 0, 2, 3]: s.add_vertex(f[g])
		var u: Vector2 = P[-1]; var v: Vector2 = P[0]; for f in [[Vector3(-u.x, y, u.y), Vector3(-u.x, y - ep, u.y), Vector3(u.x, y - ep, u.y), Vector3(u.x, y, u.y)], [Vector3(v.x, y, v.y), Vector3(v.x, y - ep, v.y), Vector3(-v.x, y - ep, v.y), Vector3(-v.x, y, v.y)]]: for g in [0, 1, 2, 0, 2, 3]: s.add_vertex(f[g])
		s.generate_normals(); var m := s.commit(); var mm := mt.duplicate() as StandardMaterial3D; mm.cull_mode = BaseMaterial3D.CULL_DISABLED; pose(m, Vector3.ZERO, mm)
	func kit(k: int) -> void:
		if k <= 0: return
		var C: Array = Auto.MOD[a.modele].c; var R: float = Auto.MOD[a.modele].r; var av := T.z / 2; var bas := clampf(minf(B[nb - 3], B[nb - 5]), 0.10, 0.30); var d: float = [0, 0.02, 0.05, 0.045][k]; var mt: Material = ca if k != 2 else pe
		lame([av - 0.62, av - 0.45, av - 0.28, av - 0.14, av - 0.05, av + 0.015 + d * 0.6], d * 0.35, bas + 0.03, 0.022, ca)
		if k == 3: for s in [-1.0, 1.0]: for i in 2: boite(Vector3(0.015, 0.10, 0.22), Vector3(s * (l(av - 0.3) + 0.05), bas + 0.10 + i * 0.13, av - 0.34), ca, Vector3(0.25, s * 0.18, 0)); boite(Vector3(0.12, 0.012, 0.20), Vector3(s * (l(av - 0.3) + 0.03), bas + 0.10 + i * 0.13, av - 0.36), ca, Vector3(0.22, 0, 0))
		# les jupes, entre les roues
		var z0: float = C[2].z + R + 0.07; var z1: float = C[0].z - R - 0.07; var L := []; for i in nb: if zs(i) > z0 + 0.1 and zs(i) < z1 - 0.1: L.append(W[i])
		L.sort(); var x: float = L[L.size() / 2] if L else T.x * 0.44; var yb := clampf(B[nb / 2], 0.12, 0.34)
		for s in [-1.0, 1.0]: boite(Vector3(0.07 + d, 0.075, z1 - z0), Vector3(s * (x - 0.02 + d / 2), yb + 0.015, (z0 + z1) / 2), mt); boite(Vector3(0.10 + d, 0.014, z1 - z0 + 0.06), Vector3(s * (x + d * 0.8), yb - 0.028, (z0 + z1) / 2), ca)
		# élargisseurs d'ailes
		if k == 2 or k == 3:
			for c in C:
				arche(signf(c.x), clampf(minf(l(c.z), minf(l(c.z - R), l(c.z + R)) + 0.02), absf(c.x) + 0.02, absf(c.x) + 0.10), c.y - a.haut, c.z, R, mt)
		# le diffuseur
		var ar := -T.z / 2; var y2 := clampf(B[2] + 0.04, 0.17, 0.38); var w := l(ar + 0.2) * 1.5; boite(Vector3(w, 0.018, 0.40), Vector3(0, y2 - 0.01, ar + 0.16), ca, Vector3(0.22, 0, 0)); for i in (4 if k < 3 else 7): boite(Vector3(0.014, 0.075, 0.34), Vector3(w * ((i + 0.5) / (4.0 if k < 3 else 7.0) - 0.5) * 0.92, y2 - 0.035, ar + 0.13), ca, Vector3(0.16, 0, 0))
	## un élargisseur : un arc plat posé sur l'aile, au-dessus de la roue
	func arche(s: float, x: float, y: float, z: float, R: float, mt: Material) -> void:
		var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); var N := 28; var S := [[0.035, -0.10], [0.035, 0.035], [0.055, 0.050], [0.105, 0.030], [0.125, -0.10]]; var K := S.size()
		for i in N + 1: var u := lerpf(-0.10, PI + 0.10, float(i) / N); for q in S: t.set_smooth_group(1); t.add_vertex(Vector3(s * (x + q[1]), y + sin(u) * (R + q[0]), z + cos(u) * (R + q[0])))
		for i in N: for k in K - 1: var b := i * K + k; for q in [b, b + 1, b + K, b + 1, b + K + 1, b + K]: t.add_index(q)
		t.generate_normals(s < 0); var mm := mt.duplicate() as StandardMaterial3D; mm.cull_mode = BaseMaterial3D.CULL_DISABLED; pose(t.commit(), Vector3.ZERO, mm)
	func capot(k: int) -> void:
		if k <= 0: return
		var av := T.z / 2; var C: Array = Auto.MOD[a.modele].c; var z: float = C[0].z - 0.02; var toit := 0.0; for x in H: toit = maxf(toit, x)
		while z > 0.4 and h(z - 0.35) > toit * 0.80: z += 0.05
		z = minf(z, av - 0.45); var y := h(z); var p := -atan2(h(z - 0.2) - h(z + 0.2), 0.4) * -1.0
		if k == 3:
			boite(Vector3(0.44, 0.16, 0.46), Vector3(0, y + 0.05, z), ch); for i in 6: boite(Vector3(0.46, 0.012, 0.44), Vector3(0, y + 0.0 + i * 0.022, z), ca)
			boite(Vector3(0.40, 0.13, 0.26), Vector3(0, y + 0.20, z + 0.02), ch); for s in [-0.115, 0.115]: tube(0.085, 0.05, Vector3(s, y + 0.21, z + 0.16), no)
			for s in [-0.24, 0.24]: tube(0.07, 0.03, Vector3(s * 0.6, y + 0.08, z + 0.25), ca)
			return
		for s in ([0.0] if k == 1 else [-0.30, 0.30]):
			var w := 0.52 if k == 1 else 0.24; var m := PrismMesh.new(); m.left_to_right = 1.0; m.size = Vector3(0.62, 0.115, w); pose(m, Vector3(s, y + 0.045, z), pe if k == 1 else ca, Vector3(p, -PI / 2, 0) if false else Vector3(0, -PI / 2, 0)).basis = Basis(Vector3.RIGHT, p) * Basis(Vector3.UP, -PI / 2)
			boite(Vector3(w * 0.90, 0.065, 0.02), Vector3(s, y + 0.055 + sin(-p) * 0.31, z + 0.302 * cos(p)), no, Vector3(p, 0, 0))
	func echap(k: int) -> void:
		var ar := -T.z / 2; var y := clampf(B[1] + 0.045, 0.22, 0.46); var w := l(ar + 0.15); var L := []
		match k:
			1: L = [[-w * 0.58, 0.042], [w * 0.58, 0.042]]
			2: L = [[-w * 0.66, 0.040], [-w * 0.50, 0.040], [w * 0.50, 0.040], [w * 0.66, 0.040]]
			3: L = [[-w * 0.52, 0.072]]
			4:
				var C: Array = Auto.MOD[a.modele].c; var z: float = C[2].z + Auto.MOD[a.modele].r + 0.32; var yb := clampf(B[nb / 2], 0.12, 0.34) - 0.02
				for s in [-1.0, 1.0]: for i in 2: var x := l(z) + 0.02; tube(0.036, 0.22, Vector3(s * x, yb, z + i * 0.13), ch, Vector3(0, 0, PI / 2)); tube(0.029, 0.004, Vector3(s * (x + 0.112), yb, z + i * 0.13), no, Vector3(0, 0, PI / 2)); a.sorties.append(Vector3(s * (x + 0.12), yb, z + i * 0.13))
		for q in L: tube(q[1], 0.24, Vector3(q[0], y, ar + 0.10), ch); tube(q[1] * 0.80, 0.005, Vector3(q[0], y, ar - 0.0215), no); tube(q[1] * 1.12, 0.03, Vector3(q[0], y, ar - 0.005), ch); a.sorties.append(Vector3(q[0], y, ar - 0.03))
	func moto(ail: int, kit_: int, ech: int) -> void:
		var P: Dictionary = Auto.POSTE[a.modele]; var C: Array = Auto.MOD[a.modele].c; var s_: Vector3 = P.selle; var ar := -T.z / 2; var z2 := maxf(ar + 0.16, s_.z - 0.46); var y2 := maxf(h(z2), s_.y - 0.05)
		match ail:
			1: boite(Vector3(0.40, 0.012, 0.30), Vector3(0, y2 + 0.05, z2), ca); boite(Vector3(0.40, 0.24, 0.38), Vector3(0, y2 + 0.18, z2), pe); boite(Vector3(0.41, 0.016, 0.39), Vector3(0, y2 + 0.235, z2), ca); boite(Vector3(0.10, 0.04, 0.012), Vector3(0, y2 + 0.20, z2 - 0.195), ch)
			2: boite(Vector3(0.24, 0.20, 0.06), Vector3(0, y2 + 0.16, z2 + 0.02), ca, Vector3(-0.22, 0, 0)); for s in [-1.0, 1.0]: tube(0.010, 0.42, Vector3(s * 0.12, y2 + 0.08, z2 - 0.01), ch, Vector3(-0.22, 0, 0))
			3: for s in [-1.0, 1.0]: boite(Vector3(0.17, 0.012, 0.11), Vector3(s * 0.27, P.guidon.y - 0.14, P.guidon.z + 0.20), ca, Vector3(0.18, 0, s * -0.22)); boite(Vector3(0.012, 0.09, 0.12), Vector3(s * 0.352, P.guidon.y - 0.165, P.guidon.z + 0.20), ca)
		if kit_ & 1:
			var m := StandardMaterial3D.new(); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(0.10, 0.12, 0.14, 0.42); m.roughness = 0.04; m.metallic_specular = 0.9; m.cull_mode = BaseMaterial3D.CULL_DISABLED; var c := CylinderMesh.new(); c.top_radius = 0.15; c.bottom_radius = 0.24; c.height = 0.44; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 24
			var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in 12: for j in 6:
				for q in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: var u: float = (float(i + q[0]) / 12.0 - 0.5) * 2.0; var v: float = float(j + q[1]) / 6.0; s.add_vertex(Vector3(u * (0.23 - 0.09 * v * v), v * 0.42, -0.10 * u * u - 0.24 * v))
			s.generate_normals(); pose(s.commit(), Vector3(0, P.guidon.y - 0.03, P.guidon.z + 0.27), m)
		if kit_ & 2: for s in [-1.0, 1.0]: boite(Vector3(0.15, 0.27, 0.42), Vector3(s * 0.25, minf(y2 - 0.16, C[1].y + 0.32), C[1].z + 0.0), ca); boite(Vector3(0.158, 0.04, 0.43), Vector3(s * 0.25, minf(y2 - 0.16, C[1].y + 0.32) + 0.09, C[1].z), pe); boite(Vector3(0.012, 0.12, 0.03), Vector3(s * 0.332, minf(y2 - 0.16, C[1].y + 0.32) + 0.05, C[1].z + 0.1), ch)
		var y: float = C[1].y + 0.02
		if ech: var N := [-1.0] if ech != 2 else [-1.0, 1.0]; var lg: float = [0.0, 0.30, 0.42, 0.72][ech]; for s in N: var p := Vector3(s * 0.19, y + (0.10 if ech < 3 else -0.10), C[1].z + (0.10 if ech < 3 else 0.12)); var r := Vector3(PI / 2 + (0.24 if ech < 3 else 0.04), 0, 0); tube(0.052, lg, p, ch if ech != 1 else ca, r); var d := Basis.from_euler(r).y * (lg / 2 + 0.01) * -1.0; d = d if d.z < 0 else -d; tube(0.040, 0.03, p + d, ch, r); tube(0.032, 0.036, p + d, no, r); a.sorties.append(p + d * 1.1)
	func neon(i: int) -> void:
		if i <= 0: return
		var c := Color(Tuning.NEON[i]); var m := QuadMesh.new(); m.size = Vector2(T.x + 1.7, T.z + 1.5); m.orientation = PlaneMesh.FACE_Y; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.albedo_texture = Tuning._halo(); s.albedo_color = Color(c.r, c.g, c.b) * 1.25; s.disable_fog = true
		var n := pose(m, Vector3(0, 0.035 - a.haut, 0), s); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var o := OmniLight3D.new(); o.light_color = c; o.light_energy = 2.2; o.omni_range = 3.2; o.position = Vector3(0, 0.22, 0); o.distance_fade_enabled = true; o.distance_fade_begin = 22.0; o.distance_fade_length = 10.0; a.extra.add_child(o)
		var li := StandardMaterial3D.new(); li.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; li.albedo_color = c.lightened(0.35); if not Tuning.moto(a.modele): for x in [-1.0, 1.0]: tube(0.012, T.z * 0.42, Vector3(x * T.x * 0.36, 0.14, 0), li)
static var _h: ImageTexture
static func _halo() -> ImageTexture:
	if _h: return _h
	var g := Image.create_empty(64, 96, false, Image.FORMAT_RGBA8)
	for y in 96: for x in 64: var d := Vector2(maxf(0, absf(x - 31.5) / 32.0 - 0.42) / 0.58, maxf(0, absf(y - 47.5) / 48.0 - 0.62) / 0.38).length(); var v := pow(clampf(1.0 - d, 0, 1), 2.0); g.set_pixel(x, y, Color(v, v, v, 1))
	_h = ImageTexture.create_from_image(g); return _h
