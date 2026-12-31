class_name Meneur extends Node3D
## L'activité du groupe, dans la rue : le GPS d'étape en étape, les préparations d'un braquage (observer les lieux, prendre le matériel), et le vote pour abandonner (F1 oui, F2 non).
## Les règles sont dans operation.gd. Tout le monde a le même état : ici chacun ne fait que montrer, et l'hôte valide.
const OBSERVE := 5.0          # secondes devant la vitrine
var jv; var _t := 0.0; var _vu := ""; var _sac: Node3D; var _ou := ""; var _tv := 0.0
var sondage: Sondage
func _init(j) -> void: jv = j; name = "Meneur"
var _indices := {}      # étape -> ce qui attend au sol, ou la personne à aborder
## un très gros coup : les papiers et l'entrée du moment. Sans activité lancée, rien n'attend dehors
func _gros() -> String: var l := Operation.id().trim_prefix("b_"); return l if Operation.id().begins_with("b_") and Grand.G.has(l) else ""
func _poser_indices() -> void:
	var l := _gros(); var voulu := {}
	if l and not jv.piece: for g in ["piste0", "piste1", "acces"]: var e := _attend(g); if e and (g == "acces" or Enigme.piste(l, int(g[-1]))[1] == ""): voulu[g] = e.ou
	for g in _indices.keys(): if voulu.get(g, "") != _indices[g].get_meta("ou"): _indices[g].queue_free(); _indices.erase(g)
	for g in voulu:
		if _indices.has(g) or not jv.ville.lieux.has(voulu[g]): continue
		var o: Dictionary = jv.ville.lieux[voulu[g]]; if o.porte.distance_to(jv.ici()) > 90.0: continue
		var n := Node3D.new(); n.set_meta("ou", voulu[g]); add_child(n); _indices[g] = n; var c := Vector3(o.dir.z, 0, -o.dir.x); var p: Vector3 = o.porte + o.dir * 1.0 - c * (2.1 if g == "piste0" else (2.9 if g == "piste1" else 3.7)); p.y = Ville.sol(p.x, p.z); n.position = p; n.rotation.y = atan2(o.dir.x, o.dir.z)
		var a := Enigme.acces(l); if g != "acces": Materiel.poser(n, "colis", Vector3.ZERO, 0.5, 1.2, 1); _feuille(n)
		elif a == "tenue": Materiel.poser(n, "sac_postal", Vector3.ZERO, 0.4, 1.0, 1)
		else: var m := "Business_Male_03" if a == "badge" else "Business_Male_05"; var h := Perso.new(m); n.add_child(h); h.equiper(null); h.jouer(Perso.CLIPS.phone if a == "badge" else "idle_neutral_01")
func _feuille(n: Node3D) -> void: var i := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.21, 0.004, 0.297); var m := StandardMaterial3D.new(); m.albedo_color = Color(0.93, 0.90, 0.82); b.material = m; i.mesh = b; i.position = Vector3(0.05, 0.36, 0.0); i.rotation.y = 0.6; n.add_child(i)
func _trouve(i: int) -> void:
	var l := _gros(); if l == "": return
	Enigme.lire(l, i); Operation.noter("piste%d" % i); Campagne.garder(); jv.sons.jouer("ok"); jv.ouvrir("papiers", l)
func _entree() -> void:
	var l := _gros(); if l == "": return
	var a := Enigme.acces(l); if a == "complice" and not Empire.payer(Enigme.prix(l)): jv.sons.jouer("non"); jv.dire("Il veut %s" % Campagne.eur(Enigme.prix(l)), "bad"); return
	Enigme.obtenir(l); Operation.noter("acces"); Campagne.garder(); jv.sons.jouer("zip" if a != "complice" else "billets"); jv.dire(Enigme.ACCES[a][3], "or")
## dans un lieu où l'on entre (le casino, la Fosse) : le papier est à un endroit précis
func dedans(p: Vector3, L: Array) -> void:
	var l := _gros(); if l == "" or not jv.piece: return
	for i in 2:
		var q := Enigme.piste(l, i); if q[1] == "" or not _attend("piste%d" % i): continue
		if not (q[0] == "casino" and jv.piece is Casino or q[0] == "fosse" and jv.piece is Cage): continue
		var w: Vector3 = p - jv.piece.o - jv.piece.pts[q[1]]; var d := Vector2(w.x, w.z).length(); if d < 2.6: L.append(jv._a("op_piste%d" % i, "Prendre le papier : %s" % Operation.petit(q[2]), 0.1, 1.2, _trouve.bind(i)))
func _ready() -> void: _vu = signe(); sondage = Sondage.new(); add_child(sondage); sondage.dire = func(x, c): jv.dire(x, c)
static func signe() -> String: return "%s/%d" % [Operation.id(), Operation.rang()] if Operation.en_cours() else ""
## où mène l'étape en cours ; null : n'importe où
func but() -> Variant:
	if not Operation.en_cours() or jv.detenu or Operation.histoire(): return null
	var e := Operation.etape(); return Catalogue.ou(jv, str(e.get("ou", ""))) if e else null
func guider() -> bool:
	if not Operation.en_cours(): return false
	var b = but(); if b == null: jv.dire(Operation.etape().get("h", "") if Operation.etape() else "", "aide"); return not Operation.etape().is_empty()
	jv.guide.aller(b, Operation.etape().t); return true
func pas(dt: float) -> void:
	_t -= dt; if _t > 0.0: return
	_t = 0.4; sondage.pas(0.4); Operation.avancer(); var s := signe()
	if s != _vu:
		var avant := _vu; _vu = s; var neuve := avant.get_slice("/", 0) != s.get_slice("/", 0)
		if s == "": jv.guide.effacer(); jv.sons.jouer("sting")
		elif not Operation.histoire():
			var e := Operation.etape(); if e.is_empty(): return
			if neuve: jv.hud.carte("Activité", Operation.fiche().n, Operation.fiche().d)
			else: jv.sons.jouer("ok"); jv.dire("Étape faite. Ensuite : " + Operation.petit(e.t), "or")
			if but() != null: guider()
			else: jv.guide.effacer()
	_materiel(); _poser_indices()
## le sac de matériel attend devant l'endroit prévu, tant que personne du groupe ne l'a pris
func _attend(g: String) -> Dictionary:
	if not Operation.en_cours() or Operation.histoire(): return {}
	var L := Operation.etapes(); for i in L.size(): if L[i].get("g", "") == g and not Operation.faite(i): return L[i]
	return {}
func _materiel() -> void:
	var e := _attend("materiel"); var k: String = e.get("ou", "") if e else ""
	if k == _ou: return
	_ou = k; if is_instance_valid(_sac) and _sac: _sac.queue_free()
	_sac = null; if k == "" or not jv.ville.lieux.has(k): return
	var o: Dictionary = jv.ville.lieux[k]; var c := Vector3(o.dir.z, 0, -o.dir.x); var p: Vector3 = o.porte + o.dir * 1.1 + c * 2.3; p.y = Ville.sol(p.x, p.z); _sac = Node3D.new(); add_child(_sac); _sac.position = p; _sac.rotation.y = atan2(o.dir.x, o.dir.z)
	Materiel.poser(_sac, "colis", Vector3(0, 0, 0), 0.3, 1.7, 1); Materiel.poser(_sac, "colis", Vector3(0.42, 0, 0.1), -0.4, 1.5, 1); Materiel.poser(_sac, "colis", Vector3(0.18, 0.28, 0.02), 0.9, 1.3, 1)
func actions(p: Vector3, L: Array) -> void:
	if jv.auto or jv.piece or not Operation.en_cours(): return
	if is_instance_valid(_sac) and _sac and _sac.position.distance_to(p) < 2.4: L.append(jv._a("op_mat", "Prendre le matériel du braquage", 0.6, 1.2, func(): Operation.noter("materiel"); jv.sons.jouer("zip"); jv.dire("Matériel récupéré : les perceuses iront plus vite", "or"); _materiel()))
	if _gros(): for g in _indices:
		var d: float = _indices[g].position.distance_to(p); if d > 2.4: continue
		if g != "acces": L.append(jv._a("op_" + g, "Fouiller : %s" % Operation.petit(Enigme.piste(_gros(), int(g[-1]))[2]), 0.5, 1.6, _trouve.bind(int(g[-1]))))
		else: var a: String = Enigme.acces(_gros()); L.append(jv._a("op_acces", Enigme.ACCES[a][2] % ([Campagne.eur(Enigme.prix(_gros()))] if a == "complice" else []), 0.5, 1.6, _entree))
	var e := _attend("repere"); if e.is_empty() or not jv.ville.lieux.has(e.ou): return
	var o: Dictionary = jv.ville.lieux[e.ou]; var d: float = o.porte.distance_to(p)
	if d < 16.0: L.append(jv._a("op_rep", "Observer les lieux", 0.7, OBSERVE, func(): Operation.noter("repere"); jv.sons.jouer("ok"); jv.dire("Entrées, caméras, rondes : tout est noté. L’alarme partira plus tard", "or")))
func marques() -> Array:
	var L := []; if is_instance_valid(_sac) and _sac and _sac.position.distance_to(jv.ici()) < 60.0: L.append([_sac.position + Vector3.UP * 1.2, "Le matériel", Color("ffd25a")])
	if _gros(): for g in _indices: if _indices[g].position.distance_to(jv.ici()) < 60.0: L.append([_indices[g].position + Vector3.UP * (2.1 if g == "acces" and Enigme.acces(_gros()) != "tenue" else 1.0), "Un papier" if g != "acces" else {"badge": "Un employé", "tenue": "Les tenues", "complice": "Ton contact"}[Enigme.acces(_gros())], Color("ffd25a")])
	if jv.piece and _gros(): for i in 2: var q := Enigme.piste(_gros(), i); if q[1] and _attend("piste%d" % i) and (q[0] == "casino" and jv.piece is Casino or q[0] == "fosse" and jv.piece is Cage): L.append([jv.piece.o + jv.piece.pts[q[1]] + Vector3.UP * 1.3, "Un papier", Color("ffd25a")])
	return L

## la question posée à tout le groupe, en ville comme au QG
class Sondage extends CanvasLayer:
	var dire := func(_x, _c): pass
	var _p: PanelContainer; var _q := ""; var _t := 0.0
	func _init() -> void: layer = 9; process_mode = PROCESS_MODE_ALWAYS
	func pas(dt: float) -> void:
		var s := Operation.arret(); var q := "" if s.is_empty() else str(s.get("nom", ""))
		if s and Reseau.role != "invite":
			_t += dt; var n: String = Operation.fiche().n; var r := Operation.depouiller(maxi(1, Reseau.nb()), _t); if r: _t = 0.0; Reseau.mot("« %s » : %s" % [n, "tout le monde lâche l’affaire" if r > 0 else "on continue"], "aide"); if Reseau.a_plusieurs(): Reseau.gang.a_tous("annonce", ["« %s » : %s" % [n, "tout le monde lâche l’affaire" if r > 0 else "on continue"], "aide"])
		elif s.is_empty(): _t = 0.0
		if s and s.v.has(str(Reseau.moi_i)): q = ""
		if q == _q: return
		_q = q; if is_instance_valid(_p) and _p: _p.queue_free()
		_p = null; if q == "": return
		_p = PanelContainer.new(); _p.add_theme_stylebox_override("panel", Menus.carte(Color(0.03, 0.06, 0.10, 0.94), Hud.OR, 20, 14)); add_child(_p); _p.anchor_left = 0.5; _p.anchor_right = 0.5; _p.offset_top = 150; _p.grow_horizontal = Control.GROW_DIRECTION_BOTH; var v := VBoxContainer.new(); _p.add_child(v)
		for z in [["%s veut abandonner « %s »" % [q, Operation.fiche().get("n", "")], 26, Hud.OR], ["Les préparations et la progression seront perdues", 21, Hud.IVOIRE], ["F1 : d’accord        F2 : on continue", 24, Color.WHITE]]: var l := Label.new(); l.text = z[0]; l.add_theme_font_override("font", Hud.T2); l.add_theme_font_size_override("font_size", z[1]); l.add_theme_color_override("font_color", z[2]); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	func _unhandled_key_input(e: InputEvent) -> void:
		if _q != "" and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_F1, KEY_F2]: Operation.voter(e.physical_keycode == KEY_F1); pas(0.0); get_viewport().set_input_as_handled()
