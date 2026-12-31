class_name HudVille extends Control
## L'écran quand on joue dehors, en boîte, chez les gens et en prison : radar rond, jauges, argent, compteur, et un panneau d'activité qui passe de temps en temps.
## Recherché : une ou deux étoiles, le radar est tout rouge ; trois et plus, il clignote en bleu et rouge ; sinon il est normal.
const CIEL := Cadre.CIEL
const VERT := Color("8fdc9a")
const SALE := Cadre.VIE
const R := 150.0
var jv: JeuVille
var infos: Array = []
var carton := {"t": 0.0}
var antenne: Array = ["", "", 0.0]      # ce que dit la radio : [quelle radio, la phrase, encore combien de temps]
var pan := {"t": 0.0, "d": 1.0}        # le panneau du bas : titre, sous-titre, lignes, touches
var secousse := 0.0
var etoile := 0.0
var affiche := true
var noir := ColorRect.new()
var mini: CarteVille
var t := 0.0
var _montre := 0.0
var _vu_arg := -1.0      # la somme affichée à l'image d'avant : ce qui change passe à côté, « + 300 € »
var _gain := 0.0
var _gt := 0.0
var _obj := ""
var _to := 2.0
var _calme := 0.0
var _st := {}
static var _ic := {}
static func icone(n: String) -> Texture2D:
	if not _ic.has(n): _ic[n] = load("res://assets/ui/%s.svg" % n)
	return _ic[n]
func _init(v: JeuVille) -> void: jv = v
func _ready() -> void:
	Hud.polices(); set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; mini = CarteVille.new(jv); add_child(mini); mini.show_behind_parent = true; mini.anchor_top = 1; mini.anchor_bottom = 1; mini.offset_left = 192 - R; mini.offset_top = -189 - R; mini.offset_right = 192 + R; mini.offset_bottom = -189 + R
	var c := CanvasLayer.new(); c.layer = 7; add_child(c); noir.color = Color(0.01, 0.012, 0.02); noir.modulate.a = 0; noir.mouse_filter = MOUSE_FILTER_IGNORE; c.add_child(noir); noir.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var b := Cadre.style(16); b.set_corner_radius_all(200); b.corner_detail = 24; b.bg_color.a = 0.62; _st.rond = b
func voile(a: float, d: float) -> void:
	var w := create_tween(); w.tween_property(noir, "modulate:a", a, d); await w.finished
func info(x: String, c := "") -> void:
	if infos and infos[-1].x == x: infos[-1].l = 5.0; return
	infos.append({"x": x, "c": c, "l": 6.0}); if infos.size() > 5: infos.pop_front()
func carte(h: String, n: String, s: String) -> void: carton = {"h": h, "n": n, "s": s, "t": 5.0}
## le panneau du bas : il se montre quelques secondes, puis s'en va
func conseil(x: String, d := 8.0) -> void: pan = {"mode": "Conseil", "x": x, "t": d, "d": d}
func activite(d := 9.0) -> void:
	if not jv.parcours.etat in ["", "fini"]: return
	var o = jv.objectif(); pan = {"mode": o[0], "x": o[1], "t": d, "d": d}; _obj = o[1]; _calme = 0.0
func _process(dt: float) -> void:
	t += dt; antenne[2] = maxf(0.0, antenne[2] - dt); secousse = maxf(0, secousse - dt * 2); etoile = maxf(0, etoile - dt); carton.t = maxf(0, carton.t - dt); pan.t = maxf(0, pan.t - dt); _gt = maxf(0, _gt - dt)
	for i in infos: i.l -= dt
	infos = infos.filter(func(i): return i.l > 0); var m = jv.etat != "menu" and affiche; visible = m; mini.visible = m and jv.piece == null; queue_redraw(); if not m or jv.etat == "noir": return
	# un nouvel objectif, ou une minute et demie de silence : le panneau revient
	if jv.portiere.sortie: pan.t = 0.0   # rien devant le viseur
	_to -= dt; _calme += dt; if _to <= 0 and pan.t <= 0 and not jv.portiere.sortie: _to = 1.5; if jv.objectif()[1] != _obj or _calme > 90.0: activite()
	var e = jv.vie.etoiles if jv.piece == null else 0; var u := 0.0 if e == 0 else (1.0 if e <= 2 or fposmod(t * 2.6, 1.0) < 0.5 else 2.0); mini.teinter(int(u))
func _tx(f: Font, x: float, y: float, s: String, z: int, c := Hud.IVOIRE, al := 0, w := -1.0) -> float:
	return Cadre.texte(self, f, x, y, s, z, c, al, w)
func _barre(x: float, y: float, w: float, h: float, a: float, c: Color) -> void: Cadre.barre(self, x, y, w, minf(h, 7.0), a, c)
func _boite(x: float, y: float, w: float, h: float, a := 1.0) -> void: Cadre.boite(self, x, y, w, h, a)
func _icone(n: String, x: float, y: float, z: float, c: Color) -> void: draw_texture_rect(icone(n), Rect2(x, y, z, z), false, c)
func _draw() -> void:
	if not affiche: return
	var W := size.x; var H := size.y; var T1 := Hud.T1; var T2 := Hud.T2; var T3 := Hud.T3; var V = jv.V; var y := 0.0
	_argent(W); if jv.piece == null: _radar(H)
	elif not jv.detenu: _jauges(44, H - 148)
	if V.prison: _prison(W, H)
	elif jv.piece == null: _arme(W, H); _mire(W, H)
	if jv.piece is Maison:
		if not (jv.piece is Locaux and jv.bureaux.ouvert or jv.piece is Clubhouse and jv.membres.ouvert): _tx(T2, W / 2, 62, "Bruit", 20, Hud.IVOIRE, 1); _barre(W / 2 - 150, 74, 300, 9, jv.bruit / 60.0, Hud.ROUGE if jv.bruit > 42 else Hud.OR)
		if jv.alerte > 0: _tx(T1, W / 2, 142, "%d s" % ceili(jv.alerte), 50, Hud.ROUGE.lightened(0.2), 1); _tx(T3, W / 2, 168, "avant l’appel à la police" if jv.reveil else "avant l’alarme", 20, Hud.IVOIRE, 1)
		elif jv.alerte == -2.0: _tx(T1, W / 2, 142, "La police est en route : sors", 42, Hud.ROUGE.lightened(0.2), 1)
	if (jv.piece is Locaux or jv.piece is Clubhouse) and jv.etat == "pied":
		var U: Bureaux = jv.membres if jv.piece is Clubhouse else jv.bureaux; if not jv.reveil and (U.soupcon > 0.02 or U.regard > 0.1): _tx(T2, W / 2, 112, "On te regarde" if U.regard > 0.1 else "Méfiance", 20, Hud.ROUGE.lightened(0.35) if U.regard > 0.1 else Hud.IVOIRE, 1); _barre(W / 2 - 110, 122, 220, 7, U.soupcon, Hud.ROUGE if U.soupcon > 0.6 else Hud.OR)
		if U.prise > 0.1: _tx(T1, W / 2, H * 0.36, "Le gardien t’attrape", 44, Hud.ROUGE.lightened(0.2), 1); _barre(W / 2 - 170, H * 0.36 + 18, 340, 9, U.prise / Bureaux.PRISE, Hud.ROUGE)
	if jv.piece is Magasin and jv.etat == "pied" and jv.sorties.mode == "":
		var U := jv.sorties; if U.soupcon > 0.02 or U.regard > 0.15: _tx(T2, W / 2, 54, "On te regarde" if U.regard > 0.15 else "Méfiance", 20, Hud.ROUGE.lightened(0.35) if U.regard > 0.15 else Hud.IVOIRE, 1); _barre(W / 2 - 110, 64, 220, 7, U.soupcon, Hud.ROUGE if U.soupcon > 0.6 else Hud.OR)
		if jv.alerte > 0: _tx(T1, W / 2, 142, "%d s" % ceili(jv.alerte), 50, Hud.ROUGE.lightened(0.2), 1); _tx(T3, W / 2, 168, "avant l’alarme", 20, Hud.IVOIRE, 1)
	if jv.piece is Accueil and jv.etat == "pied":
		var U: Secours = jv.secours; if U.soupcon > 0.02 or U.regard > 0.1: _tx(T2, W / 2, 54, "On te regarde" if U.regard > 0.1 else "Méfiance", 20, Hud.ROUGE.lightened(0.35) if U.regard > 0.1 else Hud.IVOIRE, 1); _barre(W / 2 - 110, 64, 220, 7, U.soupcon, Hud.ROUGE if U.soupcon > 0.6 else Hud.OR)
		if U.file >= 0: _tx(T1, W / 2, 142, "%d s" % ceili(U.file), 54, Hud.ROUGE.lightened(0.2), 1); _tx(T3, W / 2, 168, "pour sortir", 20, Hud.IVOIRE, 1)
	if jv.piece is Cage: jv.arene.dessiner(self, W)
	elif jv.piece is Club and not jv.piece is Nocturne:
		var N := jv.nuit; if N.file >= 0: _tx(T1, W / 2, 128, "%d s" % ceili(N.file), 54, Hud.ROUGE.lightened(0.2), 1); _tx(T3, W / 2, 156, "avant que la police bloque les portes", 22, Hud.IVOIRE, 1)
		elif N.mefiance > 0.02 or N.regard > 0.25: _tx(T2, W / 2, 54, "Un videur te regarde" if N.regard > 0.25 else "Méfiance des videurs", 22, Hud.ROUGE.lightened(0.35) if N.regard > 0.25 else Hud.IVOIRE, 1); _barre(W / 2 - 130, 66, 260, 8, N.mefiance, Hud.ROUGE if N.mefiance > 0.6 else Hud.OR)
	if jv.vie.prise > 0 and jv.piece == null: _tx(T1, W / 2, H * 0.36, "Ils vont t’arrêter", 46, Hud.ROUGE.lightened(0.2), 1); _barre(W / 2 - 170, H * 0.36 + 18, 340, 9, jv.vie.prise, Hud.ROUGE)
	# l'action sous la main, et la voiture
	var yy := H * 0.66; if jv.sorties.jauge: _aiguille(W / 2 - 220, H * 0.56, jv.sorties.jauge)
	if jv.piece == null and jv.auto == null and jv.sorties.vu() > 0.05: _tx(T2, W / 2, H * 0.30, "Le mirador t’éclaire" if jv.geole.soupcon > 0.05 else "Un gardien regarde vers toi", 24, Hud.IVOIRE, 1); _barre(W / 2 - 110, H * 0.30 + 12, 220, 7, jv.sorties.vu(), Hud.ROUGE)
	if jv.act and jv.parcours.etat in ["", "fini"] and (jv.tenu > 0 or jv.j.fg.is_empty() or jv.j.fg.d > 1e8): var tx: String = jv.act.t; _touche(W / 2, yy, "E", tx, jv.tenu / jv.act.dur if jv.act.dur > 0 else 0.0); yy += 56
	if jv.auto == null and jv.piece == null and jv.passe < 0 and jv.bord >= 0: _touche(W / 2, yy, "F", "Monter avec " + jv.coop.nom(jv.bord), 0.0)
	elif jv.auto == null and jv.piece == null and jv.passe < 0 and is_instance_valid(jv.cible) and jv.cible and jv.cible != jv.fourgon.a: _touche(W / 2, yy, "F", ("Monter : " if jv.a_soi(jv.cible) else "Prendre : ") + Auto.CAT[jv.cible.modele][0], jv.vole / jv.duree_serrure(jv.cible) if jv.vole > 0 else 0.0)
	y = maxf(150.0, _guide() + 44.0); if PanneauHote.visible: y = 700.0
	for i in infos: Cadre.fondu(self, Rect2(38, y - 27, minf(W * 0.5, T2.get_string_size(i.x, 0, -1, 23).x + 150), 38), -1, clampf(i.l, 0, 1)); draw_rect(Rect2(38, y - 27, 3, 38), Color({"or": Hud.OR, "bad": Hud.ROUGE, "aide": CIEL}.get(i.c, Hud.IVOIRE), clampf(i.l, 0, 1))); _tx(T2, 56 - 14 * clampf((i.l - 5.75) * 4.0, 0, 1), y, i.x, 23, Color({"or": Hud.OR, "bad": Hud.ROUGE.lightened(0.3), "aide": Color("a9d2ff")}.get(i.c, Hud.IVOIRE), clampf(i.l, 0, 1)), 0, W * 0.5); y += 44
	if jv.defis.inv:   # un ami lance un défi
		var q: Dictionary = jv.defis.inv; _tx(Hud.T1, W / 2, H * 0.30, "Défi de %s" % jv.coop.nom(q.i), 46, Hud.OR, 1); _tx(T3, W / 2, H * 0.30 + 40, "%s   %s" % [Defis.T[q.k].n, "mise %s" % Campagne.eur(q.mise) if q.mise else "sans mise"], 28, Hud.IVOIRE, 1); Cadre.aide(self, W / 2, H * 0.30 + 82, [["F1", "Accepter"], ["F2", "Non merci"], ["%d s" % ceili(q.t), "pour répondre"]], 1)
	if antenne[2] > 0.0:
		var al := clampf(antenne[2] * 2.0, 0, 1); _tx(Hud.T2, W / 2, 46, antenne[0].to_upper(), 18, Color(Color("8fc4ff") if "police" in antenne[0] else Hud.OR, al), 1); _tx(T3, W / 2, 74, antenne[1], 22, Color(Hud.IVOIRE, al), 1, W * 0.56)
	if carton.t > 0: var a := clampf(minf(carton.t, 5.0 - carton.t) * 2, 0, 1); Cadre.titre(self, W, H * 0.24, carton.h, carton.n, carton.s, a, smoothstep(0.0, 0.8, 5.0 - carton.t))
	if pan.t > 0: _panneau(W, H)
	if jv.gps != null and jv.piece == null: _repere(jv.gps, Guide.dist(jv.guide.reste), Hud.OR); _gps(W)
	if jv.piece == null: for q in jv.gare.reperes(): if q[1] == "♥" and q[0].distance_to(jv.ici()) < 160: _repere(q[0] + Vector3.UP * 2.3, q[3], q[2])
	if jv.piece == null: for k in jv.ville.lieux: if CarteVille.ICONES.has(k): var p: Vector3 = jv.ville.lieux[k].porte; if p.distance_to(jv.ici()) < 70: _repere(p + Vector3.UP * 2.6, CarteVille.nom(k), Color(CarteVille.ICONES[k][1]))
	if jv.piece == null: for k in Empire.POINTS: if jv.point(k).distance_to(jv.ici()) < 70: _repere(jv.point(k) + Vector3.UP * 2.3, Empire.POINTS[k].n, SALE.lightened(0.2))
	if jv.piece: for q in jv.meneur.marques(): _repere(q[0], q[1], q[2])
	if jv.piece == null:
		for q in jv.secours.reperes(): _repere(q[0], q[1], q[2])
		for q in jv.aventure.marques() + jv.meneur.marques(): _repere(q[0], q[1], q[2])
		for q in jv.traque.marques(): _repere(q[0], q[1], q[2])
		for q in jv.gangs.reperes(): _repere(q[0] + Vector3.UP * (2.9 if q[3] == "!" else 0.0), q[1], q[2])
		var ad: Dictionary = jv.bagarre.adversaire() if jv.piece == null and jv.auto == null and not jv.armes.sortie else {}; if ad: _duel(size.x, ad, "Policier" if jv.vie.agents.has(ad) else (Bandes.GANGS[ad.clan.g].n if ad.has("clan") else "Passant énervé"), 100.0)
		for q in jv.vie.gens: if q.has("clan") and not q.clan.hs and jv.vie.dist(q.n.position) < 40.0: _repere(q.n.position + Vector3.UP * 2.12, "", Color("ff3a2a") if q.get("rage", 0.0) > 0 else Color(Bandes.GANGS[q.clan.g].coul))
	if jv.piece is Cage: for q in jv.arene.reperes(): _repere(q[0], q[1], q[2])
	elif jv.piece is Nocturne: for q in jv.soir.reperes(): _repere(q[0], q[1], q[2])
	elif jv.piece is Club: for q in jv.nuit.reperes(): _repere(q[0], q[1], q[2])
	if jv.detenu: for q in jv.detenu.reperes(): _repere(q[0], q[1], q[2])

# ───── en haut à droite : l'argent, la marchandise, le quartier
func _argent(W: float) -> void:
	var V = jv.V; var x := W - 44.0; var y := 74.0; Cadre.fondu(self, Rect2(W - 520, 0, 520, 190), 1, 0.62); var a := Campagne.gros(V.prison.argent if V.prison else Campagne.C.argent)
	_montre += (float(V.prison.argent if V.prison else Campagne.C.argent) - _vu_arg); if _montre != 0.0: _gain = _montre if _gt <= 0.0 else _gain + _montre; _gt = 3.2 if _vu_arg >= 0.0 else 0.0; _montre = 0.0
	_vu_arg = float(V.prison.argent if V.prison else Campagne.C.argent); var la := _tx(Hud.T1, x, y, a, 58, Hud.IVOIRE, 2); if _gt > 0.0 and absf(_gain) >= 1.0: _tx(Hud.T2, x - la - 18, y - 4, ("+ " if _gain > 0 else "− ") + Campagne.gros(absf(_gain)), 26, Color(VERT if _gain > 0 else SALE.lightened(0.2), clampf(_gt, 0, 1)), 2)
	y += 30; if V.prison: _tx(Hud.T3, x, y, "au greffe", 20, Color(Hud.IVOIRE, 0.7), 2)
	else: var lp := _tx(Hud.T2, x, y, Campagne.gros(V.propre), 24, VERT, 2); _tx(Hud.T3, x - lp - 10, y, "propre", 20, Color(Hud.IVOIRE, 0.7), 2)
	y += 30; var titre: String = "%s, %s" % [Empire.jour_nom().capitalize(), jv.heure_txt()]; if jv.piece == null: titre = jv.ville.quartier(jv.ici().x, jv.ici().z) + "   " + jv.heure_txt()
	_tx(Hud.T3, x, y, titre, 21, Color(Hud.IVOIRE, 0.88), 2); y += 16
	if not V.prison:
		var L := []; for d in V.sac: L.append(["sac", "%s  %d %s" % [Empire.DROGUES[d].n, int(V.sac[d].g), Empire.DROGUES[d].u], Color(Empire.DROGUES[d].coul).lightened(0.4)])
		var po = jv.poids(); if po > 0 or jv.piece is Maison: L.append(["sac", "Butin  %.1f / %d kg" % [po, int(jv.sac_max())], Hud.ROUGE.lightened(0.4) if po > jv.sac_max() - 0.5 else Hud.IVOIRE])
		for q in L: y += 28; var l := _tx(Hud.T2, x, y, q[1], 21, q[2], 2); _icone(q[0], x - l - 30, y - 18, 22, q[2])
	var qq := Ville.quartier(jv.ici().x, jv.ici().z) if jv.piece == null else ""; var dg := Empire.degre(qq)
	if dg: var ch := Empire.chaleur(qq) / 100.0; var cc := Color("f5c063").lerp(Color("ff5a48"), smoothstep(0.25, 0.75, ch)); y += 30; var l := _tx(Hud.T2, x, y, "Quartier " + dg, 21, cc, 2); _icone("gyro", x - l - 30, y - 18, 22, cc); _barre(x - l, y + 9, l, 3, ch, cc); y += 8
	if jv.vie.etoiles and jv.piece == null:
		y += 18; var bat := 1.0 + 0.10 * maxf(0.0, sin(t * 7.0)) if jv.vie.vus else 1.0
		for i in 5: var pl_: bool = i < jv.vie.etoiles; var z := 32.0 * (bat if pl_ else 1.0); _icone("etoile", x - 16 - i * 36 - z / 2, y + 16 - z / 2, z, (Color("ff5a45") if jv.vie.vus else Hud.IVOIRE) if pl_ else Color(1, 1, 1, 0.18))
		y += 42; if not jv.vie.vus: _tx(Hud.T3, x, y + 16, "Ils te cherchent encore", 20, Hud.IVOIRE, 2); _barre(x - 190, y + 24, 190, 4, 1.0 - jv.vie.cache / jv.vie.temps_fuite(), CIEL)

# ───── en bas à gauche : le radar, sa légende et les jauges
## le GPS : le prochain virage et ce qu'il reste à faire
func _gps(W: float) -> void:
	var G := jv.guide; if jv.etat == "noir" or jv.vie.prise > 0 or G.voie.size() < 2: return
	var v: Dictionary = G.virage; var w := 430.0; var x := W / 2 - w / 2; Cadre.fondu(self, Rect2(x - 60, 22, w + 120, 96), 0); var c := Vector2(x + 50, 72); var s := 0 if v.is_empty() else int(v.s)
	var P: PackedVector2Array = PackedVector2Array([c + Vector2(-13 * s, 24), c + Vector2(-13 * s, -4), c + Vector2(-13 * s + 9 * s, -13), c + Vector2(10 * s, -13)]) if s else PackedVector2Array([c + Vector2(0, 24), c + Vector2(0, -12)])
	draw_polyline(P, Hud.OR, 8.0, true); var b := P[-1]; var d := Vector2(s, 0) if s else Vector2(0, -1); var n := d.orthogonal(); draw_colored_polygon(PackedVector2Array([b + d * 18, b + n * 14, b - n * 14]), Hud.OR)
	_tx(Hud.T2, x + 96, 64, "%s   %s" % [Guide.dist(v.d), "à droite" if s > 0 else "à gauche"] if s else "Tout droit", 28, Hud.IVOIRE, 0, w - 116); _tx(Hud.T3, x + 96, 98, (v.rue if s and v.rue else (G.nom if G.nom else "Jusqu’au repère")), 22, Color(Hud.IVOIRE, 0.85), 0, w - 250); _tx(Hud.T3, x + w - 18, 98, "%s · %s" % [Guide.dist(G.reste), G.duree()], 21, Hud.OR, 2)
func _radar(H: float) -> void:
	var c := Vector2(192, H - 189); var e = jv.vie.etoiles; var clig := fposmod(t * 2.6, 1.0) < 0.5; var h := Color("dfe6ee") if e == 0 else (Color("ff2a1e") if e <= 2 or clig else Color("2a5cff")); var f := 0.12 if e == 0 else 0.75
	for i in 9: draw_arc(c, R + 4 + i * 2.6, 0, TAU, 72, Color(h, f * (1.0 - i / 9.0) * 0.55), 3.2, true)
	draw_arc(c, R, 0, TAU, 96, h, 2.5, true)
	for i in 72: var a := i * TAU / 72; var d := Vector2(sin(a), -cos(a)); draw_line(c + d * (R - (12 if i % 9 == 0 else 6)), c + d * (R - 2), Color(0.8, 0.9, 1.0, 0.75 if i % 9 == 0 else 0.35), 2.0 if i % 9 == 0 else 1.0)
	for q in [["N", Vector2(0, -R - 2)], ["S", Vector2(0, R + 16)], ["O", Vector2(-R - 6, 9)], ["E", Vector2(R + 8, 9)]]: _tx(Hud.T2, c.x + q[1].x, c.y + q[1].y, q[0], 25, Color("dfe8f0"), 1)
	var y := H - 300.0; var ici := jv.ici(); var n := 0      # à côté du radar : tes objectifs, et à combien ils sont
	if jv.piece == null: for q in mini.buts().slice(0, 3):
		var x: float = c.x + [150.0, 172.0, 186.0][n]; n += 1; CarteVille.pastille(self, Vector2(x + 13, y - 7), 13, CarteVille.signe(q)[0], q[2], 0.2)
		_tx(Hud.T2, x + 36, y - 6, q[3], 20, Hud.IVOIRE, 0, 330.0); _tx(Hud.T3, x + 36, y + 13, Guide.dist(Vector2(q[0].x - ici.x, q[0].z - ici.z).length()), 17, Color(q[2]).lightened(0.4)); y += 44
	_jauges(c.x + 116, H - 148)
func _jauges(x: float, y: float) -> void:
	var k := 0; for q in [["coeur", jv.V.sante / 100.0, SALE], ["gilet", jv.V.get("gilet", 0.0) / 100.0, Cadre.GILET], ["course", jv.j.souffle, Color("f5c063")]]:
		if k == 1 and q[1] <= 0.0: continue
		var yy := y + 26 + k * 28 if jv.V.get("gilet", 0.0) > 0.0 else y + 40 + k * 28; k += 1; var mal: bool = q[0] == "coeur" and q[1] < 0.3; _icone(q[0], x + 46, yy, 20, Color(1, 1, 1, 0.92) if not mal else q[2].lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 9))); _barre(x + 78, yy + 8, 170, 6, q[1], q[2])
## le viseur, et la croix quand ça touche
func _mire(W: float, H: float) -> void:
	var A = jv.armes; var P := jv.portiere; var c := Vector2(W, H) / 2; if not P.sortie and (not A.sortie or jv.etat != "pied") or P.sortie and jv.etat == "menu": return
	if P.sortie: _croix(c, 9 + P.ecart() * 520 + P.recul * 6); draw_circle(c, 3.2, Color(0, 0, 0, 0.5)); draw_circle(c, 2.0, Color.WHITE)
	elif A.jr.lunette():
		var r := H * 0.46; draw_rect(Rect2(0, 0, c.x - r, H), Color.BLACK); draw_rect(Rect2(c.x + r, 0, W, H), Color.BLACK); draw_arc(c, r * 1.22, 0, TAU, 96, Color.BLACK, r * 0.46, true); draw_line(c - Vector2(r, 0), c + Vector2(r, 0), Color(0, 0, 0, 0.9), 1.6); draw_line(c - Vector2(0, r), c + Vector2(0, r), Color(0, 0, 0, 0.9), 1.6)
	elif not A.jr.vise or jv.j.tiers:
		var e: float = (9 + A.chiffres().spr * 420) * (0.55 if A.jr.vise else 1.0) + jv.j.mv * 2.5 + A.jr.kick * 16; _croix(c, e)
	if A.touche_ > 0: var cc := Color(1, 0.3, 0.2, A.touche_) if A.tete else Color(1, 1, 1, A.touche_); for q: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]: draw_line(c + q * 9, c + q * 18, cc, 3)
func _croix(c: Vector2, e: float) -> void: for q in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: draw_line(c + q * (e - 1), c + q * (e + 13), Color(0, 0, 0, 0.55), 5); draw_line(c + q * e, c + q * (e + 12), Color(1, 1, 1, 0.95), 2.5)
# ───── en bas à droite : ce qu'on a en poche, et le compteur
func _arme(W: float, H: float) -> void:
	var C: Dictionary = Campagne.C; var au = jv.auto; var x := W - (460.0 if au else 312.0); var y := H - 152.0; Cadre.fondu(self, Rect2(W - 560, H - 230, 560, 230), 1, 0.55) if au else Cadre.fondu(self, Rect2(W - 420, H - 170, 420, 130), 1, 0.55)
	_icone("arme", x + 20, y + 10, 70, Color("d5dbe0")); var P := jv.portiere; var sort: bool = jv.armes.sortie or P.sortie; var n: String = Donnees.ARMES[P.arme if P.sortie else (jv.armes.arme() if jv.armes.sortie else C.poche)].n; _tx(Hud.T2, x + 104, y + 44, n, 25, Hud.IVOIRE, 0, 150); _tx(Hud.T3, x + 104, y + 70, ("recharge…" if P.recharge >= 0 or not P.sortie and jv.armes.jr and jv.armes.jr.recharge > 0 else "%d / %d" % (P.reste() if P.sortie else jv.armes.reste())) if sort else "rangée", 24 if sort else 18, Hud.IVOIRE if sort else Color(1, 1, 1, 0.55)); var i := 0
	for q in [["fumi", C.conso.fumigene], ["crochet", Campagne.niv("crochets")], ["onde", C.conso.brouilleur]]: _icone(q[0], x + 104 + i * 52, y + 78, 22, Color(1, 1, 1, 0.8 if q[1] else 0.3)); _tx(Hud.T2, x + 128 + i * 52, y + 97, str(int(q[1])), 19, Color(1, 1, 1, 0.8 if q[1] else 0.35)); i += 1
	if au == null: return
	var c := Vector2(W - 122, H - 118); draw_style_box(_st.rond, Rect2(c - Vector2(86, 86), Vector2(172, 172))); var a0 := PI * 0.75; var vm: float = Auto.CAT[au.modele][2]; var k := clampf(au.kmh() / vm, 0, 1)
	draw_arc(c, 74, a0, a0 + PI * 1.5, 48, Color(0.3, 0.38, 0.46, 0.7), 7, true); draw_arc(c, 74, a0, a0 + PI * 1.5 * minf(k, 0.8), 48, CIEL, 7, true); if k > 0.8: draw_arc(c, 74, a0 + PI * 1.2, a0 + PI * 1.5 * k, 16, SALE, 7, true)
	for z in 11: var a := a0 + PI * 1.5 * z / 10; var d := Vector2(cos(a), sin(a)); draw_line(c + d * 60, c + d * 68, Color(1, 1, 1, 0.5), 1.5, true)
	var a2 := a0 + PI * 1.5 * k; draw_line(c + Vector2(cos(a2), sin(a2)) * 56, c + Vector2(cos(a2), sin(a2)) * 80, SALE.lightened(0.1), 3.5, true)
	if au.vol:
		_tx(Hud.T2, c.x, c.y + 8, "%d" % int(maxf(0, au.vol.h)), 42, Color.WHITE, 1); _tx(Hud.T3, c.x, c.y + 30, "mètres", 18, Color(1, 1, 1, 0.7), 1); _tx(Hud.T3, c.x, c.y + 56, "%d km/h" % int(au.kmh()), 18, Hud.IVOIRE, 1); _tx(Hud.T3, c.x, c.y - 32, "moteur %d %%" % int(au.vol.rpm * 100) if au.vol.rpm < 0.93 else ("posé" if au.vol.pose else "en vol"), 17, Hud.OR, 1); _barre(x + 20, y + 100, 228, 4, au.etat, Hud.ROUGE if au.etat < 0.35 else CIEL); return
	_tx(Hud.T3, c.x, c.y - 30, "%d %%" % roundi(au.essence * 100), 18, SALE.lightened(0.2) if au.essence < 0.12 else Hud.IVOIRE, 1); _icone("pompe", c.x - 60, c.y - 14, 24, Color("f0a03a") if au.essence > 0.12 else SALE); _tx(Hud.T2, c.x + 2, c.y + 14, "%d" % int(au.kmh()), 42, Color.WHITE, 1); _tx(Hud.T2, c.x + 48, c.y + 10, au.rapport(), 21, Hud.IVOIRE, 1); _tx(Hud.T3, c.x, c.y + 36, "km/h", 18, Color(1, 1, 1, 0.7), 1); _tx(Hud.T3, c.x, c.y + 60, au.plaque, 17, Color(1, 1, 1, 0.85), 1)
	if au.nmax > 0: draw_arc(c, 82, a0, a0 + PI * 1.5 * au.nos, 48, Color("9a5cff") if not au.pousse else Color.WHITE, 4, true)
	_barre(x + 20, y + 100, 228, 4, au.etat, Hud.ROUGE if au.etat < 0.35 else CIEL)
# ───── en bas au milieu : le panneau d'activité
## le guide : l'étape en cours, comment faire, où aller. Rend le bas de la carte
## l'activité en cours, toujours là, en petit : son nom, l'étape, ce qu'il reste
func _activite() -> float:
	if PanneauHote.visible or jv.detenu or jv.V.prison or jv.etat == "noir": return 0.0
	var F := Operation.fiche(); var co := Color(Catalogue.RAYONS[F.cat][2]); var w := 430.0; var x := 38.0; var y := 30.0; var x1: String = jv.aventure.objectif()[1] if Operation.histoire() and jv.aventure.objectif() else (Operation.ligne() if not Operation.histoire() else "Relance-la depuis le téléphone, application Activités"); var L := _couper(x1, 23, w - 40); var n := Operation.etapes().size(); var h := 66.0 + L.size() * 28
	Cadre.fondu(self, Rect2(x, y, w + 120, h), -1); draw_rect(Rect2(x, y, 3, h), co); _icone(Catalogue.RAYONS[F.cat][1], x + 18, y + 12, 24, co.lightened(0.2)); _tx(Hud.T3, x + 52, y + 30, "%s  ·  %d sur %d" % [F.n, mini(Operation.rang() + 1, n), n], 18, Color(1, 1, 1, 0.72)); y += 62
	for l in L: _tx(Hud.T2, x + 18, y, l, 23, Hud.IVOIRE); y += 28
	var p := (w - 36.0) / maxi(1, n); for i in n: draw_rect(Rect2(x + 18 + i * p, y - 8, p - 5, 4), co if Operation.faite(i) else Color(1, 1, 1, 0.75 if i == Operation.rang() else 0.2))
	return 30.0 + h
func _guide() -> float:
	if Operation.en_cours(): return _activite()
	var e := Conseils.maintenant(); if e == "" or PanneauHote.visible or not Conseils.actif() or jv.detenu or jv.V.prison or jv.etat == "noir" or jv.vie.etoiles > 0 or jv.alerte > 0: return 0.0
	var k := Conseils.voie(); var d: Dictionary = Conseils.D[k]; var q: Array = Conseils.E[e]; var co := Color(d.coul); var w := 430.0; var L := _couper(q[1], 18, w - 40); var et := Conseils.etat(e); var ba: bool = et[1] > 1; var h := 88.0 + L.size() * 23 + (30 if ba else 0) + (30 if q[2] else 0); var x := 38.0; var y := 30.0
	Cadre.fondu(self, Rect2(x, y, w + 120, h), -1); draw_rect(Rect2(x, y, 3, h), co); _icone(d.ic, x + 18, y + 14, 26, co.lightened(0.2)); _tx(Hud.T3, x + 54, y + 33, Conseils.entete(), 18, Color(1, 1, 1, 0.72))
	_tx(Hud.T2, x + 18, y + 68, q[0], 25, Hud.IVOIRE, 0, w - 36); y += 94
	for l in L: _tx(Hud.T3, x + 18, y, l, 18, Color(1, 1, 1, 0.82)); y += 23
	if ba: _barre(x + 18, y - 4, w - 190, 7, float(et[0]) / et[1], co); _tx(Hud.T2, x + w - 18, y + 5, "%s / %s" % [Campagne.gros(et[0]).replace(" €", ""), Campagne.gros(et[1])] if et[1] > 100 else "%d / %d" % [et[0], et[1]], 18, Color.WHITE, 2); y += 30
	if q[2]: Cadre.aide(self, x + 18, y + 4, [[Touches.nom(KEY_G), "M’y emmener"], [Touches.nom(KEY_T), "Tout le guide"]])
	return 30.0 + h
func _panneau(W: float, H: float) -> void:   # ce qu'on a à faire : deux lignes au bas de l'écran, sans cadre
	var a := clampf(minf(pan.t * 2.5, (pan.d - pan.t) * 4.0), 0, 1); a = a * a * (3 - 2 * a); var L: Array = _couper(pan.x, 26, 640); var h := 44.0 + L.size() * 32; var y := H - 46 - h + (1 - a) * 18
	Cadre.fondu(self, Rect2(W / 2 - 460, y, 920, h + 8), 0, a); draw_rect(Rect2(W / 2 - 22 * a, y, 44 * a, 3), Color(Hud.OR, a)); _tx(Hud.T2, W / 2, y + 30, pan.mode.to_upper(), 18, Color(Hud.OR, a), 1); y += 60
	for l in L: _tx(Hud.T2, W / 2, y, l, 26, Color(1, 1, 1, a), 1); y += 32
static func _couper(x: String, z: int, w: float) -> Array:
	var L := [""]
	for m in x.split(" "):
		if L[-1] != "" and Hud.T2.get_string_size(L[-1] + " " + m, 0, -1, z).x > w: L.append(m)
		else: L[-1] = (L[-1] + " " + m).strip_edges()
	return L
func _aiguille(x: float, y: float, g: Dictionary) -> void:
	_tx(Hud.T2, x + 220, y - 18, g.t, 24, Hud.IVOIRE, 1); draw_rect(Rect2(x, y, 440, 26), Color(0, 0, 0, 0.7)); draw_rect(Rect2(x + (g.z - 0.14) * 440, y, 0.28 * 440, 26), Color(0.8, 0.7, 0.2, 0.5)); draw_rect(Rect2(x + (g.z - 0.05) * 440, y, 0.10 * 440, 26), Color(0.3, 0.85, 0.4, 0.85)); draw_rect(Rect2(x + g.a * 440 - 2, y - 6, 4, 38), Color.WHITE)
func _touche(x: float, y: float, k: String, tx: String, a: float) -> void: Cadre.action(self, x, y, Touches.nom(k.unicode_at(0)), tx, a)
func _repere(p: Vector3, tx: String, c: Color) -> void:
	var cam := get_viewport().get_camera_3d(); if cam == null or cam.is_position_behind(p): return
	var q := cam.unproject_position(p); if q.x < 0 or q.y < 0 or q.x > size.x or q.y > size.y: return
	draw_colored_polygon(PackedVector2Array([q + Vector2(0, -7), q + Vector2(7, 0), q + Vector2(0, 7), q + Vector2(-7, 0)]), c); _tx(Hud.T2, q.x, q.y - 14, tx, 20, c.lerp(Color.WHITE, 0.4), 1)
## contre qui on se bat : sa vie, son équilibre (plein, il est sonné), et ton souffle
func _duel(W: float, q: Dictionary, nm: String, tot: float) -> void:
	var et: float = q.get("etourdi", 0.0); _tx(Hud.T2, W / 2, 60, nm, 27, Hud.IVOIRE, 1); _barre(W / 2 - 170, 74, 340, 11, clampf(q.get("pv", tot) / tot, 0, 1), Hud.ROUGE); _barre(W / 2 - 170, 88, 340, 5, 1.0 if et > 0 else q.get("secoue", 0.0) / 100.0, Hud.OR)
	if et > 0 or q.get("tombe", 0.0) > 0: _tx(Hud.T2, W / 2, 116, "Sonné : coup de pied, il tombe" if et > 0 else "À terre", 21, Hud.OR, 1)
	_tx(Hud.T3, W / 2 - 170, 140, "Souffle", 18, Color(Hud.IVOIRE, 0.7)); _barre(W / 2 - 104, 130, 274, 6, jv.j.souffle, Color("8fd0ff"))
func _prison(W: float, H: float) -> void:
	if jv.detenu == null or jv.detenu.T == null: return   # la cellule n'est pas encore prête
	var P: Dictionary = jv.V.prison; var T = jv.detenu.T; Cadre.fondu(self, Rect2(0, 24, 480, 86), -1, 0.6); _tx(Hud.T1, 44, 66, "%d jour%s à faire" % [P.reste, "s" if P.reste > 1 else ""], 36, Hud.IVOIRE); _tx(Hud.T3, 44, 92, "Au cachot encore %d h" % ceili(P.cachot) if P.cachot > 0 else Taule.MOMENTS[T.moment()], 21)
	var ad: Dictionary = jv.detenu.rixe.adversaire(); if ad: _duel(W, ad, ad.get("nom", "Surveillant"), T.coriace(ad.nom) if ad.has("nom") else 190.0)
	if jv.detenu.rixe.alerte: _tx(Hud.T1, W / 2, 128, "Les surveillants arrivent", 40, Hud.ROUGE.lightened(0.2), 1)
	var y := H - 178.0; Cadre.fondu(self, Rect2(0, y - 50, 480, 190), -1, 0.6); for q in [["Santé", jv.V.sante, Color("e05040")], ["Soupçons", P.soupcon, Hud.ROUGE], ["Tension", P.tension, Color("f0a050")], ["Réputation", P.rep, Hud.OR]]: _tx(Hud.T3, 44, y, q[0], 20); _barre(150, y - 10, 170, 6, q[1] / 100.0, q[2]); y += 28
	_tx(Hud.T3, 44, y + 6, "Sur toi : %d / %d pochons" % [Taule.nb(P.poche), Taule.POCHE], 21); if P.alerte > 0: _tx(Hud.T1, W / 2, 100, "Fouille ! Cache tout", 54, Hud.ROUGE.lightened(0.2), 1); _barre(W / 2 - 200, 116, 400, 9, P.alerte / 0.42, Hud.ROUGE)
	Cadre.aide(self, W - 44, H - 44, [[Touches.nom(KEY_T), "Avocat, " + Campagne.eur(Empire.honoraires())]], 2); if jv.detenu.jauge != null: jv.detenu.dessiner(self, W, H)
