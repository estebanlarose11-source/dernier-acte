class_name Voix extends Node
## Se parler dans le jeu. En ville, la voix sort de la bouche de l'ami : elle baisse avec la distance ; plus loin, elle passe par la radio. Dans la planque et les braquages : l'oreillette.
## Tenir N pour parler, ou micro ouvert (réglage). Le son part en 16 000 points par seconde, serrés sur un octet : 16 Ko par seconde et par ami, seulement quand on parle.
const HZ := 16000
const PAQUET := 640            # points par envoi : 40 ms
const PRES := 26.0             # au-delà : la radio
const SEUIL := 0.012           # micro ouvert : volume à partir duquel on envoie
const TRAINE := 0.45           # et temps gardé après le dernier mot
var micro: AudioStreamPlayer
var prise: AudioEffectCapture
var gens := {}                 # numéro -> {p3: joueur en 3D, pr: radio, t: depuis quand il parle, radio}
var recus := {}                # essais : paquets reçus par ami
var parle := false
var niveau := 0.0
var _file := PackedFloat32Array()
var _pas := 0.0
var _t := 0.0
var _bip := false
var _calque := CanvasLayer.new(); var _vu := Vu.new()
static var _table := PackedFloat32Array()

func _ready() -> void:
	name = "Voix"; process_mode = PROCESS_MODE_ALWAYS; _bus(); _calque.layer = 20; add_child(_calque); _vu.v = self; _calque.add_child(_vu); _vu.set_anchors_preset(Control.PRESET_FULL_RECT); _vu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _table.is_empty(): for i in 256: _table.append(_ouvrir(i))
func _bus() -> void:
	if AudioServer.get_bus_index("Micro") >= 0: prise = AudioServer.get_bus_effect(AudioServer.get_bus_index("Micro"), 0); return
	var n := AudioServer.bus_count; AudioServer.add_bus(n); AudioServer.set_bus_name(n, "Micro"); AudioServer.set_bus_mute(n, true); prise = AudioEffectCapture.new(); prise.buffer_length = 0.3; AudioServer.add_bus_effect(n, prise)
	n += 1; AudioServer.add_bus(n); AudioServer.set_bus_name(n, "Radio"); var bp := AudioEffectBandPassFilter.new(); bp.cutoff_hz = 1500; bp.resonance = 0.35; AudioServer.add_bus_effect(n, bp); var di := AudioEffectDistortion.new(); di.mode = AudioEffectDistortion.MODE_OVERDRIVE; di.drive = 0.22; di.post_gain = -2; AudioServer.add_bus_effect(n, di)
func mode() -> String: return Reglages.v.voix
func _ecouter(o: bool) -> void:   # le micro n'est ouvert que pendant une partie à plusieurs
	if o == (micro != null): return
	if o: micro = AudioStreamPlayer.new(); micro.stream = AudioStreamMicrophone.new(); micro.bus = "Micro"; add_child(micro); micro.play()
	else: micro.queue_free(); micro = null; prise.clear_buffer(); _file.clear(); parle = false
func _process(dt: float) -> void:
	_ecouter(Reseau.a_plusieurs() and mode() != "coupee"); _t = maxf(0, _t - dt)
	for i in gens.keys():
		var g: Dictionary = gens[i]; g.t = maxf(0, g.t - dt); if not Reseau.amis.values().any(func(a): return a.i == i): g.p3.queue_free(); g.pr.queue_free(); gens.erase(i); continue
		var c := _corps(i); if c: g.p3.global_position = c.global_position + Vector3.UP * 1.6
	if micro: _capter()
	_vu.visible = parle or gens.values().any(func(g): return g.t > 0); if _vu.visible: _vu.queue_redraw()
func _tient() -> bool: return Input.is_physical_key_pressed(KEY_N) and not get_viewport().gui_get_focus_owner() is LineEdit and get_window().has_focus()
func _capter() -> void:
	var n := prise.get_frames_available(); if n <= 0: return
	var B := prise.get_buffer(n); var k := float(HZ) / AudioServer.get_mix_rate(); var s := 0.0; var m := 0.0
	for q in B:   # on ramène au bon débit en faisant la moyenne
		s += (q.x + q.y) * 0.5; m += 1.0; _pas += k
		if _pas >= 1.0: _pas -= 1.0; _file.append(s / m); s = 0.0; m = 0.0
	while _file.size() >= PAQUET: _paquet(_file.slice(0, PAQUET)); _file = _file.slice(PAQUET)
func _paquet(P: PackedFloat32Array) -> void:
	var e := 0.0; for x in P: e += x * x
	niveau = sqrt(e / P.size()); var o := _tient() if mode() == "touche" else niveau > SEUIL
	if o: _t = TRAINE if mode() == "ouverte" else 0.12
	parle = _t > 0; if parle: envoyer(P)
func envoyer(P: PackedFloat32Array) -> void:
	var b := PackedByteArray(); b.resize(P.size()); for i in P.size(): b[i] = _fermer(P[i])
	for a in Reseau.amis.values(): var p: int = Reseau.gang.pair_de(a.i); if p: son.rpc_id(p, b)
static func _fermer(x: float) -> int: var a := log(1.0 + 255.0 * minf(1.0, absf(x))) / log(256.0); return clampi(int(roundf(a * 127.0)), 0, 127) | (128 if x < 0 else 0)
static func _ouvrir(b: int) -> float: return (pow(256.0, (b & 127) / 127.0) - 1.0) / 255.0 * (-1.0 if b & 128 else 1.0)

## où est l'ami : sa tête en ville ; rien : l'oreillette
func _corps(i: int) -> Node3D: return Reseau.rue.A[i].corps if is_instance_valid(Reseau.rue) and Reseau.rue and Reseau.rue.A.has(i) and Reseau.rue.A[i].corps else null
func distance(i: int) -> float:
	if not is_instance_valid(Reseau.rue) or Reseau.rue == null or not Reseau.rue.A.has(i): return 999.0
	var a: Dictionary = Reseau.rue.A[i]; if a.dans != Reseau.rue.dans(): return 999.0
	return a.p.distance_to(Reseau.rue.jv.ici())
@rpc("any_peer", "unreliable_ordered", "call_remote", 6) func son(b: PackedByteArray) -> void:
	var q: Dictionary = Reseau.gang._qui(); if q.is_empty() or b.size() != PAQUET or mode() == "coupee": return
	var i := int(q.i); recus[i] = recus.get(i, 0) + 1; if not gens.has(i): gens[i] = _bouche(i)
	var g: Dictionary = gens[i]; var loin := distance(i) > PRES; if g.t <= 0: g.radio = loin; if loin and is_instance_valid(Reseau.rue) and Reseau.rue: Reseau.rue.jv.sons.jouer("clic", null, -14)
	g.t = 0.35; var j = g.pr if g.radio else g.p3; if not j.playing: j.play()
	var f: AudioStreamGeneratorPlayback = j.get_stream_playback(); if f == null: return
	var P := PackedVector2Array(); if f.get_frames_available() > int(HZ * 0.38): P.resize(HZ / 16); f.push_buffer(P)   # un mot qui commence : 60 ms d'avance contre les trous
	P = PackedVector2Array(); P.resize(PAQUET); for k in PAQUET: var x := _table[b[k]]; P[k] = Vector2(x, x)
	if f.can_push_buffer(PAQUET): f.push_buffer(P)
func _bouche(i: int) -> Dictionary:
	var g := {"i": i, "t": 0.0, "radio": false}; var a := AudioStreamPlayer3D.new(); a.unit_size = 5.0; a.max_distance = PRES + 6.0; a.attenuation_filter_cutoff_hz = 20500; a.volume_db = 4.0; var r := AudioStreamPlayer.new(); r.bus = "Radio"; r.volume_db = 3.0; g.p3 = a; g.pr = r
	for j in [a, r]: var s := AudioStreamGenerator.new(); s.mix_rate = HZ; s.buffer_length = 0.4; j.stream = s; add_child(j)
	return g

## qui parle, à gauche de l'écran
class Vu extends Control:
	var v: Voix
	func _draw() -> void:
		var y := size.y * 0.46; if v.parle: _un(y, "Tu parles", Color("9fe0a8")); y += 40
		for i in v.gens: if v.gens[i].t > 0: _un(y, "%s%s" % [Reseau.amis.values().filter(func(a): return a.i == i).map(func(a): return a.n)[0], ", à la radio" if v.gens[i].radio else ""], Reseau.COUL[i]); y += 40
	func _un(y: float, t: String, c: Color) -> void:
		var l := Hud.T2.get_string_size(t, 0, -1, 22).x; draw_style_box(Mobile.st(Color(0.05, 0.08, 0.13, 0.78), 10), Rect2(40, y, l + 58, 34)); for k in 3: var h := 6.0 + 7.0 * absf(sin(Time.get_ticks_msec() * 0.011 + k * 1.3)); draw_rect(Rect2(52 + k * 7, y + 17 - h / 2, 4, h), c)
		draw_string(Hud.T2, Vector2(82, y + 25), t, 0, -1, 22, Hud.IVOIRE)
