class_name JeuVille extends Node3D
## Jouer dehors : marcher, conduire, voler, cambrioler, vendre, sortir en boîte, se faire prendre.
## Les règles sont dans Empire, Progression et Taule ; la rue dans Vie ; les pages dans MenuVille ; l'écran dans HudVille ; la prison dans Detenu.
signal voyage(lieu: String, mode: String, x: Dictionary)
const JOUR := 2880.0            # secondes pour une journée de 24 h
const POCHES := 600.0           # doses qu'on peut porter sur soi
var ville: Ville
var dehors: Dehors
var vie: Vie
var j = Pieton.new()
var armes: ArmesVille
var hud: HudVille
var fourgon: Fourgon
var bagarre: Bagarre
var causeur: Causeur
var sorties: Sorties
var conso: Conso
var livreur: Livreur
var nuit: Nuit                  # boîtes et fêtes
var emb: Embarque              # monter et descendre pour de vrai
var portiere: Portiere          # tirer depuis une voiture
var gangs: Gangs                # les bandes rivales et le cartel
var engins: Engins               # avions, bus, tracteurs… (engins.gd)
var traque: Traque               # la fuite après un casse, les barrages
var defis: Defis               # courses et défis entre amis
var antenne: Antenne           # la radio, la télé, la radio de la police, ta réputation
var meteo: Meteo               # le temps qu'il fait
var aventure: Aventure         # les missions du mode histoire
var ciel: Ciel                   # les hélicoptères
var complice: Complice           # les gestes, donner, l’évasion
var rues: Trottoir              # les rencontres de la nuit
var recit: Recit                 # l’histoire, dans la rue
var jetons: Jetons              # le casino
var parcours: Parcours          # jouer au golf
var crise: Crise                # l’alerte en cours : hommes, gestes, appel de l’adjoint
var meneur: Meneur              # l'activité choisie : repères, préparations, votes
var nature: Nature              # la chasse, la pêche, les endroits cachés de la campagne
var montee: Montee              # les montées chronométrées
var antre: Antre                # les dessous de la planque et les garages
var secours: Secours             # commissariat, hôpital, caserne
var arene: Arene                 # la Fosse, sous le casino
var soir: Soir                   # l’étage du casino et Le Rubis
var ouvrage: Ouvrage             # l’usine et le coin de travail
var foyer: Foyer                # chez toi : les logements du gang
var coop: VilleReseau            # les amis dans la rue
var passe := -1                  # l'ami qui conduit, quand on est son passager
var a_terre := false             # à terre, un ami peut encore venir
var menu: MenuVille
var sons := Sons.new()
var signaux: Signaux            # incendies et police au loin
var aero: Aeroport               # l’aéroport, au bout du pont
var gare: Aerogare               # ses voyageurs, ses vols
var geole: Geole                # la prison vue de dehors
var camA := Camera3D.new()
var monde: WorldEnvironment
var auto: Auto                  # la voiture conduite
var mienne: Auto                # une de tes voitures, sortie du garage
var mienne_i := -1
var piece: Piece                # l'intérieur où l'on est
var bat := {}                   # le bâtiment de cet intérieur
var detenu: Detenu
var etat := "pied"              # pied, auto, menu, noir
var avant_menu := "pied"
var V: Dictionary
var act = null                  # l'action sous la main
var tenu := 0.0
var relache := true
var robot := false              # essais et captures : pas de souris, pas de pause
var vite := 1.0                 # vitesse de l'horloge
var gps = null                  # repère choisi sur la carte
var guide := Guide.new(self)
var radio := 0
var disques := Disques.new()
func titre_(t: String) -> void: dire("♪  " + t, "aide")
const RADIOS := [["Radio éteinte", ""], ["Radio Valmère", "club"], ["Nuit Électrique", "techno"], ["Block 93, rap américain", "rap"], ["Le Port, jazz et soul", "planque"], ["Fréquence Rouge", "percee"]]
var _grille := {}               # carré de 40 m -> bâtiments
var _ta := 0.0
var _tg := 0.0
var _tv := 0.0
var camL := 0.0
var camP := 0.16
var _camD := 6.0
var _rot := 0.0                 # depuis quand la souris n'a pas bougé
# cambriolage
var bruit := 0.0
var alerte := -1.0              # secondes avant l'appel à la police
var dormeurs: Array = []
var bureaux := Bureaux.new(self)
var membres := Membres.new(self)   # le clubhouse du golf
var reveil := false
# la rue des affaires
var clients: Array = []
var figurants := {}             # nom -> [nœuds] : vendeurs, files d'attente
var _tc := 3.0
var basse := AudioStreamPlayer3D.new()

func _init(x := {}) -> void: _x = x
var _x := {}
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE; add_to_group("partie"); V = Empire.V(); add_child(sons); Avance.code(); Maison.charger()
	add_child(contact); add_child(bazar); for l in Grand.G: Grand.op(l)
	ville = Ville.new(); ville.heure = V.heure; ville.jour = int(V.jour); add_child(ville); dehors = Dehors.new(ville); ville.add_child(dehors); ville.add_child(Usure.new(ville)); geole = Geole.new(); geole.jv = self; ville.add_child(geole); aero = Aeroport.new(ville); aero.jv = self; ville.add_child(aero); gare = Aerogare.new(self, aero); add_child(gare); signaux = Signaux.new(self); add_child(signaux); secours = Secours.new(self); add_child(secours); vie = Vie.new(ville); add_child(vie); vie.contact = contact; vie.evt.connect(_evt); armes = ArmesVille.new(self); add_child(armes); add_child(bureaux); j.decor = armes; vie.decor = armes; fourgon = Fourgon.new(self); add_child(fourgon); causeur = Causeur.new(self); add_child(causeur); bagarre = Bagarre.new(self); add_child(bagarre); vie.bagarre = bagarre; vie.gare = gare; gangs = Gangs.new(self); add_child(gangs); vie.gangs = gangs; nuit = Nuit.new(self); add_child(nuit); emb = Embarque.new(self); add_child(emb); portiere = Portiere.new(self); add_child(portiere); sorties = Sorties.new(self); conso = Conso.new(self); add_child(conso); livreur = Livreur.new(self); add_child(livreur); add_child(sorties); vie.sorties = sorties; soir = Soir.new(self); add_child(soir); arene = Arene.new(self); add_child(arene); foyer = Foyer.new(self); add_child(foyer); ouvrage = Ouvrage.new(self); add_child(ouvrage); recit = Recit.new(self); add_child(recit); rues = Trottoir.new(self); add_child(rues); complice = Complice.new(self); add_child(complice); ciel = Ciel.new(self); add_child(ciel); meteo = Meteo.new(self); add_child(meteo); ville.bouscule.choc.connect(_mobilier); defis = Defis.new(self); add_child(defis); antenne = Antenne.new(self); add_child(antenne); aventure = Aventure.new(self); add_child(aventure); traque = Traque.new(self); add_child(traque); engins = Engins.new(self); add_child(engins); vie.oeil_ciel = ciel.voit; coop = VilleReseau.new(self); add_child(coop); antre = Antre.new(self); add_child(antre); jetons = Jetons.new(self); add_child(jetons); Reseau.rue = coop
	for w in ville.find_children("*", "WorldEnvironment", true, false): monde = w
	for o in ville.bats + ville.services + [ville.lieux.yacht]: var k := Vector2i(int(floor(o.porte.x / 40.0)), int(floor(o.porte.z / 40.0))); _grille.get_or_add(k, []).append(o)
	add_child(j); j.sol = _sol; Perso.terrain = _sol; j.tiers = Reglages.v.get("tiers_ville", true); habit(); j.bruit.connect(func(n): sons.jouer(n, null, -4.0)); j.pied.connect(func(c): sons.jouer("pas_beton" if piece == null or piece is Prison else "pas_marbre", null, 3 if c else -4))
	parcours = Parcours.new(self); add_child(parcours); nature = Nature.new(self); meneur = Meneur.new(self); add_child(meneur); crise = Crise.new(self); add_child(crise); vie.gibier = nature.gibier; montee = Montee.new(self); add_child(montee); add_child(camA); camA.far = 6500; camA.fov = 70; var c := CanvasLayer.new(); add_child(c); hud = HudVille.new(self); c.add_child(hud); menu = MenuVille.new(self); add_child(menu); add_child(nature)
	sons.cam = j.cam; Empire.nouvelle.connect(_nouvelle); Progression.palier_gagne.connect(func(n): hud.carte("Palier %d" % (n + 1), Progression.titre(n), ", ".join(Progression.PALIERS[n].ouvre)); sons.jouer("sting"))
	if AudioServer.get_bus_index("Mur") < 0: var n := AudioServer.bus_count; AudioServer.add_bus(); AudioServer.set_bus_name(n, "Mur"); AudioServer.set_bus_send(n, "Musique"); var f := AudioEffectLowPassFilter.new(); f.cutoff_hz = 210; AudioServer.add_bus_effect(n, f)
	basse.bus = "Mur"; basse.max_distance = 75; basse.unit_size = 16; add_child(basse)
	if DisplayServer.get_name() != "headless": Reglages.appliquer(ville.env, ville.soleil, get_viewport(), "ville")
	for n in V.rackets: if V.rackets[n].has("x"): for o in ville.bats: if o.nom == n: V.rackets[n].x = o.porte.x; V.rackets[n].z = o.porte.z; break      # la ville a pu changer de forme depuis
	vie.dens = 1.0; ville.regler_heure(V.heure); var p := place_de("planque" if Empire.abri() else Immo.chez()); if _x.get("ou", "") == "" and V.pos.size() == 4 and not ville.dans_un_mur(Vector3(V.pos[0], 0, V.pos[2])): p = [Vector3(V.pos[0], 0, V.pos[2]), V.pos[3]]
	if _x.get("ou", "") != "" and ville.lieux.has(_x.ou): p = place_de(_x.ou)
	if Reseau.a_plusieurs(): p = [p[0] + Vector3(cos(p[1]), 0, -sin(p[1])) * (Reseau.moi_i * 1.3), p[1]]   # chacun sa place sur le trottoir
	poser(p[0], p[1]); j.cam.make_current(); vie.fuite = Progression.fuite()
	if not V.prison: _ma_voiture()
	if V.prison: _entrer_taule()
	elif not robot: hud.carte(Empire.jour_nom().capitalize() + ", " + heure_txt(), ville.quartier(j.position.x, j.position.z), "")
	if _x.get("mot", "") != "": hud.info(_x.mot, "bad")
	aventure.reprendre()
	if _x.has("bilan"): ouvrir("bilan", _x.bilan)
	elif _x.has("fuite"): traque.partir(_x.fuite); capturer(true); return
	elif V.get("fuite") != null and not Reseau.a_plusieurs(): var bf: Dictionary = Traque.reprendre(V); if bf: ouvrir("bilan", bf)
	if _x.get("sortie", false): film = SortiePrison.new(self); add_child(film); return
	if _apres_carte != "" and not robot: hud.info(_apres_carte, "or")
	if Reseau.a_plusieurs() and not robot: get_tree().create_timer(2.0, false).timeout.connect(func(): if is_instance_valid(self): _depart())
	if not V.vu.has("rue"): V.vu.rue = 1; hud.conseil("Marche avec Z Q S D. E pour agir, F pour monter en voiture. T : ton téléphone. M : la carte.", 12.0)
	if not robot: capturer(true)
## ce qu'il y a de plus utile à faire, là, maintenant : [où l'on en est, quoi faire]
func objectif() -> Array: var o := _objectif(); o[1] = _chez(o[1]); return o
func _objectif() -> Array:
	if traque and traque.res: return traque.objectif()
	if aventure and aventure.objectif() and detenu == null: return aventure.objectif()
	if detenu == null and piece == null and vie.etoiles == 0 and crise and crise.objectif(): return crise.objectif()
	if detenu == null and piece == null and vie.etoiles == 0 and Operation.en_cours() and Operation.ligne(): return [Operation.titre(), Operation.etape().h]
	var ou := "Dans la rue" if auto == null else ("À moto" if auto.est_moto() else "Au volant")
	if detenu == null and auto and auto.vol:
		if vie.etoiles: return ["En vol", "Sème-les : vole bas, passe derrière les immeubles ou la montagne"]
		return ["En vol", ciel.ligne() if ciel.ligne() else ("Espace lève le nez, Maj le baisse, S réduit les gaz" if auto.vol.has("ailes") else "Espace pour monter, Maj pour descendre")]
	if detenu:
		var T := detenu.T; var P: Dictionary = T.P; ou = "En prison, encore %d jours" % P.reste
		if P.cachot > 0: return ["Au cachot", "Attends, ou appelle l’avocat"]
		if detenu.rixe.en_cours(): return ["Bagarre", "Finis vite, et éloigne-toi avant les surveillants"]
		if P.alerte > 0: return [ou, "Cache tes pochons avant la fouille"]
		if P.colis != null: return [ou, "Ton colis est arrivé : ramasse-le" if P.colis.la else "Ton colis est en route. Dors, ou fais-toi des amis"]
		if P.vrac: return [ou, "Pèse la marchandise à la table"]
		if P.doses: return [ou, "Emballe tes doses à la table"]
		if Taule.nb(P.poche) + Taule.nb(P.pochons) > 0: return [ou, "Vends tes pochons, de cellule en cellule ou dans la cour"]
		return [ou, "Commande un colis au téléphone, ou appelle l’avocat (%s)" % Campagne.eur(Empire.honoraires())]
	if piece == null and vie.etoiles == 0 and gare.objectif(): return [ou, gare.objectif()]
	if piece is Clubhouse: return membres.objectif()
	if piece is Locaux: return [piece.S.n, "Regarde sans te faire remarquer. Les portes au voyant rouge demandent un badge" if bureaux.ouvert else "Trouve un badge, passe les portes au voyant rouge, et ressors"]
	if piece is Maison: return ["Chez quelqu’un", "Remplis ton sac sans bruit et ressors par la porte"]
	if piece is Magasin and not piece.ferme: return [piece.nom, {"s_bar": "Un verre, une partie, ou un tuyau", "s_pharma": "Fais-toi soigner au comptoir", "s_market": "De quoi manger à la caisse", "s_mode": "Essaie tout ce que tu veux, tu paies à la fin"}[piece.k] + (". Dans les rayons, attends qu’on regarde ailleurs" if piece.k != "s_bar" else "")]
	if piece is Horlogerie: return [piece.nom, "Casse les vitrines, et sors avant la police" if piece.ferme or piece.peur else "Approche-toi d’une vitrine pour voir une montre de près"]
	if piece is Casino: return ["Le Casino du Lac", "Sors, vite !" if piece.peur else ("Prends des jetons à la caisse, à gauche de l’entrée" if jetons.C().jetons < 5 else "Machines à gauche, tables à droite, bar au fond. %s en jetons" % Campagne.eur(jetons.C().jetons))]
	if piece is Salle: return [piece.nom, "Force la caisse derrière le comptoir et sors" if piece.ferme else {"coiffeur": "Change de tête : on ne te reconnaîtra plus", "sport": "Paie ta séance à l’accueil, puis choisis un appareil"}.get(piece.type, "Commande au comptoir : bien manger rend plus endurant")]
	if piece is Logis: return [Immo.BIENS[piece.k].n, "Fais le tour. Le dossier est sur le meuble de l’entrée" if piece.visite else {"cache": "Mets ton stock à l’abri dans les rayonnages", "atelier": "Remplis la cache, puis coupe à la grande table"}.get(piece.role, "Dors, mange, change-toi : ici, personne ne te cherche")]
	if piece is Dessous: return ["Les dessous", "Aménage les salles, parle à tes hommes, assieds-toi à ton bureau"]
	if piece is Parking: return [Garages.nom(piece.k), "Mets une voiture sur le pont pour la transformer, ou prends le volant"]
	if piece is Fabrique: return ["L’usine", "Arrose, coupe, prépare des lots. Des employés le font sans toi : passe au bureau"]
	if piece is Accueil: return secours.objectif()
	if piece is Cage: return arene.objectif()
	if piece is Nocturne: return soir.objectif()
	if piece is Club: return nuit.objectif()
	if vie.etoiles: return ["Recherché", "Sème la police : disparais de sa vue et ne bouge plus" if not auto else "Sème la police : tourne aux carrefours, sors de sa vue"]
	if parcours.en_cours(): return ["Trou %d" % (parcours.n + 1), "Vise le drapeau et règle ta force"]
	if montee.en_cours(): return [Montee.E[montee.id].n, "Passe sous chaque portique, le plus vite possible"]
	var os := secours.objectif(); if os: return os
	var og := gangs.objectif(); if og: return [ou, og]
	if auto and auto.essence < 0.12: return [ou, "Presque plus d’essence : passe à la station"]
	if auto and auto.volee and auto != mienne and auto.modele != "logan": return [ou, "Revends cette %s à Mirko, au garage (%s)" % [Auto.CAT[auto.modele][0], Campagne.eur(prix_volee(auto))]]
	if V.fonds or fourgon.pleines(ici(), 30.0): return [ou, "Trouve la balise cachée dans les sacs" if V.balise and fourgon.balise <= 0 else "Rapporte les sacs du fourgon au QG"]
	if fourgon.a and fourgon.etat == "ouvert" and fourgon.sacs: return [ou, "Vide le fourgon et file"]
	if fourgon.a and vie.dist(fourgon.a.position) < 90: return [ou, "Un fourgon blindé. Suis-le de loin pour repérer ses arrêts" if V.fourgon.vus.size() < 3 else "Le fourgon : attaque-le à l’arrêt, bloque-le ou crève ses pneus"]
	if V.vip: return [ou, "Livre %s avant 5 h : %s" % [str(V.vip.qui).to_lower(), Campagne.eur(V.vip.prix)]]
	if poids() > sac_max() * 0.6: return [ou, "Ton sac est plein : rapporte le butin au QG"]
	for k in Empire.POINTS:
		var p: Dictionary = V.points[k]; if not p.equipe: continue
		var s: float = Empire.total(p.stock); if s < 40: return [ou, "Ravitaille %s (stock : %d doses)" % [Empire.POINTS[k].n, int(s)]]
		if p.caisse > 800: return [ou, "Va chercher la caisse de %s : %s" % [Empire.POINTS[k].n, Campagne.eur(p.caisse)]]
	if Empire.club_ouvert() and Empire.total(V.sac) >= 1 and (V.sac.has("cocaine") or V.sac.has("ecstasy")): return [ou, "Les boîtes sont ouvertes : le Néon attend ta marchandise"]
	if not Empire.abri():
		if Campagne.C.argent >= Empire.PLANQUE: return [ou, "Tu as de quoi : va acheter le QG (P sur la carte)"]
		if Campagne.C.stock.values().any(func(n): return n > 0): return [ou, "Téléphone (T) : revends ce que tu as rapporté"]
	if Empire.total(V.sac) >= 5: return [ou, "Vends au détail au coin des Halles : les clients viennent à toi"]
	if Progression.acces("equipe") and not Empire.POINTS.keys().any(func(k): return V.points[k].equipe): return [ou, "Engage un vendeur : le coin des Halles peut tourner sans toi"]
	if not Empire.abri(): return [ou, "Vole, revends, et mets de côté pour le QG : %s sur %s" % [Campagne.eur(Campagne.C.argent), Campagne.eur(Empire.PLANQUE)]]
	return [ou, "Cambriole une maison, vole une voiture, ou achète à Nadir pour revendre" if Progression.palier() == 0 else "Prépare un braquage au QG, ou ravitaille-toi à la campagne"]
func heure_txt() -> String: return "%d h %02d" % [int(V.heure), int(fmod(V.heure, 1.0) * 60)]
func capturer(o: bool) -> void: if not robot and DisplayServer.get_name() != "headless": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if o else Input.MOUSE_MODE_VISIBLE
## la tenue choisie dans la penderie se voit dans la rue
func habit() -> void:
	if V.prison and Allure.modele(): j.habiller(Allure.modele(), Allure.code()); return
	if V.prison: j.habiller("Male_Adult_17" if not Reglages.v.get("femme", false) else "Female_Adult_13", ""); return
	var t: String = Campagne.C.tenue if Campagne.C.tenue in Campagne.C.tenues else "rue"; if t == "rue" and V.look: j.habiller(V.look, Allure.code()); return
	var h := Tenues.de({"tenue": t, "masque": "cagoules", "g": 0}, Reseau.moi_i, Reglages.v.get("femme", false), Allure.moi()); j.habiller(h[0], h[1])
func _sol(x: float, y: float, z: float) -> float:
	if piece == null: return Aeroport.hauteur(x, z, Aeroport.niv) if x > 2700.0 and Aeroport.dans(x, z) else Ville.sol(x, z)
	return piece.o.y + ((piece as Prison).sol(x - piece.o.x, z - piece.o.z, y - piece.o.y) if piece is Prison else 0.0)
func poser(p: Vector3, c: float) -> void: p.y = Ville.sol(p.x, p.z); j.poser(p, c); vie.moi = p; vie.t = 0.0; vie._t = 0.0; ville.autour(p)
func place_de(k: String) -> Array: var o: Dictionary = ville.lieux[k]; return [o.porte + o.dir * 1.6, atan2(o.dir.x, o.dir.z)]
func chauffe_en(p: Vector3, x: float) -> void: Empire.chauffer(Ville.quartier(p.x, p.z), x)
func chauffe(x: float) -> void: Empire.chauffer(Ville.quartier(ici().x, ici().z), x)
func _debout() -> String: return "auto" if auto else ("passager" if passe >= 0 else "pied")
## le guide : le GPS mène à l'étape en cours
func y_aller() -> void:
	if Operation.en_cours() and meneur.guider(): sons.jouer("ok"); return
	var e := Conseils.maintenant(); if not Conseils.actif() or e == "" or detenu: return
	var p = Conseils.lieu(self, e); if p == null: dire(Conseils.E[e][1], "aide"); return
	guide.aller(p, Conseils.E[e][0]); sons.jouer("ok"); dire("Le GPS t’y emmène", "aide")
var _etape := ""
var _tcs := 0.0
func _conseils() -> void:   # une étape vient d'être faite : on le dit, et on passe à la suivante
	if auto and Conseils.fois("volant") == 0: Conseils.compter("volant")
	var e := Conseils.maintenant(); if e == _etape: return
	if _etape != "" and Conseils.actif() and Conseils.faite(_etape): sons.jouer("ok"); dire("C’est fait : " + Conseils.E[_etape][0].to_lower(), "or"); if e: dire("Ensuite : " + Conseils.E[e][0].to_lower(), "aide")
	_etape = e
## en sortant de prison, chacun choisit par où il commence
func _depart() -> void: if not robot and Conseils.voie() == "" and Campagne.C.gagne < 6000.0 and not V.prison and etat != "menu" and piece is Logis or not robot and Reseau.a_plusieurs() and Conseils.voie() == "" and etat != "menu" and not V.prison: ouvrir("depart")
func ici() -> Vector3: return auto.position if auto else j.position
func dire(t: String, c := "") -> void:
	hud.info(_chez(t), c); if "«" in t: sons.parler(t, t.get_slice(" : «", 0) if " : «" in t else "")
static func _chez(t: String) -> String: return t if Empire.abri() else t.replace("au QG", "chez toi")
func _nouvelle(t: String, x: String, g: String) -> void: hud.info(_chez(t + " : " + x), {"or": "or", "bad": "bad"}.get(g, "aide"))

# ───── chaque image
func _process(dt: float) -> void:
	dt = minf(dt, 0.05); if etat == "noir": return
	var fige := etat == "menu" and (not Reseau.a_plusieurs() or menu.id == "arrete")   # à plusieurs, un menu n'arrête pas la rue
	if not fige: _temps(dt)
	coop.pas(dt); guide.pas(dt)
	if emb.occupe(): pass
	elif etat == "pied": _a_pied(dt)
	elif etat == "auto": _au_volant(dt)
	elif passe >= 0: _passager()
	if piece == null:
		if auto == null and piece == null: ville.bouscule.pied(j.position, j.avant() * j.mv)
		vie.moi = ici(); vie.auto = auto if passe < 0 else coop.auto_de(passe); vie.allure = j.mv; vie.chaud = Empire.chaleur(Ville.quartier(ici().x, ici().z)) / 100.0; vie.porte = Empire.total(V.sac) >= 3 or poids() > 0; vie.obst = (laissees + [mienne] + gangs.voitures() + ([fourgon.a] if fourgon.etat in ["coince", "bloque", "ouvert"] or not fourgon.a_moi() else []) + traque.autos() + coop.autos_amis() + coop.pietons()).filter(func(a): return is_instance_valid(a) and a and a != auto); if not fige: vie.pas(dt); _affaires(dt)
		_tv -= dt; if _tv <= 0: _tv = 0.4; ville.autour(ici()); _rue()
		V.etoiles = vie.etoiles
	montee.pas(dt); parcours.pas(dt); nature.pas(dt); meneur.pas(dt); crise.pas(dt); j.pare = parade()
	emb.pas(dt); _geste_suivant(dt)
	if not fige: contact.pas(dt)
	bazar.pas(dt)
	if emb.occupe(): pass
	elif etat == "pied": j.image(dt)
	elif etat == "auto": _camera(dt, auto)
	elif etat == "menu" and menu.causerie and menu.causerie.active(): menu.causerie.pas(dt, fige)
	elif etat == "menu" and menu.id == "telephone" and avant_menu == "pied" and j.tiers: j.tient("telephone"); j.image(dt)   # de dos, on le voit regarder son téléphone
	elif etat == "menu" and sorties.mode == "coupe": j.image(dt)   # on se voit dans le fauteuil
	elif passe >= 0: var a := coop.auto_de(passe); if a: _camera(dt, a)
	armes.pas(dt); portiere.pas(dt)
	if not fige:
		fourgon.pas(dt); gangs.pas(dt); causeur.pas(dt); rues.pas(dt); nuit.pas(dt); arene.pas(dt); sorties.pas(dt); conso.pas(dt); livreur.pas(dt); complice.pas(dt); ciel.pas(dt); traque.pas(dt); _pousses(dt); aventure.pas(dt); meteo.pas(dt); antenne.pas(dt); defis.pas(dt); engins.pas(dt); geole.pas(dt); aero.nuit = ville.nuit; aero.pas(dt, ici() if piece == null else Vector3(-9999, 0, 0)); gare.pas(dt); signaux.pas(dt); secours.pas(dt); if piece == null: bagarre.pas(dt)
	_ambiance(dt); _tg += dt; if _tg > 45.0: _tg = 0.0; garder()
func _temps(dt: float) -> void:
	var dh := dt * 24.0 / JOUR * vite; var dp := dt * (0.012 if detenu and detenu.en_cour() else 0.021) * vite
	if detenu and not Reseau.a_plusieurs(): dh = dp
	if Reseau.role == "invite": V.heure = fposmod(V.heure + dh, 24.0)   # l'hôte donne l'heure
	else: Empire.avancer(dh)
	ville.jour = int(V.jour); ville._t_ciel += dh; ville.heure = V.heure; if ville._t_ciel > 0.03: ville._t_ciel = 0.0; ville.regler_heure(V.heure)
	if detenu: detenu.pas(dt, dp)
func garder() -> void:
	if piece == null: var p := ici(); V.pos = [p.x, 0.0, p.z, auto.cap if auto else j.lacet]
	Campagne.garder()
func _a_pied(dt: float) -> void:
	if not robot:
		var k := func(a: int, b := 0) -> float: return 1.0 if Touches.tient(a) or b and Touches.tient(b) else 0.0
		j.bouge = Vector2(k.call(KEY_D, KEY_RIGHT) - k.call(KEY_A, KEY_LEFT), k.call(KEY_W, KEY_UP) - k.call(KEY_S, KEY_DOWN)) + _manche(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y); j.court = Touches.tient(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_STICK); var r := _manche(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y); if r: j.regarder(Vector2(r.x, -r.y) * dt * 1100)
	j.recul = 3.1 if piece == null else (1.9 if piece is Maison else 2.3); j.charge = 1.0 - 0.22 * clampf(poids() / maxf(1, sac_max()), 0, 1); j.bouger(dt); _agir(dt)
	if piece is Maison: _cambriole(dt)
	if a_terre and j.terre <= 0: a_terre = false; _reveil(); return
	if auto_proche_choc(): blesser(_fc)
	elif V.sante < 100: V.sante = minf(100, V.sante + dt * (0.5 if j.mv > 0.5 else 1.1))
## un coup : le gilet en prend une bonne partie, puis la santé ; à zéro, on se réveille chez soi, plus léger
var _fc := 0.0
## clic droit, à mains nues : on se protège
var pare_ := false
func parade() -> bool: return etat == "pied" and auto == null and not armes.sortie and j.terre <= 0 and j.an == "" and (pare_ or not robot and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT) > 0.4))
func blesser(x: float) -> void:
	if a_terre or Triche.invincible: return
	Tactile.couper(self)
	x *= Progression.resiste() * Conso.dur(); var g: float = minf(V.gilet, x * 0.6 * clampf(Campagne.val("gilet") / 75.0, 0.25, 1.0)); V.gilet -= g; V.sante = maxf(0, V.sante - (x - g)); hud.secousse = 1.0 if x > 14 else 0.45; sons.jouer("coup")
	if x > 14: Empire.stat("terre", 1); j.terre = 2.2; relache = false
	if V.sante <= 0:
		if auto: _descendre()
		elif passe >= 0: debarquer()
		if detenu: detenu.rixe.perdu(); return
		if coop.secours(): a_terre = true; V.sante = 1.0; j.terre = 30.0; armes.ranger(); dire("Tu es à terre. Un ami a 30 secondes pour te relever", "bad"); coop.dit("annonce", ["%s est à terre !" % Reglages.pseudo(), "bad"])
		else: _reveil()
func relever(qui: String) -> void:
	if a_terre: a_terre = false; j.terre = 0.0; V.sante = 45.0; dire("%s t’a relevé" % qui, "or"); sons.jouer("ok")
func _reveil() -> void:
	a_terre = false; traque.perdre("Tombé pendant la fuite"); aventure.rater("Tu es tombé")
	var x := roundf(minf(Campagne.C.argent * 0.08, 2500)); Campagne.C.argent -= x; Empire.saisir(); V.butin = {}; V.prises = []; V.sante = 60.0; vie.calmer()
	gangs.saisie(ici())
	secours.finir(false); noir(func(): Empire.avancer(6.0); secours.reveil(x), 0.8)
func auto_proche_choc() -> bool:
	# se faire renverser
	if piece != null or j.terre > 0: return false
	for f in vie.flics + vie.circ:
		var a: Auto = f.a; var s := a.vit.length(); if s < 5.0: continue
		var r = j.position - a.position; var q := a.avant(); if absf(r.dot(q)) < a.t().z / 2 + 0.2 and absf(r.x * q.z - r.z * q.x) < a.t().x / 2 + 0.15: _fc = s * 3.2; return true
	return false
func _manche(x: int, y: int) -> Vector2: var q := Vector2(Input.get_joy_axis(0, x), -Input.get_joy_axis(0, y)); return q if q.length() > 0.18 else Vector2.ZERO
func _au_volant(dt: float) -> void:
	if not robot:
		var k := func(a: int, b: int) -> float: return 1.0 if Touches.tient(a) or Touches.tient(b) else 0.0
		auto.gaz = maxf(k.call(KEY_W, KEY_UP), Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT)); auto.frein = maxf(k.call(KEY_S, KEY_DOWN), Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)); auto.pousse = auto.nmax > 0.0 and (Touches.tient(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_RIGHT_SHOULDER)); auto.frein_main = Touches.tient(KEY_SPACE) or Input.is_joy_button_pressed(0, JOY_BUTTON_A); var m := _manche(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y).x
		auto.volant = move_toward(auto.volant, clampf(k.call(KEY_A, KEY_LEFT) - k.call(KEY_D, KEY_RIGHT) - m, -1, 1), dt * 4.5); var r := _manche(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y); if r: _tourner(Vector2(r.x, -r.y) * dt * 1100)
	_plaques(dt); if auto.sirene: auto.gyro(vie.t)
	var debout := not auto.renversee; auto.conduire(dt)
	if auto == null: return   # jeté de la moto
	if auto.renversee and debout: dire("Sur le toit ! %s : sortir, puis encore %s : la remettre sur ses roues" % [Touches.nom(KEY_F), Touches.nom(KEY_F)], "bad")
	auto.eclairer(ville.nuit > 0.4); auto.grands_phares(ville.nuit > 0.4); _agir(dt); var q := auto.position; j.position = q
	if Dehors.mouille(q.x, q.z) and (not auto.vol or auto.vol.pose): dire("À l’eau ! Tu rentres à la nage.", "bad"); var a := auto; _descendre(); a.queue_free(); var L := Dehors.route(q.x, q.z, 200.0); j.poser(Vector3(q.x, 0, q.z) if L.is_empty() else L[3] if L[3] is Vector3 else Vector3(0, 0, 0), 0)
## les plaques : une voiture volée est signalée au bout d'une minute, la tienne dès qu'on l'a vue fuir. Une patrouille qui la croise te reconnaît.
var _reco := 0.0
func _plaques(dt: float) -> void:
	if auto.modele == "police" or auto.pretee or auto.vol: return
	if auto.volee: auto.age += dt
	if not auto.connue and (auto.volee and auto.age > 60.0 or vie.etoiles >= 2 and vie.vus):
		auto.connue = true
		if auto == mienne: V.garage[mienne_i].connue = true
		dire("Tes plaques sont signalées. Mirko peut les changer", "bad")
	_reco = maxf(_reco, -45.0) + dt if _reco < 0 else (_reco + dt if auto.connue and vie.etoiles == 0 and vie.patrouille(auto.position, 22.0) else 0.0)
	if _reco > 1.5: _reco = -45.0; vie.chercher(1); dire("Une patrouille a reconnu tes plaques", "bad")
func _tourner(r: Vector2) -> void:
	if portiere.sortie: portiere.tourner(r); return
	camL = wrapf(camL - r.x * 0.0022 * Reglages.v.souris, -PI, PI); camP = clampf(camP + r.y * 0.0018 * Reglages.v.souris * (-1.0 if Reglages.v.inverse else 1.0), -0.05, 1.1); _rot = 0.0
func _camera(dt: float, auto: Auto) -> void:
	if portiere.sortie: portiere.camera(dt, auto); return
	_rot += dt; var s := auto.vit.length(); if _rot > 1.6 and s > 2.0: camL = lerp_angle(camL, 0.0, 1 - exp(-dt * 2.5)); camP = lerpf(camP, 0.16, 1 - exp(-dt * 2.5))
	var der := auto.cap if s < 1.0 else lerp_angle(auto.cap, atan2(auto.vit.x, auto.vit.y), 0.35 if auto.vit.dot(Vector2(auto.avant().x, auto.avant().z)) > 0 else 0.0); _camD = lerpf(_camD, auto.t().z * 1.05 + 1.5 + s * 0.035, 1 - exp(-dt * 4)); var a := der + camL + PI
	var c := auto.position + Vector3(0, auto.t().y * 0.72 + 0.35, 0); var z := c + Vector3(sin(a) * cos(camP), sin(camP) + (0.22 if auto.est_moto() else 0.12), cos(a) * cos(camP)) * _camD; var q := PhysicsRayQueryParameters3D.create(c, z, 1); var m := get_world_3d().direct_space_state.intersect_ray(q); if not m.is_empty(): z = c.lerp(m.position, 0.9)
	z.y = maxf(z.y, Ville.sol(z.x, z.z) + 0.35); camA.global_position = z if camA.global_position.distance_to(z) > 25 else camA.global_position.lerp(z, 1 - exp(-dt * 14)); camA.look_at(c + auto.avant() * 1.2); camA.fov = lerpf(camA.fov, 66.0 + minf(18, s * 0.42), 1 - exp(-dt * 3))
func _ambiance(dt: float) -> void:
	var s := auto.vit.length() if auto else 0.0; var r := 0.0
	if auto: var vm := Auto.vmax(auto.modele); var g := s / vm * 5.0; r = 0.55 + fposmod(g, 1.0) * 0.55 + g * 0.05 if g < 5 else 1.35
	sons.boucle("moteur", (0.16 + 0.3 * auto.gaz) if auto and not auto.vol else 0.0, null, dt); if sons.L.has("moteur"): sons.L.moteur[0].pitch_scale = maxf(0.4, lerpf(sons.L.moteur[0].pitch_scale, r if auto else 0.6, 1 - exp(-dt * 8)))
	sons.boucle("crisse", clampf(auto.glisse - 0.25, 0, 0.6) if auto else 0.0, null, dt); sons.boucle("rue", (0.16 if ville.nuit < 0.7 else 0.07) if piece == null else 0.02, null, dt); sons.boucle("salle", 0.12 if piece is Prison else 0.0, null, dt)
	var f = null; for q in vie.flics + vie.circ + secours.autos().map(func(a): return {"a": a}): if q.a.sirene and (f == null or vie.dist(q.a.position) < vie.dist(f)): f = q.a.position
	sons.boucle("sirene", 0.5 if f != null and piece == null else (0.05 if vie.etoiles else 0.0), f if f != null else j.position, dt); sons.boucle("alarme", 0.35 if piece is Maison and alerte > 0 and piece.alarme and not reveil else 0.0, null, dt)
	var m: String = {"cafe": "planque", "resto": "planque", "sport": "techno", "coiffeur": "club", "bar": "rap", "casino": "planque"}.get(piece.type, "") if piece is Salle else ("rap" if piece.k == "rubis" else "planque") if piece is Nocturne else ("infiltration" if arene.file < 0 else "percee") if piece is Cage else nuit.musique() if piece is Club else (RADIOS[radio][1] if auto else ("planque" if piece is Clubhouse and membres.ouvert else "infiltration" if piece is Maison else "planque" if piece is Logis or piece is Fabrique or piece is Dessous or piece is Parking else ("percee" if vie.etoiles >= 3 else "")))
	if Disques.liste(m): m = disques.passe(m, sons, V.jour, V.heure, dt, titre_)
	elif m == "": disques.lieu = ""
	if m != sons.mus: sons.musique(m)
	# les basses à travers les murs
	var k := ""; var b := 75.0
	if piece == null: for n in nuit.soirees(): var e: float = nuit.porte(n).porte.distance_to(ici()); if e < b: b = e; k = n
	if k == "": basse.stop()
	elif not basse.playing: basse.stream = sons.flux(Disques.liste("techno" if k == "techno" else "club")[Disques.premier("techno" if k == "techno" else "club", V.jour, V.heure)], "musique"); basse.position = nuit.porte(k).porte + Vector3.UP; basse.play(randf() * 20)

# ───── monter, descendre, voler
func _sur(p: Vector3, r := 3.6) -> Auto:
	var b: Auto = null; var m := r
	for a in vie.autos() + vie.flics.map(func(f): return f.a) + ([mienne] if is_instance_valid(mienne) and mienne else []) + ([gangs.van] if gangs.est_van() else []) + laissees + secours.autos() + ciel.autos() + engins.autos(): if is_instance_valid(a): var q: Vector3 = p - a.position; var f: Vector3 = a.avant(); var e := Vector2(maxf(0, absf(q.dot(f)) - a.t().z / 2), maxf(0, absf(q.x * f.z - q.z * f.x) - a.t().x / 2)).length(); if e < m and absf(q.y) < 2.5: m = e; b = a
	return b
var laissees: Array = []        # voitures volées puis quittées
func a_soi(a: Auto) -> bool: return a.volee or a == mienne
## toutes les voitures se volent vite, même les plus chères (demande du propriétaire)
func duree_serrure(a: Auto) -> float: return 0.15 if a.has_meta("golf") and int(Membres.G().cles) == membres.nuit_n() else ([0.25, 0.35, 0.45, 0.6, 0.75][clampi(Auto.CAT[a.modele][5], 0, 4)] if a.modele != "police" else 0.4) * Progression.duree_vol()
func _mobilier(p: Vector3, f: float, k: String) -> void:   # ce qu'on renverse dans la rue
	if vie.dist(p) > 60.0: return
	sons.jouer({"trashbag": "sac", "cardboard_box_01": "sac", "plastic_monobloc_chair_01": "bois", "banc": "bois", "old_tyre": "sac"}.get(k, "tole"), p, clampf(f * 0.7 - 9.0, -10.0, 3.0))
	if f > 5.0: vie.effrayer(p, 8.0)
	if k in Bouscule.DROIT: hud.secousse = maxf(hud.secousse, 0.4)
## les voitures vides qu'un choc fait encore glisser
func _pousses(dt: float) -> void:
	for a in Auto.pousses.duplicate():
		if not is_instance_valid(a) or a == auto or not a.is_inside_tree(): Auto.pousses.erase(a); continue
		if a.vol or Engine.get_process_frames() - a._guide < 3 or vie.circ.any(func(c): return c.a == a) or vie.flics.any(func(q): return q.a == a) or a == fourgon.a:
			a.elan *= exp(-dt * 3)
			if a.elan.length() < 0.1: Auto.pousses.erase(a)
		else:
			a.laisser(dt); if a.vit.length() < 0.25 and a.elan.length() < 0.3 and not a.culbute() and not a.en_l_air(): a.vit = Vector2.ZERO; Auto.pousses.erase(a)
## la touche F : on va à la portière, on ouvre, on s'assoit
func portiere_de(a: Auto) -> void:
	if robot or appuiF or not Embarque.possible(a) or a.vit.length() > 1.0: monter(a); return
	for c in vie.circ: if c.a == a: c.pris = 2.5   # le conducteur ne repart pas pendant qu'on ouvre sa portière
	emb.monter(a, 1, monter.bind(a))
func _rejoindre(i: int) -> void:   # la place à côté d'un ami
	var a := coop.auto_de(i)
	if a and a.vit.length() < 1.0 and Embarque.possible(a) and not a.ouverte() and not appuiF: emb.monter(a, -1, embarquer.bind(i))
	else: embarquer(i)
func descendre() -> void:
	var a := auto; var doux := a.vit.length() < 1.6 and Embarque.possible(a) and not robot; _descendre()
	if doux: emb.descendre(a, 1 if (j.position - a.position).dot(Basis(Vector3.UP, a.cap) * Vector3.RIGHT) >= 0 else -1)
func monter(a: Auto) -> void:
	if a.renversee:   # à l'épaule : elle retombe sur ses roues
		a.chassis().remettre(); a.pousser(Vector2.ZERO); a.vit = Vector2(0.3, 0.0).rotated(a.cap); sons.jouer("tole", a.position, -6.0); j.boxer(0, 1); hud.secousse = maxf(hud.secousse, 0.25); dire("Remise sur ses roues", "or"); return
	a.relever()
	if not a_soi(a):
		var roulait := vie.circ.any(func(c): return c.a == a); a.volee = true; if a.modele == "police": _voiture_de_police(a)
		if a.has_meta("golf"): Membres.G().partis[str(a.get_meta("golf"))] = int(V.jour) + Membres.VOITURE
		Progression.gain("vol_voiture"); chauffe(2.0); Empire.stat("volees", 1)
		if not laissees.has(a): laissees.append(a)
		if roulait:
			causeur.crier("vol", a.position, 25.0); if not a.has_meta("vide"): _chasser(a)
			if vie.patrouille(a.position, 40.0): vie.chercher(1)
		elif vie.patrouille(a.position, 40.0) or vie.temoin(a.position, 11.0) and randf() < 0.35: vie.chercher(1); dire("Quelqu’un t’a vu forcer la portière", "bad")
		if a.get_parent() != self: a.reparent(self)
		if a.has_meta("engin"): engins.prendre(a)
		if a.vol: ciel.voler_un(a)
	while laissees.size() > 5: var v0 = laissees.pop_front(); if is_instance_valid(v0) and v0 != a: v0.queue_free()
	armes.ranger(); auto = a; etat = "auto"; act = null; tenu = 0; a.sirene = false; if a.ouverte(): a._affaisser(); a.piloter(j.corps.modele, str(j.corps.get_meta("coul", "")))
	Tole.montre = _tole
	if not a.choc.is_connected(_choc): a.choc.connect(_choc)
	j.collision_mask = 0; j.corps.visible = false; j.set_process(false); camL = 0; camP = 0.16; camA.global_position = j.cam.global_position; camA.make_current(); sons.cam = camA; sons.jouer("porte"); vie.effrayer(a.position, 6.0)
	if a.vol.has("ailes"): hud.conseil("Z pousser les gaz, S freiner ou reculer, Q et D tourner. Aligne-toi sur la piste, prends de la vitesse, puis Espace pour lever le nez. Maj pour le baisser. Pour te poser : réduis avec S et descends doucement.", 16.0)
	elif a.vol: hud.conseil("Attends que les pales tournent, puis Espace pour monter, Maj pour descendre. Z avancer, S reculer, Q et D tourner. Pose-toi, puis F pour descendre.", 12.0)
	elif not V.vu.has("volant"): V.vu.volant = 1; hud.conseil("Z accélérer, S freiner, Espace frein à main, F descendre, R la radio, 1 sortir ton arme par la fenêtre. Une voiture puissante sème mieux la police.", 10.0)
## monter à côté d'un ami : sa voiture, sa police
func embarquer(i: int) -> void:
	if vie.etoiles: coop.envoyer(i, "cherche", [vie.etoiles])
	vie.calmer(); vie.autrui = i; armes.ranger(); passe = i; etat = "passager"; act = null; tenu = 0; j.collision_mask = 0; j.corps.visible = false; j.set_process(false); camL = 0; camP = 0.16; camA.global_position = j.cam.global_position; camA.make_current(); sons.cam = camA; sons.jouer("porte"); dire("Tu montes avec %s. F pour descendre" % coop.nom(i), "aide")
func debarquer(mot := "") -> void:
	portiere.ranger()
	var a := coop.auto_de(passe); var n: int = coop.A[passe].etoiles if coop.A.has(passe) else 0; passe = -1; vie.autrui = -1; vie.auto = null; if etat == "passager": etat = "pied"
	j.corps.visible = true; j.collision_mask = 17; var p = j.position
	if a:
		var c := Basis(Vector3.UP, a.cap) * Vector3(a.t().x / 2 + 0.6, 0, 0); p = a.position - c; if not vie._voit(a.position + Vector3.UP, p + Vector3.UP): p = a.position + c
	p.y = Ville.sol(p.x, p.z); j.poser(p, a.cap if a else j.lacet); vie.moi = p; j.cam.make_current(); sons.cam = j.cam; sons.jouer("porte"); act = null
	if n: vie.chercher(n)
	if mot: dire(mot, "aide")
func _passager() -> void:
	var a := coop.auto_de(passe)
	if a == null: debarquer(); return
	j.position = a.position
## prendre la voiture des policiers : ceux qui sont dedans descendent, et toute la ville te cherche
func _voiture_de_police(a: Auto) -> void:
	for f in vie.flics.duplicate():
		if f.a != a: continue
		while f.agents + f.get("hs", 0) < 2 and vie.agents.size() < 6: vie._descendre(f)
		vie.flics.erase(f)
	vie.chercher(3); dire("Tu as pris une voiture de police !", "bad")
func _chasser(a: Auto, cote := 1) -> void:
	# le conducteur se retrouve sur le trottoir
	vie._passant(); if vie.gens.is_empty(): return
	var q: Dictionary = vie.gens[-1]; q.n.position = a.position + Basis(Vector3.UP, a.cap) * Vector3(1.6 * cote, 0, 0); Embarque.battre(a, cote, 0.3); q.b = Ville.case(a.position); q.erase("pose"); q.n.visible = true
	if Bagarre.courage(q) > 0.5: bagarre.enrager(q)
	else: bagarre.fuir(q); q.appel = 6.0
func _descendre() -> void:
	portiere.ranger(); var a := auto; auto = null; etat = "pied"; a.gaz = 0; a.pousse = false; a.piloter(""); a.derriere(""); a.set_meta("der", ""); a.grands_phares(false); j.corps.visible = true; j.collision_mask = 17; var p := a.position + Basis(Vector3.UP, a.cap) * Vector3(a.t().x / 2 + 0.55, 0, 0.2)
	if not vie._voit(a.position + Vector3.UP, p + Vector3.UP): p = a.position - Basis(Vector3.UP, a.cap) * Vector3(a.t().x / 2 + 0.55, 0, -0.2)
	p.y = Ville.sol(p.x, p.z); j.poser(p, a.cap); j.cam.make_current(); sons.cam = j.cam; sons.jouer("porte"); act = null
## un gros choc, et ce qui est fragile dans le sac se brise
func _casser() -> void:
	var B: Dictionary = V.get("butin", {})
	for k in B.keys():
		if not (Campagne.OBJ[k].f in ["cave", "tech"] or k == "toile"): continue
		B[k] -= 1; if B[k] <= 0: B.erase(k)
		sons.jouer("verre"); dire("Cassé dans le choc : " + Campagne.OBJ[k].n, "bad"); return
## projeté de la moto : elle se couche, on roule par terre
func _chute(f: float) -> void:
	var a := auto; var v := a.vit; _descendre(); a.coucher(); a.vit = v * 0.3; j.terre = 2.2; blesser(minf(f * 1.3, 30.0)); sons.jouer("aie"); dire("Tu es tombé de la moto", "bad")
## ce qu'une voiture perd dans un choc : étincelles, verre, pare-chocs (toutes les voitures, pas seulement la tienne)
func _tole(a: Auto, r: Array, p: Vector3, F: float) -> void:
	if vie.dist(p) > 90.0: return
	var h := Vector3(p.x, a.position.y + clampf(p.y - a.position.y, 0.35, 0.8), p.z); var dos := (a.position - h).normalized()
	var fx := F > 3.0 and Effets.jouer("choc" if F > 5.0 else "impact_tole", armes, h, dos + Vector3.UP * 0.5, clampf(F / 11.0, 0.6, 1.5)) != null
	for i in 0 if fx else clampi(int(F * 1.4), 0, 26): armes.feu.add(h, dos * randf_range(-0.6, 2.2) + Vector3(randf_range(-2.4, 2.4), randf_range(0.2, 2.6), randf_range(-2.4, 2.4)) + Vector3(a.vit.x, 0, a.vit.y) * 0.4, randf_range(0.15, 0.55), randf_range(0.010, 0.026), Color(6, randf_range(2, 3.6), 0.6), 7)
	if F > 6.0 and not fx: armes._bouffee(h, clampi(int(F * 0.3), 1, 5), 0.35, 0.22)
	if "vitre" in r or "feu" in r:
		if a != auto or "vitre" in r: sons.jouer("verre", a.position)
		for i in 26 if "vitre" in r else 12: armes.fumee.add(h + Vector3(randf_range(-0.4, 0.4), 0.35 if "vitre" in r else 0.0, randf_range(-0.4, 0.4)), Vector3(randf_range(-1.8, 1.8), randf_range(0.6, 2.8), randf_range(-1.8, 1.8)) + Vector3(a.vit.x, 0, a.vit.y) * 0.3, randf_range(0.5, 0.9), randf_range(0.014, 0.035), Color(0.80, 0.90, 0.92, 0.85), 9)
	if a == auto:
		if "parechoc0" in r: dire("Pare-chocs avant arraché", "bad")
		elif "parechoc1" in r: dire("Pare-chocs arrière arraché", "bad")
		elif "roue" in r: dire("Une roue est voilée : elle tire d’un côté", "bad")
	else:
		if a.modele == "police" and a.etat < 0.35: vie.panne(a)
		if a.modele != "police" and F > 5.0: vie.effrayer(p, 9.0)
func _choc(f: float, quoi: Object) -> void:
	sons.jouer("tole", null, clampf(f * 0.6 - 4, -8, 6)); hud.secousse = minf(1.0, f / 14.0); Empire.stat("choc", auto.kmh() + f * 3.6 if auto else f * 3.6)
	gare.choc(f); defis.cogne(f, quoi); bazar.folies.cogne(f)
	if f > 9.0: V.sante = maxf(12, V.sante - (f - 8.0) * 1.6 * Progression.resiste())
	if f > 8.0: _casser()
	if f > 8.0 and auto and auto.est_moto(): _chute(f)
	if auto == null: return
	if quoi is Auto and quoi.modele == "fourgon": fourgon.choc(f)
	if quoi is Auto and quoi.modele == "police": vie.chercher(maxi(2, vie.etoiles)); return
	if quoi is Auto and f > 7 and vie.temoin(ici()): vie.chercher(1)
	if auto and auto.etat <= 0.03: dire("Le moteur a rendu l’âme", "bad")
func _evt(n: String, d: Variant) -> void:
	match n:
		"couchee": if not laissees.has(d): laissees.append(d); d.volee = false; if d.get_parent() != self: d.reparent(self)
		"roule_dessus": sons.jouer("coup", d, -8.0); hud.secousse = maxf(hud.secousse, 0.12)
		"renverse": sons.jouer("coup"); sons.jouer("aie", d.p); vie.effrayer(d.p, 25.0); causeur.crier("auto", d.p, 20.0); vie.chercher(2 if d.v > 9 else 1)
		"controle": sons.jouer("radio"); dire("« Police ! Contrôle d’identité, on ne bouge plus. » Reste là, ou cours.", "bad")
		"fuit": vie.chercher(2); dire("Tu t’es enfui pendant un contrôle", "bad")
		"fouille": _fouille()
		"repere": chauffe(3.0 + 2.0 * d); hud.etoile = 1.0; sons.jouer("radio"); dire("La police te recherche", "bad")
		"perdu": sons.parler(Paroles.POLICE.perdu.pick_random(), "agent"); Progression.gain("semer" if d < 3 else "fuite", "", clampf(d / 5.0, 0, 1)); Empire.stat("semees", 1); dire("Tu les as semés", "or"); sons.jouer("ok")
		"arrete": sons.parler(Paroles.POLICE.pris.pick_random(), "agent"); _arrete(d)
		"klaxon": sons.jouer("klaxon", d)
		"blinde": fourgon.touche(d)
		"fant": coop.toucher(d[0], d[1])
		"perce": coop.percer(d[0], d[1], d[2])
		"pneu": sons.jouer("boum", d.position, -12.0); armes._bouffee(d.position + Vector3.UP * 0.3, 4, 0.3, 0.4)
		"panne": sons.jouer("panne", d.position); dire("Voiture de police hors course", "or")
		"fuyard": d.volee = true; d.vit = Vector2.ZERO; laissees.append(d); _chasser(d); if d.get_parent() != self: d.reparent(self)
		"tir_auto": portiere.tire_sur_toi(d.f, d.ok)
		"autrui": coop.envoyer(d[0], "cherche", [d[1]])
		"place": coop.dit("place", [d])
		"garde": fourgon.garde_touche(d)
		"tir":
			if auto: portiere.encaisser(d.n.position + Vector3.UP * 1.42 + Vector3(sin(d.n.rotation.y), 0, cos(d.n.rotation.y)) * 0.8, d.ok); return
			armes.riposte(d.n, j.position + Vector3.UP * 1.2, d.ok); if d.ok and etat == "pied" and j.terre <= 0: blesser(7.0)
		"atterre": sons.jouer("aie", d.p); vie.effrayer(d.p, 45.0); causeur.crier("tir", d.p, 30.0); Empire.stat("fusillades", 1); chauffe(5.0)

## pris avec quelque chose sur soi : ils gardent tout, et une amende. Pas de prison tant qu'on ne court pas.
func _fouille() -> void:
	var g := Empire.total(V.sac); var b := poids(); if g < 3 and b <= 0: dire("« C’est bon, circulez. »", "aide"); return
	if V.fonds or b > 14: vie.chercher(2); dire("« Et ça vient d’où, tout ça ? »", "bad"); return
	var x := roundf(minf(Campagne.C.argent * 0.05, 1500.0) + 80.0); Campagne.C.argent = maxf(0, Campagne.C.argent - x); V.sac = {}; V.butin = {}; V.prises = []; sons.jouer("zip"); dire("Fouille : tout est saisi, et %s d’amende" % Campagne.eur(x), "bad"); garder()

# ───── ce qu'on peut faire ici
func actions() -> Array:
	var L := _gestes(); if piece: conso.sur_table(L); meneur.dedans(j.position, L)
	return L
func _gestes() -> Array:
	var L := []; var p = j.position; if Tactile.ouvert(self): return L
	if auto:
		if auto.vit.length() < 3.0:
			for k in ["garage", "c_auto"]: if ville.lieux.has(k) and ville.lieux[k].porte.distance_to(auto.position) < 20.0 and auto != mienne and auto != gangs.van and (k == "garage" or V.commerces.c_auto.a_moi): L.append(_a("vendre", "Vendre la voiture à Mirko : %s" % Campagne.eur(prix_volee(auto)), 0.0, 0.9, vendre_auto))
			for k in ["station", "c_lavage", "c_relais"]: if ville.lieux.has(k) and ville.lieux[k].porte.distance_to(auto.position) < 18.0 and auto.essence < 0.95: L.append(_a("plein", "Faire le plein : %s" % Campagne.eur(prix_plein()), 0.4, 1.4, faire_le_plein))
			for k in ["station", "c_lavage"]: if auto.crasse > 0.12 and ville.lieux.has(k) and ville.lieux[k].porte.distance_to(auto.position) < 18.0: L.append(_a("laver", "Laver la voiture : %s" % ("offert, c’est chez toi" if V.commerces.c_lavage.a_moi and k == "c_lavage" else Campagne.eur(LAVAGE)), 0.8, 2.2, laver.bind(k)))
			sorties.au_volant(auto, L); montee.au_volant(auto, L); antre.au_volant(auto, L); secours.actions_dehors(auto.position, auto, L); gangs.au_volant(auto, L); rues.actions(auto.position, L, 6.5); traque.actions(auto.position, L, 13.0); livreur.actions(auto.position, L, 6.5); gangs.au_coup(auto.position, auto, L)
			if auto == mienne and ville.lieux.garage.porte.distance_to(auto.position) < 16.0: L.append(_a("rentrer", "Rentrer la voiture au garage", 0.0, 0.6, rentrer_auto))
		return L
	if j.terre > 0 or passe >= 0: return L
	coop.actions(L, p); if L: return L
	if detenu: return detenu.actions(p)
	if piece is Accueil: return secours.actions(p)
	if piece is Cage: return arene.actions(p)
	if piece is Nocturne: return soir.actions(p)
	if piece is Club: return nuit.actions(p)
	if piece is Casino: return jetons.actions(p)
	if piece is Salle: return sorties.dedans(p)
	if piece is Logis: return foyer.dedans(p)
	if piece is Fabrique: return ouvrage.dedans(p)
	if piece is Halle: return ouvrage.dans_halle(p)
	if piece is Dessous or piece is Parking: return antre.dedans(p)
	if parcours.en_cours(): parcours.actions(p, L); return L
	if nature.peche.en_cours(): nature.peche.actions(p, L); return L
	if sorties.mode: return sorties.gestes()
	if piece is Maison: return _actions_maison(p)
	for o in _portes(p): L.append_array(_porte(o, p))
	for k in Empire.POINTS: var q := point(k); var e := q.distance_to(p); if e < 4.0: L.append(_a("point", "%s : %s" % [Empire.POINTS[k].n, "gérer le coin" if V.points[k].equipe else "ton coin de vente"], e + 0.5, 0.25, func(): ouvrir("point", k)))
	if not L: _observable(p, L)
	for c in clients: if c.etat == "attend" and c.n.position.distance_to(p) < 2.4: L.append(_a("client", _offre_txt(c), c.n.position.distance_to(p) * 0.5, 0.45, vendre_client.bind(c)))
	if armes.vise():
		var q := vie.vise_par(armes.jr.cam.global_position, -armes.jr.cam.global_basis.z); if q.has("garde"): L.append_array(fourgon.menace(q))
		elif q and q.has("clan"): pass   # on ne braque pas une bande
		elif q: q.mains = 2.5; if not q.get("vide", false): L.append(_a("passant", "Prendre son portefeuille", 0.1, 0.7, depouiller.bind(q)))
	else: bagarre.actions(L); gangs.actions(p, L); gangs.au_coup(p, null, L); recit.actions(p, L); rues.actions(p, L); complice.actions(p, L); ciel.actions(p, L); traque.actions(p, L, 6.0); aventure.actions(p, L); livreur.actions(p, L)
	nature.actions(p, L); meneur.actions(p, L); crise.actions(p, L); parcours.actions(p, L); L.append_array(fourgon.actions(p)); sorties.dehors(p, L); geole.actions(p, L); aero.actions(p, L); gare.actions(p, L); nuit.action_porte(p, L); secours.actions_dehors(p, null, L)
	for i in dehors.caisses.size(): var c: Array = dehors.caisses[i]; if c[1].distance_to(p) < 2.2 and not (V.vides.has("caisse%d" % i) and (c[0] in Empire.ZONES or not nature.pleine("caisse%d" % i))): L.append(_a("caisse", "Charger la caisse : %s" % Empire.DROGUES[c[2]].n.to_lower(), c[1].distance_to(p), 2.2, prendre_caisse.bind(i)))
	return L
static func _a(id: String, t: String, d: float, dur: float, f: Callable) -> Dictionary: return {"id": id, "t": t, "d": d, "dur": dur, "f": f}
func depouiller(q: Dictionary) -> void:
	q.vide = true; var x := float(randi_range(15, 140)); Empire.sale(x); q.mains = 1.2; sons.jouer("billets"); dire("%s dans son portefeuille" % Campagne.eur(x), "or"); Empire.stat("passants", 1)
	if randf() < 0.55 or vie.temoin(j.position, 20.0): vie.chercher(1)
func _portes(p: Vector3) -> Array:
	var L := []; var c := Vector2i(int(floor(p.x / 40.0)), int(floor(p.z / 40.0)))
	for x in range(-1, 2): for z in range(-1, 2): for o in _grille.get(c + Vector2i(x, z), []): if o.porte.distance_to(p) < 2.6: L.append(o)
	return L
func _porte(o: Dictionary, p: Vector3) -> Array:
	var e: float = o.porte.distance_to(p); var L := []; var k: String = o.get("lieu", "")
	if k == "planque" and not Empire.abri(): return [_a("planque", "QG à vendre : %s" % Campagne.eur(Empire.PLANQUE), e, 0.35, func(): ouvrir("planque"))]
	if k == "planque": return [_a("planque", "Entrer dans le QG", e, 0.4, func(): ouvrir("porte_planque"))]
	if Garages.G.has(k): return [antre.porte(k, e)]
	if k == "tailleur": return [sorties.porte_magasin(_mode_de(o), e)]
	if k in ["garage", "concession", "avocat"]: return [_a(k, {"garage": "Parler à Mirko", "concession": "Regarder les voitures", "avocat": "Voir maître Ferrand"}[k], e, 0.3, func(): ouvrir(k))]
	if Foyer.est(k): return [foyer.porte(k, e)]
	if k == "usine": return [ouvrage.porte(e)]
	if k in ["p_hangar", "p_siege"]: return [ouvrage.porte_halle(k, e)]
	if k == "rubis": return [soir.porte(e)]
	if k == "port" and Campagne.C.get("charge", {}).get("etat", "") == "chercher": return [_a("charge", "Charger la marchandise : %s" % Empire.COMMERCES[Campagne.C.charge.k].n, e, 3.0, sorties.charger_soc)]
	if k == "port": return [_a(k, "Parler à Basile, le docker", e, 0.3, func(): ouvrir("docks"))]
	if k == "fourriere": return [sorties.porte_four(e)]
	if k == "casino": return [jetons.porte(e)]
	if k == "golf": return [membres.porte(o, e)]
	if Services.S.has(k): return [secours.porte(k, o, e)]
	if Salle.LIEUX.has(k): return [sorties.porte(k, e)]
	if Empire.COMMERCES.has(k):
		if Etablissement.a(k) and (Empire.ouvert(k) or V.commerces[k].a_moi): return [_a(k, "Entrer : %s%s" % [Empire.COMMERCES[k].n, " (à toi)" if V.commerces[k].a_moi else ""], e, 0.35, sorties.entrer_soc.bind(k))]
		return [_a(k, Empire.COMMERCES[k].n + (" : gérer ton entreprise" if V.commerces[k].a_moi else " : parler affaires"), e, 0.3, func(): ouvrir("commerce", k))]
	if k in ["neon", "velvet"]: return [_a(k, ("Entrer au %s : %s" % [Empire.CLUBS[k].n.trim_prefix("Le "), Campagne.eur(Empire.CLUBS[k].entree)]) if Empire.club_ouvert() else "Fermé. Ouvre à 23 h", e, 0.4, nuit.entrer.bind(k))]
	if k == "hangar": return [_a(k, "Un hangar vide. Des fêtes s’y préparent, le week-end", e, 0.4, nuit.entrer.bind("techno"))] if not (nuit.ouvert("techno") and nuit.site() == "hangar") else []
	if Campagne.LIEUX.has(k): L.append(_a("lieu", "Braquer : %s" % Campagne.LIEUX[k].n, e, 0.3, func(): ouvrir("lieu", k)))
	if k == "friperie" and commerce_ouvert(): L.append(_a("fripes", "Fouiller les portants : tout est à moitié prix", e - 0.4, 0.3, func(): ouvrir("cabine", "friperie")))
	if k == "bijouterie" and Sorties.ouvert("s_montre", V.heure): L.append(sorties.porte_magasin(_vitrine_de(o), e - 0.4))
	elif o.has("salle"): return [sorties.porte_magasin(o, e)]
	elif o.genre == "boutique": L.append(_a("lieu", "%s : parler au gérant" % o.nom.capitalize() if commerce_ouvert() else "%s : forcer la porte" % o.nom.capitalize(), e, 0.3 if commerce_ouvert() else duree_porte(o), (func(): ouvrir("gerant", o)) if commerce_ouvert() else cambrioler.bind(o)))
	elif o.genre == "bureau" and Acces.ouvert() and not vide(o): L.append(_a("bureaux", "Entrer : %s" % Acces.de(o).get("n", "des bureaux"), e, 0.4, cambrioler.bind(o)))
	elif not Campagne.LIEUX.has(k): L.append(_a("maison", "Déjà vidé, il n’y a plus rien" if vide(o) else ("Crocheter la porte · " + ("alarme" if repere(o).al else "pas d’alarme") + ", %d à l’intérieur" % (repere(o).nu if ville.nuit > 0.6 else repere(o).jo) if repere(o) else "Crocheter la porte"), e, 0.3 if vide(o) else duree_porte(o), cambrioler.bind(o)))
	return L
## les bureaux de cette société les plus proches où il reste quelque chose à prendre
func societe(k: String) -> Dictionary:
	var r := {}; var m := 1e9
	for o in ville.bats: if o.get("boite", "") == k and not vide(o): var e: float = o.porte.distance_to(ici()); if e < m: m = e; r = o
	return r
## la bijouterie du grand coup se visite aussi en client, aux heures d’ouverture
func _vitrine_de(o: Dictionary) -> Dictionary: var r := o.duplicate(); r.salle = "s_montre"; return r
func _mode_de(o: Dictionary) -> Dictionary: var r := o.duplicate(); r.salle = "s_mode"; r.nom = "CHEZ LISON"; return r
func commerce_ouvert() -> bool: return V.heure >= 8.5 and V.heure < 20.0
## repérer un bâtiment depuis le trottoir : ce qu'il y a dedans, qui y dort et quand. Valable trois jours.
func repere(o: Dictionary) -> Dictionary: var r: Dictionary = V.reperes.get(str(o.id), {}); return r if r and V.jour < int(r.fin) else {}
func _observable(p: Vector3, L: Array) -> void:
	var c := Vector2i(int(floor(p.x / 40.0)), int(floor(p.z / 40.0))); var best = null; var bd := 0.9
	for x in range(-1, 2): for z in range(-1, 2): for o in _grille.get(c + Vector2i(x, z), []): var e: float = o.porte.distance_to(p); var k: float = j.avant().dot((o.porte - p).normalized() * Vector3(1, 0, 1)); if e > 2.6 and e < 16.0 and k > bd and _cambriolable(o) and not vide(o) and not repere(o): bd = k; best = o
	if best: L.append(_a("repere%d" % best.id, "Observer : %s" % GENRES.get(best.genre, "ce bâtiment"), 6.0, 3.5, reperer.bind(best)))
const GENRES := {"appart": "un appartement", "maison": "une maison", "villa": "une villa", "bureau": "des bureaux", "entrepot": "un entrepôt", "musee": "le musée", "eglise": "l’église", "boutique": "une boutique"}
func _cambriolable(o: Dictionary) -> bool: return o.get("lieu", "") == "" and not o.has("salle")
func reperer(o: Dictionary) -> void:
	var M := Locaux.creer(o, ville.nuit); var r := {"fin": int(V.jour) + 3, "al": M.alarme, "ri": M.riche, "co": M.butins.any(func(b): return b.type == "coffre"), "jo": _dort(o, M, false).size(), "nu": _dort(o, M, true).size()}; M.free(); if o.genre == "bureau": r.bo = o.boite; r.jo = 7; r.nu = 1
	if o.genre == "entrepot": r.ha = Hangar.sorte(o)
	V.reperes[str(o.id)] = r
	for k in V.reperes.keys(): if V.jour >= int(V.reperes[k].fin): V.reperes.erase(k)
	sons.jouer("ok"); hud.carte(["Modeste", "Des gens aisés", "Une fortune"][r.ri], "Une alarme" if r.al else "Pas d’alarme", _fiche(r) + ". Tu connais les lieux : porte plus rapide pendant trois jours")
static func _fiche(r: Dictionary) -> String:
	if r.has("ha"): return Hangar.N[r.ha] + ". Personne ne dort là" + (", un coffre-fort" if r.co else "")
	if r.has("bo"): return Acces.BOITES[r.bo].n + " : ouvert de 8 h à 19 h, un gardien la nuit" + (", un coffre-fort" if r.co else "")
	var m: String = "Personne ne dort là" if r.jo + r.nu == 0 else "Occupants : %d le jour, %d la nuit" % [r.jo, r.nu]
	return m + (", un coffre-fort" if r.co else "")
func _dort(o: Dictionary, M: Maison, nuit: bool) -> Array:   # [lit, qui] : le même tirage pour le repérage et pour la visite
	var g := RandomNumberGenerator.new(); g.seed = hash("%d %d" % [o.id, V.jour]); var L := []
	for i in mini(Maison.DORMEUR.get(M.genre, 0), M.lits.size()): var x := g.randf(); var q := g.randi() % 4; if (not Clubhouse.ouvert() and (i < 5 or x < 0.5) if M is Clubhouse else x < (0.8 if nuit else 0.22)): L.append([i, q])
	return L
func duree_porte(o: Dictionary) -> float: return (0.7 if repere(o) else 1.0) * {"villa": 7.0, "bureau": 6.0, "musee": 9.0, "boutique": 5.0, "entrepot": 5.0}.get(o.genre, 3.2) * Progression.duree_serrure() * (1.0 - 0.09 * Campagne.niv("crochets"))
func vide(o: Dictionary) -> bool: return V.jour < float(V.vides.get(str(o.id), 0)) and not coop.habitee(int(o.id))   # un ami y est encore : on peut le rejoindre
func _agir(dt: float) -> void:
	_ta -= dt; if j.occupe(): act = null; _ta = 0; return   # la main est en route
	if _ta <= 0:
		_ta = 0.12; var L := actions(); L.sort_custom(func(a, b): return a.d < b.d); var n = L[0] if L else null
		var pareil: bool = n != null and act != null and n.id == act.id
		if pareil: act.f = n.f; act.t = n.t
		else: act = n; tenu = 0
	var o := not robot and (Touches.tient(KEY_E) or Input.is_joy_button_pressed(0, JOY_BUTTON_X)) or appui
	if not o: relache = true; tenu = 0; vole = 0 if not appuiF else vole
	if o and act and relache:
		if tenu == 0 and act.dur > 1.0: sons.jouer("serrure" if act.id in ["maison", "lieu"] else "zip")
		tenu += dt * Conso.vif(); if act.id == "maison" and vie.temoin(j.position, 18.0) and tenu > 1.0: vie.chercher(1); dire("Un passant t’a vu forcer la porte", "bad"); relache = false; tenu = 0; return
		var ge := Gestes.pour(act.id, act.t, act.dur); if etat == "pied" and ge[0] and act.dur > (1.0 if j.tiers else 0.45): j.tient(ge[0])
		if tenu >= act.dur:
			var f: Callable = act.f; tenu = 0; relache = false; act = null; _ta = 0; if ge[1] and etat == "pied" and not robot and not appui and not j.cloue and j.an == "": var ici_ := piece; j.fait(ge[1], ge[2], null, func(): if etat == "pied" and piece == ici_: f.call(), Gestes.QUAND.get(ge[1], 0.3))
			else: f.call()
	# F : monter, forcer une portière
	if auto == null and piece == null:
		var a := _sur(j.position); bord = coop.a_bord(j.position) if coop.A else -1; if bord >= 0: a = null
		elif a and coop.proprietaire(a) >= 0: a = null
		cible = a; var f := not robot and (Touches.tient(KEY_F) or Input.is_joy_button_pressed(0, JOY_BUTTON_Y)) or appuiF
		if not f: vole = 0; relF = true
		elif bord >= 0 and relF: relF = false; vole = 0; _rejoindre(bord)
		elif a and relF and a != fourgon.a:
			if a.culbute(): return
			vole = 0; relF = false; portiere_de(a)   # un seul appui, pour toutes (demande du propriétaire)
var appui := false              # essais : la touche E tenue par le robot
var appuiF := false
var vole := 0.0
var relF := true
var cible: Auto
var bord := -1                 # l'ami arrêté à côté, au volant

# ───── commandes
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if etat == "pied" and parcours.en_cours(): parcours.tourner(e.relative)
		elif etat == "pied": j.regarder(e.relative)
		elif etat in ["auto", "passager"]: _tourner(e.relative)
	elif e is InputEventKey and e.pressed and not e.echo: touche(Touches.de(e))
	elif e is InputEventMouseButton and e.pressed and Touches.de(e): touche(Touches.de(e))
	elif e is InputEventMouseButton and e.pressed and etat in ["pied", "auto", "passager"]:
		if parcours.en_cours() and etat == "pied":
			if e.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: parcours.cliquer()
			elif e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: parcours.roue(1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
			capturer(true); return
		if nature.peche.en_cours(): capturer(true); return
		if e.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not armes.sortie: bagarre.frapper()
		capturer(true); if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and etat == "pied": armes.roue(1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
		elif e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: portiere.roue(1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
	elif e is InputEventJoypadButton and e.pressed: var k: int = {JOY_BUTTON_START: KEY_ESCAPE, JOY_BUTTON_BACK: KEY_M, JOY_BUTTON_B: KEY_C, JOY_BUTTON_DPAD_UP: KEY_T, JOY_BUTTON_RIGHT_STICK: KEY_V, JOY_BUTTON_DPAD_RIGHT: KEY_R, JOY_BUTTON_DPAD_LEFT: KEY_1, JOY_BUTTON_LEFT_SHOULDER: KEY_1, JOY_BUTTON_Y: KEY_F if auto else 0, JOY_BUTTON_RIGHT_SHOULDER: KEY_X}.get(e.button_index, 0); if k: touche(k)
func touche(k: int) -> void:
	if etat == "noir": return
	if etat == "menu":
		if get_viewport().gui_get_focus_owner() is LineEdit and k != KEY_ESCAPE: return
		if (k in [KEY_ESCAPE, KEY_T, KEY_M] or k == KEY_J and menu.id == "poche" or k == KEY_B and menu.id == "gestes") and menu.fermable: fermer()
		return
	if nature.peche.en_cours() and k in [KEY_ESCAPE, KEY_1, KEY_2, KEY_3, KEY_C, KEY_F, KEY_R, KEY_X]:
		if k == KEY_ESCAPE: nature.peche.finir()
		return
	match k:
		KEY_ESCAPE:
			if etat == "pied" and parcours.en_cours(): ouvrir("golf", "arret")
			else: ouvrir("pause")
		KEY_T: ouvrir("telephone")
		KEY_M: if not detenu: ouvrir("carte")
		KEY_V: j.tiers = not j.tiers; Reglages.v.tiers_ville = j.tiers
		KEY_C: j.bas = not j.bas
		KEY_F:
			if auto and auto.vol and not ciel.peut_descendre(auto): return
			if emb.occupe(): return
			if auto and auto.vit.length() < 6.0: relF = false; descendre()
			elif passe >= 0 and coop.auto_de(passe) and coop.auto_de(passe).vol and coop.auto_de(passe).vol.h > 2.5: dire("Pas en plein vol !", "bad")
			elif passe >= 0: relF = false; var ap := coop.auto_de(passe); debarquer(); if ap and ap.vit.length() < 1.6 and Embarque.possible(ap) and not robot: emb.descendre(ap, 1 if (j.position - ap.position).dot(Basis(Vector3.UP, ap.cap) * Vector3.RIGHT) >= 0 else -1)
		KEY_1, KEY_2, KEY_3:
			if etat == "pied": armes.prendre(k - KEY_1)
			else: portiere.prendre(k - KEY_1)
		KEY_R:
			if armes.sortie: armes.recharger()
			elif portiere.sortie: portiere.recharger()
			elif auto: radio = (radio + 1) % RADIOS.size(); dire(RADIOS[radio][0], "aide")
		KEY_X: bagarre.frapper()
		KEY_SPACE when bazar.sauter(): pass
		KEY_SPACE: if etat == "pied" and j.esquiver(): sons.jouer("sac", null, -12.0)
		KEY_B: if auto == null and passe < 0 and sorties.mode == "": ouvrir("gestes")
		KEY_G: y_aller()
		KEY_J: if not detenu and sorties.mode == "" and auto == null: ouvrir("poche")
		KEY_H: if not detenu and sorties.mode == "": sorties.encas()
		KEY_K:
			if auto and auto.modele in Auto.SECOURS: secours.sirene(auto)
			elif auto: sons.jouer("klaxon", auto.position); vie.effrayer(auto.position, 12.0)
## un geste à faire dès que les mains sont libres (après un menu, par exemple) : boire, manger, payer…
var _file: Array = []
var bazar := Bazar.new(self)           # les effets du mode menu
var contact := Contact.new(self)       # se toucher, se bousculer
func geste(k: String, ce := "") -> void: if not robot: _file = [k, ce, 1.5]
func _geste_suivant(dt: float) -> void:
	if _file.is_empty(): return
	if etat == "menu" or etat == "noir": return
	_file[2] -= dt; if etat != "pied" or _file[2] <= 0.0: _file = []; return
	if j.fg.is_empty() and (j.an == "" or j.an.begins_with("assis")): j.fait(_file[0], _file[1]); _file = []
const SANS_PAYER := ["telephone", "casino_jeu", "triche", "carte", "plan", "amis"]   # là, l'argent part sans qu'on ouvre son portefeuille
var _bourse := 0.0
func ouvrir(k: String, a = null) -> void:
	Tactile.couper(self)
	if etat != "menu": _bourse = Campagne.C.argent
	if etat != "menu": avant_menu = etat
	etat = "menu"; act = null; capturer(false); menu.ouvrir(k, a)
func fermer() -> void:
	if etat == "menu" and not menu.id in SANS_PAYER and Campagne.C.argent < _bourse - 0.5 and _file.is_empty(): geste("paie")
	_bourse = Campagne.C.argent
	menu.fermer(); if sorties.mode == "coupe": sorties.lever()
	etat = _debout(); relache = false; relF = false; capturer(true); habit()
## un fondu au noir pendant qu'on change d'endroit
func noir(f: Callable, d := 0.35) -> void:
	Tactile.couper(self)
	etat = "noir"; act = null; if menu.id: menu.fermer()
	if robot:
		f.call(); if etat == "noir": etat = _debout()
		return
	await hud.voile(1.0, d); f.call(); for i in 3: await get_tree().process_frame   # la première image d'un lieu neuf est longue : elle passe dans le noir
	if etat == "noir": etat = _debout()
	capturer(etat != "menu"); await hud.voile(0.0, d)

# ───── voitures : vendre, garer, sortir
func prix_volee(a: Auto) -> float: return roundf(a.prix(0.32 if Progression.acces("garagiste") else 0.14) * Progression.livreur() * (1.15 if V.commerces.c_auto.a_moi else 1.0) * (1.15 if Conseils.dans("auto") else 1.0) * (1.3 if a.modele == V.commande else 1.0) / 10.0) * 10.0
## ce qui attend devant l'atelier de Mirko, à vendre entier ou en morceaux
func devant_atelier() -> Auto:
	for a in laissees: if is_instance_valid(a) and a != mienne and a.position.distance_to(ville.lieux.garage.porte) < 20.0: return a
	return null
static func nb_pieces(m: String) -> int: return clampi(2 + int(Auto.CAT[m][1] / 12000.0), 2, 14)
func prix_demonte(a: Auto) -> float: return roundf(prix_volee(a) * 0.55 / 10.0) * 10.0
func _ceder(a: Auto, x: float) -> bool:
	if vie.etoiles: dire("Mirko : « Pas avec les flics aux fesses ! »", "bad"); return false
	if a.coffre.get("sacs", []): dire("Il reste des sacs dans le coffre : rapporte-les d’abord au QG", "bad"); return false
	if a == auto: _descendre()
	laissees.erase(a); a.queue_free(); Empire.sale(x); Progression.gain("voiture_vendue"); return true
func demonter(a: Auto) -> bool:
	var x := prix_demonte(a); var n := nb_pieces(a.modele); if not _ceder(a, x): return false
	V.pieces += n; sons.jouer("meca"); dire("%s démontée : %s et %d pièces" % [Auto.CAT[a.modele][0], Campagne.eur(x), n], "or"); garder(); return true
func replaquer(a: Auto, i := -1) -> bool:
	if not Empire.payer(PLAQUES, false, "sale"): return false
	if i >= 0: V.garage[i].connue = false
	if a: a.connue = false; a.age = -1e6; a.plaque = Auto.new_plaque()
	sons.jouer("zip"); garder(); return true
const PLAQUES := 250.0
const MOTEUR := [6, 14, 28]            # pièces par niveau de préparation
func preparer(i: int) -> bool:
	var q: Dictionary = V.garage[i]; var n := int(q.get("prep", 0)); if n >= MOTEUR.size() or V.pieces < MOTEUR[n]: return false
	V.pieces -= MOTEUR[n]; q.prep = n + 1; if mienne_i == i and is_instance_valid(mienne) and mienne: mienne.prep = n + 1
	sons.jouer("ok"); garder(); return true
## arrêté : la voiture restée sur place part à la fourrière, les voitures volées sont rendues
func _fourriere(ou: Vector3) -> void:
	gangs.saisie(ou)
	if is_instance_valid(mienne) and mienne and mienne.position.distance_to(ou) < 150.0: mienne.noter(V.garage[mienne_i]); V.garage[mienne_i].four = true; mienne.queue_free(); mienne = null; mienne_i = -1
	for a in laissees.duplicate(): if is_instance_valid(a) and a.position.distance_to(ou) < 150.0: laissees.erase(a); a.queue_free()
func prix_fourriere(i: int) -> float: return roundf((120.0 + Auto.CAT[V.garage[i].m][1] * 0.05) / 10.0) * 10.0
func recuperer(i: int) -> bool:
	if not V.garage[i].get("four", false) or not Empire.payer(prix_fourriere(i), false, "sale"): return false
	V.garage[i].four = false; V.garage[i].connue = false; sons.jouer("ok"); garder(); return true
func vendre_auto() -> void:
	if auto.coffre.get("sacs", []): dire("Il reste des sacs dans le coffre : rapporte-les d’abord au QG", "bad"); return
	var a := auto; if vie.etoiles: dire("Mirko : « Pas avec les flics aux fesses ! »", "bad"); return
	var x := prix_volee(a); _descendre(); laissees.erase(a); a.queue_free(); Empire.sale(x); Progression.gain("voiture_vendue"); sons.jouer("billets"); dire("%s vendue : %s" % [Auto.CAT[a.modele][0], Campagne.eur(x)], "or"); garder()
func prix_plein() -> float: return 0.0 if Societes.a("c_relais") and ville.lieux.has("c_relais") and ville.lieux.c_relais.porte.distance_to(auto.position) < 18.0 else roundf((1.0 - auto.essence) * 85.0)
const LAVAGE := 15.0
func laver(k: String) -> void:
	if auto == null: return
	if not (k == "c_lavage" and V.commerces.c_lavage.a_moi) and not Empire.payer(LAVAGE, false, "sale"): dire("Pas assez d’argent pour le lavage", "bad"); return
	auto.salir(0.0); sons.jouer("ok"); dire("Propre comme un sou neuf", "or")
func faire_le_plein() -> void:
	if not Empire.payer(prix_plein(), false, "sale"): dire("Pas assez d’argent pour le plein", "bad"); return
	auto.essence = 1.0; sons.jouer("ok"); dire("Le plein est fait", "or")
## une voiture qui n'est plus à nous (vendue, offerte) : les numéros des autres suivent
func enlever_auto(i: int) -> void:
	if mienne_i == i and is_instance_valid(mienne) and mienne:
		if auto == mienne: _descendre()
		mienne.queue_free(); mienne = null
	if mienne_i == i: mienne_i = -1
	V.garage.remove_at(i); if mienne_i > i: mienne_i -= 1
	V.auto = mienne_i
	if antre and antre.pont >= i: antre.pont = -1 if antre.pont == i else antre.pont - 1
func rentrer_auto() -> void: var a := auto; a.noter(V.garage[mienne_i]); _descendre(); a.queue_free(); mienne = null; mienne_i = -1; V.auto = -1; dire("Elle est au chaud.", "aide"); garder()
## ta voiture t'attend dehors ; la toute première est offerte : une Twingo 2
func _ma_voiture() -> void:
	if not V.premiere:
		V.premiere = true; V.garage.push_front({"m": "twingo2", "c": "3f73a0", "etat": 0.9}); V.auto = 0
		_apres_carte = "Pixel : « Je t’ai trouvé une Twingo 2. Elle est garée devant, les clés sont dedans. Elle est à toi. »"
	if V.auto >= 0 and V.auto < V.garage.size() and not V.garage[V.auto].get("four", false): sortir_auto(V.auto, _x.get("ou", ""), false)
var _apres_carte := ""
var film: SortiePrison          # l'arrivée, au début d'une carrière
func _bienvenue() -> void:
	hud.carte("Studio des Halles", Empire.jour_nom().capitalize() + ", " + heure_txt(), "Libre, 300 € en poche, tout à refaire"); V.vu.accueil = 1; garder(); var L := [[5.5, _apres_carte], [13.0, "Pixel : « Vole une voiture ou une maison, et rapporte tout ici. Je m’occupe des acheteurs : touche T. »"], [21.0, "Pixel : « Et quand on aura %s, on s’offre un vrai QG. »" % Campagne.eur(Empire.PLANQUE)]]
	get_tree().create_timer(4.6, false).timeout.connect(func(): if is_instance_valid(self): _depart())
	for q in L: get_tree().create_timer(q[0], false).timeout.connect(func(): if is_instance_valid(self) and q[1] != "": hud.info(q[1], "or"))
func sortir_auto(i: int, ou := "garage", dit := true) -> void:
	if V.garage[i].get("four", false): dire("Elle est à la fourrière. Mirko peut la récupérer", "bad"); return
	if is_instance_valid(mienne) and mienne:
		if auto == mienne: _descendre()
		mienne.queue_free()
	var q: Dictionary = V.garage[i]; mienne = Auto.de(q); add_child(mienne); mienne_i = i; V.auto = i; var p := libre(ville.lieux[ou].porte if ou in ville.lieux else j.position); mienne.poser(p[0], p[1])
	if dit: dire("%s t’attend devant" % Auto.CAT[q.m][0], "aide")
func libre(p: Vector3) -> Array:
	# la place de stationnement la plus proche ; ce qui y est garé s'en va
	# à plusieurs, chacun a son rang : l'hôte la plus proche, son premier ami la suivante… même si l'on arrive en même temps sans se voir encore
	var prises := (coop.autos_amis() + laissees).filter(func(a): return is_instance_valid(a)); var L := []
	for i in ville.places.size():
		var q: Array = ville.places[i]; if q.size() > 4: continue   # réservée aux secours
		L.append([Vector2(q[0] - p.x, q[1] - p.z).length_squared(), i])
	L.sort_custom(func(x, y): return x[0] < y[0]); var n: int = L[0][1]; var r0 := Reseau.moi_i if Reseau.actif() else 0
	for k in range(r0, L.size()):
		var q: Array = ville.places[L[k][1]]; if not prises.any(func(a): return Vector2(a.position.x - q[0], a.position.z - q[1]).length() < 3.5): n = L[k][1]; break
	if vie.garees.has(n): if is_instance_valid(vie.garees[n]) and vie.garees[n] != auto: vie.garees[n].queue_free(); vie.garees.erase(n)
	vie.parties[n] = true; coop.dit("place", [n]); var r: Array = ville.places[n]; return [Vector3(r[0], Ville.sol(r[0], r[1]) + 0.02, r[1]), r[2]]
## un taxi : on paie, le temps passe, on arrive
func prix_taxi(p: Vector3) -> float: return roundf(6.0 + ici().distance_to(p) * 0.022)
func taxi(p: Vector3, nom: String) -> void:
	var x := prix_taxi(p); if vie.etoiles: dire("Aucun taxi ne s’arrête quand la police te cherche", "bad"); return
	if not Empire.payer(x, false, "sale"): dire("Le chauffeur veut être payé d’avance", "bad"); return
	noir(_course.bind(p, nom, x))
func _course(p: Vector3, nom: String, x: float) -> void:
	if auto: _descendre()
	if passe >= 0: debarquer()
	Empire.avancer(clampf(ici().distance_to(p) / 4000.0, 0.05, 0.5)); poser(p, j.lacet); hud.carte(nom, "Course : %s" % Campagne.eur(x), "")

# ───── entrer, sortir
func entrer_planque() -> void:
	if vie.etoiles: dire("Pas ici : tu mènerais la police droit au QG", "bad"); return
	if V.balise and (V.fonds or fourgon.pleines(ici(), 60.0)): dire("Il y a une balise dans les sacs : trouve-la avant de rentrer", "bad"); fourgon.balise = 0.0; return
	fourgon.livrer()
	V.gilet = 100.0; V.mun = {}; ranger(); garder(); V.pos = []; voyage.emit("planque", "planque", {"ou": "sortie"})
## ce qu'on rapporte va dans les réserves de la planque
func ranger() -> Dictionary:
	var B: Dictionary = V.get_or_add("butin", {}); var r := {"objets": B.duplicate(), "doses": Empire.total(V.sac)}
	if not Empire.abri(): return _sous_le_lit(B, r)
	for k in B: Campagne.C.stock[k] = int(Campagne.C.stock.get(k, 0)) + int(B[k]); Campagne.tracer(k, mini(int(B[k]), int(V.butin_chaud.get(k, 0))))
	V.butin = {}; V.butin_chaud = {}; for d in V.sac.keys(): var pur: float = V.sac[d].pur; Empire.melanger(V.drogue, d, Empire.retirer(V.sac, d, Empire.place()), pur)
	return r
const LIT := 30.0             # kilos de butin que cache le studio
func _sous_le_lit(B: Dictionary, r: Dictionary) -> Dictionary:
	var kg := 0.0; for k in Campagne.C.stock: kg += Campagne.OBJ[k].p * Campagne.C.stock[k]
	for k in B.keys():
		var n := mini(int(B[k]), int(floorf((LIT - kg) / maxf(0.01, Campagne.OBJ[k].p)))); if n <= 0: continue
		var ch := mini(n, int(V.butin_chaud.get(k, 0))); Campagne.C.stock[k] = int(Campagne.C.stock.get(k, 0)) + n; Campagne.tracer(k, ch); V.butin_chaud[k] = int(V.butin_chaud.get(k, 0)) - ch; kg += n * Campagne.OBJ[k].p; B[k] = int(B[k]) - n
		if B[k] <= 0: B.erase(k); V.butin_chaud.erase(k)
	return r
func braquer(k: String) -> void:
	if Reseau.role == "invite": dire("C’est l’hôte qui donne le départ. Ton idée est envoyée", "aide"); coop.dit("annonce", ["%s propose un coup : %s" % [Reglages.pseudo(), Campagne.LIEUX[k].n], "ok"]); return
	# depuis la rue, avec le plan déjà choisi à la planque
	Campagne.C.cible = k; if Campagne.manque() != "": dire(Campagne.manque(), "bad"); return
	var o := Campagne.options(); if o.badge: V.badges -= 1
	Campagne.partir(); V.pos = []; voyage.emit(k, "casse", o)
func _dedans(P: Piece, p: Vector3, c: float) -> void:
	armes.ranger(); piece = P; add_child(P); var hh = P.get("H"); if hh == null: hh = P.get_script().get_script_constant_map().get("H")
	j.toit = P.o.y + float(hh) if hh != null else INF; ville.visible = false; vie.visible = false; ville.soleil.visible = false; monde.environment = P.env; Reglages.appliquer(P.env, null, get_viewport(), "piece"); j.poser(P.o + p, c); j.bas = false; j.recul = 2.0; for q in clients: q.n.queue_free()
	clients.clear()
func _dehors(o: Dictionary) -> void:
	j.toit = INF; piece.queue_free(); piece = null; bat = {}; ville.visible = true; vie.visible = true; ville.soleil.visible = true; monde.environment = ville.env; Reglages.appliquer(ville.env, ville.soleil, get_viewport(), "ville"); ville.regler_heure(V.heure); j.bas = false; var p: Vector3 = o.porte + o.dir * 1.4; poser(p, atan2(o.dir.x, o.dir.z))
func sortir() -> void: var o := bat; noir(func(): _dehors(o); garder())

# ───── cambriolages
func sac_max() -> float: return Campagne.val("sac") * Progression.sac() + (8.0 if Societes.a("c_demenage") else 0.0)
func poids() -> float:
	var s: float = V.fonds.size() * Fourgon.KILO; var B: Dictionary = V.get("butin", {}); for k in B: s += Campagne.OBJ[k].p * B[k]
	return s
func cambrioler(o: Dictionary) -> void:
	if vide(o): return
	if vie.etoiles: dire("Pas maintenant : la police est dans la rue", "bad"); return
	noir(func(): entrer_maison(o))
func entrer_maison(o: Dictionary) -> void:
	bat = o; var M := Locaux.creer(o, ville.nuit); _dedans(M, M.entree, PI); bruit = 0; reveil = false; alerte = (38.0 * (1.0 - 0.35 * Empire.chaleur(Ville.quartier(o.porte.x, o.porte.z)) / 100.0) + Progression.alarme([Progression.moi()]) + (10.0 if repere(o) else 0.0) + (16.0 if M is Locaux else 0.0)) if M.alarme and not (M is Locaux and Acces.ouvert()) else -1.0; dormeurs = []; if M is Locaux and Acces.ouvert(): M.alarme = false
	for z in _dort(o, M, ville.nuit > 0.6): var q: Array = M.lits[z[0]]; var c := Perso.new(["Male_Adult_08", "Female_Adult_15", "Male_Adult_20", "Female_Adult_05"][z[1]]); c.equiper(null); M.add_child(c); c.chute = 1.0; dormeurs.append({"n": c, "x": q[0].x, "y": q[0].y, "z": q[0].z, "yaw": q[1], "debout": false, "but": Vector3.ZERO}); c.position = q[0]
	coop.entrer(M)
	if M is Locaux: bureaux.entrer(M)
	if M is Clubhouse: membres.entrer(M)
	if M.alarme: dire("Une alarme ! Trouve le boîtier près de la porte, ou fais vite", "bad"); sons.jouer("touche")
	elif not V.vu.has("maison") and not M is Clubhouse: hud.conseil("C pour marcher accroupi : moins de bruit. Remplis ton sac et ressors par la porte.", 8.0); V.vu.maison = 1
func couper(mot: String) -> void: alerte = -1.0; piece.alarme = false; coop._fiche_maison(int(bat.id)).coupee = true; coop.dit("coupee", [int(bat.id)]); sons.jouer("ok"); dire(mot, "or")
func _actions_maison(p: Vector3) -> Array:
	var L := []; var M: Maison = piece; var q := p - M.o; var e := q.distance_to(M.sortie); if e < 1.8: L.append(_a("sortie", "Sortir", e, 0.4, sortir))
	var bo := Vector3(0.9, 0, M.P / 2 - 0.5); var eb := q.distance_to(bo)
	if M.alarme and alerte > 0 and not reveil and eb < 1.5:
		L.append(_a("boitier", "Neutraliser l’alarme", eb - 0.6, 6.5 * Progression.duree_serrure(), func(): couper("Alarme coupée"); Progression.gain("serrure")))
		if V.badges > 0 and M.genre in ["bureau", "musee"]: L.append(_a("badge", "Passer le badge volé", eb - 0.8, 0.6, func(): V.badges -= 1; couper("Badge accepté : l’alarme est coupée")))
		if Acces.nb("codes"): L.append(_a("code", "Taper un code volé", eb - 0.9, 0.6, func(): if Acces.user("codes"): couper("Le bon code du premier coup. Alarme coupée")))
	if M is Locaux: bureaux.actions(q, L)
	if M is Clubhouse: membres.actions(q, L)
	for b in M.butins: var d := Vector2(b.p.x - q.x, b.p.z - q.z).length(); if d < 1.55 and not b.get("pris", false): L.append(_a("butin%d" % hash(b.p), b.n, d + (0.0 if j.avant().dot((b.p - q).normalized()) > 0.3 else 1.0), b.dur * (Progression.duree_serrure() if b.type == "coffre" else 1.0), prendre.bind(b)))
	return L
func prendre(b: Dictionary) -> void:
	if V.get("butin", {}).is_empty(): V.butin_chaud = {}
	b.pris = true; bruit += b.bruit * 0.6 * Progression.bruit(); var B: Dictionary = V.get_or_add("butin", {}); var mots := []; var reste := {}
	for k in b.obj:
		for i in b.obj[k]:
			if poids() + Campagne.OBJ[k].p > sac_max(): reste[k] = int(reste.get(k, 0)) + 1
			else:
				B[k] = int(B.get(k, 0)) + 1; if (piece as Maison).riche == 2 and Campagne.bijou(k): V.butin_chaud[k] = int(V.butin_chaud.get(k, 0)) + 1
		if int(b.obj[k]) - int(reste.get(k, 0)) > 0: mots.append(Campagne.OBJ[k].n + (" × %d" % b.obj[k] if b.obj[k] > 1 else ""))
	if b.cash > 0: Empire.sale(b.cash); mots.append(Campagne.eur(b.cash)); sons.jouer("billets"); b.cash = 0.0
	elif mots: sons.jouer("sac")
	if reste: b.pris = false; b.obj = reste; dire("Sac plein", "bad")
	if b.type == "coffre": Progression.gain("coffre")
	if b.type == "donnees" and randf() < 0.55: Empire.badge()
	if b.has("noeud") and b.pris and is_instance_valid(b.noeud): b.noeud.queue_free()
	if b.has("vol") and not b.get("donne", false): b.donne = true; Acces.gagner(b.vol, b.nb); mots.append("Plans des agences" if b.vol == "plans" else Acces.SORTES[b.vol].n)
	if b.get("badge", false) and piece is Locaux: b.badge = false; bureaux.badge = true; mots.append("Un badge")
	if piece is Clubhouse: membres.pris(b)
	coop.prendre(b); dire(", ".join(mots) if mots else "Rien d’intéressant", "or" if mots else ""); piece.set_meta("vole", int(piece.get_meta("vole", 0)) + (1 if mots else 0))
	if piece.get_meta("vole", 0) == 2 and piece is Clubhouse: Progression.gain("maison", "", 1.0); Empire.chauffer("Campagne", 6.0); Empire.stat("maisons", 1); piece.set_meta("vole", 3)
	elif piece.get_meta("vole", 0) == 2: V.vides[str(bat.id)] = V.jour + 7; Progression.gain("maison", "", clampf((piece as Maison).riche / 2.0, 0.15, 1)); Empire.chauffer(Ville.quartier(bat.porte.x, bat.porte.z), 9.0); Empire.stat("maisons", 1)
func _cambriole(dt: float) -> void:
	if piece is Locaux or piece is Clubhouse:
		(membres if piece is Clubhouse else bureaux).pas(dt); if piece == null or etat == "menu": return
	var k := Progression.bruit(); bruit = maxf(0, bruit - dt * 7.0) + (0.0 if j.mv < 0.3 else (1.5 if j.bas else (26.0 if j.mv > 4 else 10.5))) * k * dt; if tenu > 0 and act: bruit += dt * (2.0 if act.id != "boitier" else 0.5)
	if act and tenu > 0 and act.dur > 10: bruit += dt * 12.0 * k
	for d in dormeurs:
		var n: Perso = d.n; var e := Vector2(d.x + piece.o.x - j.position.x, d.z + piece.o.z - j.position.z).length()
		if not d.debout:
			if bruit > 52.0 + e * 2.2: d.debout = true; d.y = 0.0; d.x += sin(d.yaw + PI / 2) * 0.9; if not reveil: sons.jouer("aie", n.global_position); reveiller(); coop._fiche_maison(int(bat.id)).reveil = true; coop.dit("reveil", [int(bat.id)])
			n.vivre({"x": d.x, "y": d.y, "z": d.z, "yaw": d.yaw, "an": "" if d.debout else "lie", "mv": 0.0}, dt, false)
		else: d.yaw = lerp_angle(d.yaw, atan2(j.position.x - piece.o.x - d.x, j.position.z - piece.o.z - d.z), dt * 5); n.vivre({"x": d.x, "y": 0.0, "z": d.z, "yaw": d.yaw, "an": "phone" if alerte > 0 else "panic", "mv": 0.0}, dt, false)
	if alerte > 0:
		alerte -= dt
		if alerte <= 0: alerte = -2.0; vie.chercher(2); dire("La police arrive. Sors de là !", "bad"); prisT = 26.0
	if alerte == -2.0: prisT -= dt; if prisT <= 0: _arrete(vie.etoiles)   # ils entrent
var prisT := 0.0
func reveiller(mot := "Quelqu’un s’est réveillé ! Il appelle la police") -> void:
	reveil = true; alerte = 14.0; dire(mot if not piece is Locaux or mot.begins_with("Le gardien") or mot.begins_with("On t") else "L’alerte est donnée ! La police est prévenue", "bad"); sons.jouer("sting"); if piece is Locaux: bureaux.alarme()
	if piece is Clubhouse: membres.alarme()

# ───── coins de vente
func point(k: String) -> Vector3: var c: Array = Empire.POINTS[k].c; return Ville.dans(c[0], c[1], Vector3(-9.0, 0.13, 23.4))
func proche() -> String:
	for k in Empire.POINTS: if point(k).distance_to(ici()) < 26.0: return k
	return ""
func _affaires(dt: float) -> void:
	_tcs -= dt; if _tcs <= 0: _tcs = 1.0; _conseils()
	# les clients viennent quand on a de quoi vendre
	var k := proche(); _tc -= dt
	if k and auto == null and _tc <= 0 and clients.size() < 3 and Empire.total(V.sac) >= 1 and vie.etoiles == 0:
		var L = V.sac.keys().filter(func(d): return V.sac[d].g >= 1 and Empire.POINTS[k].gout.get(d, 0) > 0); var p: Dictionary = V.points[k]; _tc = randf_range(4.0, 9.0) / clampf(p.clients * (1.4 if V.heure > 17 or V.heure < 2 else 0.8), 0.25, 1.5)
		if L: var d: String = L.pick_random(); var n := Perso.new(Vie.GENS.pick_random()); n.equiper(null); add_child(n); var s := 1 if randf() < 0.5 else -1; n.position = point(k) + Vector3(s * 24.0, 0, 0.6); clients.append({"n": n, "d": d, "q": {"herbe": [2, 3, 5, 10], "cocaine": [1, 1, 2, 3], "ecstasy": [1, 2, 3, 6], "champi": [2, 3, 5]}[d].pick_random(), "etat": "vient", "yaw": 0.0, "t": 0.0, "k": k, "s": s})
	for c in clients.duplicate():
		var n: Perso = c.n; var p := n.position; c.t += dt; var but: Vector3 = j.position if c.etat != "part" else point(c.k) + Vector3(c.s * 40.0, 0, 0.6); var d := Vector3(but.x - p.x, 0, but.z - p.z); var l := d.length(); var mv := 1.45 if l > (1.5 if c.etat != "part" else 0.5) else 0.0
		if c.etat == "vient" and l < 1.7: c.etat = "attend"; c.t = 0.0
		if c.etat == "attend" and (c.t > 16.0 or l > 9.0) or c.etat == "vient" and c.t > 40.0 or vie.etoiles and c.etat != "part": c.etat = "part"
		if c.etat == "part" and (l < 1.0 or vie.dist(p) > 60): n.queue_free(); clients.erase(c); continue
		if l > 0.1: c.yaw = lerp_angle(c.yaw, atan2(d.x, d.z), 1 - exp(-dt * 7))
		if mv > 0 and c.etat != "attend": p += Vector3(sin(c.yaw), 0, cos(c.yaw)) * mv * dt
		else: mv = 0.0
		n.vivre({"x": p.x, "y": Ville.sol(p.x, p.z), "z": p.z, "yaw": c.yaw, "an": "", "mv": mv}, dt, false)
func _offre_txt(c: Dictionary) -> String: var D: Dictionary = Empire.DROGUES[c.d]; return "Vendre %d %s de %s" % [c.q, D.u, D.n.to_lower()] if D.u == "g" else "Vendre %d %s" % [c.q, D.u]
func vendre_client(c: Dictionary) -> void:
	var r := Empire.vente(c.d, V.sac, Empire.POINTS[c.k].pur, 1.0, c.q); c.etat = "part"; c.t = 0.0; if not r.ok: dire(r.mot, "bad"); return
	sons.jouer("billets"); dire("+ %s   « %s »" % [Campagne.eur(r.prix), r.mot], "or"); var p: Dictionary = V.points[c.k]; chauffe(0.5); p.clients = clampf(p.clients + 0.01, 0, 1); p.bande = maxf(0, p.bande - 0.6); p.chaud += 0.6; gangs.vendu(c.k)
	if r.balance: vie.chercher(1); dire("C’était une balance. La police est prévenue", "bad")
	elif r.embrouille: blesser(18.0); var x := roundf(minf(Campagne.C.argent * 0.05, 300)); Campagne.C.argent -= x; dire("Il n’a pas aimé la qualité : tu y laisses %s" % Campagne.eur(x), "bad")
func prendre_caisse(i: int) -> void:
	var c: Array = dehors.caisses[i]; var D: Dictionary = Empire.DROGUES[c[2]]; var n := minf(D.caisse, POCHES * (3.0 if _sur(j.position, 14.0) and a_soi(_sur(j.position, 14.0)) else 1.0) - Empire.total(V.sac)); if n < 10: dire("Tu ne peux rien porter de plus", "bad"); return
	Empire.melanger(V.sac, c[2], n, randf_range(0.78, 0.94)); V.vides["caisse%d" % i] = 1 if c[0] in Empire.ZONES else int(V.jour) + Nature.PLEIN; if not c[0] in Empire.ZONES: nature.alerte(c[0])
	sons.jouer("sac"); dire("+ %d %s de %s" % [int(n), D.u, D.n.to_lower()], "or"); if randf() < 0.45: vie.chercher(2)
## les gens qui montrent que ça tourne : vendeurs, files d'attente, videurs
func _rue() -> void:
	var p := ici(); var veut := {}
	for k in Empire.POINTS:
		if point(k).distance_to(p) > 80 or V.attaque != null and V.attaque.k == k: continue   # attaqués, les vendeurs ont filé
		if V.points[k].equipe: veut["p_" + k] = [point(k), mini(3, V.points[k].equipe + 1), k]
		elif Bandes.tient(k): veut["pr_" + k] = [point(k), 0, k]
	for k in nuit.soirees(): if nuit.porte(k).porte.distance_to(p) < 85: veut["f_" + k] = [nuit.porte(k).porte, 9 if k != "velvet" else 6, k]
	for n in figurants.keys(): if not veut.has(n): for q in figurants[n]: q.queue_free()
	for n in figurants.keys(): if not veut.has(n): figurants.erase(n)
	for n in veut: if not figurants.has(n): figurants[n] = _groupe(n[0] == "p", veut[n])
func _groupe(coin: bool, q: Array) -> Array:
	var L := []
	if coin:
		var s := MeshInstance3D.new(); s.mesh = Maison.mesh("sofa_02"); s.position = q[0] + Vector3(-2.2, 0, -0.9); add_child(s); L.append(s); var c := MeshInstance3D.new(); c.mesh = Maison.mesh("wooden_crate_01"); c.position = q[0] + Vector3(-0.4, 0, -0.9); add_child(c); L.append(c)
		for i in q[1]: L.append(_figurant(["Male_Adult_18", "Male_Adult_04", "Male_Adult_13"][i], q[0] + Vector3(-1.4 + i * 1.3, 0, 0.3 * (i % 2)), 0.0, ["idle_look_around_01", "cell_phone_talk_01", "idle_neutral_03"][i]))
		return L
	var o: Dictionary = nuit.porte(q[2]); var r := Vector3(o.dir.z, 0, -o.dir.x); var y := atan2(o.dir.x, o.dir.z)
	L.append(_figurant("Security_Male_01", o.porte + o.dir * 0.7 + r * 1.0, y, "idle_neutral_01")); L.append(_figurant("Business_Male_03", o.porte + o.dir * 0.7 - r * 1.0, y, "idle_look_around_01"))
	for i in q[1]: L.append(_figurant(Club.GENS[(i * 3 + hash(q[2]) % 5) % Club.GENS.size()], o.porte + o.dir * (1.1 + 0.25 * (i % 2)) + r * (2.3 + i * 0.85), y - PI / 2 + (i % 3 - 1) * 0.5, ["idle_neutral_03", "gestic_listen_nervous_01", "cell_phone_talk_01", "idle_neutral_01"][i % 4]))
	var l := OmniLight3D.new(); l.light_color = {"neon": Color(1, 0.15, 0.6), "velvet": Color(1, 0.25, 0.25), "techno": Club.COUL[nuit.site() if nuit.site() in Club.COUL else "techno"][0]}[q[2]]; l.light_energy = 5.0; l.omni_range = 13; l.position = o.porte + o.dir * 2.4 + Vector3.UP * 3.0; add_child(l); L.append(l); return L
func _figurant(m: String, p: Vector3, r: float, a: String) -> Perso: var n := Perso.new(m); add_child(n); n.position = Vector3(p.x, Ville.sol(p.x, p.z), p.z); n.rotation.y = r; n.ap.play(a); n.ap.seek(randf() * 4.0); return n

# ───── la nuit
# ───── la justice
func _arrete(n: int) -> void:
	if detenu or etat == "menu" and (not Reseau.a_plusieurs() or menu.id == "arrete"): return
	a_terre = false; j.terre = 0.0; if passe >= 0: debarquer()
	traque.perdre("Arrêté pendant la fuite"); aventure.rater("La police t’a eu")
	if auto: _descendre()
	j.bouge = Vector2.ZERO; sons.jouer("sting"); if piece: _dehors(bat)
	ouvrir("arrete", n)
func payer_amende(n: int) -> void:
	_fourriere(ici())
	var x := Empire.amende(n); Campagne.C.argent = maxf(0, Campagne.C.argent - x); var s := Empire.saisir(); V.butin = {}; V.prises = []; vie.calmer(); noir(func(): poser(place_de("avocat")[0], place_de("avocat")[1]); Empire.avancer(1.5); hud.carte("Relâché", "Amende : %s" % Campagne.eur(x), ("Saisi : %d doses et %s" % [int(s.doses), Campagne.eur(s.argent)]) if s.doses or s.argent else "")); garder()
func aller_en_prison(n: int) -> void:
	Antenne.fait("arrete")
	_fourriere(ici())
	Empire.saisir(); V.butin = {}; V.prises = []; vie.calmer(); V.prison = Taule.neuve(Empire.peine(n)); Empire.stat("prison", V.prison.reste); noir(_entrer_taule, 0.8)
func _entrer_taule() -> void:
	var P := Prison.new(); detenu = Detenu.new(self, P); habit(); _dedans(P, P.pts.arrivee, PI); add_child(detenu); hud.carte("Maison d’arrêt de Valmère", "%d jours" % V.prison.reste, "Cellule %d, rez-de-chaussée" % Prison.numero(Prison.MOI)); garder()
## dehors, tout de suite : la planque, l'argent et les voitures n'ont pas bougé
func liberer(paye: bool) -> void:
	if paye: var x := Empire.honoraires(); if not Empire.payer(x, false, "sale"): dire("Maître Ferrand veut être payé d’abord : %s" % Campagne.eur(x), "bad"); return
	Empire.sale(V.prison.argent); V.prison = null; noir(func(): detenu.queue_free(); detenu = null; _dehors(geole.porte()); habit(); hud.carte("Libre", Empire.jour_nom().capitalize() + ", " + heure_txt(), "La ville est à l’est. Un taxi peut venir te chercher : T, téléphone"); garder(), 0.7)
func quitter() -> void: garder(); Reseau.fermer(); get_tree().paused = false; voyage.emit("planque", "titre", {})
func _exit_tree() -> void:
	membres.free(); fourgon.confier(true); if Reseau.rue == coop: Reseau.rue = null
	if Empire.nouvelle.is_connected(_nouvelle): Empire.nouvelle.disconnect(_nouvelle)
