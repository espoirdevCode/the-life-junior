@tool
extends EditorScript

func _run() -> void:
	var packed: PackedScene = load("res://scenes/test_marche.tscn")
	var racine := packed.instantiate()
	var junior := racine.find_child("Junior", true, false)

	var ancien := junior.find_child("CorpsJunior", true, false)
	if ancien:
		junior.remove_child(ancien)
		ancien.free()

	var base_scene: PackedScene = load("res://personnages/Junior.fbx")
	var modele := base_scene.instantiate()
	modele.name = "CorpsJunior"
	modele.position = Vector3(0, -1.0, 0)
	modele.rotation_degrees = Vector3(0, 180, 0)
	junior.add_child(modele)
	modele.owner = racine
	_definir_proprietaire(modele, racine)

	# Cherche l'AnimationPlayer existant dans Remy
	var anim_player: AnimationPlayer = null
	for n in modele.find_children("*", "AnimationPlayer", true, false):
		anim_player = n
		break
	if not anim_player:
		anim_player = AnimationPlayer.new()
		anim_player.name = "AnimationPlayer"
		modele.add_child(anim_player)
		anim_player.owner = racine

	# Récupère le chemin exact du Skeleton3D dans Remy
	var skel: Skeleton3D = null
	for n in modele.find_children("*", "Skeleton3D", true, false):
		skel = n
		break
	var chemin_skel := String(anim_player.get_parent().get_path_to(skel)) if skel else "Skeleton3D"

	var biblio := AnimationLibrary.new()
	_ajouter_anim_corrigee(biblio, "idle", "res://personnages/Junior_Idle.fbx", chemin_skel)
	_ajouter_anim_corrigee(biblio, "walk", "res://personnages/Junior_Walking.fbx", chemin_skel)

	for lib_name in anim_player.get_animation_library_list():
		anim_player.remove_animation_library(lib_name)
	anim_player.add_animation_library("", biblio)

	var nouvelle_scene := PackedScene.new()
	nouvelle_scene.pack(racine)
	ResourceSaver.save(nouvelle_scene, "res://scenes/test_marche.tscn")
	print("SUCCÈS : Squelette = ", chemin_skel, " | Anims = ", biblio.get_animation_list())

func _ajouter_anim_corrigee(biblio: AnimationLibrary, nom_court: String, chemin_fbx: String, chemin_skel: String) -> void:
	if not ResourceLoader.exists(chemin_fbx):
		return
	var scene_anim: PackedScene = load(chemin_fbx)
	var inst := scene_anim.instantiate()
	var ap: AnimationPlayer = null
	for n in inst.find_children("*", "AnimationPlayer", true, false):
		ap = n
		break
	if ap:
		for anim_name in ap.get_animation_list():
			if anim_name != "RESET":
				var anim: Animation = ap.get_animation(anim_name).duplicate()
				anim.loop_mode = Animation.LOOP_LINEAR
				# Réaligne chaque piste sur le squelette de Junior
				for t in range(anim.get_track_count()):
					var piste := String(anim.track_get_path(t))
					if ":" in piste:
						var os := piste.split(":")[1]
						anim.track_set_path(t, NodePath(chemin_skel + ":" + os))
				biblio.add_animation(nom_court, anim)
				break
	inst.free()

func _definir_proprietaire(noeud: Node, proprio: Node) -> void:
	for enfant in noeud.get_children():
		enfant.owner = proprio
		_definir_proprietaire(enfant, proprio)
