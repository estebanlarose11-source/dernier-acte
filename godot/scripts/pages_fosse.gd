class_name PagesFosse extends RefCounted
## Les pages de la Fosse : le guichet des paris et le soigneur. m : MenuVille.
var m: MenuVille
var jv: JeuVille
const L := MenuVille.L
func _init(x: MenuVille) -> void: m = x; jv = x.jv
func _petit(p: Node, t: String, w := L - 70) -> void: m._txt(p, t, 21, null, Color(Hud.IVOIRE, 0.8), w)
func book() -> void:
	var A := jv.arene; var c := A.c(); var f := Fosse.F(); var v := m._page("Le guichet", "« Rouge ou bleu. Un seul remonte. Je paie comptant, je ne discute pas. »"); var b := m._boite(v, Color(Hud.OR, 0.10)); var h := m._ligne(b)
	m._etire(m._txt(h, "Ta mise", 26, Hud.T2, Hud.OR)); m._b(h, "−", func(): A.regler_mise(-1); m.refaire(), A.mise > Fosse.MIN, 26); m._txt(h, Campagne.eur(A.mise), 30, Hud.T1); m._b(h, "+", func(): A.regler_mise(1); m.refaire(), A.mise < Fosse.MAX, 26)
	_petit(b, "Le gong sonne dans %d secondes." % maxi(0, ceili(A.reste())) if Fosse.potentiel() else "« Tu m’as assez coûté pour cette nuit. Reviens demain. »")
	for i in 2:
		var q: Dictionary = c.L[i]; var co := Color("ff5a44") if i == 0 else Color("6aa8ff"); b = m._boite(v, Color(co, 0.12)); h = m._ligne(b); m._etire(m._txt(h, q.n, 28, Hud.T2, co)); m._txt(h, "%.2f" % c.cotes[i], 32, Hud.T1, Hud.OR)
		_petit(b, ("%d victoires" % q.vic if q.vic > 1 else ("Une victoire" if q.vic else "Premier combat")) + ("" if q.soir == 0 else (". Déjà un combat ce soir : il fatigue" if q.soir == 1 else ". Déjà %d combats ce soir : il est usé" % q.soir)))
		for z in [["Force", q.force], ["Vitesse", q.vite], ["Encaisse", q.dur]]: h = m._ligne(b); var t := m._txt(h, z[0], 20, null, Color(Hud.IVOIRE, 0.8)); t.custom_minimum_size.x = 120; var g := VBoxContainer.new(); m._etire(g); g.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(g); m._jauge(g, z[1] / 10.0, co)
		_pari(b, str(i), c.cotes[i])
	b = m._boite(v); h = m._ligne(b); m._etire(m._txt(h, "Fini avant %d secondes" % int(Fosse.AVANT), 26, Hud.T2)); m._txt(h, "%.2f" % c.vite, 30, Hud.T1, Hud.OR); _pari(b, "vite", c.vite)
	b = m._boite(v); m._couple(b, "Cette nuit", ("+ " if f.net >= 0 else "− ") + Campagne.eur(absf(f.net)), Hud.OR if f.net >= 0 else Hud.ROUGE.lightened(0.3)); m._couple(b, "Paris gagnés et perdus", "%d et %d" % [f.gagnes, f.perdus]); if f.top > 0: m._couple(b, "Ton plus beau coup", Campagne.eur(f.top))
func _pari(b: Node, k: String, co: float) -> void:
	var A := jv.arene; if A.paris.has(k): m._txt(b, "Misé : %s, pour toucher %s" % [Campagne.eur(A.paris[k].x), Campagne.eur(A.paris[k].x * co)], 22, Hud.T2, Hud.OR); return
	m._b(b, "Miser %s   (pour toucher %s)" % [Campagne.eur(A.mise), Campagne.eur(A.mise * co)], func(): if not A.miser(k): m.mot = "« Montre ton liquide d’abord. »"; jv.sons.jouer("non"); m.refaire() else: m.refaire(), A.ouverts() and Fosse.potentiel())
func soin() -> void:
	var A := jv.arene; var c := A.c(); var su: bool = Fosse.F().su == c.n; var L2 := []
	L2.append(["Un tuyau sur ces deux-là ?", "Déjà payé" if su else Campagne.eur(Fosse.TUYAU), func(): m.mot = Fosse.su(c) if su else Fosse.tuyau(c); if m.mot == "": m.mot = "« Rien sans rien. »"; m.refaire() else: jv.sons.jouer("billets"); m.refaire(), A.ouverts() and (su or Empire.peut(Fosse.TUYAU))])
	L2.append(["Recouds-moi", "150 €, sans questions", func(): if Empire.payer(150.0, false, ""): jv.V.sante = 100.0; m.mot = "« Voilà. T’évites la pluie deux jours. »"; jv.garder(); m.refaire(), jv.V.sante < 99.0 and Empire.peut(150.0)])
	if not Reseau.a_plusieurs(): L2.append(["Fais sonner le gong", "Commencer tout de suite", func(): A.gong(); jv.fermer(), A.reste() > 6.0])
	m._face("Doc", "Le soigneur", Fosse.su(c) if su else ("« Je recouds ceux qui remontent. Les autres… »" if A.ouverts() else "« Pas maintenant. Regarde. »"), L2)
