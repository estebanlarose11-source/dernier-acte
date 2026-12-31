class_name PlanRues extends RefCounted
## Le dessin de la ville vue du ciel, les noms des rues et le GPS. Rien ici ne dépend du joueur : fabriqué une fois, montré par CarteVille (le radar) et GrandeCarte (touche M).
const VERT := ["Quai Ouest", "Rue des Forges", "Rue du Lavoir", "Rue des Peupliers", "Rue du Moulin", "Rue Saint-Clair", "Rue des Entrepôts", "Rue du Garage", "Rue des Halles", "Boulevard Carnot", "Rue du Marché", "Rue Neuve", "Avenue de la République", "Rue du Palais", "Rue des Orfèvres", "Boulevard Voltaire", "Rue Montclar", "Rue de la Banque", "Avenue de la Gare", "Rue Pasteur", "Rue des Tilleuls", "Avenue de la Tour", "Boulevard de la Nuit", "Rue des Cèdres", "Rue des Hauts", "Avenue du Phare", "Rue du Rempart Est"]
const HORI := ["Boulevard Nord", "Rue des Acacias", "Rue du Belvédère", "Rue des Lilas", "Rue Jules-Ferry", "Rue de l’Église", "Rue Haute", "Rue des Marchands", "Grande Rue", "Rue Basse", "Quai de la Rive Nord", "Quai de la Rive Sud", "Rue du Canal", "Rue des Docks", "Rue des Tanneurs", "Rue de la Gare", "Rue des Vignes", "Rue Victor-Hugo", "Rue du Stade", "Rue des Peintres", "Boulevard Sud"]
const DEHORS := {"ouest": "Route de l’Ouest", "est": "Route de l’Est", "sud": "Route du Sud", "ceinture_o": "Autoroute", "ceinture_e": "Autoroute", "nord": "Route du Nord", "cote": "Route de la Côte", "aeroport": "Route de l’Aéroport", "aerogare1": "Accès Terminal 1", "aerogare2": "Accès Terminal 2", "golf": "Allée du Golf", "phare": "Route du Phare", "col": "Route du Col", "sommet": "Route du Sommet", "corniche": "La Corniche", "cretes": "Route des Crêtes", "vignes": "Route des Vignes", "acacias": "Route des Acacias", "peupliers": "Route des Peupliers", "forges": "Route des Forges", "jardins": "Route des Jardins"}
const EAU := Color("1b4a68")
const PARC := Color("2c5a3c")
const RUE := Color("232a33")
const AXE := Color("b9c0c4")          # les boulevards
const BAT := {"appart": "7f8a94", "maison": "8d8374", "villa": "a08f72", "bureau": "7f9cc0", "entrepot": "83796c", "eglise": "b8a884", "musee": "b8a884", "lieu": "c89a4e"}
const GRANDS := [[9, 12, 15, 18, 21], [4, 8, 10, 11, 15]]   # les rues plus larges, verticales et horizontales
static var fond: ArrayMesh
static var relief: Texture2D
static var ile: Texture2D             # l’aéroport
static var quartiers := []            # [nom, centre]
## une couleur par quartier : le sol des pâtés de maisons
const TEINTE := {"Cité des Peupliers": "3d5f80", "Les Acacias": "5a7038", "Vieille ville": "86493c", "Centre d’affaires": "4650a0", "Les Hauts": "8a7032", "Zone industrielle": "595a60", "Rive sud": "8a5a30", "Les Jardins": "2f7466", "Quartier de la nuit": "8c2f72"}
static var cases := {}                # pâté de maisons -> son contour plié (rues comprises)
static var limites := {}              # quartier -> les bouts de rue qui le bordent
static var reseau: AStar2D
static var _pts := []
static var _noms := {}                # nœud -> route

# ───── le dessin
static func batir(v: Ville) -> void:
	if fond: return
	relief = load("res://assets/ui/terrain.webp"); ile = load("res://assets/ui/aeroport.webp"); var P := PackedVector2Array(); var C := PackedColorArray()
	var q := func(a: Vector2, b: Vector2, c: Vector2, d: Vector2, k: Color) -> void: for x in [a, b, c, a, c, d]: P.append(x); C.append(k)
	var r := func(x: float, z: float, w: float, h: float, k: Color) -> void: q.call(Vector2(x, z), Vector2(x + w, z), Vector2(x + w, z + h), Vector2(x, z + h), k)
	# les routes de campagne : un liseré sombre, puis la chaussée
	for tour in 2:
		for n in Dehors.D.routes:
			if n.begins_with("aerogare"): continue
			var L: Array = Dehors.D.routes[n].p; var grand: bool = n.begins_with("ceinture") or n == "aeroport"; var terre: bool = n.begins_with("ch_"); var w := (13.0 if grand else 5.0 if terre else 8.5) if tour == 0 else (9.5 if grand else 3.2 if terre else 5.8); var k := Color("141c22") if tour == 0 else (Color("d3dae2") if grand else Color("9c7d55") if terre else Color("99a08f")); var av := PackedVector2Array()
			for i in L.size():
				var a := Vector2(L[maxi(0, i - 1)][0], L[maxi(0, i - 1)][2]); var b := Vector2(L[mini(L.size() - 1, i + 1)][0], L[mini(L.size() - 1, i + 1)][2]); var t := (b - a).normalized().orthogonal() * w; var o := Vector2(L[i][0], L[i][2])
				if av.size(): q.call(av[0], av[1], o + t, o - t, k)
				av = PackedVector2Array([o - t, o + t])
	_golf(P, C); var debut := P.size()
	# la ville : le fleuve, puis chaque bout de rue, les ponts, les pâtés de maisons
	var rz := Ville.OZ + Ville.RIV * Ville.PZ; r.call(-Ville.HX - 36, rz - 5, Ville.HX * 2 + 72, Ville.PZ + 10, PARC); r.call(-Ville.HX - 36, rz + 9, Ville.HX * 2 + 72, Ville.PZ - 18, EAU); r.call(-Ville.HX - 36, rz + 9, Ville.HX * 2 + 72, 2.0, Color("9fb7c0")); r.call(-Ville.HX - 36, rz + Ville.PZ - 11, Ville.HX * 2 + 72, 2.0, Color("9fb7c0"))
	for i in Ville.PONTS: r.call(Ville.OX + i * Ville.PX - 9.5, rz + 4, 19, Ville.PZ - 8, Color("a7b2bd")); r.call(Ville.OX + i * Ville.PX - 7, rz + 2, 14, Ville.PZ - 4, AXE)
	var som := {}; var qu := {}
	for z in Ville.NZ: for x in Ville.NX: if z != Ville.RIV and not Ville.vide(x, z): var w := Ville.centre(x, z); var n := Ville.quartier(w.x, w.z); qu[Vector2i(x, z)] = n; som[n] = som.get(n, []); som[n].append(Vector2(w.x, w.z)); cases[Vector2i(x, z)] = _case(x, z)
	for z in Ville.NZ: for x in Ville.NX:
		var o := Ville._c(x, z); var k: String = Ville.PLAN[z][x]; if k in "~.": continue
		var sol := Color(TEINTE[qu[Vector2i(x, z)]]).darkened(0.10); if k == "P" and not Services.de(x, z): sol = PARC
		if k == "P" and Services.de(x, z) == "": r.call(o.x - 42, o.z - 31, 84, 62, PARC)
		r.call(o.x - Ville.BX - 3.5, o.z - Ville.BZ - 3.5, Ville.BX * 2 + 7, Ville.BZ * 2 + 7, sol)
	for tour in 2:      # les petites rues, puis les boulevards par-dessus
		for z in Ville.NZ + 1: for x in Ville.NX + 1:
			var o := Vie.noeud(Vector2i(x, z))
			for s in 2:      # 0 : vers l'est ; 1 : vers le sud
				if (x if s == 0 else z) >= (Ville.NX if s == 0 else Ville.NZ) or s == 1 and z == Ville.RIV or Ville.vide(x, z) and (Ville.vide(x, z - 1) if s == 0 else Ville.vide(x - 1, z)): continue
				var gr: bool = (z if s == 0 else x) in GRANDS[1 - s]; var bois := _bois(x, z - 1 if s == 0 else z) and _bois(x if s == 0 else x - 1, z); if bois: gr = false
				if gr != (tour == 1): continue
				var e := 2.6 if bois else (7.0 if gr else 5.2); var ca := Color("6d8a68") if bois else (AXE if gr else RUE)
				if s == 0: r.call(o.x - e, o.z - e, Ville.PX + e * 2, e * 2, ca)
				else: r.call(o.x - e, o.z - e, e * 2, Ville.PZ + e * 2, ca)
	for z in Ville.NZ: for x in Ville.NX: if _bois(x, z): for i in 22: var h := hash(Vector3i(x, z, i)); var c := Ville._c(x, z) + Vector3((h % 100) / 100.0 - 0.5, 0, (h / 100 % 100) / 100.0 - 0.5) * Vector3(66, 0, 45); _disque(P, C, Vector2(c.x, c.z), 3.2 + (h % 7) * 0.5, Color("3a7a4c").darkened((h % 5) * 0.06))
	# le tour de la ville : un trait clair qui en montre la forme
	for k in qu: for s in 4:
		var l: Vector2i = k + [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)][s]; if not Ville.vide(l.x, l.y): continue
		var o := Vie.noeud(k); var e := 7.4; r.call(o.x + (Ville.PX + e if s == 0 else -e - 3.0 if s == 2 else -e - 3.0), o.z + (Ville.PZ + e if s == 1 else -e - 3.0 if s == 3 else -e - 3.0), 3.0 if s % 2 == 0 else Ville.PX + e * 2 + 6.0, 3.0 if s % 2 else Ville.PZ + e * 2 + 6.0, Color("e9dcc0")) if not (s % 2 == 0 and k.y >= Ville.RIV - 1 and k.y <= Ville.RIV + 1) else null
	# où un quartier s'arrête : un pointillé clair au milieu de la rue
	for k in qu: for s in 2:
		var l: Vector2i = k + (Vector2i(1, 0) if s == 0 else Vector2i(0, 1)); if not qu.has(l) or qu[l] == qu[k]: continue
		var o := Vie.noeud(Vector2i(l.x, l.y)); var d := Vector3(0, 0, Ville.PZ) if s == 0 else Vector3(Ville.PX, 0, 0); var n := 6 if s == 0 else 8; var av := PackedVector2Array(); for i in 7: var w := Pli.monde(o + d * i / 6.0); av.append(Vector2(w.x, w.z))
		for z in [qu[k], qu[l]]: limites[z] = limites.get(z, []); limites[z].append(av)
		for i in n: var p := o + d * (i + 0.18) / n; var g := d * 0.60 / n; r.call(p.x - (1.7 if s == 0 else 0.0), p.z - (0.0 if s == 0 else 1.7), 3.4 if s == 0 else g.x, g.z if s == 0 else 3.4, Color("fff2d0"))
	_plier(P, C, debut)
	for b in v.bats:
		var B := Basis(Vector3.UP, b.r); var ca := Ville.case(b.p).clamp(Vector2i.ZERO, Vector2i(Ville.NX - 1, Ville.NZ - 1)); var c := Color(TEINTE.get(qu.get(ca, ""), "6a7078")).lightened(0.30); if b.get("lieu", "") != "" or b.genre in ["eglise", "musee"]: c = Color(BAT.get("lieu" if b.get("lieu", "") != "" else b.genre)).lerp(c, 0.3)
		c = c.lightened(clampf(b.t.y / 90.0, 0.0, 0.32)); var e := []
		for u in [[-0.5, 0.0], [0.5, 0.0], [0.5, -1.0], [-0.5, -1.0]]: var w: Vector3 = b.p + B * Vector3(u[0] * b.t.x, 0, u[1] * b.t.z); e.append(Vector2(w.x, w.z))
		var om := Vector2(1.5, 1.8); q.call(e[0] + om, e[1] + om, e[2] + om, e[3] + om, Color(0.05, 0.07, 0.10, 0.55)); q.call(e[0], e[1], e[2], e[3], c)
		var m: Vector2 = (e[0] + e[2]) / 2.0; q.call(m + (e[0] - m) * 0.72, m + (e[1] - m) * 0.72, m + (e[2] - m) * 0.72, m + (e[3] - m) * 0.72, c.lightened(0.10))
	for u in v.services:
		if u.has("urgences") or u.lieu == "golf": continue
		var w: Array = {"police": [-4, -7, 46, 20], "hopital": [-4, -8, 60, 20], "caserne": [2.5, -6, 45, 19]}[u.lieu]; var co := Color({"police": "4a6fb8", "hopital": "3fa08a", "caserne": "b8483a"}[u.lieu]); var z: Vector3 = Ville._c(Services.S[u.lieu].c.x, Services.S[u.lieu].c.y); var d0 := P.size(); r.call(z.x + w[0] - w[2] / 2.0, z.z + w[1] - w[3] / 2.0, w[2], w[3], co); r.call(z.x + w[0] - w[2] * 0.36, z.z + w[1] - w[3] * 0.36, w[2] * 0.72, w[3] * 0.72, co.lightened(0.12)); _plier(P, C, d0)
	for n in som:
		var L: Array = som[n]; var s := Vector2.ZERO; for p in L: s += p
		s /= L.size(); var m: Vector2 = L[0]; for p in L: if p.distance_to(s) < m.distance_to(s): m = p
		quartiers.append([n, m])
	quartiers.append(["Aéroport", Vector2(4100, 600)]); quartiers.append(["Golf de Montrevel", Vector2(-20, -880)])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = P; A[Mesh.ARRAY_COLOR] = C; fond = ArrayMesh.new(); fond.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
## entre deux parcs : la rue qui le longe n'est qu'une petite allée
static func _bois(x: int, z: int) -> bool: return not Ville.vide(x, z) and Ville.PLAN[z][x] == "P" and Services.de(x, z) == ""
static func _case(x: int, z: int) -> PackedVector2Array:
	var K := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(0, 0)]; var r := PackedVector2Array(); var o := Vie.noeud(Vector2i(x, z))
	for i in 4: for j in 4: var p: Vector2 = K[i].lerp(K[i + 1], j / 4.0); var w := Pli.monde(o + Vector3(p.x * Ville.PX, 0, p.y * Ville.PZ)); r.append(Vector2(w.x, w.z))
	return r
## ce qui est dessiné à plat suit la forme de la ville ; les grandes pièces sont d'abord coupées
static func _plier(P: PackedVector2Array, C: PackedColorArray, de: int) -> void:
	var F := []; for i in range(de, P.size(), 3): F.append([P[i], P[i + 1], P[i + 2], C[i]])
	P.resize(de); C.resize(de)
	F.reverse()
	while F:
		var t: Array = F.pop_back(); var l := [t[0].distance_squared_to(t[1]), t[1].distance_squared_to(t[2]), t[2].distance_squared_to(t[0])]; var k := l.find(l.max())
		if l[k] > 1300.0: var a: Vector2 = t[k]; var b: Vector2 = t[(k + 1) % 3]; var c: Vector2 = t[(k + 2) % 3]; var m := (a + b) / 2.0; F.append([a, m, c, t[3]]); F.append([m, b, c, t[3]]); continue
		for i in 3: var w := Pli.monde(Vector3(t[i].x, 0, t[i].y)); P.append(Vector2(w.x, w.z)); C.append(t[3])
static func _golf(P: PackedVector2Array, C: PackedColorArray) -> void:   # allées, greens, étangs, clubhouse
	Golf.charger(); var G := Golf.D; var ruban := func(L: Array, w: float, k: Color) -> void:
		for i in L.size() - 1:
			var a := Vector2(L[i][0], L[i][1]); var b := Vector2(L[i + 1][0], L[i + 1][1]); var t := (b - a).normalized().orthogonal() * w
			for x in [a - t, a + t, b + t, a - t, b + t, b - t]: P.append(x); C.append(k)
	for c in G.chemins: ruban.call(c, 1.5, Color("7f8a80"))
	for h in G.trous:
		var L: Array = h.l; if int(h.par) > 3: ruban.call(L, float(h.w), Color("3f8f4c")); for q in L.slice(1): _disque(P, C, Vector2(q[0], q[1]), float(h.w), Color("3f8f4c"))
		else: _disque(P, C, Vector2(h.g[0], h.g[1]), 17.0, Color("3f8f4c"))
		_disque(P, C, Vector2(h.g[0], h.g[1]), 11.0, Color("8fd070")); for b in h.b: _disque(P, C, Vector2(b[0], b[1]), float(b[2]), Color("d8c48a"))
	for l in G.lacs:
		for i in 20: P.append(Vector2(l.c[0], l.c[1])); for k in 2: var a := (i + k) * TAU / 20; P.append(Vector2(l.c[0], l.c[1]) + Vector2(cos(a) * l.r[0], sin(a) * l.r[1]).rotated(l.a))
		for i in 60: C.append(EAU)
	var o := Golf.centre(); for q in [[G.park[0], G.park[1], G.park[2] - G.park[0], G.park[3] - G.park[1], RUE], [o.x - 32, o.z - 11, 64, 22, Color("c89a4e")], [o.x - 26, o.z - 7, 52, 14, Color("dbb26a")]]: for u in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]: P.append(Vector2(q[0] + u[0] * q[2], q[1] + u[1] * q[3])); C.append(q[4])
static func _disque(P: PackedVector2Array, C: PackedColorArray, o: Vector2, r: float, k: Color) -> void:
	for i in 7: P.append(o); P.append(o + Vector2.from_angle(i * TAU / 7) * r); P.append(o + Vector2.from_angle((i + 1) * TAU / 7) * r); for j in 3: C.append(k)
static func dessiner(c: CanvasItem) -> void:   # en mètres : celui qui dessine règle sa place et son échelle
	c.draw_rect(Rect2(-6000, -6000, 12000, 12000), Color("173f5b")); c.draw_rect(Rect2(-6000, -6000, 6000, 12000), Color("26382f")); c.draw_texture_rect(relief, Rect2(Dehors.X0, Dehors.Z0, Dehors.NX * Dehors.PAS, Dehors.NZ * Dehors.PAS), false); c.draw_mesh(fond, null); c.draw_rect(Rect2(2754, -286, 2692, 1772), Color("9fb7c0")); c.draw_texture_rect(ile, Rect2(2760, -280, 2680, 1760), false)

# ───── les rues et le trajet
static func rue(p: Vector3) -> String:
	if not Dehors.dedans(p.x, p.z): var r := Dehors.route(p.x, p.z, 60.0); return DEHORS.get(r[2], "Un chemin de terre") if r else ("La montagne" if Dehors.terrain(p.x, p.z) > 60.0 else "")
	p = Pli.plat(p); var x := (p.x - Ville.OX) / Ville.PX; var z := (p.z - Ville.OZ) / Ville.PZ; var i := clampi(roundi(x), 0, Ville.NX); var j := clampi(roundi(z), 0, Ville.NZ)
	return VERT[i] if absf(x - i) * Ville.PX < absf(z - j) * Ville.PZ else HORI[j]
static func _reseau() -> void:
	if reseau: return
	reseau = AStar2D.new(); var W := Ville.NX + 1; var id := func(i: int, j: int) -> int: return j * W + i
	for j in Ville.NZ + 1: for i in W: var c := Vie.carref(Vector2i(i, j)); if Ville.carrefour(Vector2i(i, j)): reseau.add_point(id.call(i, j), Vector2(c.x, c.z))
	for j in Ville.NZ + 1: for i in W:
		if i < Ville.NX and Vie.libre(Vector2i(i, j), Vector2i(1, 0)): reseau.connect_points(id.call(i, j), id.call(i + 1, j))
		if j < Ville.NZ and Vie.libre(Vector2i(i, j), Vector2i(0, 1)): reseau.connect_points(id.call(i, j), id.call(i, j + 1))
	var n := 1000; var bouts := []; var ville := Array(reseau.get_point_ids())
	for k in Dehors.D.routes:
		var L: Array = Dehors.D.routes[k].p; var av := -1
		for i in L.size():
			if i % 4 and i != L.size() - 1: continue
			reseau.add_point(n, Vector2(L[i][0], L[i][2])); _noms[n] = k
			if av >= 0: reseau.connect_points(av, n)
			if i == 0 or i == L.size() - 1: bouts.append(n)
			av = n; n += 1
	for b in bouts:   # un bout de route rejoint la ville, ou la route qu'il touche
		var m := 90.0; var z := -1; var p := reseau.get_point_position(b)
		for q in ville: var d := reseau.get_point_position(q).distance_to(p); if d < m: m = d; z = q
		for q in _noms: if _noms[q] != _noms[b]: var d := reseau.get_point_position(q).distance_to(p); if d < m: m = d; z = q
		if z >= 0: reseau.connect_points(b, z)
## le trajet par les rues entre deux endroits : une suite de points au sol
static func trajet(a: Vector3, z: Vector3) -> PackedVector2Array:
	_reseau(); var A := Vector2(a.x, a.z); var Z := Vector2(z.x, z.z); var u := reseau.get_closest_point(A); var w := reseau.get_closest_point(Z); var L := reseau.get_point_path(u, w); if L.is_empty(): return PackedVector2Array([A, Z])
	for s in 2:   # inutile de reculer jusqu'au carrefour qu'on vient de passer
		var p := A if s == 0 else Z
		if L.size() > 1: var q := Geometry2D.get_closest_point_to_segment(p, L[0], L[1]); if q.distance_to(p) < 14.0: L[0] = q
		L.reverse()
	var r := PackedVector2Array([A])      # dans la ville, le tracé suit les virages
	for i in L.size():
		if i:
			var p := Pli.plat(Vector3(L[i - 1].x, 0, L[i - 1].y)); var q := Pli.plat(Vector3(L[i].x, 0, L[i].y))
			if minf(absf(p.x - q.x), absf(p.z - q.z)) < 3.0: for k in range(1, 6): var v := Pli.monde(p.lerp(q, k / 6.0)); r.append(Vector2(v.x, v.z))
		r.append(L[i])
	r.append(Z); return r
static func longueur(L: PackedVector2Array) -> float:
	var s := 0.0
	for i in L.size() - 1: s += L[i].distance_to(L[i + 1])
	return s
