@tool
extends EditorScript

func _run() -> void:
	var packed: PackedScene = load("res://scenes/test_marche.tscn")
	var racine := packed.instantiate()
	var junior := racine.find_child("Junior", true, false)
	var corps := junior.find_child("CorpsJunior", true, false)

	if not corps:
		print("ERREUR : CorpsJunior introuvable !")
		return

	# Nettoie d'éventuels anciens vêtements
	var ancien_tenue := corps.find_child("TenueJunior", true, false)
	if ancien_tenue:
		corps.remove_child(ancien_tenue)
		ancien_tenue.free()

	var tenue := Node3D.new()
	tenue.name = "TenueJunior"
	corps.add_child(tenue)
	tenue.owner = racine

	# Matériaux (Chemise bleu clair, Pantalon bleu foncé, Sac marron usé, Cheveux noirs)
	var mat_chemise := StandardMaterial3D.new()
	mat_chemise.albedo_color = Color(0.55, 0.78, 0.95)

	var mat_pantalon := StandardMaterial3D.new()
	mat_pantalon.albedo_color = Color(0.12, 0.16, 0.28)

	var mat_sac := StandardMaterial3D.new()
	mat_sac.albedo_color = Color(0.35, 0.22, 0.12)

	var mat_cheveux := StandardMaterial3D.new()
	mat_cheveux.albedo_color = Color(0.06, 0.05, 0.05)

	# 1. Chemise (Torse)
	var torse := MeshInstance3D.new()
	var box_torse := BoxMesh.new()
	box_torse.size = Vector3(0.36, 0.50, 0.23)
	torse.mesh = box_torse
	torse.position = Vector3(0, 1.18, 0)
	torse.material_override = mat_chemise
	tenue.add_child(torse)
	torse.owner = racine

	# 2. Pantalon (Bassin + 2 jambes)
	var bassin := MeshInstance3D.new()
	var box_bassin := BoxMesh.new()
	box_bassin.size = Vector3(0.35, 0.22, 0.22)
	bassin.mesh = box_bassin
	bassin.position = Vector3(0, 0.85, 0)
	bassin.material_override = mat_pantalon
	tenue.add_child(bassin)
	bassin.owner = racine

	for cote in [-0.10, 0.10]:
		var jambe := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.085
		cyl.bottom_radius = 0.07
		cyl.height = 0.72
		jambe.mesh = cyl
		jambe.position = Vector3(cote, 0.42, 0)
		jambe.material_override = mat_pantalon
		tenue.add_child(jambe)
		jambe.owner = racine

	# 3. Sac à dos usé (dans le dos de Junior)
	var sac := MeshInstance3D.new()
	var box_sac := BoxMesh.new()
	box_sac.size = Vector3(0.28, 0.36, 0.14)
	sac.mesh = box_sac
	sac.position = Vector3(0, 1.20, -0.17)
	sac.material_override = mat_sac
	tenue.add_child(sac)
	sac.owner = racine

	# 4. Coupe afro courte
	var cheveux := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.135
	sph.height = 0.22
	cheveux.mesh = sph
	cheveux.position = Vector3(0, 1.66, -0.01)
	cheveux.material_override = mat_cheveux
	tenue.add_child(cheveux)
	cheveux.owner = racine

	var nouvelle_scene := PackedScene.new()
	nouvelle_scene.pack(racine)
	ResourceSaver.save(nouvelle_scene, "res://scenes/test_marche.tscn")
	print("SUCCÈS : Junior est habillé et prêt à marcher !")
