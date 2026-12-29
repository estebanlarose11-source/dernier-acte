class_name Meteo extends Node3D
## Le temps qu'il fait : ciel couvert, pluie, orage, brouillard. Il se calcule d'après le jour et l'heure (toutes les 3 h), donc le même pour tous les amis sans rien envoyer.
## Sous la pluie : la route brille et glisse (Auto.mouille), la police voit moins loin (vie.brume), il y a moins de monde dehors.
const BLOC := 3.0
const FONDU := 0.35              # heures du jeu pour passer d'un temps à l'autre
const T := {"clair": [0.0, 0.0, 0.0], "nuages": [0.75, 0.0, 0.12], "pluie": [0.95, 0.75, 0.35], "orage": [1.0, 1.0, 0.45], "brouillard": [0.7, 0.0, 1.0]}   # [ciel couvert, pluie, brume]
var jv; var couv := 0.0; var pluie := 0.0; var brume := 0.0; var eau := 0.0        # eau : ce qui reste sur le sol
var force := ""                  # essais, triche : un temps imposé
var _g: GPUParticles3D; var _s: GPUParticles3D; var _ecl := 0.0; var _to := 8.0; var _ton := -1.0
func _init(j) -> void: jv = j; name = "Meteo"
static func prevu(h: float) -> String:   # h : heures depuis le premier jour
	var b := int(floor(h / BLOC)); if b < 5: return "clair"
	var g := RandomNumberGenerator.new(); g.seed = hash("temps %d" % b); var x := g.randf(); var heure := fposmod(b * BLOC, 24.0)
	if x < 0.50: return "clair"
	if x < 0.68: return "nuages"
	if x < 0.83: return "pluie"
	if x < 0.90: return "orage"
	return "brouillard" if heure < 10.0 or heure > 20.0 else "nuages"
func _h() -> float: return float(jv.V.jour) * 24.0 + float(jv.V.heure)
func genre() -> String: return force if force else prevu(_h())
func _ready() -> void:
	var q := Vector2(0.018, 0.62); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(0.74, 0.80, 0.88, 0.20); m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.vertex_color_use_as_albedo = true; m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; m.distance_fade_min_distance = 1.6; m.distance_fade_max_distance = 5.0
	var me := QuadMesh.new(); me.size = q; me.material = m; _g = GPUParticles3D.new(); _g.amount = [500, 900, 1500][clampi(int(Reglages.v.get("qualite", 1)), 0, 2)]; _g.lifetime = 0.75; _g.local_coords = false; _g.draw_pass_1 = me; _g.visibility_aabb = AABB(Vector3(-16, -16, -16), Vector3(32, 32, 32))
	var p := ParticleProcessMaterial.new(); p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(13, 1.5, 13); p.direction = Vector3(0.06, -1, 0.03); p.spread = 1.5; p.initial_velocity_min = 15.0; p.initial_velocity_max = 19.0; p.gravity = Vector3.ZERO; _g.process_material = p; _g.emitting = false; add_child(_g)
	# les gouttes qui éclatent au sol
	var ms := ShaderMaterial.new(); ms.shader = load("res://shaders/goutte.gdshader"); var pm := PlaneMesh.new(); pm.size = Vector2(0.16, 0.16); pm.material = ms; _s = GPUParticles3D.new(); _s.amount = [120, 260, 420][clampi(int(Reglages.v.get("qualite", 1)), 0, 2)]; _s.lifetime = 0.34; _s.local_coords = false; _s.draw_pass_1 = pm; _s.visibility_aabb = AABB(Vector3(-12, -2, -12), Vector3(24, 4, 24))
	var ps := ParticleProcessMaterial.new(); ps.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; ps.emission_box_extents = Vector3(9, 0.0, 9); ps.gravity = Vector3.ZERO; ps.initial_velocity_min = 0.0; ps.initial_velocity_max = 0.0; ps.scale_min = 0.5; ps.scale_max = 1.2; var gr := Gradient.new(); gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)]); var gt := GradientTexture1D.new(); gt.gradient = gr; ps.color_ramp = gt; _s.process_material = ps; _s.emitting = false; add_child(_s)
	var c := _cible(); couv = c[0]; pluie = c[1]; brume = c[2]; eau = pluie; jv.ville.meteo = self
func _exit_tree() -> void: Auto.mouille = 0.0; RenderingServer.global_shader_parameter_set("mouille", 0.0)
func _cible() -> Array: return T[genre()]
func pas(dt: float) -> void:
	var c := _cible(); var k: float = dt * 24.0 / JeuVille.JOUR / FONDU * jv.vite; if force: k = maxf(k, dt * 0.5)
	couv = move_toward(couv, c[0], k); pluie = move_toward(pluie, c[1] if couv > 0.5 else 0.0, k); brume = move_toward(brume, c[2], k); eau = move_toward(eau, minf(1.0, pluie * 1.3), dt * (0.05 if pluie > 0.05 else 0.012) * jv.vite)
	var dehors: bool = jv.piece == null and jv.ville.visible; var cam: Camera3D = get_viewport().get_camera_3d(); Auto.mouille = eau; jv.vie.brume = 1.0 - 0.32 * pluie - 0.45 * maxf(0.0, brume - 0.45) / 0.55
	RenderingServer.global_shader_parameter_set("mouille", eau)
	_g.emitting = dehors and pluie > 0.03; _s.emitting = _g.emitting; _g.visible = dehors; _s.visible = dehors
	if _g.emitting and cam:
		var v := Vector3.ZERO; if jv.auto: v = Vector3(jv.auto.vit.x, 0, jv.auto.vit.y)
		_g.amount_ratio = clampf(pluie, 0.1, 1.0); _s.amount_ratio = _g.amount_ratio; var o := cam.global_position; _g.position = o + v * 0.45 + Vector3(0, 7.5, 0) - cam.global_basis.z * 5.0; var a := o - cam.global_basis.z * 6.0 + v * 0.15; _s.position = Vector3(a.x, Ville.sol(a.x, a.z) + 0.03, a.z)
	jv.sons.boucle("pluie", pluie * (0.55 if dehors and not jv.auto else 0.34 if dehors else 0.10), null, dt); _orage(dt, dehors)
func _orage(dt: float, dehors: bool) -> void:
	if _ecl > 0.0: _ecl = maxf(0.0, _ecl - dt * 2.6)
	if _ton > 0.0: _ton -= dt; if _ton <= 0.0: jv.sons.jouer("tonnerre", null, -2.0 if dehors else -14.0)
	if genre() != "orage" or pluie < 0.6: return
	_to -= dt; if _to <= 0.0: _to = randf_range(9.0, 26.0); _ecl = 1.0; _ton = randf_range(0.5, 3.2)
	if _ecl > 0.0: teinter(jv.ville)
## appelé par la ville à chaque réglage de l'heure : le ciel se ferme, la lumière baisse, le lointain disparaît
func teinter(v) -> void:
	var e := 1.0 - 0.82 * couv; var n: float = v.nuit; var g := lerpf(0.56, 0.035, n); var gris := Color(g * 0.96, g, g * 1.05); var cr: float = couv * 0.86; var eclat := 0.0; if _ecl > 0.0: eclat = _ecl * (0.6 + 0.4 * sin(_ecl * 40.0))
	v.soleil.light_energy *= e; var S: ShaderMaterial = v.ciel
	for q in [["haut", 0.72], ["bas", 1.05], ["nuage", 0.92], ["lueur", 0.9]]: var c: Color = S.get_shader_parameter(q[0]); S.set_shader_parameter(q[0], c.lerp(gris * q[1], cr).lerp(Color(0.75, 0.80, 1.0), eclat * 0.6))
	S.set_shader_parameter("couvert", lerpf(0.45, 1.1, couv)); S.set_shader_parameter("etoiles", float(S.get_shader_parameter("etoiles")) * (1.0 - couv))
	var fc: Color = v.env.fog_light_color.lerp(gris * 1.05, maxf(cr, brume * 0.8)); v.env.fog_light_color = fc; v.env.fog_density = lerpf(0.00026, 0.0014, minf(1.0, brume / 0.45)) + 0.0165 * pow(maxf(0.0, brume - 0.45) / 0.55, 1.5); v.env.fog_sky_affect = clampf((brume - 0.4) * 1.6, 0.0, 0.95)
	v.env.ambient_light_energy = v.env.ambient_light_energy * lerpf(1.0, 0.92, couv) + eclat * 1.6
