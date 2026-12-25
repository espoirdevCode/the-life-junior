@tool
extends EditorScript

func _run() -> void:
	var packed: PackedScene = load("res://scenes/test_marche.tscn")
	var racine := packed.instantiate()

	var junior := racine.find_child("Junior", true, false)
	if not junior:
		print("ERREUR : Nœud Junior introuvable !")
		return

	# 1. Supprime TOUTES les anciennes capsules ou anciens corps
	for enfant in junior.get_children():
		if enfant is MeshInstance3D or enfant.name == "CorpsJunior":
			junior.remove_child(enfant)
			enfant.free()

	# 2. Importe le personnage Quaternius
	var chemin_perso := "res://personnages/Godot - UE/Superhero_Male_FullBody.gltf"
	var scene_perso: PackedScene = load(chemin_perso)
	if not scene_perso:
		print("ERREUR : Fichier introuvable à ", chemin_perso)
		return

	var modele := scene_perso.instantiate()
	modele.name = "CorpsJunior"
	modele.position = Vector3(0, -1.0, 0)
	modele.rotation_degrees = Vector3(0, 180, 0)
	junior.add_child(modele)
	modele.owner = racine

	# 3. Applique la texture de peau foncée
	var tex_peau: Texture2D = load("res://personnages/Godot - UE/T_Superhero_Male_Dark.png")
	if tex_peau:
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex_peau
		_appliquer_materiau_recursif(modele, mat)

	# 4. Sauvegarde
	var nouvelle_scene := PackedScene.new()
	nouvelle_scene.pack(racine)
	ResourceSaver.save(nouvelle_scene, "res://scenes/test_marche.tscn")
	print("SUCCÈS : Capsule supprimée, Junior complet affiché !")

func _appliquer_materiau_recursif(noeud: Node, mat: StandardMaterial3D) -> void:
	if noeud is MeshInstance3D:
		noeud.material_override = mat
	for enfant in noeud.get_children():
		_appliquer_materiau_recursif(enfant, mat)
