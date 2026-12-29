class_name Touches extends RefCounted
## Les touches que le joueur a choisies. Tout le jeu parle des touches d'origine (KEY_E pour agir…) ; ce fichier traduit : de() pour un appui, tient() pour une touche tenue, nom() pour l'écran.
## Les boutons de souris 3, 4 et 5 comptent comme des touches (SOURIS + numéro). Réglage : Reglages.v.touches {touche d'origine: touche choisie}. Échap ne se change pas.
const SOURIS := 5000000
const L := [   # [groupe, [[touche d'origine, ce qu'elle fait]]]
	["Bouger", [[KEY_W, "Avancer, accélérer"], [KEY_S, "Reculer, freiner"], [KEY_A, "À gauche"], [KEY_D, "À droite"], [KEY_SHIFT, "Courir, nitro au volant"], [KEY_C, "S’accroupir, marcher sans bruit"], [KEY_SPACE, "Esquiver, frein à main"]]],
	["Agir", [[KEY_E, "Agir (rester appuyé)"], [KEY_F, "Prendre un véhicule, descendre, crier"], [KEY_V, "Changer de vue"], [KEY_X, "Frapper, fumigène"], [KEY_H, "Mettre le masque, manger un encas"], [KEY_K, "Klaxon, sirène"]]],
	["Armes", [[KEY_1, "Première arme"], [KEY_2, "Deuxième arme"], [KEY_3, "Troisième arme"], [KEY_R, "Recharger, changer de radio"]]],
	["Menus et gang", [[KEY_T, "Téléphone"], [KEY_M, "Carte"], [KEY_G, "Suivre le guide, lancer le sac"], [KEY_J, "Les poches"], [KEY_B, "Roue des gestes, brouilleur"], [KEY_N, "Parler au micro"], [KEY_TAB, "Le plan"]]]]
static func M() -> Dictionary: return Reglages.v.touches
static func choisie(k: int) -> int: return int(M().get(k, k))
static func modifie() -> bool: return not M().is_empty()
static func toutes() -> Array:
	var r := []; for g in L: for q in g[1]: r.append(q[0])
	return r
## l'appui -> la touche d'origine, ou 0
static func de(e: InputEvent) -> int:
	var p := 0
	if e is InputEventKey: p = e.physical_keycode
	elif e is InputEventMouseButton and e.button_index in [3, 8, 9]: p = SOURIS + e.button_index
	return vers(p)
static func vers(p: int) -> int:
	var T := M(); if p == 0 or T.is_empty(): return 0 if p >= SOURIS else p
	for k in T: if int(T[k]) == p: return int(k)
	return 0 if T.has(p) or p >= SOURIS else p
static func tient(k: int) -> bool:
	if k in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT] and PanneauHote.visible: return false      # les flèches servent au mode menu
	var p := choisie(k); return Input.is_mouse_button_pressed((p - SOURIS) as MouseButton) if p >= SOURIS else Input.is_physical_key_pressed(p as Key)
## donner une touche à une action ; si elle servait déjà, les deux s'échangent. Rend l'action qui a dû bouger, ou 0
static func donner(k: int, p: int) -> int:
	var T := M(); var avant := choisie(k); var autre := 0
	for q in toutes(): if q != k and choisie(q) == p: autre = q
	_mettre(T, k, p); if autre: _mettre(T, autre, avant)
	Reglages.garder(); return autre
static func _mettre(T: Dictionary, k: int, p: int) -> void:
	if p == k: T.erase(k)
	else: T[k] = p
static func origine() -> void: Reglages.v.touches = {}; Reglages.garder()
const FR := {"Space": "Espace", "Shift": "Maj", "Tab": "Tab", "Enter": "Entrée", "Kp Enter": "Entrée (pavé)", "Backspace": "Retour", "CapsLock": "Verr. maj", "Ctrl": "Ctrl", "Alt": "Alt", "Up": "Haut", "Down": "Bas", "Left": "Gauche", "Right": "Droite", "Delete": "Suppr", "Insert": "Inser", "PageUp": "Page haut", "PageDown": "Page bas", "Home": "Début", "End": "Fin", "Ampersand": "1", "Eacute": "2", "QuoteDbl": "3"}
const AZERTY := {KEY_W: "Z", KEY_A: "Q", KEY_Q: "A", KEY_Z: "W", KEY_M: ",", KEY_SEMICOLON: "M"}
static func ecrit(p: int) -> String:   # le nom gravé sur le clavier du joueur
	if p >= SOURIS: return {3: "Molette", 8: "Souris 4", 9: "Souris 5"}.get(p - SOURIS, "Souris")
	if p >= KEY_0 and p <= KEY_9: return char(p)
	var l := DisplayServer.keyboard_get_label_from_physical(p as Key) if DisplayServer.get_name() != "headless" else KEY_NONE; var s := OS.get_keycode_string(l if l != KEY_NONE else p); if (l == KEY_NONE or l == p) and AZERTY.has(p) and _francais(): s = AZERTY[p]
	return FR.get(s, s)
static func _francais() -> bool: return DisplayServer.get_name() == "headless" or DisplayServer.keyboard_get_label_from_physical(KEY_W) in [KEY_W, KEY_NONE] and OS.get_locale_language() == "fr"
static func nom(k: int) -> String: return ecrit(choisie(k))
## les textes du jeu nomment les touches d'origine : on les corrige à l'écran quand le joueur en a changé
static var _r: RegEx
const LETTRE := {"Z": KEY_W, "Q": KEY_A}
static func txt(s: String) -> String:
	if M().is_empty() or s == "": return s
	if _r == null: _r = RegEx.create_from_string("Z Q S D|(?<=\\[)(?:[A-Z]|Tab)(?=\\])|(?<=ouche |iens |uie sur )[A-Z]\\b|(?<![\\p{L}’'])(?:[A-Z]|Maj|Espace|Tab)(?= (?:pour|:|·|accél|frein|descendre|la radio|marcher))")
	var o := ""; var i := 0
	for m in _r.search_all(s):
		o += s.substr(i, m.get_start() - i); i = m.get_end(); var x := m.get_string()
		o += " ".join([KEY_W, KEY_A, KEY_S, KEY_D].map(nom)) if x == "Z Q S D" else nom({"Maj": KEY_SHIFT, "Espace": KEY_SPACE, "Tab": KEY_TAB}.get(x, LETTRE.get(x, x.unicode_at(0))))
	return o + s.substr(i)
