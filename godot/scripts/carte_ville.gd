class_name CarteVille extends Control
## Le radar au coin de l'écran. Le dessin de la ville vient de PlanRues, la grande carte (touche M) est dans GrandeCarte.
const ICONES := {"planque": ["P", "d9a653"], "garage": ["G", "c0721c"], "tailleur": ["T", "a4508a"], "concession": ["A", "5a7fd0"], "avocat": ["F", "8fb0d0"], "neon": ["N", "e0308f"], "velvet": ["V", "c02040"], "hangar": ["H", "50c070"], "bijouterie": ["B", "6fd0e0"], "banque": ["€", "e8e2c8"],
	"kebab": ["R", "e07040"], "burger": ["R", "e07040"], "cafe": ["R", "e07040"], "sport": ["S", "e0a030"], "golf": ["O", "8fd070"], "port": ["Q", "4aa0c0"], "fourriere": ["X", "6a88c8"],
	"galerie": ["B", "e0c080"], "souveraine": ["B", "ffd25a"], "casinof": ["B", "ffd25a"], "raffinerie": ["B", "ffd25a"], "r_loups": ["X", "3fae5a"], "r_freres": ["X", "e08a2a"], "r_cercle": ["X", "9a6af0"], "train": ["B", "e0c080"], "yacht": ["B", "e0c080"], "police": ["1", "5a8cff"], "hopital": ["2", "3fd0a0"], "caserne": ["3", "ff6a4a"], "casino": ["J", "e0b040"], "usine": ["U", "b98ad0"], "p_hangar": ["H", "d0a060"], "p_siege": ["S", "f0c860"], "rubis": ["N", "e0405a"], "g_box": ["K", "6fb0d8"], "g_quai": ["K", "6fb0d8"], "g_show": ["K", "6fb0d8"], "g_bunker": ["K", "6fb0d8"], "b_studio": ["L", "d07a9a"], "b_deux": ["L", "d07a9a"], "b_loft": ["L", "d07a9a"], "b_bourg": ["L", "d07a9a"], "b_villa": ["L", "d07a9a"], "b_pent": ["L", "d07a9a"]}
var jv: JeuVille
var ech := 1.0               # points par mètre
const ROND := "shader_type canvas_item; uniform float r = 150.0; uniform int mode = 0; varying vec2 p; void vertex(){ p = VERTEX - vec2(r); } void fragment(){ float d = length(p); vec3 c = COLOR.rgb; float l = dot(c, vec3(0.3, 0.6, 0.1)); if (mode == 1) c = mix(c, vec3(0.42 + l * 1.3, 0.05 + l * 0.25, 0.05 + l * 0.2), 0.82); if (mode == 2) c = mix(c, vec3(0.05 + l * 0.25, 0.12 + l * 0.5, 0.55 + l * 1.3), 0.82); COLOR = vec4(c * mix(1.0, 0.62, smoothstep(r * 0.4, r, d)), COLOR.a * (1.0 - smoothstep(r - 1.5, r, d))); }"
static var _sh: Shader
var _fond: Node2D   # pas un Control : hors du centre-ville, le radar se viderait
var _mf := ShaderMaterial.new()
func teinter(k: int) -> void: (material as ShaderMaterial).set_shader_parameter("mode", k); _mf.set_shader_parameter("mode", k)
func _init(v: JeuVille) -> void:
	if _sh == null: _sh = Shader.new(); _sh.code = ROND
	var m := ShaderMaterial.new(); m.shader = _sh; material = m; jv = v; clip_contents = true; mouse_filter = MOUSE_FILTER_IGNORE; PlanRues.batir(jv.ville)
	_mf.shader = Shader.new(); _mf.shader.code = ROND.replace("varying vec2 p;", "uniform vec2 centre; uniform float ech = 1.0; varying vec2 p;").replace("p = VERTEX - vec2(r);", "p = (VERTEX - centre) * ech;")
	_fond = Node2D.new(); _fond.material = _mf; _fond.show_behind_parent = true; _fond.draw.connect(func(): PlanRues.dessiner(_fond)); add_child(_fond)
func _process(dt: float) -> void:
	var v: float = jv.auto.vit.length() if jv.auto else 0.0; ech = lerpf(ech, clampf(0.95 - v * 0.016, 0.42, 0.95) if jv.auto else 1.05, 1.0 - exp(-dt * 1.6))
	var i := jv.ici(); var c := Vector2(i.x, i.z); _fond.scale = Vector2.ONE * ech; _fond.position = size / 2 - c * ech; _mf.set_shader_parameter("centre", c); _mf.set_shader_parameter("ech", ech); queue_redraw()
## chaque lettre de repère : son dessin et sa famille (les filtres de la grande carte)
const SIGNES := {"➤": ["epingle", "but"], "★": ["etoile", "but"], "v": ["maison", "coups"], "◐": ["masque", "but"], "✕": ["barreaux", "but"], "◷": ["chrono", "boutiques"], "1": ["barreaux", "police"], "2": ["croix", "police"], "3": ["alerte", "police"], "P": ["etoile", "chez"], "L": ["maison", "chez"], "U": ["usine", "chez"], "K": ["voiture", "chez"], "G": ["voiture", "boutiques"], "A": ["voiture", "boutiques"], "T": ["chemise", "boutiques"], "F": ["balance", "boutiques"], "€": ["boutique", "boutiques"], "M": ["panier", "boutiques"], "+": ["croix", "boutiques"], "✂": ["ciseaux", "boutiques"],
	"♣": ["arme", "sorties"], "~": ["ancre", "sorties"], "◇": ["maison", "sorties"], "O": ["golf", "sorties"], "✈": ["avion", "sorties"], "h": ["helico", "sorties"], "♥": ["club", "sorties"], "J": ["jeton", "sorties"], "W": ["chrono", "sorties"], "N": ["club", "sorties"], "V": ["club", "sorties"], "H": ["club", "sorties"], "♪": ["onde", "sorties"], "R": ["resto", "sorties"], "Y": ["verre", "sorties"], "S": ["haltere", "sorties"], "D": ["feuille", "trafic"], "C": ["feuille", "trafic"], "B": ["bijou", "coups"], "·": ["crochet", "coups"], "Q": ["ancre", "coups"], "X": ["barreaux", "police"], "!": ["alerte", "police"]}
static func signe(q: Array) -> Array:
	if q[4] == "fourriere": return ["voiture", "police"]
	if q[4] == "banque" or q[1] == "·" and Campagne.genre(q[4]) == "banque": return ["banque", "coups"]
	if q[4].begins_with("f_"): return ["fourgon", "coups"]
	if q[4].begins_with("v_"): return ["maison", "coups"]
	if q[4].begins_with("g_") and not q[1] in ["♪", "K"]: return ["poing", "trafic"]
	return SIGNES.get(q[1], ["epingle", "coups"])
static func pastille(c: CanvasItem, p: Vector2, z: float, im: String, coul: Color, clair := 0.0) -> void:
	c.draw_circle(p + Vector2(0, z * 0.12), z * 1.1, Color(0, 0, 0, 0.35), true, -1, true); c.draw_circle(p, z, coul.darkened(0.62).lerp(coul, clair), true, -1, true); c.draw_arc(p, z, 0, TAU, 32, coul.lightened(0.15 + clair * 0.6), maxf(1.5, z * 0.14), true)
	c.draw_texture_rect(HudVille.icone(im), Rect2(p - Vector2(z, z) * 0.62, Vector2(z, z) * 1.24), false, coul.lightened(0.55))
## les familles de la carte : les objectifs sont toujours là, le reste s'allume si on veut (touche M) et on s'en souvient (Reglages.v.carte)
static func voir(f: String) -> bool: return f == "but" or f in Reglages.v.carte
static func montrer(f: String, oui: bool) -> void:
	var L: Array = Reglages.v.carte.duplicate(); L.erase(f); if oui: L.append(f)
	Reglages.v.carte = L; Reglages.garder()
static func a_moi(k: String) -> bool:
	if k == "planque": return Empire.abri()
	if k in ["p_hangar", "p_siege"]: return Usine.a_moi(k.trim_prefix("p_"))
	if k.begins_with("p_"): return Empire.V().points[k.trim_prefix("p_")].equipe > 0
	return k == "h_mien" or k == "usine" and Usine.a_moi() or k == "rubis" and Nuits.a_moi(k) or Garages.G.has(k) and Garages.a_moi(k) or Immo.BIENS.has(k) and Immo.B(k).a_moi or Empire.COMMERCES.has(k) and Empire.V().commerces[k].a_moi
static func famille(q: Array) -> String:
	var k: String = q[4]; if k in ["histoire", "guide", "coup", "op"] or k.begins_with("vol_") or k.begins_with("cache_") or q[1] == "✕" or k.begins_with("g_") and not q[1] in ["♪", "K"]: return "but"
	if a_moi(k): return "chez"
	return "vendre" if k in ["planque", "usine", "rubis", "p_hangar", "p_siege"] or Garages.G.has(k) or Immo.BIENS.has(k) or Empire.COMMERCES.has(k) else signe(q)[1]
## ce qu'on a à faire maintenant : la mission, ce qui presse, l'étape du guide, et le prochain endroit à braquer. [où, lettre, couleur, nom, clé, une phrase]
func objectifs() -> Array:
	var L := []; for q in jv.aventure.reperes(): L.append([q[0], q[1], q[2], q[3], q[4], jv.aventure.mot])
	for q in jv.gangs.reperes(): L.append([q[0], q[3], q[2], q[1], "g_" + q[1], "À ne pas laisser traîner"])
	for q in jv.gare.reperes(): if q[4].begins_with("vol_"): L.append([q[0], q[1], q[2], q[3], q[4], "Va la chercher"])
	if jv.detenu or jv.V.prison: return L
	var e := Conseils.maintenant() if Conseils.actif() else ""; var o = Conseils.lieu(jv, e) if e else null; if o != null and e != "@suite": L.append([o, "➤", Color(Conseils.domaine().coul), Conseils.fiche(e)[0], "guide", Conseils.domaine().n])
	var bo = jv.meneur.but() if jv.meneur else null; if bo != null: L.append([bo, "★", Color("ffd25a"), Operation.etape().t, "op", Operation.titre()]); return L      # une activité est lancée : on ne propose rien d'autre
	if Empire.abri(): for k in Campagne.LIEUX: if not Campagne.LIEUX[k].has("bientot") and jv.ville.lieux.has(k) and int(Campagne.LIEUX[k].rang) <= Campagne.palier() and int(Campagne.C.faits.get(k, 0)) == 0: L.append([jv.ville.lieux[k].porte, "➤", Color("e6c98a"), "Braque : " + nom(k), "coup", "À voler : %s" % Campagne.LIEUX[k].but]); break
	return L
var _buts := []; var _tb := -1e9
func buts() -> Array:      # les mêmes, recalculés trois fois par seconde : pour l'écran
	var n := Time.get_ticks_msec() / 1000.0; if n - _tb > 0.33: _tb = n; _buts = objectifs()
	return _buts
var _vus := []; var _tv := -1e9
func visibles() -> Array:      # ceux du radar, relus trois fois par seconde : les relire tous à chaque image prenait le tiers du temps de calcul du jeu
	var n := Time.get_ticks_msec() / 1000.0; if n - _tv > 0.33: _tv = n; _vus = reperes().filter(func(q): return voir(famille(q)))
	return _vus
func reperes(tout := false) -> Array:
	var L := []; for k in jv.ville.lieux: var i: Array = ICONES.get(k, ["€" if Empire.COMMERCES.has(k) else "·", "7fbf8a" if Empire.COMMERCES.has(k) else "c8b48a"]); L.append([jv.ville.lieux[k].porte, i[0], Color("7fd08a") if Foyer.est(k) and Immo.B(k).a_moi or k == "usine" and Usine.a_moi() or k == "rubis" and Nuits.a_moi(k) or Garages.a_moi(k) and k != "planque" else Color(i[1]), nom(k), k])
	for k in Empire.POINTS: L.append([jv.point(k), "D", Color("7fbf5a") if jv.V.points[k].equipe else Color("8a9a78"), Empire.POINTS[k].n + (" (à toi)" if jv.V.points[k].equipe else (" (%s)" % Bandes.GANGS[Bandes.de(k)].n if Bandes.tient(k) else "")), "p_" + k, Color(Bandes.GANGS[Bandes.de(k)].coul) if Bandes.tient(k) else Color("e2473d")])
	for k in Empire.ZONES: var s: Array = Dehors.D.sites[k]; L.append([Vector3(s[0], 0, s[2]), "C", Color("d07a50"), Empire.ZONES[k].n, "z_" + k])
	if Progression.acces("techno") and Empire.techno().ce_soir and (jv.V.commerces.c_comptoir.a_moi or Empire.techno().ouvert): L.append([jv.nuit.porte("techno").porte, "♪", Color("5af07a"), "Soirée techno : %s" % Empire.techno().T.n, "g_techno"])
	for s in jv.V.scenes: L.append([Vector3(s.x, 0, s.z), "!", Color("ff8a3a") if s.k == "feu" else Color("5a8cff"), s.nom, "s_%d" % int(s.x)])
	L.append([jv.geole.porte().porte, "X", Color("8fa3b8"), "Maison d’arrêt", "prison"])
	L.append_array(jv.gare.reperes()); L.append_array(jv.ciel.reperes()); if jv.traque: L.append_array(jv.traque.reperes()); L.append_array(jv.aventure.reperes())
	if jv.montee: L.append_array(jv.montee.reperes())
	if jv.nature: L.append_array(jv.nature.reperes())
	for q in (objectifs() if tout else buts()): if q[4] in ["guide", "coup", "op"] or q[4].begins_with("g_"): L.append(q)
	for i in jv.fourgon.A.size(): var z: Dictionary = jv.fourgon.A[i]; if jv.fourgon.connu(z.k): L.append([z.p, str(i + 1), Color("e8b030"), "Arrêt %d du fourgon : %s" % [i + 1, nom(z.k)], "f_" + z.k])
	for o in jv.ville.magasins: var z: Array = {"s_bar": ["Y", "c08ae0"], "s_pharma": ["+", "3fd070"], "s_market": ["M", "f0a040"], "a_salon": ["✂", "c08ae0"], "s_montre": ["◷", "f0d080"], "s_arme": ["A", "d0523a"], "s_mode": ["T", "a4508a"]}.get(o.salle, ["R", "e07040"]); if tout or o.porte.distance_to(jv.ici()) < 320.0: L.append([o.porte, z[0], Color(z[1]), Magasin.joli(o.nom), "m_%d" % o.id])
	if tout: for o in jv.ville.bats: if jv.V.reperes.has(str(o.id)): L.append([o.porte, "v", Color("c8b48a"), "Adresse repérée, " + PlanRues.rue(o.porte), "v_%d" % o.id])
	return L
static func nom(k: String) -> String: return Garages.G[k].n + ("" if Garages.a_moi(k) else " (à vendre)") if Garages.G.has(k) else Immo.BIENS[k].n + ("" if Immo.B(k).a_moi else " (à vendre)") if Immo.BIENS.has(k) else Campagne.LIEUX[k].n if Campagne.LIEUX.has(k) else (Empire.COMMERCES[k].n if Empire.COMMERCES.has(k) else {"golf": "Golf de Montrevel", "police": "Commissariat", "hopital": "Hôpital Saint-Aubin", "caserne": "Caserne des pompiers", "casino": "Le Casino du Lac", "rubis": "Le Rubis" + ("" if Nuits.a_moi("rubis") else " (à vendre)"), "usine": "L’usine" if Usine.a_moi() else "Atelier à vendre", "p_hangar": "Ton hangar" if Usine.a_moi("hangar") else "Grand hangar (à vendre)", "p_siege": "Ton siège" if Usine.a_moi("siege") else "Immeuble et halle (à vendre)", "planque": "Le QG" if Empire.abri() else "Le QG (à vendre)", "garage": "Garage Mirko", "tailleur": "Lison, tailleur", "concession": "Prestige Automobiles", "avocat": "Maître Ferrand, avocat", "neon": "Néon, boîte de nuit", "velvet": "Le Velvet, boîte de nuit", "hangar": "Hangar 9", "kebab": "Istanbul Grill", "burger": "Burger Royal", "cafe": "Café du Marché", "sport": "La Forge, sport", "port": "Les docks", "fourriere": "La fourrière"}.get(k, k))
func pos(p: Vector3) -> Vector2: var c := jv.ici(); return size / 2 + Vector2(p.x - c.x, p.z - c.z) * ech
func _draw() -> void:
	var L := jv.guide.voie; if jv.gps != null and L.size() > 1:
		var K := PackedVector2Array(); for q in L: K.append(pos(Vector3(q.x, 0, q.y)))
		draw_polyline(K, Color(0.03, 0.05, 0.09, 0.8), 9.0); draw_polyline(K, Hud.OR, 5.0)
	var R := visibles()
	for q in R:
		var p := pos(q[0]); var hors: bool = p.distance_to(size / 2) > size.x / 2 - 16; if hors and not (q[4] == "planque" and Empire.abri() or q[4] in ["histoire", "guide", "coup"] or q[4].begins_with("g_") and not q[1] in ["K", "♪"] or q[4] == Immo.chez()): continue
		if hors: p = size / 2 + (p - size / 2).normalized() * (size.x / 2 - 18)
		var c: Color = q[2]
		if q[1] == "D": c = Color("7fd06a") if q[2] == Color("7fbf5a") else q[5]
		pastille(self, p, 11.5, signe(q)[0], c)
	if jv.gps != null:
		var p := pos(jv.gps); if p.distance_to(size / 2) > size.x / 2 - 16: p = size / 2 + (p - size / 2).normalized() * (size.x / 2 - 18)
		pastille(self, p, 13.0, "drapeau", Hud.OR, 0.25)
	# la police : un cône vers la voiture la plus proche, un gyrophare sur chacune
	var P = jv.vie.flics.map(func(f): return f.a) + jv.vie.circ.filter(func(c): return c.a.modele == "police").map(func(c): return c.a); var pr: Auto = null
	for f in jv.gangs.autos: var q := pos(f.a.position); if Rect2(Vector2.ZERO, size).has_point(q): draw_circle(q, 7, Color("10131f")); draw_circle(q, 5.5, Color(Bandes.GANGS[f.g].coul))
	for a2: Auto in P: if pr == null or jv.vie.dist(a2.position) < jv.vie.dist(pr.position): pr = a2
	if pr and jv.vie.dist(pr.position) < 170: _cone(pos(pr.position) - size / 2)
	for a2: Auto in P: var q := pos(a2.position); draw_circle(q, 9, Color(1, 0.2, 0.15, 0.4)); draw_texture_rect(HudVille.icone("gyro"), Rect2(q - Vector2(8, 8), Vector2(16, 16)), false, Color("ff5a48") if fposmod(jv.vie.t * 2, 1) < 0.5 or jv.vie.etoiles == 0 else Color("5a8cff"))
	var F = jv.fourgon; if F.etat != "absent" and (F.a != null and jv.vie.dist(F.ici()) < 140 or Progression.acces("hacker")): var q := pos(F.ici()); if Rect2(Vector2.ZERO, size).has_point(q) and q.distance_to(size / 2) < size.x / 2 - 8: draw_rect(Rect2(q - Vector2(9, 6), Vector2(18, 12)), Color("10131f")); draw_rect(Rect2(q - Vector2(7, 4), Vector2(14, 8)), Color("ffc53a")); draw_rect(Rect2(q + Vector2(2, -4), Vector2(3, 8)), Color("10131f"))
	if jv.vie.etoiles and not jv.vie.vus: draw_circle(pos(jv.vie.der), 60 * ech, Color(1, 0.3, 0.2, 0.18))
	if is_instance_valid(jv.mienne) and jv.mienne and jv.mienne != jv.auto: draw_circle(pos(jv.mienne.position), 4.5, Hud.IVOIRE)
	for ami in jv.coop.A.values():   # les amis : une flèche de leur couleur, au bord du radar s'ils sont loin
		if ami.dans != -1: continue
		var q := pos(ami.p); if q.distance_to(size / 2) > size.x / 2 - 14: q = size / 2 + (q - size / 2).normalized() * (size.x / 2 - 14)
		var f3 := Vector2(sin(ami.yaw), cos(ami.yaw)); var g3 := Vector2(-f3.y, f3.x); draw_circle(q, 11, Color(0.03, 0.05, 0.08, 0.85)); draw_colored_polygon(PackedVector2Array([q + f3 * 10, q - f3 * 6 + g3 * 6, q - f3 * 3, q - f3 * 6 - g3 * 6]), Reseau.COUL[ami.i])
	var m := pos(jv.ici()); var c2 = jv.auto.cap if jv.auto else jv.j.lacet; var f2 := Vector2(sin(c2), cos(c2)); var g2 := Vector2(-f2.y, f2.x); draw_colored_polygon(PackedVector2Array([m + f2 * 12, m - f2 * 7 + g2 * 7, m - f2 * 3, m - f2 * 7 - g2 * 7]), Color.WHITE)
func _cone(d: Vector2) -> void:
	var V := PackedVector2Array([size / 2]); for i in 11: V.append(size / 2 + Vector2.from_angle(d.angle() - 0.34 + i * 0.068) * size.x / 2)
	draw_colored_polygon(V, Color(0.9, 0.12, 0.1, 0.42)); draw_line(V[0], V[1], Color(1, 0.35, 0.3, 0.8), 1.5); draw_line(V[0], V[11], Color(1, 0.35, 0.3, 0.8), 1.5)
