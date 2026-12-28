class_name Palace extends RefCounted
## Le Casino du Lac vu de la rue : un socle de marbre noir et de verre, une grande marquise, la tour de l'hôtel, le parvis avec sa fontaine et ses voitures de luxe. L'intérieur est dans casino.gd.
## Repère local de l'îlot : la rue est vers +Z.
const PORTE := Vector3(0, 0.13, 8.2)
static var _amp: ShaderMaterial
static var _eau: ShaderMaterial
## les ampoules de la marquise : une vague de lumière qui court
static func _ampoules() -> ShaderMaterial:
	if _amp == null:
		_amp = ShaderMaterial.new(); _amp.shader = Shader.new(); _amp.shader.code = "shader_type spatial; render_mode shadows_disabled; varying vec3 p; void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; } void fragment(){ float v = 0.5 + 0.5 * sin((p.x + p.z) * 2.1 - p.y * 1.3 - TIME * 5.0); ALBEDO = vec3(1.0, 0.82, 0.55); ROUGHNESS = 0.3; EMISSION = vec3(1.0, 0.70, 0.34) * (0.7 + 3.4 * v * v); }"
	return _amp
static func _onde() -> ShaderMaterial:
	if _eau == null:
		_eau = ShaderMaterial.new(); _eau.shader = Shader.new(); _eau.shader.code = "shader_type spatial; varying vec3 p; void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; } void fragment(){ vec2 q = p.xz * 5.0; float t = TIME; vec2 n = vec2(sin(q.x * 1.3 + t * 2.1) + sin(q.x * 0.7 + q.y * 1.9 - t * 1.6), cos(q.y * 1.2 - t * 1.8) + cos(q.x * 1.6 - q.y + t * 2.3)) * 0.10; NORMAL = normalize((VIEW_MATRIX * vec4(n.x, 1.0, n.y, 0.0)).xyz); ALBEDO = vec3(0.03, 0.13, 0.17); ROUGHNESS = 0.05; SPECULAR = 0.8; EMISSION = vec3(0.05, 0.32, 0.42) * (0.35 + 0.25 * n.x * 5.0); }"
	return _eau
## les fenêtres de la nuit : chacune sa lumière, des voilages, l'ombre d'une lampe ; éteintes le jour
static var baie: ShaderMaterial
static func _baie() -> ShaderMaterial:
	if baie == null:
		baie = ShaderMaterial.new(); baie.shader = Shader.new(); baie.shader.code = "shader_type spatial; uniform float nuit = 0.0; varying vec3 p; varying vec3 n; float h(vec2 q){ return fract(sin(dot(q, vec2(12.9898, 78.233))) * 43758.5453); } void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); } void fragment(){ float u = abs(n.z) > 0.6 ? p.x : p.z; vec2 c = vec2(floor(u / 1.7), floor(p.y / 3.3)); float r = h(c); float y = fract(p.y / 3.3); float pli = 0.78 + 0.22 * sin(u * 38.0 + r * 9.0); float bord = smoothstep(0.10, 0.34, abs(fract(u / 1.7) - 0.5)); float voile = mix(1.0, pli, bord); vec3 co = mix(vec3(1.0, 0.56, 0.24), vec3(1.0, 0.80, 0.56), h(c + 3.1)); if (h(c + 7.7) < 0.10) co = vec3(0.42, 0.58, 1.0); float lampe = exp(-pow(distance(vec2(fract(u / 1.7), y), vec2(0.3 + 0.4 * r, 0.42)) * 2.6, 2.0)); ALBEDO = vec3(0.05, 0.06, 0.08); ROUGHNESS = 0.08; SPECULAR = 0.7; EMISSION = co * voile * (0.16 + 0.95 * lampe) * (0.45 + 0.75 * h(c + 1.7)) * nuit; }"
	return baie
static func batir(v: Ville, C: Vector3, ilot: Vector2i) -> Dictionary:
	if Services.fen == null: Services.fen = StandardMaterial3D.new(); Services.fen.albedo_color = Color(0.10, 0.12, 0.15); Services.fen.roughness = 0.12; Services.fen.emission_enabled = true; Services.fen.emission = Color(1.0, 0.86, 0.62)
	var L := Places.Lot.new(); var mn := Piece.mat("marbre_noir", Color(0.62, 0.64, 0.70), 0.30, 0.10); var mb := Piece.mat("marbre", Color(0.80, 0.80, 0.80), 0.28, 0.25); var or_ := Piece.mat("laiton", Color(1.0, 0.86, 0.62), 0.6, 0.28, 0.7); var noir := Services._m(Color(0.05, 0.05, 0.06), 0.35, 0.3); var pi := Piece.mat("pierre", Color(0.80, 0.77, 0.72), 0.3, 0.8); var fen := _baie()
	var chaud := Piece.lum(Color(1.0, 0.76, 0.44), 2.4); var bl := Piece.lum(Color(1.0, 0.92, 0.78), 2.6); var am := _ampoules()
	v.places = v.places.filter(func(p): return not (p[3] == ilot and p[1] > C.z + 20.0 and absf(p[0] - C.x) < 17.0))
	# le socle : 58 m de large, marbre noir, lignes de laiton
	var S := Vector3(58, 8.4, 25); var c := Vector3(0, 0, -5.0); var zf := c.z + S.z / 2
	L.b(c + Vector3(0, S.y / 2, 0), S, mn); L.b(c + Vector3(0, 0.3, 0), Vector3(S.x + 0.3, 0.6, S.z + 0.3), pi); L.b(c + Vector3(0, S.y + 0.15, 0), Vector3(S.x + 0.9, 0.5, S.z + 0.9), noir); L.b(c + Vector3(0, S.y - 0.14, 0), Vector3(S.x + 0.5, 0.10, S.z + 0.5), chaud); L.b(c + Vector3(0, S.y + 0.42, 0), Vector3(S.x + 0.96, 0.06, S.z + 0.96), or_)
	for f in [[0.0, S.x, S.z / 2], [PI / 2, S.z, S.x / 2], [PI, S.x, S.z / 2], [-PI / 2, S.z, S.x / 2]]:   # des lames de laiton tout autour, sauf devant l'entrée
		var B := Basis(Vector3.UP, f[0]); var n := int(f[1] / 1.6)
		for i in n + 1: var x: float = -f[1] / 2 + i * f[1] / n; if f[0] != 0.0 or absf(x) > 9.6: L.b(c + B * Vector3(x, 4.4, f[2] + 0.10), Vector3(0.09, 7.4, 0.22), or_, B)
	# les vitrines hautes : on devine la salle allumée derrière
	for s in [-1.0, 1.0]:
		for i in 6: var x: float = s * (11.2 + i * 3.2); L.b(Vector3(x, 2.35, zf + 0.04), Vector3(2.9, 3.5, 0.10), noir); L.b(Vector3(x, 2.35, zf + 0.08), Vector3(2.7, 3.3, 0.06), fen); L.b(Vector3(x, 2.35, zf + 0.12), Vector3(0.05, 3.3, 0.04), or_); L.b(Vector3(x, 3.2, zf + 0.12), Vector3(2.7, 0.05, 0.04), or_)
	# les écrans des machines, au-dessus
	var K := Machines.M.keys()
	for i in 10:
		var x := (-26.4 + i * 3.2) if i < 5 else (13.6 + (i - 5) * 3.2); L.b(Vector3(x, 6.15, zf + 0.10), Vector3(2.6, 3.0, 0.18), noir)
		var q := QuadMesh.new(); q.size = Vector2(2.4, 2.8); var m := Places.pose(v, q, C + Vector3(x, 6.28, zf + 0.205), 0.0, 260.0, false); m.material_override = Casino._aff(K[(i * 4 + 2) % K.size()])
	v.mur(C + c + Vector3(0, S.y / 2 + 0.1, 0), S)
	# l'entrée : un grand portail de verre et de laiton
	L.b(Vector3(0, 3.9, zf + 0.08), Vector3(18.4, 7.8, 0.16), mb); L.b(Vector3(0, 2.5, zf + 0.14), Vector3(11.4, 5.0, 0.12), or_); for i in 8: var x := (i - 3.5) * 1.38; L.b(Vector3(x, 2.45, zf + 0.19), Vector3(1.26, 4.7, 0.06), fen); L.b(Vector3(x, 2.75, zf + 0.23), Vector3(1.26, 0.06, 0.04), or_); if i in [2, 3, 4, 5]: L.b(Vector3(x + (0.48 if i % 2 else -0.48), 1.2, zf + 0.28), Vector3(0.05, 0.9, 0.06), or_)
	for s in [-1.0, 1.0]: for i in 2: L.b(Vector3(s * (6.6 + i * 1.7), 4.0, zf + 0.30), Vector3(0.7, 7.8, 0.40), mn); L.b(Vector3(s * (6.6 + i * 1.7), 4.0, zf + 0.52), Vector3(0.10, 7.2, 0.05), chaud)
	# la marquise : elle couvre l'arrivée des voitures
	var ym := 5.6; var zm := zf + 5.4; L.b(Vector3(0, ym + 0.45, zm), Vector3(20.0, 0.9, 10.4), noir); L.b(Vector3(0, ym + 0.94, zm), Vector3(20.3, 0.08, 10.7), or_); L.b(Vector3(0, ym - 0.02, zm), Vector3(20.3, 0.08, 10.7), or_); L.b(Vector3(0, ym - 0.05, zm), Vector3(19.4, 0.04, 9.8), Services._m(Color(0.10, 0.07, 0.05), 0.12, 0.6))
	for i in 13: for j in 7: L.b(Vector3((i - 6) * 1.48, ym - 0.09, zm + (j - 3) * 1.40), Vector3(0.11, 0.05, 0.11), am)
	for i in 40: L.b(Vector3((i - 19.5) * 0.51, ym + 0.12, zm + 5.38), Vector3(0.09, 0.09, 0.06), am); L.b(Vector3((i - 19.5) * 0.51, ym + 0.80, zm + 5.38), Vector3(0.09, 0.09, 0.06), am)
	for s in [-1.0, 1.0]:
		for i in 20: for y in [0.12, 0.80]: L.b(Vector3(s * 10.18, ym + y, zm + (i - 9.5) * 0.53), Vector3(0.06, 0.09, 0.09), am)
		for z in [zm - 1.0, zm + 4.2]:
			var p := Vector3(s * 8.6, 0, z); L.cyl(p + Vector3(0, ym / 2, 0), 0.42, ym, mn, Basis.IDENTITY, -1.0, 24); L.cyl(p + Vector3(0, 0.25, 0), 0.60, 0.5, or_, Basis.IDENTITY, 0.50, 24); L.cyl(p + Vector3(0, ym - 0.2, 0), 0.46, 0.4, or_, Basis.IDENTITY, 0.62, 24); L.cyl(p + Vector3(0, 0.56, 0), 0.47, 0.05, chaud, Basis.IDENTITY, -1.0, 24); v.mur(C + p + Vector3(0, 2, 0), Vector3(0.9, 4, 0.9))
	Services._mot(v, C + Vector3(0, ym + 1.9, zm + 4.7), "CASINO DU LAC", 1.7, Color(1.0, 0.80, 0.46), 0.0, 2.2); for i in 9: L.b(Vector3((i - 4) * 2.0, ym + 1.05, zm + 4.6), Vector3(0.08, 0.3, 0.08), or_)
	# la tour de l'hôtel : des étages de verre fumé, un filet de lumière à chacun
	var T := Vector3(27, 33.0, 13.0); var ct := Vector3(5.0, S.y + 0.4, -9.0); var ve := Services._m(Color(0.045, 0.06, 0.085), 0.07, 0.5); L.b(ct + Vector3(0, T.y / 2, 0), T, ve)
	for s in [-1.0, 1.0]: L.cyl(ct + Vector3(s * T.x / 2, T.y / 2, 0), T.z / 2, T.y, ve, Basis.IDENTITY, -1.0, 28)   # les deux bouts arrondis
	for e in 11:
		var y := e * T.y / 10.0; var d: Material = noir if e % 10 else or_
		L.b(ct + Vector3(0, y, 0), Vector3(T.x, 0.42, T.z + 0.5), d); for s in [-1.0, 1.0]: L.cyl(ct + Vector3(s * T.x / 2, y, 0), T.z / 2 + 0.25, 0.42, d, Basis.IDENTITY, -1.0, 28)
		L.b(ct + Vector3(0, y - 0.24, 0), Vector3(T.x, 0.06, T.z + 0.42), chaud); for s in [-1.0, 1.0]: L.cyl(ct + Vector3(s * T.x / 2, y - 0.24, 0), T.z / 2 + 0.21, 0.06, chaud, Basis.IDENTITY, -1.0, 28)
		if e == 10: continue
		for f in [-1.0, 1.0]: for i in 16:
			var x := (i - 7.5) * T.x / 16.0; L.b(ct + Vector3(x - T.x / 32.0, y + 1.65, f * (T.z / 2 + 0.06)), Vector3(0.10, 3.3, 0.14), or_); if posmod(hash(e * 31 + i * 7 + int(f)), 100) < 52: L.b(ct + Vector3(x, y + 1.62, f * (T.z / 2 + 0.03)), Vector3(1.45, 2.5, 0.05), fen)
		for s in [-1.0, 1.0]: for i in 7:
			var a: float = (i - 3) * 0.42; var B := Basis(Vector3.UP, (PI / 2 - a) * s); var p := ct + Vector3(s * (T.x / 2 + cos(a) * (T.z / 2 + 0.02)), y + 1.62, sin(a) * (T.z / 2 + 0.02)); if posmod(hash(e * 17 + i * 5 + int(s) * 3), 100) < 50: L.b(p, Vector3(1.7, 2.5, 0.06), fen, B)
	L.b(ct + Vector3(0, T.y + 1.7, -1.0), Vector3(20.0, 3.0, 7.0), noir); L.b(ct + Vector3(0, T.y + 3.3, -1.0), Vector3(20.6, 0.2, 7.6), or_); Services._mot(v, C + ct + Vector3(0, T.y + 1.7, 2.62), "CASINO", 2.6, Color(1.0, 0.24, 0.20), 0.0, 2.6); Services._mot(v, C + ct + Vector3(0, T.y + 1.7, -4.62), "CASINO", 2.6, Color(1.0, 0.24, 0.20), PI, 2.6)
	v.mur(C + ct + Vector3(0, T.y / 2, 0), Vector3(T.x + T.z * 0.8, T.y, T.z))
	var oc := OccluderInstance3D.new(); var bo := BoxOccluder3D.new(); bo.size = Vector3(T.x, T.y * 0.9, T.z - 1.0); oc.occluder = bo; oc.position = C + ct + Vector3(0, T.y * 0.46, 0); v._aj(oc); var o2 := OccluderInstance3D.new(); var b2 := BoxOccluder3D.new(); b2.size = Vector3(S.x - 0.6, S.y * 0.94, S.z - 1.0); o2.occluder = b2; o2.position = C + c + Vector3(0, S.y * 0.47, 0); v._aj(o2)
	# l'enseigne verticale, au coin
	var pe := Vector3(-25.6, 0, zf + 1.1); L.b(pe + Vector3(0, 11.6, 0), Vector3(1.9, 15.0, 0.6), noir); L.b(pe + Vector3(0, 11.6, 0), Vector3(2.1, 15.2, 0.4), or_); for y in [6.0, 10.0]: L.b(pe + Vector3(0, y - 0.6, -0.8), Vector3(0.3, 0.3, 1.4), noir)
	for i in 6: Services._mot(v, C + pe + Vector3(0, 17.4 - i * 2.35, 0.34), "CASINO"[i], 1.7, Color(1.0, 0.24, 0.20), 0.0, 2.6)
	for i in 38: for s in [-1.0, 1.0]: L.b(pe + Vector3(s * 0.86, 4.5 + i * 0.385, 0.32), Vector3(0.10, 0.10, 0.06), am)
	# le parvis : dalles claires, allée, tapis rouge, cordons
	var zp := zf + 7.3; L.b(Vector3(0, 0.012, zp - 0.2), Vector3(57.0, 0.02, 14.0), mb); L.b(Vector3(0, 0.02, zm + 0.9), Vector3(19.0, 0.02, 5.4), Piece.mat("granit", Color(0.36, 0.36, 0.38), 0.5, 0.6)); L.b(Vector3(0, 0.032, zf + 1.6), Vector3(4.6, 0.02, 3.2), Piece.mat("tapis", Color(0.62, 0.06, 0.09), 0.6, 1.0)); for s in [-1.0, 1.0]: L.b(Vector3(s * 2.36, 0.034, zf + 1.6), Vector3(0.10, 0.024, 3.2), or_)
	for s in [-1.0, 1.0]: for i in 2: var co := Places.pose(v, Materiel.mesh("cordon"), C + Vector3(s * 2.75, 0.13, zf + 1.0 + i * 1.45), PI / 2, 60.0, false); Materiel.teindre(co, Color(1.0, 0.82, 0.55))
	# deux fontaines rondes, éclairées par en dessous
	for s in [-1.0, 1.0]:
		var p := Vector3(s * 19.0, 0, zf + 6.6); L.cyl(p + Vector3(0, 0.28, 0), 3.5, 0.56, mn, Basis.IDENTITY, -1.0, 40); L.cyl(p + Vector3(0, 0.58, 0), 3.62, 0.08, or_, Basis.IDENTITY, -1.0, 40); L.cyl(p + Vector3(0, 0.615, 0), 3.2, 0.03, _onde(), Basis.IDENTITY, -1.0, 40); L.cyl(p + Vector3(0, 0.9, 0), 0.35, 1.0, mn, Basis.IDENTITY, 0.22, 20); L.cyl(p + Vector3(0, 1.45, 0), 0.4, 0.16, or_, Basis.IDENTITY, 1.25, 28); L.cyl(p + Vector3(0, 1.535, 0), 1.18, 0.02, _onde(), Basis.IDENTITY, -1.0, 28)
		_jet(v, C + p + Vector3(0, 1.65, 0), 40, 3.9, 0.35); for i in 8: var a := i * TAU / 8; _jet(v, C + p + Vector3(cos(a) * 2.7, 0.75, sin(a) * 2.7), 10, 2.6, 0.06, Vector3(-cos(a), 0, -sin(a)) * 0.9)
		v.mur(C + p + Vector3(0, 0.4, 0), Vector3(6.2, 1.1, 6.2)); Services._lum(v, C + p + Vector3(0, 1.5, 0), Color(0.35, 0.85, 1.0), 9.0)
	for x in [-27.0, -12.4, 12.4, 27.0]:   # des jardinières de marbre
		var p := Vector3(x, 0, zf + 9.0); L.b(p + Vector3(0, 0.35, 0), Vector3(1.8, 0.7, 1.8), mn); L.b(p + Vector3(0, 0.71, 0), Vector3(1.9, 0.05, 1.9), or_); L.b(p + Vector3(0, 0.06, 0), Vector3(1.9, 0.05, 1.9), chaud); v.semer("arbre%d" % (int(absf(x)) % 2), C + p + Vector3(0, 0.6, 0), x, 0.62); v.mur(C + p + Vector3(0, 0.6, 0), Vector3(1.8, 1.4, 1.8))
	for q in [Vector3(0, ym - 0.6, zm + 1.0), Vector3(0, 3.6, zf + 1.8), Vector3(-16, 3.4, zf + 3.0), Vector3(16, 3.4, zf + 3.0), Vector3(-24, 9.0, zf + 4.0)]: Services._lum(v, C + q, Color(1.0, 0.80, 0.52), 13.0)
	# les belles voitures laissées au voiturier
	for q in [["aventador", -5.4, zm + 1.1, PI / 2], ["911", 5.2, zm + 1.3, PI / 2], ["classeg", 11.8, zm - 1.6, 0.0]]: v.places.append([C.x + q[1], C.z + q[2], q[3], ilot, q[0]])
	return {"mesh": L.mesh(), "t": S, "zf": zf}
## un jet d'eau : des gouttes qui montent et retombent
static func _jet(v: Ville, p: Vector3, n: int, f: float, e: float, d := Vector3.ZERO) -> void:
	var q := CPUParticles3D.new(); q.amount = n; q.lifetime = 2.0 * f / 9.8 + 0.15; q.preprocess = 1.0; q.direction = Vector3.UP + d / f; q.spread = 3.0 + e * 20.0; q.initial_velocity_min = f * 0.92; q.initial_velocity_max = f; q.gravity = Vector3(0, -9.8, 0); q.scale_amount_min = 0.6; q.scale_amount_max = 1.2
	var m := QuadMesh.new(); m.size = Vector2(0.07, 0.24); var a := StandardMaterial3D.new(); a.albedo_color = Color(0.80, 0.94, 1.0, 0.42); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.material = a; q.mesh = m; q.position = p; q.visibility_range_end = 90.0; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; v._aj(q)
