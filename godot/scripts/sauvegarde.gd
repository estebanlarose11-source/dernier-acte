extends Node
## Les parties enregistrées. Deux emplacements qui ne se touchent jamais :
##   solo : campagne.dat, ta carrière à toi ;
##   gang : gang.dat, la campagne entre amis, gardée par l'hôte = {meta, gangState, playersState, journal}.
## Chez un ami, ce qui est à moi est gardé dans gang_moi.dat, et la campagne de l'hôte est recopiée dans gang_copie.dat :
## si l'hôte n'est pas là, un autre peut la reprendre. Avant tout remplacement, l'ancien fichier part dans copies/ avec la date.
const VERSION := 1
const GARDEES := 12
const A_MOI := ["xp", "ville", "perso", "hote_n"]     # ce qui appartient au gang, jamais à un invité
var dos := "user://"
var slot := "solo"
var gang := {}             # la campagne chargée (hôte)
var sale := false          # il reste quelque chose à envoyer à l'hôte ou aux amis
var _t := 0.0

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; Empire.nouvelle.connect(func(t: String, x: String, _g): noter(t + " : " + x)); Progression.palier_gagne.connect(func(n: int): noter("Le gang passe au palier %d, « %s »" % [n + 1, Progression.titre(n)]))
	if Campagne.essai: return
	var d = sauver("campagne.dat", "solo", solo_juste); if d == null: return   # jamais de copie d'un fichier abîmé
	if repris: Campagne.C = Campagne.reprendre(d)
	copier("campagne.dat", "solo")

# ───── lire et écrire sans jamais abîmer un fichier
func ecrire(n: String, d: Variant) -> bool:   # d'abord à côté, puis on remplace : une coupure de courant ne perd rien
	var f := FileAccess.open(dos + n + ".tmp", FileAccess.WRITE); if f == null: return false
	var bien := f.store_var(d); f.flush(); bien = bien and f.get_error() == OK; f.close()
	if not bien: DirAccess.remove_absolute(dos + n + ".tmp"); return false   # disque plein : l'ancien fichier reste
	return DirAccess.rename_absolute(dos + n + ".tmp", dos + n) == OK
## un fichier abîmé (PC éteint en pleine écriture, disque malade) : la plus récente de ses copies qui se lit encore ; l'abîmé est mis de côté
func sauver(n: String, nom: String, juge: Callable) -> Variant:
	if not FileAccess.file_exists(dos + n): return null
	var d = lire(n); if juge.call(d): return d
	var L := Array(DirAccess.get_files_at(dos + "copies")).filter(func(z): return z.begins_with(nom + "_")); L.sort(); L.reverse()
	for c in L:
		d = lire("copies/" + c)
		if juge.call(d): DirAccess.rename_absolute(dos + n, dos + n + ".abime"); ecrire(n, d); repris = c; return d
	DirAccess.rename_absolute(dos + n, dos + n + ".abime"); return null
var repris := ""   # la copie qui vient de servir, pour le dire au joueur
static func solo_juste(d: Variant) -> bool: return d is Dictionary and d.get("v", 0) == 1
func lire(n: String) -> Variant:
	if not FileAccess.file_exists(dos + n): return null
	var f := FileAccess.open(dos + n, FileAccess.READ); return f.get_var() if f and f.get_length() > 4 else null
func copier(n: String, nom: String) -> String:   # une copie datée ; on garde les dernières
	if not FileAccess.file_exists(dos + n): return ""
	DirAccess.make_dir_recursive_absolute(dos + "copies"); var h := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_"); var c := "copies/%s_%s.dat" % [nom, h]; DirAccess.copy_absolute(dos + n, dos + c)
	var L := Array(DirAccess.get_files_at(dos + "copies")).filter(func(z): return z.begins_with(nom + "_")); L.sort()
	while L.size() > GARDEES: DirAccess.remove_absolute(dos + "copies/" + L.pop_front())
	return c
static func juste(d: Variant) -> bool: return d is Dictionary and d.get("meta") is Dictionary and int(d.meta.get("version", 0)) in range(1, VERSION + 1) and d.get("gangState") is Dictionary and d.gangState.get("v", 0) == 1 and d.get("playersState") is Dictionary
static func date(t: float) -> String: var d := Time.get_datetime_dict_from_unix_time(int(t + Time.get_time_zone_from_system().bias * 60)); return "%02d/%02d à %d h %02d" % [d.day, d.month, d.hour, d.minute]

# ───── changer d'emplacement
func moi() -> String:   # l'identifiant de ce PC, tiré au sort une fois
	if Reglages.v.id == "": Reglages.v.id = "%08x%08x" % [randi(), randi()]; if not Campagne.essai: Reglages.garder()
	return Reglages.v.id
func en_gang() -> Variant: return sauver("gang.dat", "gang", juste)
func copie() -> Variant: var d = lire("gang_copie.dat"); return d if juste(d) else null
## ouvrir la campagne du gang chez l'hôte : "suite", "neuve", "solo" (départ avec une copie de sa carrière) ou "copie" (reprendre celle d'un ami absent)
func ouvrir_gang(quoi := "suite") -> void:
	garder(); var d = en_gang()
	if quoi == "copie" and copie() != null: copier("gang.dat", "gang"); d = copie()
	if quoi == "solo": copier("gang.dat", "gang"); d = _neuf(Campagne.C.duplicate(true))
	elif quoi == "neuve" or d == null: copier("gang.dat", "gang"); d = _neuf(Campagne.neuve()); d.gangState.prologue = 1
	else: copier("gang.dat", "gang")
	slot = "gang"; gang = d; Campagne.C = Campagne.reprendre(d.gangState); gang.gangState = Campagne.C; gang.meta.hostId = moi(); gang.meta.host = Reglages.pseudo(); noter("%s ouvre la partie" % Reglages.pseudo()); garder()
func _neuf(c: Dictionary) -> Dictionary: return {"meta": {"version": VERSION, "id": "%08x" % randi(), "updatedAt": Time.get_unix_time_from_system(), "hostId": moi(), "host": Reglages.pseudo(), "n": 0}, "gangState": c, "playersState": {}, "journal": []}
## chez un ami : ma part à moi, la plus récente entre ce que l'hôte a gardé et ce que j'ai ici
func entrer_chez(id: String, chez_lui: Variant) -> void:
	garder(); var ici = lire("gang_moi.dat"); var d: Dictionary = {}; if ici is Dictionary and ici.get("id", "") == id and ici.get("etat") is Dictionary: d = ici
	if chez_lui is Dictionary and chez_lui.get("etat") is Dictionary and float(chez_lui.get("t", 0)) > float(d.get("t", 0)): d = chez_lui
	slot = "invite"; gang = {"meta": {"id": id}}; Campagne.C = Campagne.reprendre(d.etat) if d and d.etat.get("v", 0) == 1 else Campagne.neuve(); if Campagne.C.prologue == 0: Campagne.C.prologue = 1
	garder()
func revenir_solo() -> void:   # la carrière solo est exactement comme on l'avait laissée
	if slot == "solo": return
	garder(); if slot == "gang": exporter(false)
	slot = "solo"; gang = {}; Campagne.C = Campagne.neuve(); var d = sauver("campagne.dat", "solo", solo_juste) if not Campagne.essai or dos != "user://" else null; if d != null: Campagne.C = Campagne.reprendre(d)
	Campagne.change.emit()
func ma_part() -> Dictionary:
	var c := Campagne.C.duplicate(true); for k in A_MOI: c.erase(k)
	return {"etat": c, "t": Time.get_unix_time_from_system()}
func garder() -> void:
	if Campagne.essai and dos == "user://": return
	match slot:
		"solo": ecrire("campagne.dat", Campagne.C)
		"gang": gang.gangState = Campagne.C; gang.meta.updatedAt = Time.get_unix_time_from_system(); gang.meta.n = int(gang.meta.get("n", 0)) + 1; ecrire("gang.dat", gang); sale = true
		"invite": var d := ma_part(); d.id = gang.meta.id; ecrire("gang_moi.dat", d); sale = true
func _process(dt: float) -> void:
	_t -= dt; if _t > 0 or not sale: return
	if Reseau.role == "invite" and slot == "invite": sale = false; _t = 4.0; Reseau.mon_etat.rpc_id(1, ma_part())
	elif Reseau.role == "hote" and slot == "gang" and Reseau.amis: sale = false; _t = 30.0; Reseau.donner_copie()
## l'hôte range la part d'un ami sous son pseudo ; un même ami la retrouve à sa prochaine visite
func part_de(n: String) -> Variant: return gang.playersState.get(Progression.cle(n)) if slot == "gang" else null
func ranger(n: String, d: Dictionary) -> void:
	if slot != "gang" or not d.get("etat") is Dictionary or var_to_bytes(d).size() > 400000: return
	gang.playersState[Progression.cle(n)] = d
func recevoir(d: Variant) -> void:   # chez un ami : la campagne de l'hôte, gardée au cas où
	if not juste(d): return
	var v = copie(); if v != null and v.meta.id == d.meta.id and float(v.meta.updatedAt) >= float(d.meta.updatedAt): return
	if v != null and v.meta.id != d.meta.id: copier("gang_copie.dat", "recue")
	ecrire("gang_copie.dat", d)
func copie_plus_recente() -> bool: var a = copie(); var b = en_gang(); return a != null and (b == null or a.meta.id != b.meta.id or float(a.meta.updatedAt) > float(b.meta.updatedAt) + 5)

# ───── le fichier à partager
func fichier() -> String:
	var d := OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS); return (d + "/Breakout" if dos == "user://" and d != "" else ProjectSettings.globalize_path(dos + "partage")) + "/campagne_du_gang.json"
func exporter(dit := true) -> String:   # dans Documents/Breakout, lisible par un ami
	var d: Variant = gang if slot == "gang" else en_gang(); if d == null: return ""
	var p := fichier().get_base_dir(); DirAccess.make_dir_recursive_absolute(p)
	var f := FileAccess.open(fichier(), FileAccess.WRITE); if f == null: return ""
	f.store_string(JSON.stringify(JSON.from_native(d), "\t")); f.close(); if dit: noter("Campagne copiée dans le dossier partagé")
	return fichier()
## renvoie "" si c'est fait, sinon pourquoi. Sans forcer, une campagne plus ancienne que la tienne est refusée.
func importer(p: String, forcer := false) -> String:
	var t := FileAccess.get_file_as_string(p); if t == "" or t.length() > 20000000: return "Fichier illisible."
	var d = JSON.to_native(JSON.parse_string(t)) if t.begins_with("{") else null; if not juste(d): return "Ce n’est pas une campagne de Breakout, ou elle vient d’une version plus récente du jeu."
	var ici = en_gang(); if ici != null and not forcer and ici.meta.id == d.meta.id and float(ici.meta.updatedAt) > float(d.meta.updatedAt): return "Ta campagne est plus récente (%s) que ce fichier (%s)." % [date(ici.meta.updatedAt), date(d.meta.updatedAt)]
	copier("gang.dat", "gang"); return "" if ecrire("gang.dat", d) else "Impossible d’écrire le fichier."

# ───── le journal du gang, avec la vraie date
func noter(t: String) -> void:
	if slot != "gang" or gang.is_empty(): return
	gang.journal.push_front([Time.get_unix_time_from_system(), t]); if gang.journal.size() > 120: gang.journal.resize(120)
func dernier(n := 6) -> Array:   # à l'écran titre : [date, texte, gang ?], sans ouvrir la campagne
	var d = en_gang(); if d != null and d.get("journal", []): return d.journal.slice(0, n).map(func(q): return [date(q[0]), q[1], true])
	var V = Campagne.C.get("ville", {}); if not V is Dictionary or not V.get("journal", []): return []
	return V.journal.slice(0, n).map(func(q): return ["%s, %d h" % [Empire.jour_nom(q[0]), int(q[1])], "%s : %s" % [q[2], q[3]], false])
func journal(n := 8) -> Array:   # [[date, texte]…]
	var J: Array = gang.get("journal", []) if slot == "gang" else []
	if J: return J.slice(0, n).map(func(q): return [date(q[0]), q[1]])
	return Empire.V().journal.slice(0, n).map(func(q): return ["%s, %d h" % [Empire.jour_nom(q[0]), int(q[1])], "%s : %s" % [q[2], q[3]]])
