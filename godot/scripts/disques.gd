class_name Disques
## Les disques des boîtes, des bars et de la radio : techno (frenchcore, hardtechno), rap (le Rubis), club. Morceaux libres ou composés pour le jeu : tools/art/disques.py, tools/art/boites.py.
## Un lieu enchaîne ses morceaux ; l'ordre dépend du jour et de l'heure, donc deux amis qui entrent ensemble entendent le même.
static var T := {}
static var _l := {}
var lieu := ""
var rang := 0
var t := 0.0
static func charger() -> void: if T.is_empty(): T = JSON.parse_string(FileAccess.get_file_as_string("res://data/disques.json"))
static func est(k: String) -> bool: charger(); return T.has(k)
static func liste(l: String) -> Array:
	charger(); if not _l.has(l): _l[l] = T.keys().filter(func(k): return T[k].lieu == l)
	return _l[l]
static func premier(l: String, jour: int, heure: float) -> int: return posmod(hash([l, jour]) + int(heure * 2.0), maxi(1, liste(l).size()))
static func nom(k: String) -> String: charger(); return "%s, %s" % [T[k].t, T[k].a] if T.has(k) else ""
## ce qui passe maintenant dans ce lieu ; « dire » reçoit le titre à chaque nouveau morceau
func passe(l: String, son: Node, jour: int, heure: float, dt: float, dire: Callable) -> String:
	var L := liste(l); if L.is_empty(): return ""
	if l != lieu: lieu = l; rang = premier(l, jour, heure); t = 0.0; dire.call(nom(L[rang]))
	t += dt; var m: AudioStreamPlayer = son.M[son.mi]
	if t > 5.0 and son.mus == L[rang] and not m.playing: suivant(dire)
	return L[rang]
func suivant(dire: Callable) -> void: var L := liste(lieu); if L: rang = (rang + 1) % L.size(); t = 0.0; dire.call(nom(L[rang]))
## la musique et la danse tapent ensemble : au-delà de 160, on danse un temps sur deux
static func pas_(k: String) -> float: var b: float = T[k].bpm; return b / 2.0 if b > 160.0 else b
func caler(c: Club, son: Node, dt: float) -> void:
	if not T.has(son.mus): return
	var b := pas_(son.mus); if absf(c.bpm - b) > 0.01: c.tempo(b)
	var m: AudioStreamPlayer = son.M[son.mi]; if not m.playing: return
	var x: float = (m.get_playback_position() + AudioServer.get_time_since_last_mix() - float(T[son.mus].dec)) * b / 60.0; var e := fposmod(x - c.temps + 64.0, 128.0) - 64.0; c.temps += e if absf(e) > 1.0 else e * minf(1.0, dt * 3.0)
