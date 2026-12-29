class_name HudVille extends Control
## L'écran quand on joue dehors, en boîte, chez les gens et en prison : radar rond, jauges, argent, compteur, et un panneau d'activité qui passe de temps en temps.
## Recherché : une ou deux étoiles, le radar est tout rouge ; trois et plus, il clignote en bleu et rouge ; sinon il est normal.
const FOND := Color(0.035, 0.07, 0.11, 0.90)
const BORD := Color(0.20, 0.42, 0.60, 0.85)
const HALO := Color(0.10, 0.30, 0.50, 0.38)
const CIEL := Color("5cc4f0")
const VERT := Color("57b868")
const SALE := Color("e2473d")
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
	for k in [["pan", 8, 12], ["tete", 8, 0], ["rond", 200, 16]]:
		var b := StyleBoxFlat.new(); b.bg_color = FOND; b.border_color = BORD; b.set_border_width_all(2); b.set_corner_radius_all(k[1]); b.shadow_color = HALO; b.shadow_size = k[2]; b.corner_detail = 24 if k[1] > 20 else 6; _st[k[0]] = b
	var h: StyleBoxFlat = _st.tete; h.bg_color = Color(0.09, 0.20, 0.30, 0.9); h.set_border_width_all(0); h.shadow_size = 0; h.corner_radius_bottom_left = 0; h.corner_radius_bottom_right = 0
func voile(a: float, d: float) -> void:
	var w := create_tween(); w.tween_property(noir, "modulate:a", a, d); await w.finished
func info(x: String, c := "") -> void:
	if infos and infos[-1].x == x: infos[-1].l = 5.0; return
	infos.append({"x": x, "c": c, "l": 6.0}); if infos.size() > 5: infos.pop_front()
func carte(h: String, n: String, s: String) -> void: carton = {"h": h, "n": n, "s": s, "t": 5.0}
## le panneau du bas : il se montre quelques secondes, puis s'en va
func conseil(x: String, d := 8.0) -> void: pan = {"titre": "CONSEIL", "mode": "", "x": x, "t": d, "d": d}
func activite(d := 9.0) -> void:
	if not jv.parcours.etat in ["", "fini"]: return
	var o = jv.objectif(); pan = {"titre": "ACTIVITÉ", "mode": o[0], "x": o[1], "t": d, "d": d, "touches": true}; _obj = o[1]; _calme = 0.0
func _process(dt: float) -> void:
	t += dt; antenne[2] = maxf(0.0, antenne[2] - dt); secousse = maxf(0, secousse - dt * 2); etoile = maxf(0, etoile - dt); carton.t = maxf(0, carton.t - dt); pan.t = maxf(0, pan.t - dt); for i in infos: i.l -= dt
	infos = infos.filter(func(i): return i.l > 0); var m = jv.etat != "menu" and affiche; visible = m; mini.visible = m and jv.piece == null; queue_redraw(); if not m or jv.etat == "noir": return
	# un nouvel objectif, ou une minute et demie de silence : le panneau revient
	if jv.portiere.sortie: pan.t = 0.0   # rien devant le viseur
	_to -= dt; _calme += dt; if _to <= 0 and pan.t <= 0 and not jv.portiere.sortie: _to = 1.5; if jv.objectif()[1] != _obj or _calme > 90.0: activite()
	var e = jv.vie.etoiles if jv.piece == null else 0; var u := 0.0 if e == 0 else (1.0 if e <= 2 or fposmod(t * 2.6, 1.0) < 0.5 else 2.0); mini.teinter(int(u))
func _tx(f: Font, x: float, y: float, s: String, z: int, c := Hud.IVOIRE, al := 0, w := -1.0) -> float:
	s = Touches.txt(s)
	var l := f.get_string_size(s, 0, -1, z).x; if w > 0 and l > w: z = int(z * w / l); l = w
	var p := Vector2(x - (l / 2 if al == 1 else (l if al == 2 else 0.0)), y); draw_string_outline(f, p, s, 0, -1, z, 6, Color(0, 0, 0, 0.5 * c.a)); draw_string(f, p, s, 0, -1, z, c); return l
func _barre(x: float, y: float, w: float, h: float, a: float, c: Color) -> void: draw_rect(Rect2(x, y, w, h), Color(0, 0, 0, 0.55)); draw_rect(Rect2(x, y, w * clampf(a, 0, 1), h), c)
func _boite(x: float, y: float, w: float, h: float, a := 1.0) -> void:
	var b: StyleBoxFlat = _st.pan; b.bg_color = Color(FOND, FOND.a * a); b.border_color = Color(BORD, BORD.a * a); b.shadow_color = Color(HALO, HALO.a * a); draw_style_box(b, Rect2(x, y, w, h))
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
	if jv.act and jv.parcours.etat in ["", "fini"]: var tx: String = jv.act.t; _touche(W / 2, yy, "E", tx, jv.tenu / jv.act.dur if jv.act.dur > 0 else 0.0); yy += 56
	if jv.auto == null and jv.piece == null and jv.passe < 0 and jv.bord >= 0: _touche(W / 2, yy, "F", "Monter avec " + jv.coop.nom(jv.bord), 0.0)
	elif jv.auto == null and jv.piece == null and jv.passe < 0 and is_instance_valid(jv.cible) and jv.cible and jv.cible != jv.fourgon.a: _touche(W / 2, yy, "F", ("Monter : " if jv.a_soi(jv.cible) else "Prendre : ") + Auto.CAT[jv.cible.modele][0], jv.vole / jv.duree_serrure(jv.cible) if jv.vole > 0 else 0.0)
	y = maxf(150.0, _guide() + 44.0); for i in infos: _tx(T2, 44, y, i.x, 25, Color({"or": Hud.OR, "bad": Hud.ROUGE.lightened(0.3), "aide": Color("a9d2ff")}.get(i.c, Hud.IVOIRE), clampf(i.l, 0, 1)), 0, W * 0.55); y += 34
	if jv.defis.inv:   # un ami lance un défi
		var q: Dictionary = jv.defis.inv; _tx(Hud.T1, W / 2, H * 0.30, "Défi de %s" % jv.coop.nom(q.i), 46, Hud.OR, 1); _tx(T3, W / 2, H * 0.30 + 40, "%s   %s" % [Defis.T[q.k].n, "mise %s" % Campagne.eur(q.mise) if q.mise else "sans mise"], 28, Hud.IVOIRE, 1); _tx(T3, W / 2, H * 0.30 + 76, "F1 : accepter     F2 : non merci     %d s" % ceili(q.t), 24, Hud.IVOIRE, 1)
	if antenne[2] > 0.0:
		var al := clampf(antenne[2] * 2.0, 0, 1); _tx(Hud.T4, W / 2, 46, antenne[0], 21, Color(Color("8fc4ff") if "police" in antenne[0] else Hud.OR, al), 1); _tx(T3, W / 2, 74, antenne[1], 22, Color(Hud.IVOIRE, al), 1, W * 0.56)
	if carton.t > 0: var a := clampf(minf(carton.t, 5.0 - carton.t) * 2, 0, 1); _tx(Hud.T4, W / 2, H * 0.24, carton.h, 32, Color(Hud.OR, a), 1); _tx(T1, W / 2, H * 0.24 + 66, carton.n, 70, Color(Hud.IVOIRE, a), 1, W * 0.8); _tx(T3, W / 2, H * 0.24 + 104, carton.s, 25, Color(Hud.IVOIRE, a * 0.9), 1, W * 0.8)
	if pan.t > 0: _panneau(W, H)
	if jv.gps != null and jv.piece == null: _repere(jv.gps, Guide.dist(jv.guide.reste), Hud.OR); _gps(W)
	if jv.piece == null: for q in jv.gare.reperes(): if q[1] == "♥" and q[0].distance_to(jv.ici()) < 160: _repere(q[0] + Vector3.UP * 2.3, q[3], q[2])
	if jv.piece == null: for k in jv.ville.lieux: if CarteVille.ICONES.has(k): var p: Vector3 = jv.ville.lieux[k].porte; if p.distance_to(jv.ici()) < 70: _repere(p + Vector3.UP * 2.6, CarteVille.nom(k), Color(CarteVille.ICONES[k][1]))
	if jv.piece == null: for k in Empire.POINTS: if jv.point(k).distance_to(jv.ici()) < 70: _repere(jv.point(k) + Vector3.UP * 2.3, Empire.POINTS[k].n, SALE.lightened(0.2))
	if jv.piece == null:
		for q in jv.secours.reperes(): _repere(q[0], q[1], q[2])
		for q in jv.aventure.marques(): _repere(q[0], q[1], q[2])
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
	var V = jv.V; var x := W - 38.0; var a := Campagne.gros(V.prison.argent if V.prison else Campagne.C.argent); var b := Campagne.gros(V.propre); var la := maxf(Hud.T2.get_string_size(a, 0, -1, 38).x, 74); var lb := maxf(Hud.T2.get_string_size(b, 0, -1, 38).x, 88); var w := la + lb + 206; var y := 34.0
	if V.prison: w = la + 120
	_boite(x - w, y, w, 104); _icone("billets", x - w + 18, y + 22, 58, Color("b9b26a")); _tx(Hud.T2, x - w + 88, y + 52, a, 38, SALE.lightened(0.12)); _tx(Hud.T3, x - w + 88, y + 82, "en prison" if V.prison else "(sale)", 22, SALE.lightened(0.12))
	if not V.prison: _icone("banque", x - lb - 86, y + 24, 54, VERT); _tx(Hud.T2, x - lb - 20, y + 52, b, 38, VERT.lightened(0.1)); _tx(Hud.T3, x - lb - 20, y + 82, "(blanchi)", 22, VERT.lightened(0.1))
	y += 112; var L := []
	if not V.prison:
		for d in V.sac: L.append(["sac", "%s : %d %s" % [Empire.DROGUES[d].n, int(V.sac[d].g), Empire.DROGUES[d].u], Color(Empire.DROGUES[d].coul).lightened(0.3)])
		var po = jv.poids(); if po > 0 or jv.piece is Maison: L.append(["sac", "Butin : %.1f / %d kg" % [po, int(jv.sac_max())], Hud.ROUGE.lightened(0.3) if po > jv.sac_max() - 0.5 else Hud.IVOIRE])
	var titre: String = "%s, %s" % [Empire.jour_nom().capitalize(), jv.heure_txt()]
	for q in L: var l := Hud.T2.get_string_size(q[1], 0, -1, 23).x + 62; _boite(x - l, y, l, 38); _icone(q[0], x - l + 12, y + 7, 24, q[2]); _tx(Hud.T2, x - 14, y + 27, q[1], 23, Hud.IVOIRE, 2); y += 46
	if jv.piece == null: titre = jv.ville.quartier(jv.ici().x, jv.ici().z).to_upper() + "  ·  " + jv.heure_txt()
	var l2 := Hud.T2.get_string_size(titre, 0, -1, 22).x + 32; _boite(x - l2, y, l2, 38); _tx(Hud.T2, x - 16, y + 27, titre, 22, Hud.IVOIRE, 2); y += 52
	var qq := Ville.quartier(jv.ici().x, jv.ici().z) if jv.piece == null else ""; var dg := Empire.degre(qq)
	if dg:
		var ch := Empire.chaleur(qq) / 100.0; var mt := "Quartier " + dg; var l3 := Hud.T2.get_string_size(mt, 0, -1, 22).x + 66; var cc := Color("f0b040").lerp(Color("ff4a3a"), smoothstep(0.25, 0.75, ch)); y -= 6
		_boite(x - l3, y, l3, 46); _icone("gyro", x - l3 + 12, y + 8, 26, cc); _tx(Hud.T2, x - 16, y + 27, mt, 22, cc, 2); _barre(x - l3 + 46, y + 35, l3 - 62, 4, ch, cc); y += 60
	if jv.vie.etoiles and jv.piece == null:
		for i in 5: _icone("etoile", x - 34 - i * 38, y, 32, (Color("ff5a45") if jv.vie.vus else Hud.IVOIRE) if i < jv.vie.etoiles else Color(1, 1, 1, 0.16))
		y += 44; if not jv.vie.vus: _tx(Hud.T3, x, y + 16, "Ils te cherchent encore", 20, Hud.IVOIRE, 2); _barre(x - 190, y + 24, 190, 5, 1.0 - jv.vie.cache / jv.vie.temps_fuite(), CIEL)

# ───── en bas à gauche : le radar, sa légende et les jauges
## le GPS : le prochain virage et ce qu'il reste à faire
func _gps(W: float) -> void:
	var G := jv.guide; if jv.etat == "noir" or jv.vie.prise > 0 or G.voie.size() < 2: return
	var v: Dictionary = G.virage; var w := 430.0; var x := W / 2 - w / 2; _boite(x, 26, w, 92); var c := Vector2(x + 50, 72); var s := 0 if v.is_empty() else int(v.s)
	var P: PackedVector2Array = PackedVector2Array([c + Vector2(-13 * s, 24), c + Vector2(-13 * s, -4), c + Vector2(-13 * s + 9 * s, -13), c + Vector2(10 * s, -13)]) if s else PackedVector2Array([c + Vector2(0, 24), c + Vector2(0, -12)])
	draw_polyline(P, Hud.OR, 8.0, true); var b := P[-1]; var d := Vector2(s, 0) if s else Vector2(0, -1); var n := d.orthogonal(); draw_colored_polygon(PackedVector2Array([b + d * 18, b + n * 14, b - n * 14]), Hud.OR)
	_tx(Hud.T2, x + 96, 64, "%s   %s" % [Guide.dist(v.d), "à droite" if s > 0 else "à gauche"] if s else "Tout droit", 28, Hud.IVOIRE, 0, w - 116); _tx(Hud.T3, x + 96, 98, (v.rue if s and v.rue else (G.nom if G.nom else "Jusqu’au repère")), 22, Color(Hud.IVOIRE, 0.85), 0, w - 250); _tx(Hud.T3, x + w - 18, 98, "%s · %s" % [Guide.dist(G.reste), G.duree()], 21, Hud.OR, 2)
func _radar(H: float) -> void:
	var c := Vector2(192, H - 189); var e = jv.vie.etoiles; var clig := fposmod(t * 2.6, 1.0) < 0.5; var h := Color("2f7fd0") if e == 0 else (Color("ff2a1e") if e <= 2 or clig else Color("2a5cff")); var f := 0.30 if e == 0 else 0.75
	for i in 9: draw_arc(c, R + 4 + i * 2.6, 0, TAU, 72, Color(h, f * (1.0 - i / 9.0) * 0.55), 3.2, true)
	draw_arc(c, R, 0, TAU, 96, h.lerp(Color("8fc6ee"), 0.35), 3.0, true)
	for i in 72: var a := i * TAU / 72; var d := Vector2(sin(a), -cos(a)); draw_line(c + d * (R - (12 if i % 9 == 0 else 6)), c + d * (R - 2), Color(0.8, 0.9, 1.0, 0.75 if i % 9 == 0 else 0.35), 2.0 if i % 9 == 0 else 1.0)
	for q in [["N", Vector2(0, -R - 2)], ["S", Vector2(0, R + 16)], ["O", Vector2(-R - 6, 9)], ["E", Vector2(R + 8, 9)]]: _tx(Hud.T2, c.x + q[1].x, c.y + q[1].y, q[0], 25, Color("dfe8f0"), 1)
	var y := H - 316.0; var L := [["etoile", "QG", Color("f5a23a"), 146.0], ["boutique", "Commerces", Color("4a86e0"), 166.0], ["", "Points de deal", SALE, 180.0], ["club", "Boîtes de nuit", Color("3fd0e0"), 188.0], ["gyro", "Police", Color("ff4a3a"), 190.0]]
	for q in L:
		if q[0] != "": _icone(q[0], c.x + q[3], y - 21, 25, q[2])
		else: draw_circle(Vector2(c.x + q[3] + 12, y - 8), 8, q[2], true, -1, true)
		_tx(Hud.T3, c.x + q[3] + 34, y, q[1], 21, Color("e9eef2")); y += 31
	_jauges(c.x + 116, H - 148)
func _jauges(x: float, y: float) -> void:
	_boite(x, y, 270, 108); var k := 0; for q in [["coeur", jv.V.sante / 100.0, SALE], ["gilet", jv.V.get("gilet", 0.0) / 100.0, Color("4f7fd0")], ["course", jv.j.souffle, Color("f0b040")]]:
		var yy := y + 14 + k * 30; k += 1; _icone(q[0], x + 44, yy, 22, q[2]); draw_rect(Rect2(x + 78, yy + 5, 116, 12), Color(0.25, 0.32, 0.40, 0.6)); draw_rect(Rect2(x + 78, yy + 5, 116 * clampf(q[1], 0, 1), 12), q[2]); _tx(Hud.T3, x + 204, yy + 18, "%d %%" % roundi(q[1] * 100), 20)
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
	var C: Dictionary = Campagne.C; var au = jv.auto; var x := W - (460.0 if au else 312.0); var y := H - 152.0; if au: _boite(x, y, 268, 112)
	_icone("arme", x + 20, y + 10, 70, Color("d5dbe0")); var P := jv.portiere; var sort: bool = jv.armes.sortie or P.sortie; var n: String = Donnees.ARMES[P.arme if P.sortie else (jv.armes.arme() if jv.armes.sortie else C.poche)].n; _tx(Hud.T2, x + 104, y + 44, n, 25, Hud.IVOIRE, 0, 150); _tx(Hud.T3, x + 104, y + 70, ("recharge…" if P.recharge >= 0 or not P.sortie and jv.armes.jr and jv.armes.jr.recharge > 0 else "%d / %d" % (P.reste() if P.sortie else jv.armes.reste())) if sort else "rangée · touche 1", 24 if sort else 18, Hud.IVOIRE if sort else Color(1, 1, 1, 0.55)); var i := 0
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
func _guide() -> float:
	var e := Conseils.maintenant(); if e == "" or not Conseils.actif() or jv.detenu or jv.V.prison or jv.etat == "noir" or jv.vie.etoiles > 0 or jv.alerte > 0: return 0.0
	var k := Conseils.voie(); var d: Dictionary = Conseils.D[k]; var q: Array = Conseils.E[e]; var co := Color(d.coul); var w := 430.0; var L := _couper(q[1], 18, w - 40); var et := Conseils.etat(e); var ba: bool = et[1] > 1; var h := 88.0 + L.size() * 23 + (30 if ba else 0) + (30 if q[2] else 0); var x := 38.0; var y := 30.0
	_boite(x, y, w, h); draw_rect(Rect2(x, y + 6, 4, h - 12), co); _icone(d.ic, x + 18, y + 14, 26, co.lightened(0.2)); _tx(Hud.T3, x + 54, y + 33, "%s  ·  étape %d sur %d" % [d.n, Conseils.numero(k) + 1, d.E.size()], 18, Color(1, 1, 1, 0.72))
	_tx(Hud.T2, x + 18, y + 68, q[0], 25, Hud.IVOIRE, 0, w - 36); y += 94
	for l in L: _tx(Hud.T3, x + 18, y, l, 18, Color(1, 1, 1, 0.82)); y += 23
	if ba: _barre(x + 18, y - 4, w - 190, 7, float(et[0]) / et[1], co); _tx(Hud.T2, x + w - 18, y + 5, "%s / %s" % [Campagne.gros(et[0]).replace(" €", ""), Campagne.gros(et[1])] if et[1] > 100 else "%d / %d" % [et[0], et[1]], 18, Color.WHITE, 2); y += 30
	if q[2]: _tx(Hud.T2, x + 18, y + 4, "[G] M’y emmener", 18, co.lightened(0.35)); _tx(Hud.T3, x + w - 18, y + 4, "[T] le guide complet", 18, Color(1, 1, 1, 0.6), 2)
	return 30.0 + h
func _panneau(W: float, H: float) -> void:
	var a := clampf(minf(pan.t * 2.5, (pan.d - pan.t) * 4.0), 0, 1); a = a * a * (3 - 2 * a); var w := 540.0; var L: Array = _couper(pan.x, 23, w - 90); var h := 62.0 + L.size() * 28 + (50 if pan.mode else 6) + (44 if pan.has("touches") else 0); var x := W / 2 - w / 2; var y := H - 40 - h + (1 - a) * 26
	_boite(x, y, w, h, a); var b: StyleBoxFlat = _st.tete; b.bg_color = Color(0.09, 0.20, 0.30, 0.9 * a); draw_style_box(b, Rect2(x + 2, y + 2, w - 4, 40)); _tx(Hud.T2, x + 18, y + 31, pan.titre, 24, Color(1, 1, 1, a)); y += 70
	if pan.mode: _tx(Hud.T2, x + 18, y, pan.mode, 21, Color(CIEL.lightened(0.3), a)); y += 32
	for i in L.size(): if i == 0: draw_colored_polygon(PackedVector2Array([Vector2(x + 20, y - 15), Vector2(x + 33, y - 8), Vector2(x + 20, y - 1)]), Color(0.96, 0.62, 0.2, a))
	for l in L: _tx(Hud.T2, x + 44, y, l, 23, Color(1, 1, 1, a)); y += 28
	if pan.has("touches"): draw_line(Vector2(x + 18, y - 8), Vector2(x + w - 18, y - 8), Color(1, 1, 1, 0.16 * a), 1); _tx(Hud.T3, x + 18, y + 20, "[T] Téléphone   ·   [M] Carte   ·   [Échap] Menu" if not jv.detenu else "[T] Appeler l’avocat   ·   [Échap] Menu", 20, Color(1, 1, 1, 0.85 * a))
static func _couper(x: String, z: int, w: float) -> Array:
	var L := [""]
	for m in x.split(" "):
		if L[-1] != "" and Hud.T2.get_string_size(L[-1] + " " + m, 0, -1, z).x > w: L.append(m)
		else: L[-1] = (L[-1] + " " + m).strip_edges()
	return L
func _aiguille(x: float, y: float, g: Dictionary) -> void:
	_tx(Hud.T2, x + 220, y - 18, g.t, 24, Hud.IVOIRE, 1); draw_rect(Rect2(x, y, 440, 26), Color(0, 0, 0, 0.7)); draw_rect(Rect2(x + (g.z - 0.14) * 440, y, 0.28 * 440, 26), Color(0.8, 0.7, 0.2, 0.5)); draw_rect(Rect2(x + (g.z - 0.05) * 440, y, 0.10 * 440, 26), Color(0.3, 0.85, 0.4, 0.85)); draw_rect(Rect2(x + g.a * 440 - 2, y - 6, 4, 38), Color.WHITE)
func _touche(x: float, y: float, k: String, tx: String, a: float) -> void:
	var l := Hud.T2.get_string_size(tx, 0, -1, 27).x + 74; _boite(x - l / 2, y - 24, l, 46); if a > 0: draw_rect(Rect2(x - l / 2, y - 24, l * clampf(a, 0, 1), 46), Color(CIEL, 0.40))
	draw_rect(Rect2(x - l / 2 + 8, y - 16, 32, 30), Hud.IVOIRE); draw_string(Hud.T2, Vector2(x - l / 2 + 8, y + 8), k, HORIZONTAL_ALIGNMENT_CENTER, 32, 24, Color("10131f")); draw_string(Hud.T2, Vector2(x - l / 2 + 52, y + 8), tx, 0, -1, 27, Hud.IVOIRE)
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
	var P: Dictionary = jv.V.prison; var T = jv.detenu.T; _tx(Hud.T2, 44, 62, "%d jour%s à faire" % [P.reste, "s" if P.reste > 1 else ""], 27, Hud.OR); _tx(Hud.T3, 44, 92, "Au cachot encore %d h" % ceili(P.cachot) if P.cachot > 0 else Taule.MOMENTS[T.moment()], 21)
	var ad: Dictionary = jv.detenu.rixe.adversaire(); if ad: _duel(W, ad, ad.get("nom", "Surveillant"), T.coriace(ad.nom) if ad.has("nom") else 190.0)
	if jv.detenu.rixe.alerte: _tx(Hud.T1, W / 2, 128, "Les surveillants arrivent", 40, Hud.ROUGE.lightened(0.2), 1)
	var y := H - 178.0; for q in [["Santé", jv.V.sante, Color("e05040")], ["Soupçons", P.soupcon, Hud.ROUGE], ["Tension", P.tension, Color("f0a050")], ["Réputation", P.rep, Hud.OR]]: _tx(Hud.T3, 44, y, q[0], 20); _barre(150, y - 10, 170, 8, q[1] / 100.0, q[2]); y += 28
	_tx(Hud.T3, 44, y + 6, "Sur toi : %d / %d pochons" % [Taule.nb(P.poche), Taule.POCHE], 21); if P.alerte > 0: _tx(Hud.T1, W / 2, 100, "Fouille ! Cache tout", 54, Hud.ROUGE.lightened(0.2), 1); _barre(W / 2 - 200, 116, 400, 9, P.alerte / 0.42, Hud.ROUGE)
	_tx(Hud.T3, W - 44, H - 44, "T : appeler l’avocat (%s)" % Campagne.eur(Empire.honoraires()), 21, Color(Hud.IVOIRE, 0.85), 2); if jv.detenu.jauge != null: jv.detenu.dessiner(self, W, H)
