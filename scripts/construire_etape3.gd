@tool
extends EditorScript

func _run() -> void:
	var packed: PackedScene = load("res://scenes/test_marche.tscn")
	var racine := packed.instantiate()

	# Supprime l'ancienne interface si déjà présente
	var ancien_hud := racine.find_child("InterfaceTactile", true, false)
	if ancien_hud:
		ancien_hud.queue_free()

	var hud := CanvasLayer.new()
	hud.name = "InterfaceTactile"
	racine.add_child(hud)
	hud.owner = racine

	# Joystick en bas à gauche
	var joy := Control.new()
	joy.name = "Joystick"
	joy.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joy.offset_left = 30
	joy.offset_top = -210
	joy.offset_right = 210
	joy.offset_bottom = -30
	joy.set_script(load("res://scripts/joystick_tactile.gd"))
	hud.add_child(joy)
	joy.owner = racine

	# Bouton Sauter en bas à droite
	var btn_saut := TouchScreenButton.new()
	btn_saut.name = "BoutonSaut"
	btn_saut.position = Vector2(950, 500)
	var tex := GradientTexture2D.new()
	tex.width = 110
	tex.height = 110
	btn_saut.texture_normal = tex
	btn_saut.action = "ui_accept"
	hud.add_child(btn_saut)
	btn_saut.owner = racine

	var nouvelle_scene := PackedScene.new()
	nouvelle_scene.pack(racine)
	ResourceSaver.save(nouvelle_scene, "res://scenes/test_marche.tscn")
	print("SUCCÈS : Joystick tactile ajouté à test_marche.tscn !")
