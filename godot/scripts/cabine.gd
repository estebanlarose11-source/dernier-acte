class_name Cabine extends Createur
## La cabine d'essayage : on enfile tout ce qu'on veut, on se voit tourner, et on ne paie qu'à la fin. « chez » : la même chose à la maison, avec seulement ce qu'on possède.
var chez := false
var remise := 1.0
var rayon := "tshirts"
var titre := "La cabine d’essayage"
var _dep := ""             # l'allure en entrant
var _pied: VBoxContainer
var _grille: GridContainer
var _coul: VBoxContainer
var _onglets := {}
var _info: Label

func _init(s: Sons = null, t := "", maison := false, r := 1.0, ray := "") -> void:
	super._init(s); chez = maison; remise = r; if t: titre = t
	if ray: rayon = ray
	_dep = a
func _prevoir() -> void: _lire(rayon)
func _lire(r: String) -> void: var F := femme_de(a); Avance.doucement(Avance.habits(contenu(r).filter(func(x): return x[0] < 3).map(func(x): return Habits.modele(x[0], x[1], F))), true)
static func femme_de(x: String) -> bool: return "Female" in x
func q() -> Array: return Habits.lire(a)
## ce qu'un rayon contient pour ce corps : [[sorte, clé]…]
func contenu(r: String) -> Array:
	var L := []; var F := femme_de(a)
	for i in 5: for k in Habits.TABLES[i]: if Habits.rayon(i, k) == r and Habits.va(i, k, F) and (not chez or Habits.possede(i, k)): L.append([i, k])
	return L
static func sorte(r: String) -> int:
	for i in 5: for k in Habits.TABLES[i]: if Habits.rayon(i, k) == r: return i
	return 0
func _page() -> void:
	for c in _v.get_children(): _v.remove_child(c); c.queue_free()
	_onglets.clear(); _v.add_theme_constant_override("separation", 12); _t(_v, titre, 46, Hud.T1); var g := HFlowContainer.new(); g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6); _v.add_child(g)
	for r in Habits.RAYONS:
		if remise < 1.0 and r == "costumes" or contenu(r).is_empty(): continue
		var b := _b(g, Habits.RAYONS[r], func(): aller(r), 18); b.toggle_mode = true; b.set_pressed_no_signal(r == rayon); _onglets[r] = b
	if _onglets.is_empty(): _t(_v, "Ta penderie est vide. Les magasins de vêtements en ont pour tous les goûts.", 21, Hud.T3)
	elif not _onglets.has(rayon): rayon = _onglets.keys()[0]; _onglets[rayon].set_pressed_no_signal(true)
	_grille = GridContainer.new(); _grille.columns = 3; _grille.add_theme_constant_override("h_separation", 8); _grille.add_theme_constant_override("v_separation", 8); _v.add_child(_grille); _coul = VBoxContainer.new(); _coul.add_theme_constant_override("separation", 8); _v.add_child(_coul); _pied = VBoxContainer.new(); _pied.add_theme_constant_override("separation", 10); _v.add_child(_pied); _tout()
func _tout() -> void: _articles(); _couleurs(); _addition()
func aller(r: String) -> void:
	rayon = r; _lire(r); for k in _onglets: _onglets[k].set_pressed_no_signal(k == r)
	_vers = 1.0 if r in ["chapeaux", "lunettes"] else 0.0; _tout()
func _vider(n: Node) -> void: for c in n.get_children(): n.remove_child(c); c.queue_free()
func _articles() -> void:
	_vider(_grille); var Q := q()
	for x in contenu(rayon):
		var i: int = x[0]; var k: String = x[1]; var b := _b(_grille, Habits.TABLES[i][k][0], func(): essayer(i, k), 19); b.toggle_mode = true; b.set_pressed_no_signal(Q[i][0] == k); b.custom_minimum_size = Vector2(250, 62); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.text += "\n" + ("À toi" if Habits.possede(i, k) else Campagne.eur(prix(i, k)))
func prix(i: int, k: String) -> float: return roundf(Habits.prix(i, k) * remise)
## enfile une pièce, ou l'enlève si on la portait
func essayer(i: int, k: String) -> void:
	var Q := q(); Q[i] = ["", 0, 0] if Q[i][0] == k else [k, 0, 0]; _mettre(Q); _tout()
func _mettre(Q: Array) -> void: a = a.get_slice("|", 0) + "|" + Allure.ecrire(Allure.lire(a)) + Habits.ecrire(Q); _habiller()
func teinter(i: int, c: int) -> void: var Q := q(); Q[i][1] = c; _mettre(Q)
func orner(i: int, m: int) -> void: var Q := q(); Q[i][2] = m; _mettre(Q)
func nouer(c: int) -> void: var Q := q(); Q[5] = c; _mettre(Q)
func _couleurs() -> void:
	_vider(_coul); if _onglets.is_empty(): return
	var i := sorte(rayon); var Q := q(); if Q[i][0] == "" or Habits.rayon(i, Q[i][0]) != rayon: _t(_coul, "Clique pour enfiler, clique encore pour enlever.", 19, Hud.T3, Color(Hud.IVOIRE, 0.65)); return
	if i != 4: _bande("Couleur", Q[i][1], func(c): teinter(i, c))
	if int(Habits.opt(i, Q[i][0], "c")): _bande("Cravate", Q[5], nouer)
	if int(Habits.opt(i, Q[i][0], "m")):
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); _coul.add_child(h); _t(h, "Motif", 22, Hud.T2, Hud.OR).custom_minimum_size.x = 110; var g := HFlowContainer.new(); g.custom_minimum_size.x = 660; g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6); h.add_child(g); var L := []
		for m in Habits.MOTIFS: if m[0] < 10 or i == 0: var b := _b(g, m[1], func(): orner(i, m[0]); for w in L: w[0].set_pressed_no_signal(w[1] == m[0]), 17); b.toggle_mode = true; b.set_pressed_no_signal(Q[i][2] == m[0]); L.append([b, m[0]])
func _bande(n: String, ici: int, f: Callable) -> void:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); _coul.add_child(h); _t(h, n, 22, Hud.T2, Hud.OR).custom_minimum_size.x = 110; var L := []; var C: Array = Allure.TISSUS
	for k in C.size():
		var b := Button.new(); b.custom_minimum_size = Vector2(34, 42); b.tooltip_text = C[k][0]; b.focus_mode = FOCUS_NONE; h.add_child(b); L.append(b)
		b.pressed.connect(func(): _clic(); f.call(k); for w in L.size(): _pastille(L[w], C[w][1], w == k)); _pastille(b, C[k][1], k == ici)
## les pièces portées qui ne sont pas encore à soi
func panier() -> Array: var Q := q(); return range(5).filter(func(i): return Q[i][0] != "" and Habits.va(i, Q[i][0], femme_de(a)) and not Habits.possede(i, Q[i][0])).map(func(i): return [i, Q[i][0]])
func total() -> float: return panier().reduce(func(s, x): return s + prix(x[0], x[1]), 0.0)
func _addition() -> void:
	_vider(_pied); var P := panier(); var x := total(); var ok := Empire.peut(x)
	_info = _t(_pied, "Sur toi : " + ", ".join(P.map(func(z): return str(Habits.TABLES[z[0]][z[1]][0]))) if P else ("Tout ce que tu portes est à toi." if not chez else "Change-toi autant que tu veux."), 20, Hud.T3, Color(Hud.IVOIRE, 0.8)); _info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _info.custom_minimum_size.x = 780
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); _pied.add_child(h); var b := _b(h, ("Payer %s et sortir avec" % Campagne.eur(x)) if P else "Garder cette tenue", payer, 27); b.disabled = not ok; b.add_theme_color_override("font_color", Hud.OR)
	_b(h, "Tout enlever", func(): _mettre(Habits.VIDE.duplicate(true)); _tout(), 22); _b(h, "Annuler", func(): fini.emit(false), 22); if not ok: _t(_pied, "Il te manque de l’argent. Enlève une pièce ou reviens plus tard.", 20, Hud.T3, Hud.ROUGE.lightened(0.3))
func payer() -> bool:
	for z in panier(): if not Habits.acheter(z[0], z[1], remise): return false
	if sons: sons.jouer("zip")
	Allure.garder(a); fini.emit(true); return true
