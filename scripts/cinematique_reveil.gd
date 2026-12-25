extends Node
# Cinématique : avance toute seule (toucher l'écran pour accélérer)

var presse := false

var junior: CharacterBody3D
var corps: Node3D
var camera: Camera3D
var noir: ColorRect
var texte: Label

func _ready() -> void:
	junior = get_node("../Junior")
	corps = junior.get_node("CorpsJunior")
	var repos := corps.transform
	_creer_ecran()
	camera = Camera3D.new()
	add_child(camera)
	get_node("../InterfaceTactile").visible = false
	junior.set_physics_process(false)
	corps.visible = false

	# Plan 1 : la maison au lever du jour
	_plan(Vector3(7, 4.5, 9), Vector3(0, 1.5, -3), Vector3(3, 3.5, 7), 6.0)
	await _dire("Narrateur", "Avant tout ça, j'étais un garçon comme les autres.")
	# Plan 2 : Junior dort, vu de haut
	await _fondu(1.0)
	junior.position = Vector3(0, 0.75, -6) # le toit se cache quand il entre
	corps.global_position = Vector3(-1.2, 0.55, -6.1) # couché sur le lit
	corps.rotation = Vector3(-PI / 2, 0, 0)
	corps.visible = true
	_plan(Vector3(0.6, 2.6, -5), Vector3(-1.2, 0.5, -6.8), Vector3(-0.2, 1.7, -5.8), 5.0)
	await _fondu(0.0)
	_placer("Maman", -2.6, -2.0)
	await _dire("Maman", "Junior ! Tu vas être en retard à l'école !")
	await _dire("Junior", "Mmh… Encore cinq minutes, maman.")
	await _dire("Maman", "Cinq minutes ? Je t'apporte le seau d'eau !")
	await _dire("Junior", "Je suis levé ! Je suis levé !")

	# Petit-déjeuner au salon
	await _fondu(1.0)
	corps.transform = repos
	junior.position = Vector3(-1.8, 0.75, -2.4)
	_placer("Papa", -4.4, -1.4)
	_placer("Sarah", -3.2, -2.9)
	_plan(Vector3(-1.2, 2.3, -0.3), Vector3(-3.2, 0.9, -2.2), Vector3(-1.5, 2.1, -0.4), 4.0)
	await _fondu(0.0)
	await _dire("Sarah", "Papa, grand frère a mis sa chemise à l'envers !")
	await _dire("Junior", "C'est la nouvelle mode. Tu ne peux pas comprendre.")
	await _dire("Papa", "Alors la mode, c'est d'avoir l'étiquette sous le menton ?")
	await _dire("Maman", "Mon fils, le premier de sa classe… mais pas pour s'habiller.")
	await _dire("Sarah", "Ce soir, tu m'aides pour mes devoirs ?")
	await _dire("Junior", "Oui, promis. Si tu arrêtes de te moquer.")
	await _dire("Papa", "Tiens, ton transport. Et choisis bien tes amis.")
	await _dire("Junior", "Oui papa.")

	# Retour au jeu
	await _fondu(1.0)
	junior.find_children("*", "Camera3D", true, false)[0].make_current()
	junior.set_physics_process(true)
	get_node("../InterfaceTactile").visible = true
	texte.get_parent().visible = false
	await _fondu(0.0)
	noir.get_parent().queue_free()
	camera.queue_free()

func _creer_ecran() -> void:
	var ecran := CanvasLayer.new()
	ecran.layer = 10
	add_child(ecran)
	noir = ColorRect.new()
	noir.color = Color.BLACK
	noir.set_anchors_preset(Control.PRESET_FULL_RECT)
	noir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ecran.add_child(noir)
	var bandeau := PanelContainer.new()
	bandeau.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bandeau.offset_top = -140
	bandeau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ecran.add_child(bandeau)
	texte = Label.new()
	texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.add_theme_font_size_override("font_size", 28)
	bandeau.add_child(texte)
	create_tween().tween_property(noir, "modulate:a", 0.0, 1.5)

# Caméra de "depart" vers "arrivee", en regardant "cible"
func _plan(depart: Vector3, cible: Vector3, arrivee: Vector3, duree: float) -> void:
	camera.look_at_from_position(depart, cible)
	camera.make_current()
	create_tween().tween_property(camera, "position", arrivee, duree)

func _placer(nom: String, x: float, z: float) -> void:
	var p: Node3D = get_node("../" + nom)
	p.position = Vector3(x, p.position.y, z)

# La caméra vise celui qui parle, puis on attend selon la longueur
func _dire(nom: String, phrase: String) -> void:
	texte.text = nom + " : " + phrase
	if nom != "Narrateur":
		_viser(nom)
	presse = false
	var reste := 1.8 + phrase.length() * 0.06
	while reste > 0.0 and not presse:
		await get_tree().process_frame
		reste -= get_process_delta_time()

func _viser(nom: String) -> void:
	var p: Node3D = get_node("../" + nom)
	var tete := p.global_position
	var recul := Vector3(0.5, 0.35, 1.3)
	if nom == "Junior":
		tete.y += 0.15
		if absf(corps.rotation.x) > 1.0: # couché
			tete = Vector3(-1.2, 0.65, -6.9)
			recul = Vector3(0.9, 1.0, 0.8)
	else:
		tete.y *= 1.6 # hauteur du visage
	# Devant le personnage, du côté du centre de la famille
	if junior.position.z > -4.0:
		var vers := Vector3(-3.0, tete.y, -2.0) - tete
		if vers.length() > 0.2:
			recul = vers.normalized() * 1.4 + Vector3(0, 0.3, 0)
	var depart := camera.global_transform
	var arrivee := Transform3D(Basis(), tete + recul).looking_at(tete, Vector3.UP)
	create_tween().tween_method(func(t: float): camera.global_transform = depart.interpolate_with(arrivee, t), 0.0, 1.0, 0.7)

func _fondu(opacite: float) -> void:
	var t := create_tween()
	t.tween_property(noir, "modulate:a", opacite, 0.8)
	await t.finished

func _input(event: InputEvent) -> void:
	var clic: bool = event is InputEventMouseButton and event.pressed
	if clic or event.is_action_pressed("ui_accept"):
		presse = true
