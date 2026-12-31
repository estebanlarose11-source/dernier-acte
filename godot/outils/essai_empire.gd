extends Node
## L'économie sans image : --empire. Vérifie les règles une par une, puis joue 30 jours.
var n := 0; var ko := 0
func v(x: bool, t: String) -> void: n += 1; if not x: ko += 1; print("ESSAI RATÉ : ", t)
func _ready() -> void:
	Campagne.essai = true; Campagne.C = Campagne.neuve(); Campagne.C.niv.coffre = 4; Campagne.C.xp = 1500.0; seed(7); var E := Empire; var V := E.V(); Campagne.C.argent = 60000.0
	E.melanger(V.drogue, "herbe", 1000, 0.8); E.melanger(V.drogue, "herbe", 1000, 0.6); v(absf(V.drogue.herbe.pur - 0.7) < 0.001 and V.drogue.herbe.g == 2000, "mélange des lots"); v(E.couper("herbe", 1.25) and absf(V.drogue.herbe.pur - 0.56) < 0.001 and V.drogue.herbe.g == 2500, "coupe"); v(not E.couper("herbe", 1.5), "réserve pleine")
	v(E.recruter("peupliers"), "équipe"); v(not E.recruter("sud"), "coin tenu par une bande"); E.ravitailler("peupliers", "herbe", 400, V.drogue); var a: float = V.points.peupliers.clients
	E.avancer(8.0); v(V.points.peupliers.caisse > 100, "vente continue"); v(E.ramasser("peupliers") > 100 and V.points.peupliers.caisse == 0, "ramassage"); E.avancer(60.0); v(V.points.peupliers.vide > 3 and V.points.peupliers.clients < 0.9, "rupture : les clients partent")
	for i in 2: Campagne.C.argent = 90000.0; E.recruter("peupliers")
	E.ravitailler("peupliers", "herbe", 900, V.drogue); var s0: float = Campagne.C.argent; E.avancer(30.0); v(V.points.peupliers.equipe == 3, "chef de coin")
	Campagne.C.argent = 90000.0; v(E.acheter_commerce("c_salon"), "achat commerce"); for i in 2: Salaries.creer("t%d" % i, "c_salon", 0.3, false)
	var dep := E.deposer("c_salon", 99999); v(dep == E.plafond("c_salon"), "plafond de blanchiment"); var p0: float = V.propre; E.avancer(24.0); v(V.propre > p0 + 800, "blanchiment"); v(V.commerces.c_salon.sale < dep, "réserve vidée")
	seed(12); E.contact("neon"); E.melanger(V.clubs.neon.stock, "cocaine", 100, 0.8); V.heure = 22.5; E.avancer(4.0); v(V.clubs.neon.caisse > 500, "club la nuit"); var c0: float = V.clubs.neon.caisse; V.heure = 10.0; E.avancer(4.0); v(V.clubs.neon.caisse == c0, "club fermé le jour")
	V.jour = 5; V.heure = 23.5; v(E.techno().ouvert, "techno le vendredi soir"); V.jour = 6; V.heure = 3.0; v(E.techno().ouvert, "techno après minuit"); V.jour = 3; v(not E.techno().ouvert, "pas de techno en semaine")
	E.melanger(V.drogue, "cocaine", 300, 0.85); var x := E.offre_cartel("cocaine", 300); v(E.charger_convoi("cocaine", 300) and not V.drogue.has("cocaine"), "convoi chargé"); v(E.finir_convoi(true) == x and x > 6000, "convoi payé")
	Campagne.C.argent = 100.0; v(E.amende(3) < 1000, "amende légère"); E.melanger(V.sac, "herbe", 50, 0.5); E.saisir(); v(Campagne.C.argent == 100.0 and V.sac.is_empty(), "saisie : il reste de quoi repartir")
	V.luxe = 900000.0; V.propre = 50000.0; V.fisc = 90.0; for i in 12: E._fisc()
	v(V.propre < 50000, "contrôle fiscal"); for i in 6: V.jour += 1; E.pression("PRIMEUR", 1.0)
	v(V.rackets.PRIMEUR.pct > 0, "racket")
	# trente jours avec un seul coin d'herbe tenu sérieusement
	Campagne.C = Campagne.neuve(); Campagne.C.niv.coffre = 3; Campagne.C.xp = 500.0; V = E.V(); Campagne.C.argent = 4000.0; E.recruter("peupliers"); var L := []
	for j in 30: for k in 2: E.melanger(V.points.peupliers.stock, "herbe", 160, 0.6); Campagne.C.argent -= 160 * 3.0; E.avancer(12.0); E.ramasser("peupliers"); if j % 5 == 4 and k == 1: L.append(int(Campagne.C.argent))
	print("BILAN trente jours, un coin d’herbe : ", L); v(L[-1] > L[0], "un coin tenu rapporte"); print("OK économie : %d vérifications, %d ratées" % [n, ko]); get_tree().quit()
