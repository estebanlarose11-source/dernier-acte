class_name Effets
## Les effets Effekseer (assets/effets, fabriqués par tools/art/effets.py) : explosion, étincelles, poussière, feu, fumée, nitro, geyser, confettis…
## L'axe +Y de l'effet est sa sortie. Sans l'extension (autre système), rien ne se passe et le jeu continue avec ses propres particules.
const MAX := 24              # effets courts à la fois : au-delà, on ne lance plus rien
const LOIN := 140.0
static var _res := {}
static var _n: Array = []
static func la() -> bool: return ClassDB.class_exists("EffekseerEmitter3D")
const TOUS := ["bouche", "choc", "confettis", "explosion", "feu", "frotte", "fumee", "geyser", "impact_mur", "impact_tole", "nitro"]
## charger tous les effets d'avance, un par image : sinon le premier tir fait un à-coup (sur un disque dur surtout)
static func preparer(t: SceneTree) -> void:
	if not la(): return
	for k in TOUS: await t.process_frame; _effet(k)
static func _effet(k: String) -> Resource:
	if not _res.has(k): _res[k] = load("res://assets/effets/%s.efkefc" % k)
	return _res[k]
static func _vers(n: Vector3) -> Basis:   # +Y vers n
	n = n.normalized(); if n.dot(Vector3.UP) > 0.999: return Basis.IDENTITY
	if n.dot(Vector3.UP) < -0.999: return Basis(Vector3.RIGHT, PI)
	return Basis(Quaternion(Vector3.UP, n))
static func _neuf(k: String, e: float) -> Node3D:
	var m: Node3D = ClassDB.instantiate("EffekseerEmitter3D"); m.set("effect", _effet(k)); m.set("autoplay", true); m.scale = Vector3.ONE * e; return m
## un effet court, qui s'efface seul ; ici : le nœud qui le porte
static func jouer(k: String, ici: Node, p: Vector3, n := Vector3.UP, e := 1.0) -> Node3D:
	if not la() or not is_instance_valid(ici) or not ici.is_inside_tree(): return null
	var c := ici.get_viewport().get_camera_3d(); if c and c.global_position.distance_to(p) > (LOIN if k != "explosion" else 600.0): return null
	_n = _n.filter(func(z): return is_instance_valid(z)); if _n.size() >= MAX and k != "explosion": return null
	var m := _neuf(k, e); m.set("autofree", true); m.top_level = true; ici.add_child(m); m.global_transform = Transform3D(_vers(n).scaled(Vector3.ONE * e), p); _n.append(m); return m
## un effet sans fin, attaché à un objet : le garder, puis `finir`
static func boucle(k: String, a: Node3D, p := Vector3.ZERO, n := Vector3.UP, e := 1.0) -> Node3D:
	if not la(): return null
	var m := _neuf(k, e); a.add_child(m); m.transform = Transform3D(_vers(n).scaled(Vector3.ONE * e), p); return m
## plus rien de neuf ne sort ; ce qui est en l'air finit sa course
static func finir(m) -> void:
	if not is_instance_valid(m) or m.is_queued_for_deletion(): return
	m.set("autofree", true); m.call("stop_root"); var t: SceneTree = m.get_tree(); if t: t.create_timer(4.0).timeout.connect(func(): if is_instance_valid(m): m.queue_free())
