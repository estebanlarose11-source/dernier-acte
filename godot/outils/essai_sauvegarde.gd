extends Node
## Les sauvegardes, sans image : --sauvegarde. Tout se passe dans un dossier à part, les vraies parties ne sont pas touchées.
var bon := 0
var rate := 0
func v(o: bool, t: String) -> void:
	if o: bon += 1
	else: rate += 1
	print("OK   " if o else "ESSAI RATÉ : ", t)
func vider(d: String) -> void:
	for f in DirAccess.get_files_at(d): DirAccess.remove_absolute(d + "/" + f)
	for f in DirAccess.get_directories_at(d): vider(d + "/" + f); DirAccess.remove_absolute(d + "/" + f)
func _ready() -> void:
	Campagne.essai = true; var S := Sauvegarde; S.dos = "user://essai_sauv/"; DirAccess.make_dir_recursive_absolute(S.dos); vider("user://essai_sauv"); S.slot = "solo"; S.gang = {}; Reglages.v.pseudo = "Patron"
	Campagne.C = Campagne.neuve(); Campagne.C.argent = 777.0; Campagne.garder(); v(S.lire("campagne.dat").argent == 777.0, "carrière solo écrite")
	S.ouvrir_gang("neuve"); v(S.slot == "gang" and Campagne.C.argent == 300, "campagne du gang neuve, à part"); Campagne.C.argent = 5000.0; Campagne.C.xp = 600.0; Empire.dire("Essai", "un mot", "or"); Campagne.garder()
	v(S.lire("campagne.dat").argent == 777.0, "la carrière solo n’a pas bougé"); v(S.juste(S.lire("gang.dat")) and S.lire("gang.dat").gangState.argent == 5000.0, "campagne du gang écrite"); v(S.journal(9).any(func(q): return "un mot" in q[1]), "journal daté")
	S.ranger("Alba", {"etat": {"v": 1, "argent": 42.0}, "t": 5.0}); v(S.part_de("alba").etat.argent == 42.0, "la part d’Alba, retrouvée par son pseudo"); Campagne.garder(); var id: String = S.gang.meta.id; var ancien := var_to_bytes(S.gang)
	S.revenir_solo(); v(S.slot == "solo" and Campagne.C.argent == 777.0, "retour en solo, comme avant"); v(FileAccess.file_exists(S.dos + "partage/campagne_du_gang.json"), "fichier à partager")
	S.ouvrir_gang(); v(Campagne.C.argent == 5000.0 and S.gang.meta.id == id, "suite de la campagne"); v(DirAccess.get_files_at(S.dos + "copies").size() >= 1, "copie de secours avant d’ouvrir"); Campagne.C.argent = 9000.0; OS.delay_msec(20); S.revenir_solo()
	var p: String = S.dos + "partage/campagne_du_gang.json"; var vieux := FileAccess.open(S.dos + "vieux.json", FileAccess.WRITE); vieux.store_string(JSON.stringify(JSON.from_native(bytes_to_var(ancien)))); vieux.close()
	v(S.importer(S.dos + "vieux.json") != "", "un fichier plus ancien est refusé"); v(S.importer(S.dos + "vieux.json", true) == "" and S.en_gang().gangState.argent == 5000.0, "sauf si on insiste"); v(S.importer(p) == "" and S.en_gang().gangState.argent == 9000.0, "un fichier plus récent est pris"); v(S.importer(S.dos + "gang.dat") != "", "n’importe quoi est refusé")
	# chez un ami
	S.entrer_chez(id, {"etat": {"v": 1, "argent": 42.0}, "t": Time.get_unix_time_from_system() + 5}); v(S.slot == "invite" and Campagne.C.argent == 42.0, "chez un ami : ma part gardée par l’hôte"); Campagne.C.argent = 60.0; Campagne.garder(); v(not S.lire("gang_moi.dat").etat.has("xp"), "je n’emporte pas ce qui est au gang")
	S.recevoir(bytes_to_var(ancien)); v(S.copie() != null, "copie de la campagne de l’hôte"); var n: Dictionary = bytes_to_var(ancien); n.meta.updatedAt = 1.0; n.gangState.argent = 1.0; S.recevoir(n); v(S.copie().gangState.argent == 5000.0, "une copie plus ancienne ne remplace rien"); S.revenir_solo(); v(Campagne.C.argent == 777.0, "et ma carrière solo est intacte")
	S.entrer_chez(id, {"etat": {"v": 1, "argent": 42.0}, "t": 3.0}); v(Campagne.C.argent == 60.0, "ma part la plus récente gagne"); S.revenir_solo(); DirAccess.remove_absolute(S.dos + "gang.dat"); v(S.copie_plus_recente(), "l’ami peut reprendre la campagne"); S.ouvrir_gang("copie"); v(Campagne.C.argent == 5000.0 and S.gang.meta.host == "Patron", "campagne reprise"); S.revenir_solo()
	var f := FileAccess.open(S.dos + "gang.dat", FileAccess.WRITE); f.store_string("abîmé"); f.close(); var rr = S.en_gang(); v(S.juste(rr) and S.repris != "" and S.juste(S.lire("gang.dat")) and FileAccess.file_exists(S.dos + "gang.dat.abime"), "un fichier abîmé : la dernière bonne copie est reprise")
	for c in DirAccess.get_files_at(S.dos + "copies"): if c.begins_with("gang"): DirAccess.remove_absolute(S.dos + "copies/" + c)
	f = FileAccess.open(S.dos + "gang.dat", FileAccess.WRITE); f.store_string("abîmé"); f.close(); v(S.en_gang() == null and not FileAccess.file_exists(S.dos + "gang.dat"), "abîmé et sans copie : écarté sans planter")
	Campagne.C.argent = 321.0; S.slot = "solo"; Campagne.garder(); S.copier("campagne.dat", "solo"); var tr := FileAccess.get_file_as_bytes(S.dos + "campagne.dat"); f = FileAccess.open(S.dos + "campagne.dat", FileAccess.WRITE); f.store_buffer(tr.slice(0, tr.size() / 2)); f.close(); var so = S.sauver("campagne.dat", "solo", S.solo_juste); v(so != null and so.argent == 321.0, "carrière solo coupée en deux : reprise depuis la copie")
	for i in 16: S.copier("campagne.dat", "x%02d" % i)
	vider("user://essai_sauv"); print("BILAN sauvegarde : %d bons, %d ratés" % [bon, rate]); get_tree().quit(1 if rate else 0)
