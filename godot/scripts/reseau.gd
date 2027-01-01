extends Node
## Jouer à 2 ou 3, chacun chez soi (`passage.gd`) ou sur la même box. L'hôte calcule toute la partie ; les invités marchent, visent et tirent chez eux,
## demandent leurs gestes à l'hôte et recopient ce qu'il leur envoie : positions 20 fois par seconde, changements d'état et événements par la voie sûre.
const PORT := 47664
const PORTD := 47665
const VERSION := 40
const INVITES := 2
const COUL := [Color("d9a653"), Color("7fb2ea"), Color("9fd89f")]
signal trouvees            # la liste des parties ouvertes a changé
signal echec(why: String)  # impossible de rejoindre
var role := ""             # "", "hote", "invite"
var amis := {}             # pair -> {i, n, f, tal, conso, pret, lieu, q (événements), but (position visée), et ce que la planque montre : x y z yaw mv…}
var moi_i := 0
var main: Node
var jeu                    # la scène en cours (Jeu)
var rue                    # la ville en cours (VilleReseau), quand on y est
var gang = GangReseau.new()   # ce que tout le gang partage
var voix := Voix.new()     # se parler
var parties := {}          # adresse -> {n, nj, lieu, v, t}
var ou := {}               # hôte : le lieu où l'on est, pour ceux qui arrivent en cours de route
var voyage := []           # déplacement demandé, dès que le chargement en cours est fini
var bilan := {}            # invité : sa part, reçue de l'hôte
var droit := 1               # invité : ce que l'hôte me laisse faire dans le mode menu (Triche.DROITS)
var droits := {}           # hôte : n° de l'ami -> son droit ; 0 : ceux qui arrivent
var sauf := {}             # hôte : les amis qui se sont rendus invincibles
var tirs := {}             # n° du joueur -> temps depuis son dernier tir
var _enet: ENetMultiplayerPeer
var _ecoute: PacketPeerUDP
var _cherche: PacketPeerUDP
var _ch := 0.0
var _tf := 0.0
var _tm := 0.0
var _tp := 0.0
var _vite := false
var _der := {}             # dernier état envoyé
var _pos := {}             # dernières positions envoyées
var _plein := 0.0
var _vise := {}            # invité : clé -> [x, y, z, yaw]
var _essai := 0.0
var _muette := ""

func _ready() -> void:
	add_child(gang); add_child(voix); _brancher_passage(); process_mode = Node.PROCESS_MODE_ALWAYS; process_priority = -10; Progression.change.connect(func(): _prog = true)
	multiplayer.peer_connected.connect(_patient); multiplayer.peer_disconnected.connect(_perdu); multiplayer.connected_to_server.connect(_connecte); multiplayer.connection_failed.connect(func(): _rate(_muette)); multiplayer.server_disconnected.connect(func(): if role == "invite": fermer("L’hôte a quitté la partie."))
func actif() -> bool: return role != ""
func a_plusieurs() -> bool: return role == "invite" or role == "hote" and not amis.is_empty()
func nom_de(i: int) -> String:
	if i == moi_i: return Reglages.pseudo()
	for p in amis: if amis[p].i == i: return str(amis[p].n)
	return "Un ami"
func nb() -> int: return 1 + amis.size() if role == "hote" else 1
func adresses() -> Array:   # les adresses de ce PC sur le réseau de la maison
	var r := Array(IP.get_local_addresses()).filter(func(a): return a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254."))
	r.sort_custom(func(a, b): return a.begins_with("192.168.") and not b.begins_with("192.168.")); return r
## le code de la partie : l'adresse de l'hôte, en 4 lettres ou chiffres sur une box ordinaire (7 sinon), avec de quoi repérer une faute de frappe
const ABC := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
static func coder(ip: String) -> String:
	var o := Array(ip.split(".")).map(func(z): return int(z)); if o.size() != 4: return ""
	var court: bool = o[0] == 192 and o[1] == 168; var n: int = o[2] << 8 | o[3] if court else o[0] << 24 | o[1] << 16 | o[2] << 8 | o[3]
	n |= (_cle(n) & (15 if court else 7)) << (16 if court else 32); var r := ""
	for i in (4 if court else 7): r = ABC[n & 31] + r; n >>= 5
	return r
static func _cle(n: int) -> int:
	var r := 0
	for i in 8: r = (r * 3 + (n >> i * 4 & 15) + 5) % 16
	return r
static func decoder(c: String) -> String:   # "" si le code est faux
	c = c.to_upper().replace(" ", "").replace("-", "").replace("O", "Q").replace("0", "Q").replace("1", "L").replace("I", "L"); if not c.length() in [4, 7]: return ""
	var n := 0
	for z in c:
		var k := ABC.find(z); if k < 0: return ""
		n = n << 5 | k
	var b := 16 if c.length() == 4 else 32; var v := n & ((1 << b) - 1); if n >> b != _cle(v) & (15 if b == 16 else 7): return ""
	return "192.168.%d.%d" % [v >> 8, v & 255] if b == 16 else "%d.%d.%d.%d" % [v >> 24, v >> 16 & 255, v >> 8 & 255, v & 255]
func code() -> String: return coder(adresse())
func invitation() -> Array:   # [code à donner, pour qui, un mot de plus]
	if loin.etat == "ouvert" and passage.muet < 15.0: return [loin.code, "Code pour tes amis, où qu’ils soient", ""]
	if loin.etat == "ouvert": return [code(), "Code pour tes amis sur la même box", "Internet ne répond pas, je réessaie…"]
	return [code(), "Code pour tes amis sur la même box", loin.mot]
func _nom_libre(n: String) -> String:   # deux joueurs ne partagent jamais la même fiche
	if n == "": n = "Ami"
	var pris := [Progression.cle(Reglages.pseudo())] + amis.values().map(func(a): return Progression.cle(a.n)); var r := n; var i := 2
	while Progression.cle(r) in pris: r = "%s %d" % [n.left(14), i]; i += 1
	return r
## une page montrée à tout le monde en même temps (briefing, débrief)
func montrer(page: String, d: Variant) -> void:
	_page(page, d); if role == "hote": for p in amis: page_.rpc_id(p, page, d)
func _page(page: String, d: Variant) -> void: if is_instance_valid(jeu) and jeu != null and jeu.s is Repaire and jeu.etat in ["jeu", "bureau"]: jeu.bureau(page, d)
@rpc("authority", "reliable") func page_(page: String, d: Variant) -> void: _page(page, d)
var _brief := -1.0
func _briefing(dt: float) -> void:   # quelques secondes après la dernière arrivée, quand tout le monde est debout dans la planque
	if role != "hote" or _brief < 0: return
	if not (is_instance_valid(jeu) and jeu != null and jeu.s is Repaire and jeu.etat == "jeu" and amis.values().all(func(a): return a.has("x") and a.lieu == "planque")): return
	_brief -= dt; if _brief < 0: _brief = -1.0; montrer("briefing", Empire.briefing().merged({"quand": Bureau.quand()}))
## dormir ensemble : le temps ne saute que si tout le monde est allongé
var couches := []
func dormir(o: bool) -> void:
	if role == "invite": je_dors.rpc_id(1, o)
	else: _couche(0, o)
@rpc("any_peer", "reliable") func je_dors(o: bool) -> void: var p := multiplayer.get_remote_sender_id(); if role == "hote" and amis.has(p): _couche(amis[p].i, o)
func _couche(i: int, o: bool) -> void:
	couches.erase(i); if o: couches.append(i)
	var L := [0] + amis.values().map(func(a): return a.i); couches = couches.filter(func(z): return z in L); var mot := ""
	if couches.size() >= L.size(): couches = []; Empire.dormir(); mot = Bureau.quand()
	_lits(couches, mot); for p in amis: lits.rpc_id(p, couches, mot)
@rpc("authority", "reliable") func lits(c: Array, mot: String) -> void: _lits(c, mot)
func _lits(c: Array, mot: String) -> void:
	couches = c; if not is_instance_valid(jeu) or jeu == null or not jeu.s is Repaire: return
	if mot == "":
		if jeu.etat == "bureau" and jeu.menus.bureau.id == "canape": jeu.menus.bureau.refaire()
	else:
		if jeu.etat == "bureau": jeu.fermer_bureau()
		jeu.hud.carton = {"h": "Le temps passe", "n": mot, "s": "", "t": 4.0}
		if role != "invite": _brief = 4.5 if role == "hote" else -1.0
## la progression du gang et de chacun : l'hôte la garde et la montre à tous
var _prog := false
var _progT := 0.0
@rpc("authority", "reliable") func progres(x: float, perso: Dictionary) -> void: Progression.recu = {"xp": x, "perso": perso, "moi": Progression.cle(mon_nom)}; Progression.change.emit()
var mon_nom := ""
func adresse() -> String: var a := adresses(); return a[0] if a else "?"

# ───── chacun chez soi : `passage.gd` fait se rejoindre deux box avec un code ; en secours, la box de l'hôte ouvre elle-même une porte (UPnP), refermée à la fin
var loin := {"etat": "", "code": "", "mot": ""}      # "", "cherche", "ouvert", "rate"
signal suivi(t: String)    # où en est la connexion, pour celui qui rejoint
var passage := Passage.new()
var _box: UPNP
var _fil: Thread
func _brancher_passage() -> void:
	add_child(passage); passage.envoi = func(ip: String, po: int, b: PackedByteArray): if role == "hote" and _enet and _enet.host: _enet.host.socket_send(ip, po, b)
	passage.suivi.connect(func(t): suivi.emit(t)); passage.rate.connect(func(t): _rate(t)); passage.pret.connect(_pret); passage.joint.connect(func(ip, po, ici): _connecter(ip, po, ici, 12.0))
func ouvrir_loin() -> void:   # le port du jeu est prêté un instant à `passage`, le temps de demander comment il est vu d'Internet
	if role != "hote" or loin.etat in ["cherche", "ouvert"]: return
	if amis: loin = {"etat": "rate", "code": "", "mot": "Un ami est déjà là : ferme la partie et rouvre-la pour avoir un code Internet."}; return
	loin = {"etat": "cherche", "code": "", "mot": "Je prépare ton code Internet…"}; _enet.close(); multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new(); _enet = null; passage.ouvrir(PORT)
func _pret(ok: bool) -> void:
	if role != "hote": return
	_enet = ENetMultiplayerPeer.new()
	if _enet.create_server(PORT, INVITES) != OK: _enet = null; fermer(); loin.mot = "Le réseau de ce PC ne répond plus. Rouvre la partie."; return
	multiplayer.multiplayer_peer = _enet; loin = {"etat": "ouvert" if ok else "rate", "code": Passage.joli(passage.code) if ok else "", "mot": "" if ok else "Pas d’accès à Internet : seuls les amis de la même box peuvent venir."}
	if ok and not OS.get_cmdline_user_args().has("--sansbox") and _fil == null: _fil = Thread.new(); _fil.start(_demander)
func _demander() -> void:
	var u := UPNP.new(); var ip := ""; if u.discover(2500, 2, "InternetGatewayDevice") != UPNP.UPNP_RESULT_SUCCESS or u.get_gateway() == null or not u.get_gateway().is_valid_gateway(): u = null
	if u: ip = u.query_external_address(); if not joignable(ip) or u.add_port_mapping(PORT, PORT, "Breakout", "UDP", 0) != UPNP.UPNP_RESULT_SUCCESS: u = null
	_loin.call_deferred(u, ip)
func _loin(u: UPNP, ip: String) -> void:
	_finir_fil(); _box = u; if u == null: return
	if role != "hote" or loin.etat != "ouvert": _refermer(); return
	passage.extra = [[ip, PORT]]
func _finir_fil() -> void: if _fil and _fil.is_started(): _fil.wait_to_finish(); _fil = null
func _refermer() -> void:
	if _box: var u := _box; var t := Thread.new(); t.start(func(): u.delete_port_mapping(PORT, "UDP")); t.wait_to_finish()
	_box = null; passage.extra = []; loin = {"etat": "", "code": "", "mot": ""}
static func joignable(ip: String) -> bool:   # une vraie adresse, pas celle d'un réseau privé ou partagé par l'opérateur
	var o := Array(ip.split(".")).map(func(z): return int(z)); if o.size() != 4 or o[0] in [0, 10, 127] or o[0] > 223: return false
	return not (o[0] == 192 and o[1] == 168 or o[0] == 172 and o[1] >= 16 and o[1] < 32 or o[0] == 100 and o[1] >= 64 and o[1] < 128 or o[0] == 169 and o[1] == 254)
func _exit_tree() -> void: _finir_fil(); _refermer()

# ───── ouvrir, chercher, rejoindre, quitter
func ouvrir(quoi := "suite") -> bool:   # quoi : quelle campagne du gang, voir Sauvegarde.ouvrir_gang
	fermer(); _enet = ENetMultiplayerPeer.new()
	if _enet.create_server(PORT, INVITES) != OK: _enet = null; return false
	multiplayer.multiplayer_peer = _enet; role = "hote"; moi_i = 0; _der = {}; _pos = {}; Sauvegarde.ouvrir_gang(quoi)
	_ecoute = PacketPeerUDP.new(); if _ecoute.bind(PORTD) != OK: _ecoute = null
	if Reglages.v.internet: ouvrir_loin()
	return true
func chercher(o: bool) -> void:
	parties = {}; _cherche = null; if not o: return
	_cherche = PacketPeerUDP.new(); _cherche.set_broadcast_enabled(true); if _cherche.bind(0) != OK: _cherche = null
	_ch = 0.0
func rejoindre(a: String) -> void:
	fermer(); a = a.strip_edges(); if a == "": _rate("Écris le code affiché chez l’hôte."); return
	if Passage.est_code(a): passage.rejoindre(a); return
	if not "." in a:
		a = decoder(a); if a == "": _rate("Ce code n’est pas bon. Vérifie-le chez l’hôte."); return
	_connecter(a, PORT, 0, 8.0 if a.begins_with("192.168.") or a.begins_with("127.") else 15.0)
func _connecter(a: String, port: int, ici: int, t: float) -> void:   # ici : le port d'où l'on a frappé à la porte, celui que la box laisse passer
	_muette = "La partie est trouvée, mais vos deux box refusent de se parler. Inversez : celui qui rejoignait ouvre la partie. Si rien ne marche, activez « UPnP » sur la box de l’hôte, et évitez le partage de connexion du téléphone." if ici else "Personne n’a répondu à cette adresse."
	_enet = ENetMultiplayerPeer.new(); if _enet.create_client(a, port, 0, 0, 0, ici) != OK: _enet = null; _rate("Cette adresse n’est pas bonne."); return
	multiplayer.multiplayer_peer = _enet; role = "invite"; _essai = t
func _rate(why: String) -> void: fermer(); echec.emit(why)
func fermer(why := "") -> void:
	passage.arreter(); _refermer()
	var r := role; gang.vider(); role = ""; moi_i = 0; droit = 1; droits = {}; sauf = {}; Progression.recu = {}; couches = []; _brief = -1.0; amis = {}; voyage = []; bilan = {}; ou = {}; tirs = {}; _vise = {}; _essai = 0.0
	if _enet: _enet.close(); _enet = null
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	if _ecoute: _ecoute.close(); _ecoute = null
	if why != "" and r == "invite" and main: voyage = ["planque", "planque", {"mot": why}]
func allure(i: int) -> String:   # le personnage d'un ami
	for a in amis.values(): if int(a.i) == i: return str(a.get("al", ""))
	return ""
## un PC lent peut se taire plusieurs secondes en chargeant un lieu : on ne le croit pas parti pour autant (qui quitte prévient, lui, tout de suite)
func _patient(p: int) -> void:
	if _enet and _enet.get_peer(p): _enet.get_peer(p).set_timeout(32, 20000, 60000)
func _connecte() -> void: _essai = 0.0; bonjour.rpc_id(1, {"v": VERSION, "n": Reglages.pseudo().left(16), "f": Reglages.v.femme, "al": Allure.moi(), "tal": Campagne.C.talents, "conso": Campagne.C.conso})
func _perdu(p: int) -> void:
	if role != "hote" or not amis.has(p): return
	var a: Dictionary = amis[p]; amis.erase(p); droits.erase(a.i); sauf.erase(a.i); _noms(); if _sim(): var q := _joueur(a.i); if q: jeu.s.partir_ami(q)
	if couches: _couche(-1, false)
	Sauvegarde.garder(); Sauvegarde.noter(a.n + " s’en va"); _dire(a.n + " a quitté la partie", "warn")
func _dire(t: String, cl := "") -> void:   # un mot pour tout le monde
	mot(t, cl)
	for p in amis:
		if amis[p].pret: amis[p].q.append(["info", {"txt": t, "cl": cl}])
		else: gang.message.rpc_id(p, "annonce", [t, cl])
	_vite = true
func mot(t: String, cl := "") -> void:   # chez soi, où que l'on soit
	if is_instance_valid(rue) and rue: rue.jv.dire(t, {"ok": "or", "warn": "bad", "bad": "bad"}.get(cl, "aide"))
	elif is_instance_valid(jeu) and jeu != null and jeu.s: jeu.hud._evt("info", {"txt": t, "cl": cl})
func _noms() -> void:
	var L := [{"i": 0, "n": Reglages.pseudo(), "f": Reglages.v.femme, "al": Allure.moi()}]; for p in amis: L.append({"i": amis[p].i, "n": amis[p].n, "f": amis[p].f, "al": amis[p].get("al", ""), "p": p})
	for q in L: q.dr = droit_de(q.i)
	for p in amis: les_noms.rpc_id(p, L)
func droit_de(i: int) -> int: return clampi(int(droits.get(i, droits.get(0, 1))), 0, 2)
func donner_droit(i: int, n: int) -> void:
	if role == "invite": return
	droits[i] = n; if n == 0: sauf.erase(i)
	if role == "hote": _noms()

@rpc("any_peer", "reliable") func bonjour(d: Dictionary) -> void:
	if role != "hote": return
	var p := multiplayer.get_remote_sender_id()
	if int(d.get("v", 0)) != VERSION: refus.rpc_id(p, "Vous n’avez pas la même version du jeu. Prenez tous le même fichier."); return
	if amis.size() >= INVITES: refus.rpc_id(p, "La partie est déjà complète (3 joueurs)."); return
	var i := 1; if amis.values().any(func(a): return a.i == 1): i = 2
	amis[p] = {"i": i, "n": _nom_libre(str(d.get("n", "Ami")).strip_edges().left(16)), "f": bool(d.get("f", false)), "al": str(d.get("al", "")).left(60), "tal": d.get("tal", {}), "conso": d.get("conso", {}), "pret": false, "lieu": "", "q": []}
	Sauvegarde.noter(amis[p].n + " arrive"); bienvenue.rpc_id(p, i, ou, str(Sauvegarde.gang.get("meta", {}).get("id", "")), Sauvegarde.part_de(amis[p].n)); _noms(); _prog = true; _brief = 3.0; _dire(amis[p].n + " rejoint la partie", "ok")
## ce que l'ami a sur lui dans la campagne du gang (et pas dans sa carrière solo)
@rpc("any_peer", "reliable") func bagage(tal: Dictionary, conso: Dictionary) -> void: var p := multiplayer.get_remote_sender_id(); if role == "hote" and amis.has(p): amis[p].tal = tal; amis[p].conso = conso
@rpc("any_peer", "reliable") func mon_etat(d: Dictionary) -> void: var p := multiplayer.get_remote_sender_id(); if role == "hote" and amis.has(p): Sauvegarde.ranger(amis[p].n, d)
## le bouton « Sauvegarder » de l'hôte : sa partie, la part de chaque ami, une copie chez chacun, une copie de secours datée
func sauver() -> void:
	if role != "hote": return
	if is_instance_valid(rue) and rue: rue.jv.garder()
	Campagne.garder(); for p in amis: envoie_ta_part.rpc_id(p)
	if amis: donner_copie(); get_tree().create_timer(1.5, true).timeout.connect(func(): if role == "hote": Sauvegarde.garder(); Sauvegarde.copier("gang.dat", "gang"))
	else: Sauvegarde.copier("gang.dat", "gang")
	_dire("Partie sauvegardée", "ok")
@rpc("authority", "reliable") func envoie_ta_part() -> void: Sauvegarde.garder(); mon_etat.rpc_id(1, Sauvegarde.ma_part())
func donner_copie() -> void:
	var b := var_to_bytes(Sauvegarde.gang); var z := b.compress(FileAccess.COMPRESSION_ZSTD); for p in amis: la_copie.rpc_id(p, z, b.size())
@rpc("authority", "reliable") func la_copie(z: PackedByteArray, n: int) -> void: if n < 8000000: Sauvegarde.recevoir(bytes_to_var(z.decompress(n, FileAccess.COMPRESSION_ZSTD)))
@rpc("authority", "reliable") func refus(why: String) -> void: _rate(why)
@rpc("authority", "reliable") func bienvenue(i: int, o: Dictionary, id: String, part: Variant) -> void:
	moi_i = i; Sauvegarde.entrer_chez(id, part); bagage.rpc_id(1, Campagne.C.talents, Campagne.C.conso); if not Campagne.commencee(): Campagne.lancer()
	voyage = [o.lieu, o.mode, o.x] if o.get("mode", "") in ["casse", "banque"] else ["planque", "planque", {}]
@rpc("authority", "reliable") func les_noms(L: Array) -> void:
	var v := amis; amis = {}
	for q in L:
		if int(q.i) == moi_i: mon_nom = str(q.n); droit = int(q.get("dr", 1)); PanneauHote.droit_change(); continue
		var a := {}; for k in v: if v[k].i == q.i: a = v[k]
		a.merge({"i": int(q.i), "n": q.n, "f": q.f, "al": str(q.get("al", "")).left(60), "p": int(q.get("p", 1)), "lieu": a.get("lieu", ""), "pret": false, "q": []}, true); amis[1 if q.i == 0 else 100 + int(q.i)] = a

# ───── les déplacements : tout le monde suit l'hôte
func partir(lieu: String, mode: String, x: Dictionary) -> void:   # appelé par main au départ de chaque voyage de l'hôte
	if role != "hote": return
	ou = {"lieu": lieu, "mode": mode, "x": x}; _der = {}; _pos = {}
	if mode == "titre": fermer(); return
	for p in amis: amis[p].pret = false; amis[p].q = []; if mode in ["casse", "banque"]: venez.rpc_id(p, lieu, mode, x)
@rpc("authority", "reliable") func venez(lieu: String, mode: String, x: Dictionary) -> void:
	if is_instance_valid(rue) and rue: rue.jv.garder()
	bilan = {}; voyage = [lieu, mode, x]
func absents() -> Array: return amis.values().filter(func(a): return not a.pret).map(func(a): return a.n)
func je_suis_la(lieu: String) -> void: if role == "invite": pret.rpc_id(1, lieu)
@rpc("any_peer", "reliable") func pret(lieu: String) -> void:
	var p := multiplayer.get_remote_sender_id(); if role != "hote" or not amis.has(p): return
	var a: Dictionary = amis[p]; a.lieu = lieu
	if not _sim() or lieu != Carte.lieu or jeu.S.fin != null: return
	var q := _joueur(a.i); if q.is_empty(): q = jeu.s.arriver(a.i, a.n, a.tal, a.conso); q.f = a.f
	a.but = [q.x, q.y, q.z, q.yaw]; a.q = []; a.pret = true; var e: Dictionary = jeu.S.duplicate(); e.erase("pl"); etat.rpc_id(p, e)
@rpc("authority", "reliable") func etat(e: Dictionary) -> void: _vise = {}; if jeu and is_instance_valid(jeu) and jeu.etat == "attente": jeu.entrer_ami(e, "pl%d" % moi_i)

# ───── chaque image
func _sim() -> bool: return is_instance_valid(jeu) and jeu != null and jeu.s != null and jeu.S.has("pls") and not jeu.s is Repaire and jeu.etat != "titre"
func _joueur(i: int) -> Dictionary: return jeu.s.joueur("pl%d" % i if i else "pl")
func _process(dt: float) -> void:
	if voyage and main and not main.occupe: var v := voyage; voyage = []; main.aller(v[0], v[1], v[2])
	_annonces(dt); _briefing(dt); _progT += dt
	if _prog and _progT > 0.5 and role == "hote": _prog = false; _progT = 0.0; for p in amis: progres.rpc_id(p, Campagne.C.xp, Campagne.C.perso)
	if _essai > 0: _essai -= dt; if _essai <= 0 and role == "invite": _rate(_muette)
	for i in tirs: tirs[i] += dt
	if role == "" or not is_instance_valid(jeu) or jeu.s == null: return
	_tp += dt
	if _tp >= 0.045 and jeu.j: _tp = 0; _presence()
	if role == "hote" and _sim() and not amis.is_empty(): _hote(dt)
	elif role == "invite" or jeu.s is Repaire: for p in amis: if amis[p].has("but"): _glisse(amis[p], amis[p].but, dt)
func _glisse(e: Dictionary, b: Array, dt: float) -> void:
	if not e.has("x"): return   # il vient d’arriver : sa fiche n’est pas encore complète
	var k := 1.0 - exp(-dt * 15.0); if Vector2(e.x - b[0], e.z - b[2]).length() > 3.5: k = 1.0
	e.x += (b[0] - e.x) * k; e.y += (b[1] - e.y) * k; e.z += (b[2] - e.z) * k; e.yaw = lerp_angle(e.yaw, b[3], k)

## où je suis, ce que je tiens
func _presence() -> void:
	var p: Dictionary = jeu.S.pl; var j: Joueur = jeu.j; var f := int(p.crouch) | int(p.arme) << 1 | int(j.vise) << 2 | int(j.bloc > 0.3) << 3 | int(jeu.etat == "bureau") << 4; var a := PackedFloat32Array([p.x, p.y, p.z, p.yaw, p.mv, j.pitch, f, Gestes.G.keys().find(j.fg.k) + 1 + 100 * (j.nfg % 9) if j.fg and j.fg.w > 0.05 else 0])
	if role == "invite": je_bouge.rpc_id(1, Carte.lieu, a, j.arme)
	elif jeu.s is Repaire: for q in amis: il_bouge.rpc_id(q, 0, Carte.lieu, a, j.arme)
@rpc("any_peer", "unreliable_ordered", "call_remote", 1) func je_bouge(lieu: String, a: PackedFloat32Array, arme: String) -> void:
	var p := multiplayer.get_remote_sender_id(); if role != "hote" or not amis.has(p) or a.size() < 7: return
	var m: Dictionary = amis[p]; m.lieu = lieu; if lieu != Carte.lieu: return
	if _sim():
		var q := _joueur(m.i); if q.is_empty() or not m.pret or q.pris: return
		m.but = [a[0], a[1], a[2], a[3]]; _flags(q, a, arme)
	else:
		_ici(m, a, arme); for z in amis: if z != p: il_bouge.rpc_id(z, m.i, lieu, a, arme)
@rpc("authority", "unreliable_ordered", "call_remote", 1) func il_bouge(i: int, lieu: String, a: PackedFloat32Array, arme: String) -> void:
	for p in amis: if amis[p].i == i: amis[p].lieu = lieu; _ici(amis[p], a, arme)
func _ici(m: Dictionary, a: PackedFloat32Array, arme: String) -> void:
	if not m.has("x"): m.merge({"x": a[0], "y": a[1], "z": a[2], "yaw": a[3], "down": 0.0, "sac": 0.0}, true)
	m.but = [a[0], a[1], a[2], a[3]]; _flags(m, a, arme)
func _flags(q: Dictionary, a: PackedFloat32Array, arme: String) -> void: var f := int(a[6]); q.mv = a[4]; q.pit = a[5]; q.crouch = f & 1 > 0; q.arme = f & 2 > 0; q.vise = f & 4 > 0; q.work = f & 24 > 0; q.k = arme if Donnees.ARMES.has(arme) else "p38"; q.ge = int(a[7]) if a.size() > 7 else 0
## le geste qu'un ami est en train de faire (percer, forcer, prendre, sniffer…) : seul son numéro voyage, la durée se compte ici
var _ges := {}
func geste_de(q: Dictionary) -> Dictionary:
	var n := int(q.get("ge", 0)); var g: Dictionary = _ges.get_or_add(q.i, {"n": 0, "k": "", "t0": 0, "w": 0.0, "der": 0}); var m := Time.get_ticks_msec(); var dt: float = clampf((m - g.der) * 0.001, 0.0, 0.1); g.der = m
	if n != g.n:
		g.n = n; if n % 100 > 0 and n % 100 <= Gestes.G.size(): g.k = Gestes.G.keys()[n % 100 - 1]; g.t0 = m
	g.w = move_toward(g.w, 1.0 if n % 100 > 0 else 0.0, dt * 5.5)
	return {"k": g.k, "t": (m - g.t0) * 0.001, "w": g.w} if g.w > 0.0 and g.k else {}

## les autres joueurs à dessiner
func autres(S: Dictionary) -> Array:
	if not a_plusieurs(): return []
	if S.has("pls") and S.get("lieu", "") != "planque": return S.pls.filter(func(p): return not is_same(p, S.pl))
	return amis.values().filter(func(a): return a.has("x") and a.lieu == Carte.lieu)

# ───── l'hôte envoie
const MOBILES := ["pls", "crew", "ot", "pol", "deh"]
const MUETS := {"x": 1, "y": 1, "z": 1, "yaw": 1, "mv": 1, "hit": 1, "pit": 1, "w": 1, "cd": 1, "tt": 1, "vt": 1, "vx": 1, "vz": 1, "adv": 1, "nb": 1, "tir": 1, "sw": 1, "wt": 1, "eng": 1, "tr": 1, "lib": 1, "passe": 1, "go": 1, "but": 1, "dk": 1, "tg": 1, "regen": 1, "pt": 1, "bb": 1}
const TUS := {"pl": 1, "opt": 1, "q": 1, "pid": 1, "t": 1, "reb": 1, "libT": 1, "porteT": 1, "rip": 1}
func brancher(s) -> void: s.net.connect(_net)
func _net(n: String, d: Variant, p: Variant) -> void:
	if role != "hote": return
	var x = _leger(d); var tout := n in ["masque", "fin", "dlg", "siege", "coffre_l", "porte_l", "caisse"]
	for k in amis: if amis[k].pret and (p == null or p.i == amis[k].i): amis[k].q.append([n, x]); _vite = _vite or tout or p != null
static func _leger(d: Variant) -> Variant:   # un personnage entier n'a pas besoin de voyager : ses coordonnées suffisent
	if not d is Dictionary: return d
	if d.has("hp") or d.has("cash"): return _coupe(d)
	var r := {}; for k in d: r[k] = _leger(d[k])
	return r
static func _coupe(d: Dictionary) -> Dictionary:
	var r := {}; for k in ["id", "i", "n", "x", "y", "z", "yaw", "st", "t", "k", "job", "an"]: if d.has(k): r[k] = d[k]
	return r
func _hote(dt: float) -> void:
	for p in amis: if amis[p].pret and amis[p].has("but"): var q := _joueur(amis[p].i); if q and not q.pris: _glisse(q, amis[p].but, dt)
	_tm += dt; _tf += dt; _plein += dt
	if _tf >= 0.05: _tf = 0; _flux()
	if _tm >= 0.12 or _vite and _tm >= 0.03: _tm = 0; _vite = false; _maj()
func _flux() -> void:
	var S: Dictionary = jeu.S; var tout := _plein > 1.0; if tout: _plein = 0
	var A := PackedFloat32Array()
	for g in MOBILES.size():
		var L: Array = S.get(MOBILES[g], [])
		for n in L.size():
			var e: Dictionary = L[n]; if e.get("st", "") in ["parti", "distance"]: continue
			var id: int = e.i if g == 0 else (n if g == 1 else int(e.id)); var v := [snappedf(e.x, 0.01), snappedf(e.y, 0.01), snappedf(e.z, 0.01), snappedf(e.yaw, 0.01), snappedf(e.mv, 0.1), snappedf(e.get("hit", 0.0), 0.1) if g else snappedf(e.pit, 0.02)]; var c := g * 100000 + id; var h := hash(v)
			if not tout and _pos.get(c) == h: continue
			_pos[c] = h; A.append(c); for z in v: A.append(z)
	for p in amis: if amis[p].pret: flux.rpc_id(p, S.t, A)
static func _propre(e: Dictionary, mobile: bool) -> Dictionary:
	var r := {}; for c in e: if not (mobile and MUETS.has(c)): var v = e[c]; r[c] = snappedf(v, 0.01) if v is float else v
	return r
func _maj() -> void:
	var S: Dictionary = jeu.S; var D := {}; var L := {}
	for k in S:
		if TUS.has(k): continue
		var v = S[k]
		if v is Array and v.size() and v[0] is Dictionary:
			var mob: bool = k in MOBILES; var par_id: bool = v[0].has("id"); var a = _der.get(k); if not a is Dictionary or not a.has("ids"): a = {"ids": [], "h": {}}
			var ids := []; var ch := {}; var h := {}
			for n in v.size():
				var e: Dictionary = v[n]; var id = e.id if par_id else n; ids.append(id); var c := _propre(e, mob); h[id] = c.hash()
				if a.h.get(id) != h[id]:
					if mob and not a.h.has(id): for z in ["x", "y", "z", "yaw", "mv"]: c[z] = e[z]
					ch[id] = c
			var neuf: bool = ids != a.ids; if neuf or ch: L[k] = [ids if neuf else null, ch]
			_der[k] = {"ids": ids, "h": h}
		else:
			var x := hash(v); if _der.get(k) is int and _der[k] == x: continue
			_der[k] = x; D[k] = v
	for p in amis: var a: Dictionary = amis[p]; if a.pret and (D or L or a.q): maj.rpc_id(p, S.t, D, L, a.q); a.q = []

# ───── l'invité recopie
const MIENS := {"x": 1, "y": 1, "z": 1, "yaw": 1, "mv": 1, "crouch": 1, "arme": 1, "k": 1, "pit": 1, "vise": 1, "work": 1, "ge": 1, "an": 1, "tal": 1}
func _miroir() -> bool: return role == "invite" and _sim() and jeu.s.miroir
@rpc("authority", "unreliable_ordered", "call_remote", 2) func flux(t: float, A: PackedFloat32Array) -> void:
	if not _miroir(): return
	jeu.S.t = lerpf(jeu.S.t, t, 0.3) if absf(jeu.S.t - t) < 0.5 else t; var k := 0
	while k + 6 < A.size(): _vise[int(A[k])] = [A[k + 1], A[k + 2], A[k + 3], A[k + 4], A[k + 5], A[k + 6]]; k += 7
@rpc("authority", "reliable") func maj(t: float, D: Dictionary, L: Dictionary, ev: Array) -> void:
	if not _miroir(): return
	var S: Dictionary = jeu.S; if absf(S.t - t) > 0.5: S.t = t
	for k in D:
		S[k] = D[k]; if k == "portes": for g in S.portes: Carte.porte(g, S.portes[g])
	for k in L:
		var q: Array = L[k]; var ch: Dictionary = q[1]; var a: Array = S[k] if S.get(k) is Array else []; var par := {}; var id_: bool = a.size() > 0 and a[0] is Dictionary and a[0].has("id")
		for n in a.size(): if a[n] is Dictionary: par[a[n].id if id_ else n] = a[n]
		for id in ch:
			var c: Dictionary = ch[id]
			if k == "pls" and par.has(id) and is_same(par[id], S.pl):
				var p: Dictionary = par[id]; for z in c: if z == "conso": p.conso.merge(c.conso, true)
				elif not MIENS.has(z): p[z] = c[z]
			elif par.has(id): par[id].merge(c, true)
			else: par[id] = c
		if q[0] != null: S[k] = q[0].map(func(id): return par[id])
	for e in ev: _joue(e[0], e[1])
func _joue(n: String, d: Variant) -> void:
	if n == "tirj": tirs[int(d.i)] = 0.0
	jeu.s.evt.emit(n, d)
func suivre(dt: float) -> void:   # une image chez l'invité : tout glisse vers la dernière position connue
	var S: Dictionary = jeu.S; S.t += dt; if S.fin != null: S.tFin += dt
	for g in MOBILES.size():
		var L: Array = S.get(MOBILES[g], [])
		for n in L.size():
			var e: Dictionary = L[n]; if g == 0 and is_same(e, S.pl): continue
			if not e.has("mv"): e.mv = 0.0
			if g and not e.has("hit"): e.hit = 0.0
			var b = _vise.get(g * 100000 + (int(e.i) if g == 0 else (n if g == 1 else int(e.id)))); if b == null: continue
			_glisse(e, b, dt); e.mv = b[4]
			if g: e.hit = maxf(b[5], 0.0); b[5] = maxf(0.0, b[5] - dt)
			else: e.pit = b[5]
	for f in S.get("fum", []): f.t -= dt

# ───── les gestes : chez soi si on est l'hôte (ou seul), sinon demandés à l'hôte
const GESTES := ["faire", "masquer", "crier", "lacher", "fumiger", "appeler", "brouiller", "choisir", "poste", "regime", "rappeler", "choisir_sortie", "priorite"]
func agir(s, n: String, a: Array = []) -> Variant:
	if not s.miroir: return s.callv(n, a)
	geste.rpc_id(1, n, a); return null
@rpc("any_peer", "reliable") func geste(n: String, a: Array) -> void:
	var p := multiplayer.get_remote_sender_id(); if role != "hote" or not amis.has(p) or not _sim() or not n in GESTES: return
	var s = jeu.s; var q := _joueur(amis[p].i); if q.is_empty() or q.pris or jeu.S.fin != null: return
	if n == "faire": s.demander_geste(q, str(a[0]))
	elif n == "masquer": s.avec(q, func(): if s.masquable(): s.masquer(false))
	else:
		var r = s.avec(q, func(): return s.callv(n, a))
		if n == "crier": aux_autres("voix", {"x": q.x, "y": q.y + 1.6, "z": q.z}, q.i); amis[p].q.append_array([["info", {"txt": jeu.obeissent(r), "cl": ""}]] if r else [])
		elif n in ["fumiger", "brouiller"] and not r: amis[p].q.append(["non", null])
	_vite = true
func aux_autres(n: String, d: Variant, i: int) -> void:   # à tout le monde sauf au joueur n° i
	if i != 0: jeu.s.evt.emit(n, d)
	for p in amis: if amis[p].i != i and amis[p].pret: amis[p].q.append([n, d])
	_vite = true
## un coup de feu : le tireur a déjà calculé où il touche
func coup(k: String, pts: Array, touches: Array, discret: bool) -> void:
	if role == "invite": feu.rpc_id(1, k, pts, touches, discret)
	elif role == "hote" and _sim(): aux_autres("tirj", {"i": 0, "k": k, "p": pts}, 0)
@rpc("any_peer", "reliable") func feu(k: String, pts: Array, touches: Array, discret: bool) -> void:
	var p := multiplayer.get_remote_sender_id(); if role != "hote" or not amis.has(p) or not _sim(): return
	var q := _joueur(amis[p].i); var s = jeu.s; if q.is_empty() or q.down > 0 or jeu.S.fin != null or not Donnees.ARMES.has(k): return
	tirs[q.i] = 0.0; aux_autres("tirj", {"i": q.i, "k": k, "p": pts.slice(0, 4)}, q.i)
	s.avec(q, func():
		for t in touches.slice(0, 12):
			for e in (jeu.S.pol if t[0] == "p" else (jeu.S.get("deh", []) if t[0] == "d" else jeu.S.ot)): if int(e.id) == int(t[1]): if not e.st in ["parti", "mort", "hors"]: s.touche(t[0], e, clampf(t[2], 0, 200), t[3], str(t[4]) if t.size() > 4 else "")
		for z in pts.slice(0, 12): if z is Vector3 and z.z > 22 and q.z < 21: s.vers_dehors(z); break
		if discret: s.feutre()
		else: s.bruit())

# ───── la fin : le butin est partagé en parts égales entre ceux qui sont sortis
func partager(res: Dictionary) -> Dictionary:
	if role != "hote" or jeu.S.pls.size() < 2: return res
	if not res.has("part"): res.part = Campagne.part()   # la même part de l’équipe pour chacun
	var S: Dictionary = jeu.S; var L: Array = S.pls.filter(func(p): return not p.pris); if not res.ok: L = []
	var tot: float = res.cash; for k in res.objets: tot += res.objets[k] * Campagne.cote(k)
	var R := {}; for p in L: R[p.i] = {"v": 0.0, "o": {}}
	var ob := []; for k in res.objets: for z in int(res.objets[k]): ob.append(k)
	ob.sort_custom(func(a, b): return Campagne.OBJ[a].v > Campagne.OBJ[b].v)
	for k in ob:
		var b: Dictionary = R[L[0].i]; for i in R: if R[i].v < b.v: b = R[i]
		b.v += Campagne.cote(k); b.o[k] = int(b.o.get(k, 0)) + 1
	var moi_ := {}
	for p in S.pls:
		var r: Dictionary = res.duplicate(true)
		if p.i: r.pris = []; r.ami = true
		if res.ok:
			if R.has(p.i): r.cash = maxf(0.0, roundf(tot / L.size() - R[p.i].v)); r.objets = R[p.i].o; r.notes = ["Butin total : %s, partagé en %s." % [Campagne.eur(tot), ["un", "deux", "trois"][L.size() - 1]]] + r.notes
			else: r.ok = false; r.arrete = false; r.cash = 0.0; r.objets = {}; r.why = "Tu as été arrêté. Les autres sont partis avec le butin."
		if p.i == 0: moi_ = r
		else: for a in amis: if amis[a].i == p.i: ta_part.rpc_id(a, r)
	return moi_
@rpc("authority", "reliable") func ta_part(r: Dictionary) -> void: bilan = r

# ───── trouver les parties de la maison, sans rien taper
func _annonces(dt: float) -> void:
	if _ecoute and role == "hote":
		while _ecoute.get_available_packet_count() > 0:
			var m := _ecoute.get_packet().get_string_from_utf8(); if m != "DERNIERACTE?": continue
			_ecoute.set_dest_address(_ecoute.get_packet_ip(), _ecoute.get_packet_port()); _ecoute.put_packet(var_to_bytes({"da": VERSION, "n": Reglages.pseudo().left(16), "nj": nb(), "lieu": ou.get("lieu", "planque")}))
	if not _cherche: return
	_ch -= dt
	if _ch <= 0:
		_ch = 1.0; var V := {"255.255.255.255": 1, "127.0.0.1": 1}; for a in adresses(): V[a.get_basename() + ".255"] = 1
		for a in V: _cherche.set_dest_address(a, PORTD); _cherche.put_packet("DERNIERACTE?".to_utf8_buffer())
		for a in parties.keys(): if Time.get_ticks_msec() - parties[a].t > 4000: parties.erase(a); trouvees.emit()
	while _cherche.get_available_packet_count() > 0:
		var d = bytes_to_var(_cherche.get_packet()); var ip := _cherche.get_packet_ip(); if not d is Dictionary or not d.has("da"): continue
		if ip == "127.0.0.1" and parties.size() > 0: continue
		var neuf: bool = not parties.has(ip) or parties[ip].nj != d.nj; parties[ip] = {"v": int(d.da), "n": str(d.n), "nj": int(d.nj), "lieu": str(d.lieu), "t": Time.get_ticks_msec()}; if neuf: trouvees.emit()
@rpc("any_peer", "reliable") func essai_sac() -> void: if Campagne.essai and _sim(): jeu.S.sacs.append({"id": jeu.s._id(), "v": 1.0, "x": 2.0, "y": 0.0, "z": 10.0})   # outils/essai_coop.gd seulement
