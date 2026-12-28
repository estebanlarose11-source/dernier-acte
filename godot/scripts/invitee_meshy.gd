extends Perso
## Squelette dédié aux poses en tenue de soirée. Les pieds restent au sol.
const ARTICULATIONS := ["Bassin", "Buste", "Tete", "BrasD", "CoudeD", "BrasG", "CoudeG"]
static var mouvements := {}

func _init(mod: String) -> void:
	super(mod)
	ap.remove_animation_library("")
	if not mouvements.has(mod):
		var lib := AnimationLibrary.new()
		for geste in ["pas", "poings", "hanches", "rave", "bras", "saut", "tranquille"]:
			lib.add_animation("nuit_" + geste, _boucle(geste))
		lib.add_animation("repos", _boucle("repos"))
		mouvements[mod] = lib
	ap.add_animation_library("", mouvements[mod])
	jouer("repos")

func jouer(n: String, v := 1.0) -> void:
	var nom := n if ap.has_animation(n) else "repos"
	super.jouer(nom, v)

func _boucle(geste: String) -> Animation:
	var a := Animation.new()
	a.length = 8.0
	a.loop_mode = Animation.LOOP_LINEAR
	var base := sq.get_bone_rest(sq.find_bone("Bassin")).origin
	a.track_set_path(a.add_track(Animation.TYPE_POSITION_3D), "S:Bassin")
	for os_nom in ARTICULATIONS:
		a.track_set_path(a.add_track(Animation.TYPE_ROTATION_3D), NodePath("S:" + os_nom))
	var repos := geste == "repos"
	var energie := 0.13 if repos else (0.55 if geste == "tranquille" else 1.0)
	var ampleur := 0.65 if modele.ends_with("02") else 1.0
	var phase := float(modele.right(1).to_int()) * PI / 2.0
	for i in 65:
		var t := float(i) / 8.0
		var b := TAU * t
		var s := sin(b * (0.125 if repos else 0.25) + phase)
		var pulse := 0.5 - 0.5 * cos(b * (0.25 if repos else 1.0))
		var tour := sin(b * 0.25 + phase + 1.2)
		var bal := 0.061 if geste == "hanches" else 0.039
		var bas := 0.052 if geste in ["rave", "saut"] else 0.022
		a.position_track_insert_key(0, t, base + Vector3(bal * s, -bas * pulse, 0.012 * tour) * energie * ampleur)
		var angles := [
			Vector3(0, tour * 0.12, -s * 0.083),
			Vector3(0.055 * pulse, -tour * 0.21, s * 0.142),
			Vector3(-0.06 * pulse, 0.16 * sin(b / 8.0), -0.07 * s)]
		for sens in [-1, 1]:
			var accent: float = 0.5 + 0.5 * s * sens
			var lever: float = 0.22 if geste in ["bras", "poings"] else 0.1
			angles.append(Vector3(-0.1 * accent, 0, sens * lever * accent))
			angles.append(Vector3(-0.28 * accent - 0.07 * pulse, 0, 0))
		for k in angles.size():
			a.rotation_track_insert_key(k + 1, t, Quaternion.from_euler(angles[k] * energie))
	return a
