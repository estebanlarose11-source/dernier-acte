class_name Passage extends Node
## Jouer chacun chez soi : les deux PC se trouvent grâce à un code, puis se parlent directement, sans rien régler sur les box.
## 1. chacun demande à un serveur public (STUN) comment il est vu d'Internet ; 2. ils s'échangent ces adresses, chiffrées avec le code, par des
## boîtes aux lettres publiques (MQTT) ; 3. ils s'envoient des petits paquets en même temps : chaque box croit que c'est une réponse et laisse passer.
## Rien d'autre ne passe par ces serveurs. Rien n'est demandé tant qu'on n'ouvre ni ne rejoint une partie.
const STUN := [["stun.l.google.com", 19302], ["stun.cloudflare.com", 3478], ["stun1.l.google.com", 19302]]
const BOITES := [["broker.hivemq.com", 1883], ["broker.emqx.io", 1883], ["test.mosquitto.org", 1883]]
const LETTRES := 8
const MAGIE := 0x2112A442
const TOC := "\u0001\u0001DERNIERACTE"     # le jeu ne lit pas ces paquets-là : ils ne servent qu'à ouvrir le passage
signal pret(ok: bool)
signal suivi(t: String)
signal joint(ip: String, port: int, d_ici: int)
signal rate(why: String)
var code := ""
var mode := ""             # "", "hote", "invite"
var cle := PackedByteArray()
var sceau := PackedByteArray()
var sujet := ""
var moi := ""
var adr := []              # mes adresses [ip, port]
var L := []                # les boîtes aux lettres
var toc := {}              # hôte : invité -> {a: [[ip, port]…], t}
var envoi := Callable()    # comment envoyer un paquet brut par le port du jeu
var _udp: PacketPeerUDP
var _t := 0.0
var _tg := 0.0
var _gen := 0              # change à chaque départ : une attente d'avant s'arrête d'elle-même
var _stuns := []           # adresses déjà traduites
var _hote := []            # invité : les adresses de l'hôte
static func serveurs(defaut: Array, k: String) -> Array:   # essais : --stun=ip:port,… --boites=ip:port,…
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % k): return Array(a.get_slice("=", 1).split(",")).map(func(z): return [z.get_slice(":", 0), int(z.get_slice(":", 1))])
	return defaut

# ───── le code et le chiffre
static func nouveau_code() -> String:
	var r := ""; for b in Crypto.new().generate_random_bytes(LETTRES): r += "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"[b & 31]
	return r
static func net(c: String) -> String: return c.to_upper().replace(" ", "").replace("-", "").replace("O", "Q").replace("0", "Q").replace("1", "L").replace("I", "L")
static func joli(c: String) -> String: return c.left(4) + " " + c.substr(4) if c.length() == LETTRES else c
static func est_code(c: String) -> bool:
	c = net(c); if c.length() != LETTRES: return false
	for z in c: if not z in "ABCDEFGHJKLMNPQRSTUVWXYZ23456789": return false
	return true
static func _sha(b: PackedByteArray) -> PackedByteArray: var h := HashingContext.new(); h.start(HashingContext.HASH_SHA256); h.update(b); return h.finish()
func _clefs(c: String) -> void:
	code = net(c); var k := ("dernier acte " + code).to_utf8_buffer(); for i in 12000: k = _sha(k)   # long à deviner, instantané à calculer
	cle = _sha(k + "a".to_utf8_buffer()); sceau = _sha(k + "b".to_utf8_buffer()); sujet = "dernieracte/2/" + _sha(k + "c".to_utf8_buffer()).hex_encode().left(24)
func fermer_pli(d: Dictionary) -> PackedByteArray:
	var b := JSON.stringify(d).to_utf8_buffer(); var n := 16 - b.size() % 16; for i in n: b.append(n)
	var iv := Crypto.new().generate_random_bytes(16); var a := AESContext.new(); a.start(AESContext.MODE_CBC_ENCRYPT, cle, iv); var c := iv + a.update(b); a.finish(); return c + Crypto.new().hmac_digest(HashingContext.HASH_SHA256, sceau, c)
func ouvrir_pli(b: PackedByteArray) -> Dictionary:   # {} si ce n'est pas un ami
	if b.size() < 64 or b.size() > 4096 or b.size() % 16: return {}
	var c := b.slice(0, b.size() - 32); if not Crypto.new().constant_time_compare(Crypto.new().hmac_digest(HashingContext.HASH_SHA256, sceau, c), b.slice(b.size() - 32)): return {}
	var a := AESContext.new(); a.start(AESContext.MODE_CBC_DECRYPT, cle, c.slice(0, 16)); var x := a.update(c.slice(16)); a.finish(); var n := x[x.size() - 1]; if n < 1 or n > 16: return {}
	var d = JSON.parse_string(x.slice(0, x.size() - n).get_string_from_utf8()); return d if d is Dictionary else {}
static func propres(A: Variant) -> Array:   # des adresses reçues : seulement ce qui en est vraiment
	var r := []; if not A is Array: return r
	for q in A.slice(0, 20): if q is Array and q.size() == 2 and q[0] is String and q[0].is_valid_ip_address() and q[1] is float and q[1] > 1023 and q[1] < 65536: r.append([q[0], int(q[1])])
	return r

# ───── « comment me vois-tu ? »
static func question() -> PackedByteArray: var b := PackedByteArray([0, 1, 0, 0, 0x21, 0x12, 0xA4, 0x42]); b.append_array(Crypto.new().generate_random_bytes(12)); return b
static func reponse(b: PackedByteArray) -> Array:   # [ip, port] ou []
	if b.size() < 20 or b[0] != 1 or b[1] != 1 or b[4] != 0x21 or b[5] != 0x12: return []
	var i := 20
	while i + 4 <= b.size():
		var t := b[i] << 8 | b[i + 1]; var n := b[i + 2] << 8 | b[i + 3]; if i + 4 + n > b.size(): return []
		if t in [0x20, 1] and n >= 8 and b[i + 5] == 1:
			var x := 0x2112 if t == 0x20 else 0; var m := [0x21, 0x12, 0xA4, 0x42] if t == 0x20 else [0, 0, 0, 0]
			return ["%d.%d.%d.%d" % [b[i + 8] ^ m[0], b[i + 9] ^ m[1], b[i + 10] ^ m[2], b[i + 11] ^ m[3]], (b[i + 6] << 8 | b[i + 7]) ^ x]
		i += 4 + n + (4 - n % 4) % 4
	return []
func _traduire(noms: Array, g: int, t := 3.0) -> Array:   # noms -> [ip, port], sans bloquer l'image
	var ids := noms.map(func(q): return -1 if q[0].is_valid_ip_address() else IP.resolve_hostname_queue_item(q[0], IP.TYPE_IPV4)); var fin := Time.get_ticks_msec() + int(t * 1000)
	while g == _gen and Time.get_ticks_msec() < fin and ids.any(func(i): return i >= 0 and IP.get_resolve_item_status(i) == IP.RESOLVER_STATUS_WAITING): await get_tree().process_frame
	var r := []
	for i in noms.size():
		var a: String = noms[i][0] if ids[i] < 0 else (IP.get_resolve_item_address(ids[i]) if IP.get_resolve_item_status(ids[i]) == IP.RESOLVER_STATUS_DONE else ""); if ids[i] >= 0: IP.erase_resolve_item(ids[i])
		if a.is_valid_ip_address(): r.append([a, noms[i][1]])
	return r
## toutes les façons de me joindre par ce port : chez moi, en direct (IPv6), et vu d'Internet
func _adresses(u: PacketPeerUDP, port: int, g: int) -> Array:
	var r := []; var n6 := 0; for a in Reseau.adresses().slice(0, 4): r.append([a, port])
	for a: String in IP.get_local_addresses(): if ":" in a and a[0] in ["2", "3"] and a.count(":") > 2 and n6 < 4: n6 += 1; r.append([a.get_slice("%", 0), port])
	_stuns = await _traduire(serveurs(STUN, "stun"), g); var vus := {}; var t0 := Time.get_ticks_msec(); var der := -999
	while g == _gen and _stuns and Time.get_ticks_msec() - t0 < 2500 and vus.size() < mini(2, _stuns.size()):
		if Time.get_ticks_msec() - der > 400: der = Time.get_ticks_msec(); for q in _stuns: u.set_dest_address(q[0], q[1]); u.put_packet(question())
		while u.get_available_packet_count(): var b := u.get_packet(); var x := reponse(b); if x: vus["%s:%d" % [u.get_packet_ip(), u.get_packet_port()]] = x
		await get_tree().process_frame
	var P := vus.values(); internet = not P.is_empty()
	for x in P: if not x in r: r.append(x)
	if P.size() > 1 and P[0][1] != P[1][1]:   # box capricieuse : un port différent pour chacun. On devine les suivants.
		var e: int = P[1][1] - P[0][1]; e = clampi(e, -8, 8); if e: for k in range(1, 7): r.append([P[1][0], clampi(P[1][1] + e * k, 1024, 65535)])
	return r
var internet := false
var muet := 0.0           # depuis combien de temps aucune boîte aux lettres ne répond

# ───── ouvrir, rejoindre, arrêter
func arreter() -> void:
	_gen += 1; mode = ""; code = ""; adr = []; toc = {}; _hote = []; muet = 0.0; internet = false
	for b in L: if b.s.get_status() == StreamPeerTCP.STATUS_CONNECTED: b.s.put_data(PackedByteArray([0xE0, 0])); b.s.disconnect_from_host()
	L = []; if _udp: _udp.close(); _udp = null
func ouvrir(port: int) -> void:   # hôte. Le port du jeu doit être libre : il est rendu avant le signal « pret »
	arreter(); mode = "hote"; var g := _gen; _clefs(nouveau_code()); var u := PacketPeerUDP.new(); var ok := false
	for i in 20:
		if u.bind(port) == OK: ok = true; break
		await get_tree().process_frame
	if ok: adr = await _adresses(u, port, g)
	u.close(); if g != _gen: return
	pret.emit(internet or adr.any(func(a): return ":" in a[0])); _boites()
func rejoindre(c: String) -> void:
	arreter(); mode = "invite"; var g := _gen; suivi.emit("Je cherche la partie…"); await get_tree().process_frame
	if g != _gen: return
	_clefs(c); moi = Crypto.new().generate_random_bytes(6).hex_encode(); _udp = PacketPeerUDP.new(); if _udp.bind(0) != OK: arreter(); rate.emit("Impossible d’ouvrir le réseau sur ce PC."); return
	_boites(); adr = await _adresses(_udp, _udp.get_local_port(), g); if g != _gen: return
	var t0 := Time.get_ticks_msec(); var der := -9999; var vu := false
	while Time.get_ticks_msec() - t0 < 20000:
		await get_tree().process_frame
		if g != _gen: return
		if Time.get_ticks_msec() - der > (1500 if _hote.is_empty() else 3000): der = Time.get_ticks_msec(); _poster("/h", {"q": "salut", "de": moi, "a": adr})
		if _hote.is_empty(): continue
		if not vu: vu = true; t0 = Time.get_ticks_msec() - 11000; suivi.emit("Partie trouvée. Je relie vos deux PC…")   # encore 9 s
		if Time.get_ticks_msec() - _tocT > 200: _tocT = Time.get_ticks_msec(); for q in _hote: _udp.set_dest_address(q[0], q[1]); _udp.put_packet(TOC.to_utf8_buffer())
		while _udp.get_available_packet_count():
			if _udp.get_packet() == TOC.to_utf8_buffer(): var ip := _udp.get_packet_ip(); var po := _udp.get_packet_port(); var ici := _udp.get_local_port(); arreter(); joint.emit(ip, po, ici); return
	var repondu: bool = not _hote.is_empty(); var bal := L.any(func(b): return b.ok); var ici := _udp.get_local_port(); var pub: Array = _hote.filter(func(q): return not ":" in q[0] and Reseau.joignable(q[0])); arreter()
	if repondu and pub: suivi.emit("Dernier essai…"); joint.emit(pub[0][0], pub[0][1], ici)   # une box plus souple laisse parfois entrer tout droit
	elif repondu: rate.emit("La partie est trouvée, mais vos box refusent de se parler. Inversez : celui qui rejoignait ouvre la partie.")
	else: rate.emit("Aucune partie avec ce code. Vérifie-le, et que l’hôte a toujours sa partie ouverte." if bal else "Pas d’accès à Internet, ou il est bloqué sur ce réseau.")
var _tocT := 0

# ───── les boîtes aux lettres (MQTT 3.1.1, le strict nécessaire)
func _boites() -> void:
	var g := _gen
	for q in serveurs(BOITES, "boites"): _boite(q, g)
func _boite(q: Array, g: int) -> void:
	var a := await _traduire([q], g, 5.0); if g != _gen or a.is_empty(): return
	var s := StreamPeerTCP.new(); if s.connect_to_host(a[0][0], a[0][1]) != OK: return
	L.append({"s": s, "q": q, "etat": 0, "ok": false, "tampon": PackedByteArray(), "t": 0.0, "age": 0.0})
static func _mot(t: String) -> PackedByteArray: var b := t.to_utf8_buffer(); return PackedByteArray([b.size() >> 8, b.size() & 255]) + b
static func _paquet(tete: int, corps: PackedByteArray) -> PackedByteArray:
	var r := PackedByteArray([tete]); var n := corps.size()
	while true:
		var o := n & 127; n >>= 7; r.append(o | (128 if n else 0)); if n == 0: break
	return r + corps
func _poster(ou: String, d: Dictionary) -> void:
	var p := _paquet(0x30, _mot(sujet + ou) + fermer_pli(d)); for b in L: if b.ok: b.s.put_data(p)
func _relever(b: Dictionary, dt: float) -> bool:   # faux : cette boîte est morte
	b.s.poll(); b.t += dt; b.age += dt; var st: int = b.s.get_status(); if st == StreamPeerTCP.STATUS_CONNECTING: return b.age < 10
	if st != StreamPeerTCP.STATUS_CONNECTED: return false
	if b.etat == 0: b.etat = 1; b.s.set_no_delay(true); b.s.put_data(_paquet(0x10, _mot("MQTT") + PackedByteArray([4, 2, 0, 60]) + _mot("da" + Crypto.new().generate_random_bytes(8).hex_encode())))
	if b.t > 25.0: b.t = 0.0; b.s.put_data(PackedByteArray([0xC0, 0]))
	var n: int = b.s.get_available_bytes(); if n > 0: var z: Array = b.s.get_data(n); b.tampon.append_array(z[1])
	if b.tampon.size() > 100000: return false
	while b.tampon.size() >= 2:
		var i := 1; var lg := 0; var dec := 0; var fini := false
		while i < b.tampon.size() and i < 5:
			var o: int = b.tampon[i]; lg |= (o & 127) << dec; dec += 7; i += 1
			if o < 128: fini = true; break
		if not fini or b.tampon.size() < i + lg: break
		var tete: int = b.tampon[0]; var c: PackedByteArray = b.tampon.slice(i, i + lg); b.tampon = b.tampon.slice(i + lg)
		match tete >> 4:
			2:
				if c.size() < 2 or c[1] != 0: return false
				b.s.put_data(_paquet(0x82, PackedByteArray([0, 1]) + _mot(sujet + ("/h" if mode == "hote" else "/i")) + PackedByteArray([0])))
			9: b.ok = true
			3: if c.size() > 2: var m := c[0] << 8 | c[1]; var x := 2 + m + (2 if tete & 6 else 0); if x < c.size(): _recu(ouvrir_pli(c.slice(x)))
	return true
func _recu(d: Dictionary) -> void:
	if mode == "hote" and d.get("q") == "salut" and d.get("de") is String and d.de.length() < 20:
		if not toc.has(d.de) and toc.size() >= 6: return
		toc[d.de] = {"a": propres(d.get("a")), "t": 14.0}; _poster("/i", {"q": "ici", "a": adr + extra, "pour": d.de})
	elif mode == "invite" and d.get("q") == "ici" and d.get("pour") == moi: _hote = propres(d.get("a"))
var extra := []            # l'adresse ouverte par la box elle-même, quand elle a bien voulu
func en_ligne() -> bool: return L.any(func(b): return b.ok)
func _process(dt: float) -> void:
	if mode == "": return
	muet = 0.0 if en_ligne() else muet + dt
	for i in range(L.size() - 1, -1, -1): if not _relever(L[i], dt): var q: Array = L[i].q; L.remove_at(i); if mode == "hote": _revenir(q, _gen)
	if mode != "hote" or not envoi.is_valid(): return
	_t -= dt; _tg -= dt
	if _tg <= 0: _tg = 12.0; for q in _stuns: envoi.call(q[0], q[1], question())   # garde la porte ouverte
	if _t > 0: return
	_t = 0.2
	for k in toc.keys():
		toc[k].t -= 0.2; for q in toc[k].a: envoi.call(q[0], q[1], TOC.to_utf8_buffer())
		if toc[k].t <= 0: toc.erase(k)
func _revenir(q: Array, g: int) -> void: await get_tree().create_timer(6.0, true).timeout; if g == _gen: _boite(q, g)
