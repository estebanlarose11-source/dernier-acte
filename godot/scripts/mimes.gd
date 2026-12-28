class_name Mimes extends RefCounted
## Les gestes pour rire et les danses ridicules, calculés à chaque image sur le corps du personnage (comme Perso._geste) : un ami voit la même chose chez lui.
## L'ordre de L compte : il part sur le réseau (Perso.GESTES). Rien de sexuel : on se moque, on danse mal, on fait un doigt.
const L := ["doigt", "doigt2", "honneur", "nargue", "bisou", "honte", "pleure", "chut", "oeil", "muscles", "applaudit", "gorge", "reverence", "dab", "poule", "robot", "floss", "zombie", "guitare", "twist", "papi", "victoire", "ventre", "cosaque"]
const HAUT := 1.72             # le poignet le plus haut
static func pas(p: Perso, d: Vector3, genou: float, pg := Vector3(0.14, 0.09, 0.02), pd := Vector3(-0.14, 0.09, 0.02)) -> void:   # le bassin bouge, les pieds restent où on les met
	var bp: Node3D = p.sq.get_parent(); bp.position += Vector3(d.x, d.y - genou, d.z)
	for c in [["L", pg, 1.0], ["R", pd, -1.0]]: p.ik(c[0] + "Thigh", c[0] + "Calf", c[0] + "Foot", c[1], Vector3(c[2] * 0.25, 0.35, 1)); p.a_plat(c[0], maxf(0.0, (c[1].y - 0.09) * 1.2))
static func deux(p: Perso, g: Vector3, d: Vector3, pg := Vector3(1, -0.7, -0.2), pd := Vector3(-1, -0.7, -0.2)) -> void: p.bras("L", g, pg); p.bras("R", d, pd)
## la main de c : quels doigts restent tendus (pouce, index, majeur, annulaire, auriculaire)
static func main(p: Perso, c: String, t: Array) -> void:
	p._ferme = true
	for d in 5: for x in ["", "1", "2"]:
		var i := p.sq.find_bone("Bip01 %s Finger%d%s" % [c, d, x]); if i < 0: continue
		var r := p.sq.get_bone_rest(i).basis.get_rotation_quaternion(); p.sq.set_bone_pose_rotation(i, r if t[d] else r * Quaternion(Vector3.BACK, Perso.POING * (0.35 if d == 0 else 1.0)))
static func faire(p: Perso, a: String, s: float) -> void:   # s : secondes depuis le début
	var X := Vector3.RIGHT; var Y := Vector3.UP; var Z := Vector3.BACK; var e := smoothstep(0.0, 0.22, s); var B := s * PI * 2.0 * 1.05   # un temps par seconde environ
	var FERME := [0, 0, 0, 0, 0]; var OUVERT := [1, 1, 1, 1, 1]; var repos := Vector3(-0.24, 0.95, 0.12)
	match a:
		"doigt":
			p.plier("Bip01 Neck", X, -0.10); p.saisir("R", repos.lerp(Vector3(-0.20, 1.52 + 0.025 * sin(s * 9.0), 0.44), e), Vector3(0.05, 1, 0.05), Vector3(0, 0.05, -1), Vector3(-1, -0.9, 0)); main(p, "R", [0, 0, 1, 0, 0])
		"doigt2":
			var k := 0.05 * sin(s * 7.0); p.plier("Bip01 Spine", X, -0.10)
			for c in [["L", 1.0], ["R", -1.0]]: p.saisir(c[0], Vector3(c[1] * 0.34, 1.0, 0.1).lerp(Vector3(c[1] * 0.36, 1.60 + k * c[1], 0.36), e), Vector3(c[1] * 0.15, 1, 0.05), Vector3(0, 0.05, -1), Vector3(c[1], -0.9, 0)); main(p, c[0], [0, 0, 1, 0, 0])
		"honneur":   # le poing monte, l'autre main claque dans le coude
			var h := smoothstep(0.10, 0.34, s) - 0.12 * smoothstep(0.42, 0.55, s) + 0.12 * smoothstep(0.62, 0.72, s); p.plier("Bip01 Spine1", Y, 0.16); p.saisir("R", Vector3(-0.26, 1.02, 0.36).lerp(Vector3(-0.16, 1.70, 0.40), h), Vector3(0.05, 1, 0.1), Vector3(0.1, 0, -1), Vector3(-0.8, -1, 0.35)); main(p, "R", FERME)
			p.bras("L", Vector3(0.24, 1.16, 0.30).lerp(Vector3(-0.13, 1.37, 0.36), smoothstep(0.16, 0.34, s)), Vector3(1, -0.7, 0.2)); main(p, "L", OUVERT)
		"nargue":    # le pouce sur le nez, les doigts qui s'agitent
			p.plier("Bip01 Neck", Z, 0.10 * sin(s * 6.0)); p.plier("Bip01 Spine", X, 0.14); p.saisir("R", repos.lerp(Vector3(-0.045, 1.60, 0.30), e), Vector3(0.0, 1, 0.45), Vector3(1, 0, 0), Vector3(-1, -0.6, 0.1)); main(p, "R", OUVERT)
			for d in range(1, 5): var i := p.sq.find_bone("Bip01 R Finger%d" % d); if i >= 0: p.sq.set_bone_pose_rotation(i, p.sq.get_bone_rest(i).basis.get_rotation_quaternion() * Quaternion(Vector3.BACK, 0.35 + 0.35 * sin(s * 13.0 + d * 1.2)))
		"bisou":
			var h := smoothstep(0.55, 1.0, s); p.plier("Bip01 Spine", X, 0.12 * h); p.saisir("R", repos.lerp(Vector3(-0.03, 1.56, 0.20), e).lerp(Vector3(-0.22, 1.42, 0.62), h), Vector3(0.1, 1.0 - 0.7 * h, 0.2 + 0.8 * h), Vector3(0, 0.2 + 0.8 * h, -1.0 + h), Vector3(-1, -0.8, 0)); main(p, "R", OUVERT)
		"honte":     # la main sur la figure, la tête qui fait non
			p.plier("Bip01 Spine1", X, 0.12); p.plier("Bip01 Neck", X, 0.32 * e); p.plier("Bip01 Neck", Y, 0.14 * sin(s * 3.4)); p.saisir("R", repos.lerp(Vector3(-0.02, 1.57, 0.26), e), Vector3(0.45, 1, 0.0), Vector3(0, 0, -1), Vector3(-1, -0.8, 0.3)); main(p, "R", OUVERT); p.bras("L", Vector3(-0.10, 1.16, 0.26), Vector3(1, -0.7, 0.1))
		"pleure":
			p.plier("Bip01 Neck", X, 0.25); p.plier("Bip01 Spine1", X, 0.10 + 0.03 * sin(s * 14.0)); for c in [["L", 1.0], ["R", -1.0]]: p.saisir(c[0], Vector3(c[1] * 0.05, 1.60, 0.21) + Vector3(0.012 * sin(s * 8.0), 0.014 * cos(s * 8.0) * c[1], 0), Vector3(-c[1] * 0.25, 1, 0.1), Vector3(0, 0, -1), Vector3(c[1], -0.6, 0.2)); main(p, c[0], FERME)
		"chut": p.plier("Bip01 Spine", X, 0.10); p.saisir("R", repos.lerp(Vector3(-0.015, 1.50, 0.245), e), Vector3(0, 1, 0.05), Vector3(0.8, 0, -0.6), Vector3(-1, -0.9, 0.1)); main(p, "R", [0, 1, 0, 0, 0])
		"oeil":      # deux doigts vers ses yeux, puis vers toi
			var h := smoothstep(0.7, 0.95, fmod(s, 2.0)) - smoothstep(1.7, 1.95, fmod(s, 2.0)); p.plier("Bip01 Spine", X, 0.08); p.saisir("R", Vector3(-0.10, 1.60, 0.32).lerp(Vector3(-0.14, 1.48, 0.58), h), Vector3(0.25, 0.15, -1).lerp(Vector3(0, 0.05, 1), smoothstep(0.35, 0.65, h)), Vector3(0, -1, 0), Vector3(-1, -0.6, 0)); main(p, "R", [0, 1, 1, 0, 0])
		"muscles":
			var k := int(s / 1.4) % 2; var q := sin(fmod(s, 1.4) / 1.4 * PI); pas(p, Vector3(0.02 * sin(s * 3), 0, 0), 0.03, Vector3(0.22, 0.09, 0.02), Vector3(-0.22, 0.09, 0.02)); p.plier("Bip01 Spine1", Y, (0.22 if k else -0.22) * q); p.plier("Bip01 Neck", Y, (-0.6 if k else 0.6) * q)
			for c in [["L", 1.0], ["R", -1.0]]: p.saisir(c[0], Vector3(c[1] * (0.42 - 0.05 * q), 1.70 - 0.03 * q, 0.05), Vector3(-c[1] * 0.6, 1, 0), Vector3(-c[1], -0.5, 0), Vector3(c[1], 0.12, 0)); main(p, c[0], FERME)
		"applaudit": # lentement, pour se moquer
			var o := absf(sin(s * 3.1)) ** 0.7; p.plier("Bip01 Neck", X, 0.08 * sin(s * 3.1)); for c in [["L", 1.0], ["R", -1.0]]: p.saisir(c[0], Vector3(c[1] * (0.045 + 0.17 * o), 1.30, 0.38), Vector3(-c[1] * 0.25, 0.7, 0.7), Vector3(-c[1], 0, 0), Vector3(c[1], -0.9, 0)); main(p, c[0], OUVERT)
		"gorge": var h := smoothstep(0.35, 0.95, s); p.plier("Bip01 Neck", X, -0.12); p.saisir("R", repos.lerp(Vector3(0.10, 1.45, 0.20), e).lerp(Vector3(-0.22, 1.45, 0.22), h), Vector3(1, 0, -0.1), Vector3(0, -1, 0), Vector3(-1, 0.1, 0.3)); main(p, "R", [1, 0, 0, 0, 0])
		"reverence":
			var h := smoothstep(0.1, 0.8, s) - smoothstep(1.7, 2.3, s); pas(p, Vector3(0, 0, -0.10 * h), 0.10 * h, Vector3(0.12, 0.09, 0.26 * h), Vector3(-0.13, 0.09, -0.12 * h)); p.plier("Bip01 Spine", X, 0.80 * h); p.plier("Bip01 Neck", X, 0.25 * h); deux(p, Vector3(0.24, 0.95, 0.10).lerp(Vector3(0.62, 1.28, -0.05), h), repos.lerp(Vector3(0.05, 1.02, 0.42), h))
		"dab":
			var h := smoothstep(0.0, 0.18, fmod(s, 1.3)) - smoothstep(1.05, 1.25, fmod(s, 1.3)); var k := -1.0 if int(s / 1.3) % 2 else 1.0; pas(p, Vector3(-0.05 * k * h, 0, 0), 0.05 * h, Vector3(0.20, 0.09, 0.0), Vector3(-0.20, 0.09, 0.0)); p.plier("Bip01 Spine1", Z, -0.18 * k * h); p.plier("Bip01 Neck", X, 0.55 * h); p.plier("Bip01 Neck", Y, -0.55 * k * h)
			var u := "L" if k > 0 else "R"; var w := "R" if k > 0 else "L"; p.bras(u, Vector3(k * 0.26, 0.98, 0.10).lerp(Vector3(k * 0.62, 1.86, 0.10), h), Vector3(k, -0.5, -0.4)); p.bras(w, Vector3(-k * 0.26, 0.98, 0.10).lerp(Vector3(k * 0.24, 1.66, 0.30), h), Vector3(-k, 0.0, 0.6)); main(p, u, OUVERT); main(p, w, OUVERT)
		"poule":     # les coudes battent, la tête picore
			var b := absf(sin(B)); var g := sin(B * 0.5); pas(p, Vector3(0.05 * g, 0, -0.10), 0.20 + 0.05 * b, Vector3(0.18, 0.09 + 0.10 * maxf(0, g), 0.03), Vector3(-0.18, 0.09 + 0.10 * maxf(0, -g), 0.03)); p.plier("Bip01 Spine", X, 0.45); p.plier("Bip01 Neck", X, -0.45 + 0.40 * b); for c in [["L", 1.0], ["R", -1.0]]: p.bras(c[0], Vector3(c[1] * (0.17 + 0.03 * b), 1.16 - 0.05 * b, 0.22), Vector3(c[1], -0.5 + 1.1 * b, -0.6)); main(p, c[0], FERME)
		"robot":
			var k := int(s * 1.6) % 4; var f := smoothstep(0.0, 0.22, fmod(s * 1.6, 1.0)); var P := [[Vector3(0.30, 1.42, 0.36), Vector3(-0.30, 0.96, 0.34), 0.35], [Vector3(0.30, 0.96, 0.34), Vector3(-0.30, 1.42, 0.36), -0.35], [Vector3(0.42, 1.62, 0.12), Vector3(-0.42, 1.10, 0.12), 0.0], [Vector3(0.42, 1.10, 0.12), Vector3(-0.42, 1.62, 0.12), 0.0]]; var o: Array = P[(k + 3) % 4]; var q: Array = P[k]
			pas(p, Vector3(0, 0, 0), 0.03); p.plier("Bip01 Spine1", Y, lerpf(o[2], q[2], f)); p.plier("Bip01 Neck", Y, -1.6 * lerpf(o[2], q[2], f)); deux(p, o[0].lerp(q[0], f), o[1].lerp(q[1], f), Vector3(1, 0.1, -0.3), Vector3(-1, 0.1, -0.3)); main(p, "L", OUVERT); main(p, "R", OUVERT)
		"floss":     # les bras passent devant, derrière, les hanches à l'opposé
			var g := sin(B); var dv := 1.0 if fmod(B, TAU * 2.0) < TAU else -1.0; pas(p, Vector3(-0.09 * g, 0, 0), 0.06, Vector3(0.17, 0.09, 0), Vector3(-0.17, 0.09, 0)); p.plier("Bip01 Spine", Z, 0.12 * g)
			p.bras("L", Vector3(0.10 + 0.34 * g, 0.92, 0.20 * dv), Vector3(0.6, -0.2, -0.5 * dv)); p.bras("R", Vector3(-0.10 + 0.34 * g, 0.92, 0.20 * -dv), Vector3(-0.6, -0.2, 0.5 * dv)); main(p, "L", FERME); main(p, "R", FERME)
		"zombie":
			var g := sin(s * 2.2); pas(p, Vector3(0.09 * g, 0, 0), 0.05, Vector3(0.15, 0.09 + 0.05 * maxf(0, -g), 0.06), Vector3(-0.15, 0.09 + 0.05 * maxf(0, g), -0.05)); p.plier("Bip01 Spine1", Z, -0.14 * g); p.plier("Bip01 Neck", Z, 0.45); p.plier("Bip01 Neck", X, -0.15); for c in [["L", 1.0], ["R", -1.0]]: p.saisir(c[0], Vector3(c[1] * 0.17, 1.42 + 0.05 * sin(s * 2.0 + c[1]), 0.56), Vector3(0, -0.55, 1), Vector3(0, -1, -0.5), Vector3(c[1], -0.3, 0)); main(p, c[0], OUVERT)
		"guitare":
			var g := sin(B * 2.0); pas(p, Vector3(0, 0, -0.04), 0.13, Vector3(0.28, 0.09, 0.12), Vector3(-0.25, 0.09, -0.10)); p.plier("Bip01 Spine", X, -0.18 + 0.10 * absf(sin(B))); p.plier("Bip01 Neck", X, 0.35 * absf(sin(B))); p.saisir("L", Vector3(0.50, 1.34 + 0.04 * sin(s * 3.1), 0.26), Vector3(-0.2, 1, 0.3), Vector3(-0.2, 0, -1), Vector3(1, -1, 0.2)); p.bras("R", Vector3(-0.05, 1.06 + 0.10 * g, 0.28), Vector3(-1, -0.2, -0.2)); main(p, "R", FERME)
		"twist":
			var g := sin(B); pas(p, Vector3(0.03 * g, 0, 0), 0.15 + 0.05 * sin(B * 0.25), Vector3(0.16, 0.09, 0.05 * g), Vector3(-0.16, 0.09, -0.05 * g)); p.plier("Bip01 Spine", Y, -0.35 * g); deux(p, Vector3(0.30, 1.16 - 0.10 * g, 0.26 + 0.14 * g), Vector3(-0.30, 1.16 + 0.10 * g, 0.26 - 0.14 * g)); main(p, "L", FERME); main(p, "R", FERME)
		"papi":      # une main sur les reins, l'index en l'air
			var b := absf(sin(B)); pas(p, Vector3(0, 0, -0.10), 0.13 + 0.03 * b, Vector3(0.16, 0.09, 0.03), Vector3(-0.16, 0.09, 0.03)); p.plier("Bip01 Spine", X, 0.50); p.plier("Bip01 Neck", X, -0.35); p.bras("L", Vector3(0.12, 1.06, -0.26), Vector3(1, 0, -0.4)); p.saisir("R", Vector3(-0.32, 1.44 + 0.14 * b, 0.42), Vector3(0, 1, 0.1), Vector3(0, 0, 1), Vector3(-1, -0.7, 0)); main(p, "R", [0, 1, 0, 0, 0])
		"victoire":  # les poings en l'air, en sautant
			var b := absf(sin(B)); pas(p, Vector3(0, 0.16 * b, 0), 0.10 * (1.0 - b), Vector3(0.16, 0.09 + 0.16 * b, 0), Vector3(-0.16, 0.09 + 0.16 * b, 0)); p.plier("Bip01 Neck", X, -0.25); for c in [["L", 1.0], ["R", -1.0]]: p.bras(c[0], Vector3(c[1] * 0.30, 1.84 + 0.14 * b, 0.10), Vector3(c[1], -0.2, 0)); main(p, c[0], FERME)
		"ventre":    # il se tape sur le ventre, bien content
			var g := sin(B * 2.0); pas(p, Vector3(0.05 * sin(B * 0.5), 0, 0), 0.05, Vector3(0.20, 0.09, 0), Vector3(-0.20, 0.09, 0)); p.plier("Bip01 Spine", X, -0.20); p.plier("Bip01 Neck", Z, 0.12 * sin(B * 0.5)); deux(p, Vector3(0.10, 1.12 + 0.03 * g, 0.27 + 0.07 * maxf(0, g)), Vector3(-0.10, 1.12 - 0.03 * g, 0.27 + 0.07 * maxf(0, -g)), Vector3(1, -0.4, -0.2), Vector3(-1, -0.4, -0.2)); main(p, "L", OUVERT); main(p, "R", OUVERT)
		"cosaque":   # accroupi, les bras croisés, une jambe puis l'autre
			var g := sin(B); pas(p, Vector3(0, 0.03 * absf(g), -0.06), 0.42, Vector3(0.14, 0.09 + 0.10 * maxf(0, g), 0.05 + 0.50 * maxf(0, g)), Vector3(-0.14, 0.09 + 0.10 * maxf(0, -g), 0.05 + 0.50 * maxf(0, -g))); p.plier("Bip01 Spine", X, 0.10); var y := -0.42; deux(p, Vector3(-0.17, 1.24 + y, 0.21), Vector3(0.17, 1.20 + y, 0.25), Vector3(1, -0.3, 0.3), Vector3(-1, -0.3, 0.3))
