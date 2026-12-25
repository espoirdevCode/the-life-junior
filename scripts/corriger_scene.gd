@tool
extends EditorScript

const SCENE := "res://scenes/test_marche.tscn"

func _run() -> void:
	var racine: Node = load(SCENE).instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	var corps: Node3D = racine.get_node_or_null("Junior/CorpsJunior")
	if not corps:
		push_error("Junior/CorpsJunior introuvable")
		racine.free()
		return

	corps.scale = Vector3(0.5, 0.5, 0.5)

	for nom in ["Skeleton3D2", "AnimationPlayer2"]:
		var noeud := corps.get_node_or_null(nom)
		if noeud:
			corps.remove_child(noeud)
			noeud.free()

	var paquet := PackedScene.new()
	paquet.pack(racine)
	var erreur := ResourceSaver.save(paquet, SCENE)
	racine.free()
	if erreur == OK:
		EditorInterface.reload_scene_from_path(SCENE)
		print("Scène corrigée.")
	else:
		push_error("Échec de l'enregistrement : " + error_string(erreur))
