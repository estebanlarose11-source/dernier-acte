class_name PagesSoc extends PagesComptes
## Les pages des entreprises et des employés. Les mêmes au téléphone (étroit), sur l'ordinateur du QG (large) et à la porte de l'entreprise. Règles : societes.gd, salaries.gd, delegue.gd.
static var sur := {}; static var soc := ""; static var volet := "jour"; static var qui := ""      # l'entreprise ouverte, son volet, l'employé ouvert
const VOLETS := {"jour": "Aujourd’hui", "gens": "L’équipe", "plus": "Améliorer", "sale": "Argent sale", "vente": "Revendre"}
const VERT := Color("7fd08a"); const ROUGE := Color("ff9a86"); const BLEU := Color("5fa8d8")
var ici := false      # on est sur place : on peut ouvrir la caisse et servir
var quand_gps := Callable()
static func image(k: String) -> Texture2D: var i := Images.de("soc/" + k); return i if i else Images.de("lieux/commerce")
func _jauge(p: Node, x: float, c := Hud.OR, h := 8.0) -> void:
	var f := Panel.new(); f.custom_minimum_size = Vector2(0, h); f.size_flags_horizontal = Control.SIZE_EXPAND_FILL; f.add_theme_stylebox_override("panel", Mobile.st(Color(1, 1, 1, 0.10), 4)); p.add_child(f); var g := Panel.new(); g.add_theme_stylebox_override("panel", Mobile.st(c, 4)); f.add_child(g); g.anchor_right = clampf(x, 0.0, 1.0); g.anchor_bottom = 1.0
func _paire(p: Node, a: String, b: String, c := Color.WHITE) -> void: var h := HBoxContainer.new(); p.add_child(h); _t(h, a, 19, null, Color(1, 1, 1, 0.7)); var l := _t(h, b, 21, Hud.T2, c); l.size_flags_horizontal = Control.SIZE_SHRINK_END; l.autowrap_mode = TextServer.AUTOWRAP_OFF
func _grille(p: Node, n: int) -> GridContainer: var g := GridContainer.new(); g.columns = n if W > 900 else maxi(1, n / 2); g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 12); g.size_flags_horizontal = Control.SIZE_EXPAND_FILL; p.add_child(g); return g
func _tuiles(p: Node, L: Array) -> void: var g := _grille(p, 4); for q in L: var b := _c(g); _t(b, q[0], 17, null, Color(1, 1, 1, 0.62)); _t(b, q[1], 27, Hud.T1, q[2] if q.size() > 2 else Color.WHITE)
func _dire(ok: bool, t: String, non := "Pas assez d’argent") -> void: mot = t if ok else non; sons.jouer("billets" if ok else "non"); refaire.call()
func _achat(p: Node, t: String, prix: float, f: Callable, dit := "", ok := true) -> Button: return _b(p, "%s   %s" % [t, Campagne.gros(prix)], func(): _dire(f.call(), dit), ok and Empire.peut(prix), Color("2c6a3c"))
static func etat(k: String) -> Array:
	var S := Societes.soucis(k); return [S[0], ROUGE] if S else ["Ouvert, ça tourne" if Societes.ouverte(k) else "Fermé à cette heure", VERT if Societes.ouverte(k) else Color(1, 1, 1, 0.65)]
# ───── toutes les entreprises
func liste(v: Node, large: float) -> void:
	W = large; if qui: fiche(v, large); return
	if soc: une(v, large); return
	var B := Societes.bilan(); _tuiles(v, [["À toi", "%d sur %d" % [B.n, Empire.COMMERCES.size()]], ["Bénéfice par jour", Campagne.gros(B.net), VERT if B.net >= 0 else ROUGE], ["Recette du jour", Campagne.gros(B.ca)], ["Dans les caisses", Campagne.gros(B.caisse), Hud.OR]])
	if mot: _t(_c(v, Color(Hud.OR, 0.16)), mot, 20, Hud.T2, Hud.OR)
	var K := Empire.COMMERCES.keys(); K.sort_custom(func(x, y): return Empire.COMMERCES[x].prix < Empire.COMMERCES[y].prix if Societes.a(x) == Societes.a(y) else Societes.a(x))
	var g := _grille(v, 3 if W > 900 else 1)
	for k in K:
		var D: Dictionary = Empire.COMMERCES[k]; var a := Societes.a(k); var b := _c(g, Color(0.12, 0.26, 0.34, 0.75) if a else Color(1, 1, 1, 0.06)); b.custom_minimum_size.x = (W - 60) / 3 - 36 if W > 900 else 0.0
		var im := Images.cadre(b, image(k), (W - 60) / 3 - 36 if W > 900 else W - 60, 118.0); im.modulate = Color.WHITE if a else Color(0.65, 0.68, 0.72); _t(b, D.n, 24, Hud.T2)
		if a: var e := etat(k); _t(b, e[0], 18, null, e[1]); _paire(b, "Bénéfice prévu", Campagne.gros(Societes.prevu(k)) + " / jour", VERT if Societes.prevu(k) >= 0 else ROUGE); _paire(b, "Équipe", "%d sur %d" % [Salaries.de(k).size(), Societes.places(k)])
		else: _t(b, D.bonus, 17, null, Color(1, 1, 1, 0.7)); _paire(b, "Prix", Campagne.gros(D.prix), Hud.OR); _paire(b, "Peut gagner", Campagne.gros(D.gain) + " / jour")
		_b(_rang(b), "Gérer" if a else "Voir", func(): soc = k; volet = "jour"; mot = ""; refaire.call())
# ───── une entreprise
func une(v: Node, large: float) -> void:
	W = large; if qui: fiche(v, large); return
	var k := soc; var D: Dictionary = Empire.COMMERCES[k]; var c := Societes.C(k); if not ici: var r := _rang(v); _b(r, "‹  Toutes les entreprises", func(): soc = ""; mot = ""; refaire.call()); if quand_gps.is_valid(): _b(r, "Y aller", func(): quand_gps.call(k))
	if W > 900 and not ici: Images.cadre(v, image(k), W, 250.0)
	if not ici: _t(v, D.n, 40, Hud.T1)
	if mot: _t(_c(v, Color(Hud.OR, 0.16)), mot, 20, Hud.T2, Hud.OR)
	if not c.a_moi: _acheter(v, k, D); return
	var e := etat(k); _t(v, "%s  ·  %s" % [Societes.taille(k), e[0]], 21, Hud.T2, e[1]); var o := _rang(v); for q in VOLETS: _b(o, VOLETS[q], func(): volet = q; mot = ""; refaire.call(), true, Color(BLEU, 0.55) if volet == q else Color(1, 1, 1, 0.10))
	call("_v_" + volet, v, k, c, D)
func _acheter(v: Node, k: String, D: Dictionary) -> void:
	var b := _c(v); _t(b, D.bonus, 22, Hud.T3, Hud.OR); _paire(b, "Ouvert", "jour et nuit" if D.a - D.de >= 24 else "de %d h à %d h" % [D.de, D.a % 24]); _paire(b, "Bénéfice quand tout tourne", Campagne.gros(D.gain) + " / jour", VERT); _paire(b, "Remboursé en", "%d jours environ" % ceili(D.prix / float(D.gain))); _paire(b, "Pour tourner à fond", "%d personnes" % Societes.besoin(k)); _paire(b, "Argent sale accepté", "%s par heure" % Campagne.gros(Empire.vitesse(k)))
	_t(b, "Au début, c’est toi qui ouvres, sers et vas chercher la marchandise. Chaque employé en prend une partie.", 18, null, Color(1, 1, 1, 0.7)); _achat(_rang(b), "Acheter l’entreprise", D.prix, func(): return Societes.acheter(k), "Elle est à toi. Il manque quelqu’un pour ouvrir.")
func _v_jour(v: Node, k: String, c: Dictionary, D: Dictionary) -> void:
	if Societes.PB.has(c.pb):
		var P: Array = Societes.PB[c.pb]; var b := _c(v, Color(0.45, 0.14, 0.10, 0.75) if c.pb != "commande" else Color(0.12, 0.34, 0.20, 0.8)); _t(b, P[0], 26, Hud.T1); _t(b, P[1], 20, null, Color(1, 1, 1, 0.85)); var h := _rang(b)
		for i in P[3].size(): var p := Societes.prix_pb(k, i); _b(h, P[3][i][0] + ("   " + Campagne.gros(p) if p > 0 else ""), func(): mot = Societes.regler(k, i); sons.jouer("ok" if mot else "non"); mot = mot if mot else "Pas assez d’argent"; refaire.call(), p <= 0 or Empire.peut(p))
	_tuiles(v, [["Recette du jour", Campagne.gros(c.j.ca)], ["Dépenses du jour", Campagne.gros(c.j.dep)], ["Salaires par jour", Campagne.gros(Salaries.paie(k))], ["Bénéfice prévu par jour", Campagne.gros(Societes.prevu(k)), VERT if Societes.prevu(k) >= 0 else ROUGE]])
	var g := _grille(v, 2); var b := _c(g); _t(b, "Ce qui se passe sans toi", 22, Hud.T2, Hud.OR); var n := Societes.auto(k)
	for i in range(1, 5): _t(b, ("✓  " if n >= i else "·  ") + Societes.AUTO[i], 19, null, Color.WHITE if n >= i else Color(1, 1, 1, 0.45))
	if n == 0: _t(b, Societes.AUTO[0], 19, null, ROUGE)
	b = _c(g); _paire(b, "Clients", "%d %%" % roundi(c.cli * 100)); _jauge(b, c.cli, BLEU); _paire(b, "Réputation", "%d sur 100" % int(c.rep)); _jauge(b, c.rep / 100.0, Hud.OR); _paire(b, "Hier", "%s de recette, %s de bénéfice" % [Campagne.gros(c.h.ca), Campagne.gros(c.h.ca - c.h.dep - c.h.sal)]); _paire(b, "Rentabilité", "%s %% par jour" % str(snappedf(Societes.rentable(k) * 100.0, 0.1)).replace(".", ","))
	g = _grille(v, 2); b = _c(g); _t(b, "La réserve : %s" % Societes.F[k][3], 22, Hud.T2, Hud.OR); _jauge(b, c.stock / maxf(1.0, Societes.reserve(k)), VERT if c.stock > Societes.reserve(k) * 0.25 else ROUGE); _paire(b, "De quoi vendre", "%s jours" % str(snappedf(c.stock / maxf(1.0, Societes.plein(k)), 0.1)).replace(".", ",")); _paire(b, "Valeur du stock", Campagne.gros(c.stock * Societes.cout(k)))
	var h2 := _rang(b); var p := Societes.prix_stock(k); if p >= 1: _achat(h2, "Se faire livrer", p, func(): return Societes.commander(k), "La réserve est pleine")
	if p >= 1 and quand_gps.is_valid(): _b(h2, "Aller la chercher : %s" % Campagne.gros(Societes.prix_stock(k, false)), func(): quand_gps.call("stock:" + k))
	b = _c(g); _t(b, "La caisse", 22, Hud.T2, Hud.OR); _t(b, Campagne.eur(c.caisse), 34, Hud.T1); _t(b, "La recette part toute seule à la banque." if n >= 3 else "Passe la prendre : au-delà de deux jours et demi, elle attire les voleurs.", 18, null, Color(1, 1, 1, 0.65)); if n < 3: _b(_rang(b), "Prendre la recette" if ici else "Il faut être sur place", func(): var x := Societes.encaisser(k); _dire(x > 0, "%s portés à la banque" % Campagne.eur(x), "La caisse est vide"), ici and c.caisse >= 1, Color("2c6a3c"))
	b = _c(v); _t(b, "Donner un coup de main", 22, Hud.T2, Hud.OR); _t(b, "Tu as servi : ça compte encore %d h." % ceili(c.aide) if c.aide > 0 else "Passe derrière le comptoir et sers les clients : pendant %d heures, elle tourne comme avec une personne de plus." % int(Societes.AIDE), 19, null, Color(1, 1, 1, 0.75))
	if c.ops: _t(v, "Réglé sans toi : " + ", ".join(c.ops.map(func(q): return "%s (jour %d)" % [(q[1] as String).to_lower(), q[0]])), 18, Hud.T4, Color(1, 1, 1, 0.6))
func _v_gens(v: Node, k: String, _c0: Dictionary, _D: Dictionary) -> void:
	_t(v, "%d sur %d places. Il en faut %d pour tourner à fond, plus un responsable." % [Salaries.de(k).size(), Societes.places(k), Societes.besoin(k)], 19, null, Color(1, 1, 1, 0.7)); equipe(v, k)
func _v_plus(v: Node, k: String, c: Dictionary, _D: Dictionary) -> void:
	var g := _grille(v, 2)
	for a in Societes.AM:
		var n := Societes.n_am(k, a); var b := _c(g); _t(b, Societes.AM[a][0], 23, Hud.T2); _t(b, Societes.AM[a][1], 18, null, Color(1, 1, 1, 0.7)); _jauge(b, n / 3.0); var p := Societes.prix_am(k, a)
		if p > 0: _achat(_rang(b), "Niveau %d" % (n + 1), p, func(): return Societes.ameliorer(k, a), "C’est fait. Passe voir le résultat.")
		else: _t(b, "Au maximum", 19, Hud.T2, Hud.OR)
	var z := _c(g); _t(z, "Développer l’enseigne", 23, Hud.T2); _t(z, "Aujourd’hui : %s. Plus de recette, et plus d’argent sale accepté." % (Empire.AMELIO[c.niv][0] as String).to_lower(), 18, null, Color(1, 1, 1, 0.7)); _jauge(z, c.niv / 3.0); var q := Empire.prix_amelio(k)
	if q > 0: _achat(_rang(z), Empire.AMELIO[c.niv + 1][0], q, func(): return Empire.ameliorer_commerce(k), "L’enseigne grandit.")
	else: _t(z, "Au maximum", 19, Hud.T2, Hud.OR)
func _v_sale(v: Node, k: String, c: Dictionary, D: Dictionary) -> void:
	var non := Empire.bloque_blanchir(); if non: _t(v, "Les entreprises n’acceptent pas encore ton argent sale. " + non, 21, Hud.T4, ROUGE); return
	var V := Empire.V(); var pl := Empire.plafond(k); var vi := Empire.vitesse(k); _tuiles(v, [["Argent sale, au coffre", Campagne.gros(Campagne.C.argent), Hud.OR], ["Argent propre, à la banque", Campagne.gros(V.propre), VERT], ["En cours ici", Campagne.gros(c.sale)], ["Regard du fisc", "%d sur 100" % int(V.fisc), ROUGE if V.fisc >= 60 else Color.WHITE]])
	var b := _c(v); _jauge(b, c.sale / pl, BLEU); _paire(b, "Capacité", "%s sur %s" % [Campagne.eur(c.sale), Campagne.eur(pl)]); _paire(b, "Vitesse, aux heures d’ouverture", "%s par heure, moins %d %%" % [Campagne.gros(vi), int(D.frais * 100)]); _paire(b, "Terminé dans", "%d heures d’ouverture" % ceili(c.sale / vi) if c.sale > 0 else "rien en cours"); _paire(b, "Déjà ressorti propre", Campagne.gros(c.blanchi))
	var h := _rang(b); for q in [1000.0, 10000.0, 1e12]: _b(h, "Confier %s" % (Campagne.gros(q) if q < 1e11 else "tout ce qui tient"), func(): var x := Empire.deposer(k, q); if x > 0: noter_op(k, x); _dire(x > 0, "%s confiés" % Campagne.eur(x), "Plus de place, ou plus de billets"), Campagne.C.argent >= 1 and c.sale < pl)
	_t(v, "Plus il en passe, plus le fisc regarde. Un comptable au service du gang aide beaucoup.", 18, Hud.T4, Color(1, 1, 1, 0.6)); var H: Array = Empire.V().get("services", {}).get("sale", []); if H: _t(v, "Les dernières opérations", 22, Hud.T2, Hud.OR)
	for q in H.slice(0, 8): _t(v, "Jour %d, %d h   %s : %s" % [q[0], q[1], Empire.COMMERCES[q[2]].n, Campagne.eur(q[3])], 18, null, Color(1, 1, 1, 0.75))
static func noter_op(k: String, x: float) -> void: var V := Empire.V(); var H: Array = V.get_or_add("services", {}).get("sale", []).duplicate(); H.push_front([int(V.jour), int(V.heure), k, x]); H.resize(mini(12, H.size())); V.services.sale = H
func _v_vente(v: Node, k: String, c: Dictionary, D: Dictionary) -> void:
	var b := _c(v); _paire(b, "Payée", Campagne.eur(D.prix)); _paire(b, "Investi depuis", Campagne.eur(c.mis)); _paire(b, "On t’en donne", Campagne.eur(Societes.valeur(k)), Hud.OR); var non := Societes.bloque_vente(k)
	if sur: _t(b, "Vendre pour de bon ? L’équipe restera à ton service, sans place.", 21, Hud.T2, ROUGE); var h := _rang(b); _b(h, "Oui, vendre", _vendre.bind(k), true, Color("7a2a20")); _b(h, "Non", func(): sur = {}; refaire.call())
	else: _b(_rang(b), non if non else "Vendre l’entreprise", func(): sur = {"v": k}; refaire.call(), non == "")
func _vendre(k: String) -> void:
	sur = {}; var ok := Societes.vendre(k)
	if ok: soc = ""
	_dire(ok, "Vendu")
# ───── les gens
func equipe(v: Node, ou: String) -> void:
	var g := _grille(v, 3 if W > 900 else 1); for id in Salaries.de(ou): _carte_e(g, id, Salaries.L()[id], true)
	if Salaries.libre(ou) <= 0: return
	var A := Salaries.de("") if ou else []; if A: _t(v, "Déjà à ton service, sans place", 22, Hud.T2, Hud.OR); g = _grille(v, 3 if W > 900 else 1); for id in A: _b(_carte_e(g, id, Salaries.L()[id], false), "Lui donner la place", func(): _dire(Salaries.placer(id, ou), "%s commence tout de suite" % Salaries.L()[id].n))
	embauche(v, ou)
func embauche(v: Node, ou: String) -> void:
	_t(v, "Ils cherchent du travail aujourd’hui", 22, Hud.T2, Hud.OR); var g := _grille(v, 3 if W > 900 else 1); var L := Salaries.candidats(); if L.is_empty(): _t(v, "Plus personne aujourd’hui. Reviens demain.", 19, Hud.T4)
	for id in L: var q := Salaries.fiche(id); _achat(_carte_e(g, id, q, false), "Embaucher", roundf(q.sal * Salaries.PRIME), func(): return Salaries.embaucher(id, ou), "%s est avec nous" % q.n)
func _carte_e(p: Node, id: String, q: Dictionary, ouvre: bool) -> VBoxContainer:
	var b := _c(p, Color(0.16, 0.24, 0.20, 0.8) if q.resp else Color(1, 1, 1, 0.07)); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); b.add_child(h); var ph := Salaries.photo(q); if ph: Images.cadre(h, ph, 92, 92)
	var d := VBoxContainer.new(); d.size_flags_horizontal = Control.SIZE_EXPAND_FILL; d.add_theme_constant_override("separation", 1); h.add_child(d); _t(d, q.n, 22, Hud.T2); _t(d, ("Responsable" if q.resp else Salaries.GRADES[int(q.gr)]) + ", " + (Salaries.POSTES[q.t][0] as String).to_lower(), 17, null, Color(1, 1, 1, 0.7)); _t(d, "%s par jour" % Campagne.eur(q.sal), 18, Hud.T2, Hud.OR)
	_paire(b, "Compétence", "%d %%" % roundi(q.co[q.t] * 100)); _jauge(b, q.co[q.t], BLEU, 6); _paire(b, "Expérience", "%d %%" % roundi(q.x * 100)); _jauge(b, q.x, Hud.OR, 6); if ouvre: _b(_rang(b), "Sa fiche", func(): qui = id; mot = ""; refaire.call())
	return b
func fiche(v: Node, large: float) -> void:
	W = large; var id := qui; if not Salaries.L().has(id): qui = ""; refaire.call_deferred(); return
	var q: Dictionary = Salaries.L()[id]; _b(_rang(v), "‹  Retour", func(): qui = ""; mot = ""; sur = {}; refaire.call()); if mot: _t(_c(v, Color(Hud.OR, 0.16)), mot, 20, Hud.T2, Hud.OR)
	var tt := HBoxContainer.new(); tt.add_theme_constant_override("separation", 18); v.add_child(tt); var ph := Salaries.photo(q); if ph: Images.cadre(tt, ph, 170 if W > 900 else 120, 170 if W > 900 else 120)
	var d := VBoxContainer.new(); d.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tt.add_child(d); _t(d, q.n, 36, Hud.T1); _t(d, "%s  ·  %s" % ["Responsable" if q.resp else Salaries.GRADES[int(q.gr)], Salaries.nom_lieu(q.ou)], 21, Hud.T2, Hud.OR); _t(d, "Avec toi depuis le jour %d" % int(q.jd), 19, null, Color(1, 1, 1, 0.7)); _t(d, "En ce moment : %s" % activite(q), 19, null, Color(1, 1, 1, 0.7))
	var g := _grille(v, 2); var b := _c(g); for p in Salaries.POSTES: _paire(b, Salaries.POSTES[p][0], "%d %%" % roundi(q.co[p] * 100), Hud.OR if p == q.t else Color.WHITE); _jauge(b, q.co[p], BLEU, 6)
	b = _c(g); _paire(b, "Expérience", "%d %%" % roundi(q.x * 100)); _jauge(b, q.x); _paire(b, "Efficacité", "%d %%" % roundi(Salaries.eff(id) * 100)); _jauge(b, Salaries.eff(id) / 1.3, VERT); _paire(b, "Loyauté", "%d %%" % int(q.loy), ROUGE if q.loy < 35 else Color.WHITE); _jauge(b, q.loy / 100.0, VERT if q.loy >= 35 else ROUGE); _paire(b, "Salaire", "%s par jour" % Campagne.eur(q.sal), Hud.OR); _paire(b, "Ce que ça vaut ailleurs", Campagne.eur(Salaries.juste(q)))
	var h := _rang(v); _b(h, "Augmenter de 10 %", func(): Salaries.augmenter(id); _dire(true, "« Merci. Ça ne s’oublie pas. »")); _b(h, "Promouvoir : %s" % Salaries.GRADES[mini(2, int(q.gr) + 1)].to_lower(), func(): _dire(Salaries.promouvoir(id), "Promotion signée"), Salaries.promu(id)); if Empire.COMMERCES.has(q.ou): _b(h, "Lui retirer la direction" if q.resp else "Nommer responsable", func(): _dire(Salaries.nommer(id), "C’est fait", "Encore trop débutant pour diriger"))
	_b(h, "Le laisser partir" if not sur else "Sûr ? Le laisser partir", _congedier.bind(id), true, Color("7a2a20"))
	_t(v, "Sa tâche", 22, Hud.T2, Hud.OR); h = _rang(v); for p in Salaries.POSTES: _b(h, Salaries.POSTES[p][0], func(): Salaries.poste(id, p); refaire.call(), true, Color(BLEU, 0.55) if q.t == p else Color(1, 1, 1, 0.10))
	_t(v, "Sa place", 22, Hud.T2, Hud.OR); h = _rang(v); _b(h, "En attente", func(): Salaries.placer(id, ""); refaire.call(), true, Color(BLEU, 0.55) if q.ou == "" else Color(1, 1, 1, 0.10))
	for k in Societes.a_moi() + Delegue.S.keys().filter(func(z): return Delegue.ouvert(z)): _b(h, "%s (%d/%d)" % [Salaries.nom_lieu(k), Salaries.de(k).size(), Salaries.de(k).size() + Salaries.libre(k)], func(): _dire(Salaries.placer(id, k), "Nouvelle place : " + Salaries.nom_lieu(k), "Plus de place là-bas"), Salaries.libre(k) > 0 or q.ou == k, Color(BLEU, 0.55) if q.ou == k else Color(1, 1, 1, 0.10))
func _congedier(id: String) -> void:
	if not sur: sur = {"x": id}; refaire.call(); return
	sur = {}; var nom: String = Salaries.L()[id].n; Salaries.virer(id); qui = ""; _dire(true, "%s ne travaille plus pour toi" % nom)
static func activite(q: Dictionary) -> String:
	if q.ou == "": return "attend une place, payé à moitié"
	if Delegue.S.has(q.ou): return (Delegue.fait(q.ou) as String).to_lower()
	if not Empire.ouvert(q.ou): return "en repos, c’est fermé"
	return "dirige l’équipe" if q.resp else {"vente": "s’occupe des clients", "stock": "range la réserve", "route": "livre des clients", "gestion": "tient les comptes"}[q.t]
## tout le personnel : les services du gang d'abord, puis chacun à sa place
func personnel(v: Node, large: float) -> void:
	W = large; if qui: fiche(v, large); return
	if mot: _t(_c(v, Color(Hud.OR, 0.16)), mot, 20, Hud.T2, Hud.OR)
	_t(v, "Ce qu’ils font à ta place", 26, Hud.T1); var g := _grille(v, 3 if W > 900 else 1)
	for k in Delegue.S:
		var D: Dictionary = Delegue.S[k]; var b := _c(g, Color(0.13, 0.27, 0.20, 0.75) if Delegue.n(k) else Color(1, 1, 1, 0.06)); _t(b, D.n, 23, Hud.T2); _t(b, D.d, 18, null, Color(1, 1, 1, 0.7)); _t(b, Delegue.fait(k), 19, Hud.T2, VERT if Delegue.n(k) else ROUGE); if Delegue.dernier(k): _t(b, Delegue.dernier(k), 17, null, Color(1, 1, 1, 0.6))
		var h := _rang(b); for id in Salaries.de(k): _b(h, Salaries.L()[id].n, func(): qui = id; refaire.call())
		if Salaries.libre(k) > 0: _b(h, "Ajouter quelqu’un (%d/%d)" % [Delegue.n(k), D.max] if Delegue.ouvert(k) else "Il faut le QG", func(): soc = "@" + k; refaire.call(), Delegue.ouvert(k), Color("2c6a3c"))
	if soc.begins_with("@"): _t(v, "Pour : " + Delegue.S[soc.substr(1)].n, 26, Hud.T1, Hud.OR); equipe(v, soc.substr(1)); return
	for k in Societes.a_moi(): if Salaries.de(k): _t(v, Empire.COMMERCES[k].n, 22, Hud.T2, Hud.OR); var z := _grille(v, 3 if W > 900 else 1); for id in Salaries.de(k): _carte_e(z, id, Salaries.L()[id], true)
	if Salaries.de(""): _t(v, "En attente d’une place", 22, Hud.T2, Hud.OR); var z := _grille(v, 3 if W > 900 else 1); for id in Salaries.de(""): _carte_e(z, id, Salaries.L()[id], true)
	embauche(v, "")
