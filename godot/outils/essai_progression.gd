extends Node
## Le gang et les spécialités, sans image : --progression. Chaque ligne du tableau du propriétaire est vérifiée.
var n := 0; var ko := 0
func v(x: bool, t: String, d = "") -> void:
	n += 1
	if not x: ko += 1; print("ESSAI RATÉ : ", t, " ", d)
func neuf(x := 0.0) -> Dictionary: Campagne.C = Campagne.neuve(); Campagne.C.xp = x; Campagne.C.argent = 5e6; Campagne.C.niv.coffre = Campagne.AM.coffre.lv.size() - 1; return Empire.V()
func _ready() -> void:
	var P := Progression; var E := Empire; Campagne.essai = true; Reglages.v.pseudo = "Hôte"; seed(3); neuf()
	for q in [[0, 0], [499, 0], [500, 1], [1500, 2], [3499, 2], [3500, 3], [7000, 4], [99999, 4]]: v(P.palier_de(q[0]) == q[1], "palier à %d" % q[0], P.palier_de(q[0]))
	for q in [[0, 1], [150, 2], [400, 3], [800, 4], [1500, 5]]: v(P.niveau_de(q[0]) == q[1] and (q[0] == 0 or P.niveau_de(q[0] - 1) == q[1] - 1), "spécialité à %d" % q[0])
	# les gains demandés
	for q in [["detail", 10, 25], ["livraison", 10, 25], ["club", 40, 80], ["techno", 40, 80], ["maison", 30, 60], ["recette", 50, 50], ["blanchiment", 60, 60], ["taule", 15, 15]]: v(P.SOURCES[q[0]][0] == q[1] and P.SOURCES[q[0]][1] == q[2], "gain " + q[0])
	v(P.braquage(0, 0, false) == 30 and P.braquage(0, 3, false) == 60 and P.braquage(3, 0, false) == 200 and P.braquage(4, 3, false) == 500, "gain des braquages")
	var a := P.gain("club", "", 1.0); v(a == 80 and Campagne.C.xp == 80, "gain ajouté au gang", a); v(P.points("trafic") == P.SOURCES.club[3], "et à la spécialité"); v(P.points("braquage") == 0, "branches indépendantes")
	# palier 1 : rien de tout ça
	neuf(); v(not E.recruter("peupliers"), "pas d’équipe au palier 1"); v(not E.contact("neon"), "pas de club"); v(E.acheter_commerce("c_lavage") and E.deposer("c_lavage", 1000) == 0.0, "acheter une entreprise : l’argent suffit ; y passer de l’argent sale : pas encore"); Campagne.C.stock = {"montre": 2}; v(Campagne.vendre("montres").n == 0, "le receleur ne répond pas"); Campagne.C.cible = "bijouterie"; v(Campagne.manque().begins_with("Palier 4"), "bijouterie fermée", Campagne.manque())
	E.melanger(Campagne.C.ville.sac, "herbe", 20, 0.6); v(E.vente("herbe", Campagne.C.ville.sac, 0.4).ok, "vente au détail possible dès le début")
	# l'argent seul décide des tenues et des armes
	for k in Campagne.ARSENAL: v(k in Campagne.C.armes or Campagne.acheter(k), "arme sans niveau : " + k)
	for q in [["tenue", Tenues.TENUES], ["masque", Tenues.MASQUES]]: for k in q[1]: v(Campagne.habiller(q[0], k), "tenue sans niveau : " + k)
	# palier 2, 3, 4, 5
	neuf(500); v(E.recruter("peupliers") and not E.recruter("acacias"), "un seul point au palier 2"); v(E.contact("neon"), "club au palier 2"); Campagne.C.stock = {"montre": 2}; v(Campagne.vendre("montres").n == 2, "receleur au palier 2"); v(E.bloque_blanchir() != "", "pas encore d’argent sale dans les entreprises")
	var V := E.V(); V.points.peupliers.caisse = 900.0; V.points.peupliers.passe = E.temps() - 30; E._point("peupliers"); v(V.points.peupliers.caisse >= 900, "pas de livraison automatique au palier 2")
	V = neuf(1500); for k in ["halles"]: V.points[k].bande = 10.0
	v(E.recruter("peupliers") and E.recruter("acacias") and E.recruter("halles") and not E.recruter("affaires"), "trois points au palier 3"); v(E.bloque_blanchir() == "", "l’argent sale peut y passer au palier 3"); v(P.acces("techno") and P.acces("garagiste") and not P.acces("hacker"), "techno et garagiste")
	var ok := 0; for i in 60: V.points.peupliers.caisse = 900.0; V.points.peupliers.passe = E.temps() - 30; var x: float = Campagne.C.argent; E._livraison("peupliers"); ok += int(Campagne.C.argent > x)
	v(ok > 45 and ok < 61, "recette livrée toute seule, petit risque", ok)
	neuf(3500); v(E.acheter_commerce("c_lavage") and E.acheter_commerce("c_salon") and E.acheter_commerce("c_comptoir"), "trois entreprises"); Campagne.C.cible = "bijouterie"; Campagne.C.equipe.perceur = "ferraille"; v(Campagne.manque() == "", "bijouterie ouverte", Campagne.manque()); v(Campagne.options().hack, "hackeuse"); v(E.regler_coupe("peupliers", 0.5), "réglage de la coupe")
	var h4 := E.honoraires(); Campagne.C.xp = 3499.0; v(absf(h4 / E.honoraires() - 0.8) < 0.01, "avocat 20 % moins cher")
	V = neuf(7000); for k in E.POINTS: V.points[k].bande = 0.0; v(E.recruter(k), "points illimités : " + k)
	for k in ["c_lavage", "c_salon", "c_comptoir", "c_auto"]: v(E.acheter_commerce(k), "entreprise : " + k)
	v(E.plafond("c_lavage") == E.COMMERCES.c_lavage.max * 1.5, "blanchiment au maximum"); V.heure = 20.5; E.avancer(1.0); v(V.vip != null, "contrat VIP"); E.melanger(V.sac, V.vip.d, 200, 0.95); var xv: float = Campagne.C.xp; v(E.livrer_vip(V.sac).ok and Campagne.C.xp > xv, "contrat livré")
	# un cycle de blanchiment ; pas de gain pour trois sous
	V = neuf(1500); E.acheter_commerce("c_lavage"); Campagne.C.xp = 1500.0; E.deposer("c_lavage", 4000); E.avancer(72.0); v(Campagne.C.xp >= 1560 and Campagne.C.xp <= 1620, "cycle de blanchiment", Campagne.C.xp)
	V = neuf(500); V.points.peupliers.caisse = 3.0; E.ramasser("peupliers"); v(Campagne.C.xp == 500, "trois euros ne comptent pas"); V.points.peupliers.caisse = 400.0; E.ramasser("peupliers"); v(Campagne.C.xp == 550, "recette ramassée")
	# les spécialités, joueur par joueur
	V = neuf(500); var ami := {"i": 1, "n": "Alba"}; V.roles["alba"] = []; P.perso("trafic", 1500, ami); P.perso("braquage", 1500, ami); P.perso("conduite", 1500, ami)
	v(P.niveau("trafic", ami) == 5 and P.niveau("trafic") == 1, "chacun ses niveaux"); v(Campagne.C.perso.has("alba") and Campagne.C.perso.alba.n == "Alba", "rangés par pseudo", Campagne.C.perso.keys())
	v(P.duree_drogue(ami) == 0.85 and P.duree_drogue() < 1.0, "découpe 15 % plus rapide"); v(P.duree_serrure(ami) == 0.85 and P.bruit(ami) < 1 and P.sac(ami) == 1.15 and P.alarme([{}, ami]) == 5.0 and P.alarme([]) == 0.0, "bonus braquage"); v(P.fuite(ami) == 0.8 and P.livreur(ami) == 1.1, "bonus conduite")
	var x1: float = E.vente("herbe", {"herbe": {"g": 10.0, "pur": 0.7}}, 0.4, 1.0, 10).prix; var x2: float = E.vente("herbe", {"herbe": {"g": 10.0, "pur": 0.7}}, 0.4, 1.0, 10, ami).prix; v(absf(x2 / x1 - 1.1) < 0.01, "+10 % de marge", [x1, x2])
	E.melanger(V.drogue, "herbe", 100, 0.8); E.couper("herbe", 1.5, ami); v(absf(V.drogue.herbe.g - 160) < 0.1, "+20 % à la coupe", V.drogue.herbe.g)
	V.points.peupliers.equipe = 1; V.points.acacias.equipe = 1; V.points.peupliers.par = "alba"; V.points.peupliers.clients = 0.9; V.points.acacias.clients = 0.9; for i in 10: E._point("peupliers"); E._point("acacias")
	v(absf((0.9 - V.points.peupliers.clients) / (0.9 - V.points.acacias.clients) - 0.8) < 0.01, "rupture 20 % plus lente")
	# l'hôte change de pseudo : ses niveaux le suivent ; la sauvegarde garde tout
	P.perso("trafic", 200); Reglages.v.pseudo = "Patron"; v(P.niveau("trafic") == 2 and Campagne.C.perso.has("patron") and not Campagne.C.perso.has("hôte"), "changement de pseudo", Campagne.C.perso.keys()); var d: Dictionary = bytes_to_var(var_to_bytes(Campagne.C)); d = Campagne.reprendre(d); v(d.perso.alba.trafic >= 1500 and d.xp == Campagne.C.xp, "sauvegarde relue")
	# anciennes parties : aucun lieu perdu
	for r in 10: var o := Campagne.neuve(); o.erase("perso"); o.xp = float(Campagne.ANCIENS[r]); o.casses = r; var z := Campagne.reprendre(o); v(Campagne.rang_de(z.xp) >= Campagne.DEVIENT[r], "ancienne partie rang %d" % r, z.xp)
	# chez un ami : je lis chez lui, je n'écris rien
	neuf(); Reseau.role = "invite"; Reseau.moi_i = 1; P.recu = {"xp": 3600.0, "perso": {"alba": {"n": "Alba", "trafic": 500.0}}, "moi": "alba"}; v(P.palier() == 3 and P.niveau("trafic") == 3 and P.niveau("trafic", {"i": 0, "n": "Patron"}) == 1, "chez un ami : son gang, ma fiche"); P.gain("club"); v(Campagne.C.xp == 0, "un invité ne touche pas à sa propre sauvegarde"); Reseau.fermer()
	# les codes
	for ip in ["192.168.1.20", "192.168.0.254", "10.0.0.7", "172.20.13.99", "25.4.200.1"]: var c := Reseau.coder(ip); v(Reseau.decoder(c.to_lower()) == ip and c.length() == (4 if ip.begins_with("192") else 7), "code " + ip, c); print("CODE ", ip, " ", c)
	v(Reseau.joignable("82.64.12.9") and not Reseau.joignable("100.72.3.4") and not Reseau.joignable("10.1.2.3") and not Reseau.joignable("192.168.1.1") and not Reseau.joignable("") and not Reseau.joignable("172.20.1.1"), "à distance : seules les vraies adresses ouvrent le passage")
	Reglages.v.internet = false; Reseau.ouvrir("neuve"); Reseau.ouvrir_loin(); v(Reseau.loin.etat == "cherche", "la demande part"); var tl := Time.get_ticks_msec(); while Reseau.loin.etat == "cherche" and Time.get_ticks_msec() - tl < 20000: await get_tree().process_frame
	v(Reseau.loin.etat == "rate" and Reseau.loin.mot != "", "sans Internet, un message clair : " + Reseau.loin.mot); Reseau.fermer(); v(Reseau.loin.etat == "", "refermé")
	var bon := 0; var c0 := Reseau.coder("192.168.1.20"); for i in 4: for z in Reseau.ABC: if z != c0[i]: var f := c0; f[i] = z; bon += int(Reseau.decoder(f) != "")
	print("BILAN fautes de frappe acceptées : %d sur 124" % bon); v(bon < 25, "fautes de frappe repérées", bon)
	# la soirée et les passerelles
	V = neuf(1500); E.stat("ventes", 900, ami); E.stat("choc", 80); E.stat("choc", 60); E.stat("prison", 3, ami); var de := E.debrief(); v(de.size() == 3 and de[0][1] == "Alba" and de[2][2].begins_with("80"), "débrief", de); E.recruter("peupliers"); var b := E.briefing(); v(b.manque.any(func(t): return "rupture" in t), "briefing", b); V.heure = 14.0; v(E.dormir() == 7.0 and V.heure == 21.0, "dormir jusqu’au soir"); v(E.dormir() == 11.0 and V.heure == 8.0 and V.jour == 2, "dormir jusqu’au matin", [V.heure, V.jour])
	E.badge(); v(Campagne.options().badge, "badge pour le prochain coup"); E.contact_club(); v(E.acheter_fourn(400) and V.drogue.cocaine.g == 150 and E.fourn_reste() == 0, "fournisseur du club"); v(E.tuyau("Doc") != "" and V.tuyaux.size() == 1, "tuyau de prison")
	print("OK progression : %d vérifications, %d ratées" % [n, ko]); get_tree().quit(1 if ko else 0)
