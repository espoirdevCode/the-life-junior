@tool
extends EditorScript

func _run() -> void:
	var racine := Node3D.new()
	racine.name = "TestMarche"

	var soleil := DirectionalLight3D.new()
	soleil.name = "Soleil"
	soleil.rotation_degrees = Vector3(-45, 45, 0)
	racine.add_child(soleil)
	soleil.owner = racine

	var env_node := WorldEnvironment.new()
	env_node.name = "Environnement"
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	env_node.environment = env
	racine.add_child(env_node)
	env_node.owner = racine

	var sol := StaticBody3D.new()
	sol.name = "Sol"
	racine.add_child(sol)
	sol.owner = racine

	var sol_mesh := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3(20, 0.5, 20)
	sol_mesh.mesh = box_mesh
	sol.add_child(sol_mesh)
	sol_mesh.owner = racine

	var sol_col := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(20, 0.5, 20)
	sol_col.shape = box_shape
	sol.add_child(sol_col)
	sol_col.owner = racine

	var junior := CharacterBody3D.new()
	junior.name = "Junior"
	junior.position = Vector3(0, 1.5, 0)
	junior.set_script(load("res://scripts/junior.gd"))
	racine.add_child(junior)
	junior.owner = racine

	var j_mesh := MeshInstance3D.new()
	j_mesh.mesh = CapsuleMesh.new()
	junior.add_child(j_mesh)
	j_mesh.owner = racine

	var j_col := CollisionShape3D.new()
	j_col.shape = CapsuleShape3D.new()
	junior.add_child(j_col)
	j_col.owner = racine

	var cam := Camera3D.new()
	cam.position = Vector3(0, 2.2, 4.5)
	cam.rotation_degrees = Vector3(-20, 0, 0)
	junior.add_child(cam)
	cam.owner = racine

	var scene := PackedScene.new()
	scene.pack(racine)
	ResourceSaver.save(scene, "res://scenes/test_marche.tscn")
	print("SUCCÈS : Scène créée !")
