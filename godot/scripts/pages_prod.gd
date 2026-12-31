class_name PagesProd extends RefCounted
## Les menus de la production et des livraisons : l'atelier, les pots et les graines, la gamme d'un lot, le chargement d'une tournée, les paliers du QG, la direction.
## Les mêmes pages en ville (MenuVille) et au QG (Bureau) : o est celui des deux qui les montre. Que de l'affichage : règles dans usine, souches, tournee et palier ; gestes dans atelier.
var o
var qg := false
var graine := ""               # la graine en main, dans la page des pots
var charge := {}               # le chargement qu'on prépare : {marchandise: doses}
var mode := ""
var de := ""
var voiture := true
func _init(x) -> void: o = x; qg = x is Bureau

# ───── les pièces, au QG comme en ville
func _l() -> float: return 860.0
func page(t: String, s := "") -> VBoxContainer: return o._page(t, s)
func boite(p: Node, c := Color(1, 1, 1, 0.05)) -> VBoxContainer: return o._boite(p, c)
func ligne(p: Node) -> HBoxContainer: return o._ligne(p)
func txt(p: Node, t: String, z := 21, f: Font = null, c := Hud.IVOIRE, w := 0.0) -> Label:
	if qg: return o.m._txt(p, t, z, f if f else Hud.T3, c, w) if w > 0 else o.m._txt(p, t, z, f if f else Hud.T3, c)
	return o._txt(p, t, z, f, c, w)
func long(p: Node, t: String, z := 21, c := Color(Hud.IVOIRE, 0.8)) -> Label: return txt(p, t, z, null, c, _l() - 70)
func large(l: Control) -> Control: l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return l
func bouton(p: Node, t: String, f: Callable, ok := true, z := 22) -> Button:
	if not qg: return o._b(p, t, f, ok, z)
	var b: Button = o.m._bouton(p, t, f, z); b.disabled = not ok; return b
func achat(p: Node, t: String, x: float, f: Callable, ok := true) -> void:
	if not qg: o._achat(p, t, x, f, ok); return
	var b: Button = o._achat(p, t, x, func(): sons().jouer("billets" if f.call() else "non"); refaire()); if not ok: b.disabled = true
func jauge(p: Node, a: float, c := Hud.OR) -> void:
	if qg: o._barre(p, a, c)
	else: o._jauge(p, a, c)
func couple(p: Node, a: String, z: String, c := Hud.IVOIRE) -> void: var h := ligne(p); large(txt(h, a, 21, null, Color(Hud.IVOIRE, 0.8))); txt(h, z, 22, Hud.T2, c)
func pied(L := []) -> void:
	if qg: o._pied(L)
func sons(): return o.m.jeu.sons if qg else o.jv.sons
func ouvrir(k: String, a = null) -> void:
	if qg: o.m.jeu.bureau(k, a)
	else: o.jv.ouvrir("prod" if k == "atelier" else k, a)      # en ville, « atelier » est déjà la table de coupe d'un logement
func refaire() -> void: o.refaire()
func dire(t: String, c := "") -> void:
	if qg: o.m.jeu.s.info(t, "ok" if c == "or" else c)
	else: o.jv.dire(t, c)
func M(w := "") -> Dictionary: return o.m.jeu.mains(w) if qg else o.jv.ouvrage.mains(w)
func _w() -> String: return o.arg if o.arg is String and o.arg in Usine.SITES else ("qg" if qg else "usine")

# ───── l'atelier en entier
## ce que l'endroit fait en ce moment, et le bouton utile
func atelier() -> void:
	var w := _w(); var X := Usine.U(w); var v := page("L’atelier" if w == "qg" else Usine.NOMS_S[w], "Réserve : %d doses, encore %d de place." % [int(Empire.total(Usine.stk(w))), int(Usine.place(w))])
	var c := Usine.cap(w, "herbe"); var b := boite(v); var h := ligne(b); large(txt(h, "La culture", 28, Hud.T2, Color(Empire.DROGUES.herbe.coul))); txt(h, "%d pots sur %d" % [X.bacs.size(), c], 21)
	var T := {}; for i in X.bacs: var g := Souches.de(X.bacs[i]); T[g] = T.get(g, 0) + 1
	if T: long(b, ", ".join(T.keys().map(func(g): return "%d %s" % [T[g], Souches.H[g][0].to_lower()])) + (".  %d ont soif." % Usine.secs(w) if Usine.secs(w) else "."))
	h = ligne(b); _geste(h, w, Atelier.cote(w, "herbe")); bouton(h, "Voir les pots", ouvrir.bind("semis", w)); bouton(h, "Graines", ouvrir.bind("graines", w))
	for d in ["cocaine", "ecstasy"]:
		var cap := Usine.cap(w, d); b = boite(v); h = ligne(b); large(txt(h, Empire.DROGUES[d].n, 28, Hud.T2, Color(Empire.DROGUES[d].coul)))
		if cap <= 0: txt(h, "Pas encore installé", 21); achat(b, "Installer", Usine.prix_niv(d), Usine.agrandir.bind(d)); continue
		txt(h, "%d %s d’avance" % [int(X.mat[d]), Usine.COTES[d].mat], 21); var pris := false
		for k in Usine.cles(w, d):
			var l := Usine.lot(w, k); if l.is_empty(): continue
			pris = true; _lot(b, w, k, l)
		h = ligne(b); var li := Usine.libre(w, d); if li: bouton(h, "Commencer un lot" if not pris else "Un autre lot", ouvrir.bind("gamme", {"w": w, "k": li}), X.mat[d] >= 1.0)
		achat(h, "%d %s" % [cap, Usine.COTES[d].mat], cap * Usine.COTES[d].prix * Usine.cher(w), Usine.commander.bind(w, d, float(cap)))
	if w == "qg": long(v, ["Aménage le labo dans les dessous : plus de place, et deux personnes qui arrosent pour toi.", "Tes gens arrosent. Au niveau suivant, ils rangeront aussi la marchandise.", "Tes gens arrosent et rangent. Il te reste les gestes.", "L’atelier tourne à plein."][mini(Domaine.niv("labo"), 3)] if Palier.niv() < 2 else "Rosa et Sélim font les gestes à ta place. Rien ne t’empêche de t’y mettre : c’est mieux fait.", 21, Hud.OR)
	h = ligne(v); if Tournee.sources(): bouton(h, "Partir en livraison", ouvrir.bind("tournee"))
	if w in ["labo", "usine"]: bouton(h, "Le stock", ouvrir.bind("stock_l", w))
	if w == "qg": bouton(h, "Agrandir le QG", ouvrir.bind("palier"))
	if Palier.niv() >= 3: bouton(h, "Tout diriger", ouvrir.bind("direction"))
	pied([["Le tableau", o.m.jeu.bureau.bind("affaires"), true]] if qg else [])
func _geste(p: Node, w: String, a: Array) -> void:
	if a[0] in ["voir", "graines", "semis", "installer"]: return
	bouton(p, a[2], agir.bind(w, a[0], a[1]))
func _lot(p: Node, w: String, k: String, l: Dictionary) -> void:
	var d := Usine.sorte(k); var E: Array = Souches.ETAPES[d]; var n := Usine.etape(l); var h := ligne(p); var a := Souches.gamme(d, l.get("v", "normale"))
	for i in E.size(): txt(h, "●" if i < n else "○", 20, Hud.T2, Hud.OR if i < n else Color(Hud.IVOIRE, 0.5))
	large(txt(h, "%s, %d %s, %s" % [a[0], int(l.g), Empire.DROGUES[d].u, Empire.qualite(l.pur).to_lower()], 21))
	if Usine.pret(w, k): bouton(h, "Ranger", agir.bind(w, "ranger", k), Usine.place(w) >= 1.0, 21)
	elif Usine.a_la_main(w, k): bouton(h, E[n][0], agir.bind(w, "etape", k), true, 21)
	else: txt(h, "%s : %s" % [E[clampi(n - 1, 0, 2)][3], Atelier.duree(l.reste)], 21, Hud.T2, Hud.OR)
func agir(w: String, quoi: String, k: String, v := "") -> void:
	Atelier.faire(M(w), w, quoi, k, v)
	if quoi == "ranger": refaire()

# ───── les pots, un par un
func semis() -> void:
	var w := _w(); var X := Usine.U(w); var L := Usine.en_stock(w); if not graine in L: graine = L[0] if L else ""
	var v := page("Les pots", "Choisis une graine, puis un pot vide. Chaque pot peut avoir la sienne."); var b := boite(v)
	if L.is_empty(): long(b, "Tu n’as aucune graine ici."); bouton(b, "Acheter des graines", ouvrir.bind("graines", w))
	else:
		var h: HBoxContainer = null
		for i in L.size():
			if i % 3 == 0: h = ligne(b)
			var g: String = L[i]; var q := bouton(h, "%s  × %d" % [Souches.H[g][0], Usine.graines(w, g)], func(): graine = g; refaire(), true, 21); if g == graine: q.add_theme_color_override("font_color", Hud.OR)
		_fiche(b, graine)
	var gr := GridContainer.new(); gr.columns = 4 if Usine.cap(w, "herbe") <= 16 else 8; gr.add_theme_constant_override("h_separation", 8); gr.add_theme_constant_override("v_separation", 8); v.add_child(gr); var vides := []
	for i in Usine.cap(w, "herbe"):
		var x: Dictionary = X.bacs.get(str(i), {}); if x.is_empty(): vides.append(i)
		var n: String = Souches.H[Souches.de(x)][0] if x else ""; var serre: bool = gr.columns == 8; var et := ("Vide" if not x else ("Prêt" if x.t >= 1.0 else "%d %%" % int(x.t * 100))) + ("" if serre or not x or x.t >= 1.0 or x.eau >= 0.55 else ", soif")
		var q := Button.new(); q.text = "%d\n%s" % [i + 1, et] if serre else "Pot %d\n%s\n%s" % [i + 1, n if x else "—", et]; q.custom_minimum_size = Vector2((_l() - 20 - 8 * (gr.columns - 1)) / gr.columns, 62 if serre else 92); q.clip_text = true; q.add_theme_font_override("font", Hud.T2); q.add_theme_font_size_override("font_size", 16 if serre else 19); q.disabled = not x.is_empty() or graine == ""; gr.add_child(q)
		if x: q.add_theme_color_override("font_disabled_color", Hud.OR if x.t >= 1.0 else (Color("e07a5a") if x.eau < 0.55 else Color(Empire.DROGUES[Souches.produit(Souches.de(x))].coul).lightened(0.3)))
		q.pressed.connect(func(): sons().jouer("clic"); planter(w, [i]))
	var h2 := ligne(v); if vides and graine: var n2 := mini(vides.size(), Usine.graines(w, graine)); bouton(h2, "Planter %d pot%s à la suite" % [n2, "s" if n2 > 1 else ""], planter.bind(w, vides))
	var a := Atelier.cote(w, "herbe"); _geste(h2, w, a); bouton(h2, "Acheter des graines", ouvrir.bind("graines", w)); pied([["L’atelier", ouvrir.bind("atelier", w), true]] if qg else [])
	if not qg: bouton(h2, "Retour", ouvrir.bind("atelier", w))
func planter(w: String, P: Array) -> void: Atelier.planter(M(w), w, P, graine)
## ce qu'il faut savoir sur une graine : trois barres faciles à comparer
func _fiche(p: Node, g: String) -> void:
	if not Souches.H.has(g): return
	var H: Array = Souches.H[g]; var B := Souches.barres(g); long(p, H[8], 20); var h := ligne(p)
	for i in 3: var c := VBoxContainer.new(); large(c); h.add_child(c); txt(c, ["Récolte : %d doses" % int(Usine.BAC * H[3]), "Qualité", "Pousse : %d h" % int(H[2])][i], 19); jauge(c, B[i], [Color("7fc16a"), Hud.OR, Color("5fa8d8")][i])
func graines() -> void:
	var w := _w(); var v := page("Les graines", "Ce qui pousse beaucoup se vend moins cher. Ce qui se vend cher demande du temps, de l’eau et du métier."); var me := Usine.metier("herbe")
	for g in Souches.H:
		var H: Array = Souches.H[g]; var b := boite(v); var h := ligne(b); large(txt(h, H[0], 27, Hud.T2, Color(Empire.DROGUES[H[7]].coul).lightened(0.2))); txt(h, "Tu en as %d" % Usine.graines(w, g), 20)
		_fiche(b, g); h = ligne(b)
		if not Souches.ouverte(g, me): txt(h, "Il te faut le métier de jardinier au niveau %d (tu es au %d)" % [H[6], me], 20, Hud.T2, Hud.ROUGE.lightened(0.3)); continue
		for n in [1, 4, Usine.cap(w, "herbe")]: achat(h, "× %d" % n, roundf(n * H[1] * Usine.cher(w)), Usine.acheter_graines.bind(w, g, n))
	if qg: pied([["Les pots", ouvrir.bind("semis", w), true]])
	else: bouton(v, "Les pots", ouvrir.bind("semis", w))
## la gamme d'un lot, avant de s'y mettre
func gamme() -> void:
	var w: String = o.arg.w; var k: String = o.arg.k; var d := Usine.sorte(k); var X := Usine.U(w); var v := page("Un lot : %s" % Empire.DROGUES[d].n.to_lower(), "Trois étapes à la main, avec de l’attente entre les deux. Bien fait, ça se vend plus cher."); var me := Usine.metier(d); var n := minf(Usine.cap(w, d), X.mat[d])
	var b := boite(v); for i in Souches.NB: var E: Array = Souches.ETAPES[d][i]; couple(b, "%d.  %s" % [i + 1, E[0]], "%s : %d h" % [E[3], int(E[2])] if E[2] > 0 else "C’est fini")
	for g in Souches.GAMMES[d]:
		var G: Array = Souches.GAMMES[d][g]; b = boite(v); txt(b, G[0], 27, Hud.T2, Color(Empire.DROGUES[d].coul).lightened(0.2)); long(b, G[5], 20); var h := ligne(b)
		for i in 3: var c := VBoxContainer.new(); large(c); h.add_child(c); txt(c, ["%d %s" % [int(n * G[1]), Empire.DROGUES[d].u], "Qualité", "%s d’attente" % Atelier.duree(Souches.ETAPES[d].reduce(func(a, e): return a + e[2], 0.0) * G[3])][i], 19); jauge(c, [G[1] / 1.5, 0.55 + G[2] * 2.0, 1.0 - G[3] / 2.0][i], [Color("7fc16a"), Hud.OR, Color("5fa8d8")][i])
		if me < int(G[4]): txt(b, "Il te faut le niveau %d du métier (tu es au %d)" % [G[4], me], 20, Hud.T2, Hud.ROUGE.lightened(0.3))
		else: bouton(b, "S’y mettre", agir.bind(w, "lancer", k, g), Usine.peut_lancer(w, k) == "")
	if qg: pied([["L’atelier", ouvrir.bind("atelier", w), true]])
	else: bouton(v, "Retour", ouvrir.bind("atelier", w))

# ───── les livraisons
func tournee() -> void:
	if Tournee.en_cours(): _en_route(); return
	var S := Tournee.sources(); if not de in S: de = S[0]; charge = {}
	if o.arg is String and o.arg in S and o.arg != de: de = o.arg; charge = {}
	var St := Tournee.stock(de); if mode == "" or not Tournee.ouvert(mode): mode = "clients"
	var v := page("Préparer une livraison", "Choisis ce que tu charges. Plus tu en prends, plus il y a d’arrêts. Le GPS te mène de l’un à l’autre, dans l’ordre.")
	if S.size() > 1: var h := ligne(v); for w in S: var q := bouton(h, "%s : %d" % [Tournee.nom(w), int(Empire.total(Tournee.stock(w)))], func(): de = w; charge = {}; refaire(), true, 21); if w == de: q.add_theme_color_override("font_color", Hud.OR)
	for m in Tournee.MODES:
		var D: Array = Tournee.MODES[m]; var b := boite(v, Color(Hud.OR, 0.14) if m == mode else Color(1, 1, 1, 0.05)); var h := ligne(b); var c := VBoxContainer.new(); large(c); h.add_child(c); txt(c, D[0], 25, Hud.T2, Hud.OR if m == mode else Hud.IVOIRE); txt(c, D[4] if Tournee.ouvert(m) else Tournee.manque(m), 19, null, Color(Hud.IVOIRE, 0.75), 600)
		bouton(h, "Choisi" if m == mode else "Choisir", func(): mode = m; charge = {}; refaire(), Tournee.ouvert(m) and m != mode, 21)
	var b2 := boite(v); var mx := Tournee.charge_max(voiture); var h3 := ligne(b2); large(txt(h3, "Le chargement : %d doses sur %d" % [int(Empire.total_de(charge)), int(mx)], 25, Hud.T2)); bouton(h3, "En voiture" if voiture else "À pied", func(): voiture = not voiture; charge = {}; refaire(), true, 21); jauge(b2, Empire.total_de(charge) / mx)
	if St.is_empty(): long(b2, "Rien en stock ici : il faut d’abord produire ou acheter.")
	for d in St:
		var h := ligne(b2); var pas: float = maxf(Tournee.LOT[d], roundf(mx / 20.0)); large(txt(h, "%s : %d  /  %d" % [Empire.DROGUES[d].n, int(charge.get(d, 0)), int(St[d].g)], 23, Hud.T2, Color(Empire.DROGUES[d].coul).lightened(0.3)))
		for q in [["−", -pas], ["+", pas], ["Tout", 1e9]]: bouton(h, q[0], _charger.bind(d, q[1], St, mx), true, 23)
	var n := Tournee.arrets(charge, mode); var bi := boite(v, Color(Hud.OR, 0.10)); couple(bi, "Arrêts", str(n) if n else "—", Hud.OR)
	if mode != "points": couple(bi, "Ce que ça devrait rapporter", Campagne.gros(Tournee.estime(charge, St, mode)) if n else "—", Hud.OR); couple(bi, "Sans attirer la police", "+ 10 % à la fin")
	else: couple(bi, "Tes vendeurs écouleront tout en", "%d h environ" % _ecoule() if n else "—")
	if mode == "gros": couple(bi, "Les grossistes achètent encore", Campagne.gros(roundf(maxf(0.0, Tournee.demande() - Tournee.servis()))) + " aujourd’hui")
	bouton(v, "Charger et partir", _partir, n > 0, 26); if qg: pied([["Le tableau", o.m.jeu.bureau.bind("affaires"), true]])
func _ecoule() -> int:
	var x := 0.0
	for d in charge:
		var g := 0.0; for k in Empire.POINTS: if Empire.V().points[k].equipe: g += float(Empire.POINTS[k].gout.get(d, 0.0))
		x = maxf(x, float(charge[d]) / maxf(0.5, g))
	return clampi(ceili(x), 1, 999)
func _charger(d: String, x: float, St: Dictionary, mx: float) -> void:
	charge[d] = clampf(float(charge.get(d, 0.0)) + x, 0.0, minf(minf(floorf(St[d].g), floorf(Tournee.prenable(charge, d, mode))), float(charge.get(d, 0.0)) + maxf(0.0, mx - Empire.total_de(charge)))); if charge[d] < 1.0: charge.erase(d)
	refaire()
func _partir() -> void:
	var c := charge.duplicate(); charge = {}
	if qg: Livreur.demain = {"de": de, "L": c, "m": mode, "v": voiture}; o.m.jeu.fermer_bureau(); o.m.jeu.bureau("ville")      # on charge au QG, on part de la porte
	else: o.jv.fermer(); o.jv.livreur.partir(de, c, mode, voiture)
func _en_route() -> void:
	var r := Tournee.R(); var v := page("Ta livraison", "%s, arrêt %d sur %d" % [Tournee.MODES[r.m][0], int(r.i) + 1, r.A.size()]); var b := boite(v)
	for i in r.A.size(): var a: Dictionary = r.A[i]; couple(b, "%s  %s" % ["✓" if a.ok else ("▶" if i == int(r.i) else "·"), a.n], ", ".join(a.L.keys().map(func(d): return "%d %s" % [int(a.L[d]), Empire.DROGUES[d].n.to_lower()])), Hud.OR if i == int(r.i) else Color(Hud.IVOIRE, 0.5 if a.ok else 1.0))
	couple(b, "Déjà encaissé", Campagne.gros(r.gagne), Hud.OR); bouton(v, "Tout arrêter et rapporter le reste", func(): var n := Tournee.annuler(); dire("%d doses rapportées" % int(n), "aide"); if not qg: o.jv.livreur.oublier(); refaire()); pied()

# ───── les paliers du QG
func palier() -> void:
	var n := Palier.niv(); var v := page("Agrandir", "Rien ne se perd : le studio, le QG et leurs améliorations restent à toi. Chaque palier s’ajoute.")
	for i in Palier.N:
		var N: Dictionary = Palier.N[i]; var b := boite(v, Color(Hud.OR, 0.14) if i == n else Color(1, 1, 1, 0.05)); var h := ligne(b); large(txt(h, "%d.  %s" % [i, N.n], 28, Hud.T2, Hud.OR if i <= n else Hud.IVOIRE)); txt(h, "À toi" if i <= n else Campagne.gros(N.prix), 24, Hud.T2, Color("6fd08a") if i <= n else Hud.IVOIRE)
		long(b, N.d, 20); txt(b, "  ·  ".join(N.plus), 19, Hud.T2, Color(Hud.IVOIRE, 0.7), _l() - 70)
		if i == n + 1: achat(b, "Acheter", N.prix, Palier.monter); if Palier.manque(): txt(b, Palier.manque(), 20, null, Hud.ROUGE.lightened(0.35))
	pied([["L’atelier", ouvrir.bind("atelier", "qg"), true]] if qg else [])
	if not qg and Palier.niv() >= 3: bouton(v, "Tout diriger", ouvrir.bind("direction"))
## le siège : chaque atelier, chaque stock, les chauffeurs
func direction() -> void:
	var v := page("La direction", "Tous tes ateliers, toutes tes réserves, tes chauffeurs. Au même endroit."); var S := Usine.SITES.filter(func(w): return Usine.a_moi(w)); var loin := Palier.niv() >= 4
	for w in S:
		var X := Usine.U(w); var b := boite(v); var h := ligne(b); large(txt(h, Usine.NOMS_S[w], 26, Hud.T2, Hud.OR)); txt(h, "%d doses, %d %% plein" % [int(Empire.total(Usine.stk(w))), int(100.0 * Empire.total(Usine.stk(w)) / maxf(1.0, Empire.total(Usine.stk(w)) + Usine.place(w)))], 21)
		couple(b, "Culture", "%d pot%s sur %d, %d à couper" % [X.bacs.size(), "s" if X.bacs.size() > 1 else "", Usine.cap(w, "herbe"), Usine.murs_(w).size()]); var P: Array = X.lots.keys().filter(func(k): return Usine.a_la_main(w, k)); couple(b, "Lots", "%d en route%s" % [X.lots.size(), ", %d à continuer à la main" % P.size() if P else ""])
		if Palier.EQUIPE.has(w): couple(b, "Équipe", "%s par jour" % Campagne.eur(Palier.EQUIPE[w]) if Palier.paye(w) else "Pas payée : personne ne travaille", Hud.IVOIRE if Palier.paye(w) else Hud.ROUGE.lightened(0.3))
		h = ligne(b); if loin or w == _w(): bouton(h, "L’atelier", ouvrir.bind("atelier", w), true, 21)
		if loin or w == _w(): bouton(h, "Les pots", ouvrir.bind("semis", w), true, 21); bouton(h, "Graines", ouvrir.bind("graines", w), true, 21)
		if w != S[-1] and Palier.niv() >= 3: var a: String = S[-1]; bouton(h, "Tout envoyer : %s" % Usine.NOMS_S[a].to_lower(), func(): for d in Usine.stk(w).keys(): Palier.transferer(w, a, d, 1e9); sons().jouer("sac"); refaire(), Empire.total(Usine.stk(w)) >= 1, 21)
	var b2 := boite(v, Color(Hud.OR, 0.10)); txt(b2, "Les chauffeurs", 26, Hud.T2, Hud.OR); var n := Tournee.auto(); long(b2, Tournee.CHAUFFEURS[n][2] + (". %s par jour." % Campagne.eur(Tournee.CHAUFFEURS[n][1]) if n else "."))
	if n < 3: long(b2, "Ensuite : %s, %s par jour." % [Tournee.CHAUFFEURS[n + 1][2].to_lower(), Campagne.eur(Tournee.CHAUFFEURS[n + 1][1])], 20, Hud.OR); if Tournee.manque_auto(): txt(b2, Tournee.manque_auto(), 20, null, Hud.ROUGE.lightened(0.35))
	if n < 3: achat(b2, "Embaucher", Tournee.prix_auto(), Tournee.embaucher, Tournee.manque_auto() == "")
	b2 = boite(v); txt(b2, "Les points de vente", 26, Hud.T2, Hud.OR); var V := Empire.V()
	for k in Empire.POINTS: if V.points[k].equipe: couple(b2, Empire.POINTS[k].n, "%d doses, %s en caisse" % [int(Empire.total(V.points[k].stock)), Campagne.gros(V.points[k].caisse)])
	if Empire.tenus() == 0: long(b2, "Aucun point de vente à toi pour l’instant.")
	pied([["L’atelier", ouvrir.bind("atelier", "qg"), true]] if qg else [])
