extends Node
## Les policiers postés dehors : calmes tant qu'on ne tire pas, ils se couvrent, ripostent, tombent et sont relevés.  godot --headless --path . -- --siege
var main: Node; var ok := 0; var mal := 0
func _init(m: Node) -> void: main = m
func v(n: String, c: bool, x: Variant = "") -> void: ok += int(c); mal += int(not c); print("ok   " if c else "MAL  ", n, "  ", x)
func _ready() -> void:
	var j: Jeu = await main._monter("banque", "banque", {}, true); var s = j.s; var S: Dictionary = s.S; S.poste = true; S.lignes = true; s.masquer(false); s.siege(); s.pl = S.pl
	for i in 3: await get_tree().physics_frame
	S.vT = 1e9; S.sonne = 1e9; S.pl.x = 0.0; S.pl.y = 0.0; S.pl.z = 16.0; var tirs := [0]; var cris := [0]; s.evt.connect(func(n, d): if n == "tir" and d.a.z > 25: tirs[0] += 1
	elif n == "dehors": cris[0] += 1)
	var va := func(t: float): for i in int(t * 20): S.dlg = null; s._dehors(0.05); S.t += 0.05
	v("8 policiers postés", S.deh.size() == 8); va.call(20.0); v("ils ne tirent pas les premiers", tirs[0] == 0, tirs[0]); for i in 40: if not S.deh.any(func(q): return q.st == "abri"): va.call(0.3)   # on attend que l’un d’eux se baisse
	v("ils se relaient à l’abri", S.deh.any(func(q): return q.st == "abri") and S.deh.any(func(q): return q.st == "vise"))
	var p0: float = S.press; var o: Vector3 = s.oeil(S.pl); s.tirer(o, (Vector3(0.6, 1.2, 40) - o).normalized(), 20.0); v("une balle dehors les fait réagir", S.rip > 0 and cris[0] == 1 and S.press > p0, [S.rip, cris[0], p0, S.press])
	S.dlg = null; va.call(9.0); v("ils ripostent", tirs[0] > 4, tirs[0]); v("le joueur est touché ou à terre", S.pl.hp + S.pl.arm < 200, [S.pl.hp, S.pl.arm])
	S.pl.x = -12.0; S.pl.z = -10.0; S.pl.hp = 100; S.pl.down = 0; tirs[0] = 0; for q in S.crew: q.x = -12.0; q.z = -9.0
	va.call(14.0); v("personne à voir : cessez-le-feu", tirs[0] == 0 and S.rip <= 0, tirs[0])
	S.pl.x = 0.0; S.pl.z = 16.0; o = s.oeil(S.pl); var c = null
	for i in 200:
		va.call(0.1)
		for q in S.deh: if c == null and q.st == "vise" and s.voit(o, Vector3(q.x, 1.25, q.z)): c = q
		if c: break
	v("un policier à découvert", c != null)
	if c:
		var r: Dictionary = s.tirer(o, (Vector3(c.x, 1.25, c.z) - o).normalized(), 45.0); v("la balle le touche", r.qui != null and is_same(r.qui, c) and r.typ == "d", r.typ); s.tirer(o, (Vector3(c.x, 0.65 if c.st == "abri" else 1.25, c.z) - o).normalized(), 45.0); if c.st != "hors": s._touche_dehors(c, 60, false)
		v("il tombe", c.st == "hors" and S.blesses == 1, [c.st, S.blesses]); va.call(45.0); v("il est relevé", S.deh.size() == 8 and not S.deh.has(c)); va.call(12.0); v("la relève est en place", S.deh.all(func(q): return absf(q.z - s.POSTES[q.p][1]) < 0.3))
	print("SIÈGE ", ok, " bons, ", mal, " mauvais"); get_tree().quit(1 if mal else 0)
