class_name Crise extends Node3D
## L'alerte en cours, vue de la rue : les hommes de la bande devant la porte (gangs.gd les fait vivre), puis les gestes à faire, le GPS, le repère et l'appel de l'adjoint. Les règles sont dans alertes.gd.
const DUREE := 2.4
var jv; var appel: Appel
var _g: Array = []; var _k := ""; var _t := 0.0; var _mien := ""
func _init(j) -> void: jv = j; name = "Crise"
func _ready() -> void:
	appel = Appel.new(func(): jv.ouvrir("telephone", "adjoint"), func(): return jv.etat in ["pied", "auto"] and jv.vie.etoiles == 0 and jv.detenu == null, jv.sons); add_child(appel); Alertes.calme = calme
func calme() -> bool: return jv.vie.etoiles == 0 and jv.detenu == null and not jv.traque.res and not jv.aventure.objectif() and jv.etat != "noir" and not jv.gangs.a_moi_convoi() and Tournee.R().is_empty()
func ou() -> Variant: var a := Alertes.E(); return jv.place_de(a.ou)[0] if a and jv.ville.lieux.has(a.ou) else null
func guider() -> void: var p = ou(); if p != null: jv.guide.aller(p, Alertes.T[Alertes.E().t][0])
func pas(dt: float) -> void:
	_t -= dt; if _t > 0.0: return
	_t = 0.5; appel.pas(0.5); var a := Alertes.E(); var k := "%.2f/%s" % [float(a.deb), a.t] if a else ""
	if k != _k: _k = k; _vider()
	if a.is_empty(): if _mien: _mien = ""; jv.guide.effacer()
	if a.is_empty(): return
	if a.mode == "moi" and _mien != k: _mien = k; guider()
	var p = ou(); if p == null or a.mode in ["adj", "pnj"]: return
	var pres: bool = jv.piece == null and p.distance_to(jv.ici()) < 70.0
	if pres: a.fin = maxf(float(a.fin), Empire.temps() + 0.3)      # quelqu'un est là : c'est ici que ça se règle
	if pres and _g.is_empty(): _poser(a)
	for i in _g.size(): _g[i].visible = i >= int(a.fait)
func _vider() -> void:
	for n in _g: if is_instance_valid(n): n.queue_free()
	_g = []
func place(i: int) -> Vector3:
	var o: Dictionary = jv.ville.lieux[Alertes.E().ou]; var c := Vector3(o.dir.z, 0, -o.dir.x); var p: Vector3 = o.porte + o.dir * 1.2 + c * [-2.3, 2.3, 3.6][i % 3]; p.y = Ville.sol(p.x, p.z); return p
## ce qui attend à la porte : des gens à délivrer ou à écouter, des caisses à sortir
func _poser(a: Dictionary) -> void:
	var o: Dictionary = jv.ville.lieux[a.ou]; var y := atan2(o.dir.x, o.dir.z)
	for i in Alertes.gestes().size():
		var n := Node3D.new(); add_child(n); n.position = place(i); n.rotation.y = y; _g.append(n)
		if a.t in ["otages", "disparu", "conflit", "rachat"]:
			var p: Perso; if a.t == "disparu" and Salaries.L().has(a.k): p = Mines.perso(int(Salaries.L()[a.k].vis))
			else: p = Perso.new("Business_Male_05" if a.t == "rachat" else ["Meshy_Female_Nadia", "Male_Adult_10"][i % 2] if a.t == "otages" else ["Construction_Male_02", "Male_Adult_08"][i % 2]); p.equiper(null)
			n.add_child(p); if p.has_meta("mine"): Mines.habiller(p)
			p.jouer(Perso.CLIPS.get("panic" if a.t in ["otages", "disparu"] else ("phone" if a.t == "rachat" else "idle"), "idle_neutral_01"))
		elif a.t == "crise" and i == 0: var b := MeshInstance3D.new(); var m := BoxMesh.new(); m.size = Vector3(0.45, 0.65, 0.18); b.mesh = m; var s := StandardMaterial3D.new(); s.albedo_color = Color("5c6a70"); s.metallic = 0.6; s.roughness = 0.45; b.material_override = s; b.position = Vector3(0, 1.35, -1.05); n.add_child(b)
		else: Materiel.poser(n, "colis", Vector3.ZERO, 0.3, 1.7, 1); Materiel.poser(n, "colis", Vector3(0.05, 0.42, 0.02), -0.2, 1.4, 1)
## les hommes de la bande, appelés par Gangs._peupler
func hommes(p: Vector3) -> void:
	var a := Alertes.E(); if a.is_empty() or a.g == "" or a.mode in ["adj", "pnj"] or int(a.reste) <= 0 or not jv.ville.lieux.has(a.ou): return
	var o: Dictionary = jv.ville.lieux[a.ou]; if o.porte.distance_to(p) > Gangs.VUE: return
	var c := Vector3(o.dir.z, 0, -o.dir.x)
	for i in int(a.nb):
		var id := Gangs._id("alerte", a.g, i); var cle := "%d-%.2f" % [id, float(a.deb)]; if jv.gangs._hs.has(cle) or jv.gangs._la(id) or jv.gangs.miens("alerte", a.ou).size() >= int(a.reste): continue
		var q: Vector3 = o.porte + o.dir * (2.6 + 0.8 * (i % 2)) + c * (-2.6 + i * 1.6); jv.gangs._homme("alerte", a.g, a.ou, i, id, q, q, cle, i == 0 and int(a.sev) >= 3 or Bandes.arme(a.g, i))
func actions(p: Vector3, L: Array) -> void:
	var a := Alertes.E(); if a.is_empty() or a.mode in ["adj", "pnj"] or int(a.reste) > 0 or jv.piece: return
	var G := Alertes.gestes(); var i := int(a.fait); if i >= G.size() or not jv.ville.lieux.has(a.ou): return
	var d := place(i).distance_to(p); if d < 2.6: L.append(jv._a("alerte_%d" % i, G[i], d * 0.3, DUREE, _fait))
func _fait() -> void:
	jv.sons.jouer("ok"); if Alertes.E() and Alertes.E().mode == "": Alertes.y_aller()
	Alertes.geste()
func objectif() -> Array:
	var a := Alertes.E(); if a.is_empty() or a.mode != "moi": return []
	var n: String = Alertes.T[a.t][0]; if int(a.reste) > 0: return [n, "Va sur place et fais-les partir : encore %d homme%s, %d minutes" % [int(a.reste), "s" if a.reste > 1 else "", Alertes.reste()]]
	return [n, "%s (%d sur %d)" % [Alertes.gestes()[int(a.fait)], int(a.fait) + 1, Alertes.gestes().size()]] if int(a.fait) < Alertes.gestes().size() else []
func reperes() -> Array:      # [où, texte, couleur, signe], comme Gangs.reperes
	var a := Alertes.E(); var p = ou(); if a.is_empty() or p == null or a.mode in ["adj", "pnj"]: return []
	var q: Vector3 = place(int(a.fait)) if int(a.reste) <= 0 and int(a.fait) < Alertes.gestes().size() and p.distance_to(jv.ici()) < 40.0 else p
	return [[q + Vector3.UP * 0.2, "%s, encore %d min" % [Alertes.T[a.t][0], Alertes.reste()], Color("ff4a3a"), "!"]]
