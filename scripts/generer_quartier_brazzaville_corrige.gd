@tool
extends EditorScript

# Générateur non destructif d'un quartier urbain inspiré de Brazzaville.
# Exécution : ouvrir ce fichier dans Godot, puis Script > Run (Ctrl+Shift+X).
# Les scènes originales ne sont jamais modifiées.

const OUTPUT_PATH := "res://scenes/quartier_brazzaville.tscn"
const CITY_ASSETS_PATH := "res://decors/city/Exports/glTF (Godot)"
const DISTRICT_HALF_SIZE := 84.0
const ROAD_WIDTH := 10.0
const BLOCK_CENTERS := [-60.0, -20.0, 20.0, 60.0]

var _building_scenes: Array[PackedScene] = []
var _rng := RandomNumberGenerator.new()
var _root: Node3D
var _materials: Dictionary = {}


func _run() -> void:
	_rng.randomize()
	_building_scenes.clear()

	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(CITY_ASSETS_PATH)):
		push_error("Dossier d'assets introuvable : " + CITY_ASSETS_PATH)
		return

	_find_building_assets(CITY_ASSETS_PATH)
	if _building_scenes.is_empty():
		push_error("Aucun modèle Building_*.gltf exploitable trouvé dans " + CITY_ASSETS_PATH)
		return

	_root = Node3D.new()
	_root.name = "Quartier_Brazzaville"
	_root.add_to_group("quartier_brazzaville")

	_create_materials()
	_create_ground()
	_create_road_network()
	_create_blocks()
	_create_public_spaces()
	_create_street_furniture()
	_create_spawn_marker()
	_create_environment()

	var packed := PackedScene.new()
	var pack_result := packed.pack(_root)
	if pack_result != OK:
		push_error("Impossible de préparer la scène. Code : " + str(pack_result))
		_root.free()
		return

	var save_result := ResourceSaver.save(packed, OUTPUT_PATH)
	if save_result != OK:
		push_error("Échec de sauvegarde : " + OUTPUT_PATH + " | code : " + str(save_result))
		_root.free()
		return

	_root.free()
	print("Quartier créé : ", OUTPUT_PATH)
	print("Modèles de bâtiments disponibles : ", _building_scenes.size())
	print("Ouvre scenes/quartier_brazzaville.tscn pour inspecter le résultat.")


func _find_building_assets(directory_path: String) -> void:
	var directory := DirAccess.open(directory_path)
	if directory == null:
		push_warning("Impossible de lire : " + directory_path)
		return

	directory.list_dir_begin()
	var entry := directory.get_next()
	while entry != "":
		if entry.begins_with("."):
			entry = directory.get_next()
			continue

		var full_path := directory_path.path_join(entry)
		if directory.current_is_dir():
			_find_building_assets(full_path)
		elif entry.get_extension().to_lower() == "gltf" and entry.get_basename().begins_with("Building_"):
			var resource := load(full_path)
			if resource is PackedScene:
				_building_scenes.append(resource)
			else:
				push_warning("Modèle non importé comme PackedScene : " + full_path)

		entry = directory.get_next()
	directory.list_dir_end()


func _create_materials() -> void:
	_materials["ground"] = _material(Color("#b9ad91"))
	_materials["asphalt"] = _material(Color("#34383b"))
	_materials["sidewalk"] = _material(Color("#aaa69c"))
	_materials["line"] = _material(Color("#e8dfbd"))
	_materials["grass"] = _material(Color("#647b4d"))
	_materials["trunk"] = _material(Color("#59402c"))
	_materials["leaves"] = _material(Color("#47734b"))
	_materials["concrete"] = _material(Color("#85827a"))
	_materials["metal"] = _material(Color("#343b40"))
	_materials["market"] = _material(Color("#b68b55"))
	_materials["white"] = _material(Color("#e6e2d8"))
	_materials["blue"] = _material(Color("#315b78"))
	_materials["red"] = _material(Color("#a64b3c"))


func _material(color: Color) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.92
	return result


func _create_ground() -> void:
	_add_box(_root, "Sol_du_quartier", Vector3(0, -0.55, 0),
		Vector3(DISTRICT_HALF_SIZE * 2.0, 1.0, DISTRICT_HALF_SIZE * 2.0),
		_materials["ground"], true)


func _create_road_network() -> void:
	# Cinq axes dans chaque direction pour former un vrai quadrillage urbain.
	for axis in BLOCK_CENTERS:
		_add_box(_root, "Route_est_ouest", Vector3(0, 0.015, axis),
			Vector3(DISTRICT_HALF_SIZE * 2.0, 0.12, ROAD_WIDTH),
			_materials["asphalt"], true)
		_add_box(_root, "Route_nord_sud", Vector3(axis, 0.02, 0),
			Vector3(ROAD_WIDTH, 0.12, DISTRICT_HALF_SIZE * 2.0),
			_materials["asphalt"], true)

		# Marquages discrets aux intersections et passages piétons.
		for offset in [-4.0, 4.0]:
			_add_box(_root, "Bande_passage_pieton", Vector3(axis + offset, 0.09, axis),
				Vector3(0.65, 0.025, ROAD_WIDTH - 1.0), _materials["line"], false)
			_add_box(_root, "Bande_passage_pieton", Vector3(axis, 0.09, axis + offset),
				Vector3(ROAD_WIDTH - 1.0, 0.025, 0.65), _materials["line"], false)

	# Trottoirs continus le long des grands axes.
	for road_position in BLOCK_CENTERS:
		for side in [-1.0, 1.0]:
			var edge: float = float(road_position) + side * (ROAD_WIDTH * 0.5 + 1.4)
			_add_box(_root, "Trottoir_est_ouest", Vector3(0, 0.12, edge),
				Vector3(DISTRICT_HALF_SIZE * 2.0, 0.24, 2.8), _materials["sidewalk"], true)
			_add_box(_root, "Trottoir_nord_sud", Vector3(edge, 0.12, 0),
				Vector3(2.8, 0.24, DISTRICT_HALF_SIZE * 2.0), _materials["sidewalk"], true)

	# Quelques ralentisseurs aux entrées du quartier.
	for p in [-60.0, 60.0]:
		_add_box(_root, "Ralentisseur", Vector3(p, 0.11, -80.0),
			Vector3(ROAD_WIDTH - 1.0, 0.12, 0.8), _materials["line"], false)
		_add_box(_root, "Ralentisseur", Vector3(-80.0, 0.11, p),
			Vector3(0.8, 0.12, ROAD_WIDTH - 1.0), _materials["line"], false)


func _create_blocks() -> void:
	var building_index := 0
	for block_x in BLOCK_CENTERS:
		for block_z in BLOCK_CENTERS:
			var block := Node3D.new()
			block.name = "Ilot_%02d_%02d" % [int(block_x), int(block_z)]
			_root.add_child(block)
			block.owner = _root

			# Quatre parcelles par îlot, avec des cours et des passages.
			var positions := [
				Vector2(block_x - 9.0, block_z - 9.0),
				Vector2(block_x + 9.0, block_z - 9.0),
				Vector2(block_x - 9.0, block_z + 9.0),
				Vector2(block_x + 9.0, block_z + 9.0)
			]
			for plot in positions:
				_add_building(block, Vector3(plot.x, 0.0, plot.y), building_index)
				building_index += 1

			# Cour centrale végétalisée.
			_add_box(block, "Cour_enherbee", Vector3(block_x, 0.035, block_z),
				Vector3(9.0, 0.07, 9.0), _materials["grass"], false)
			_add_tree(block, Vector3(block_x - 2.5, 0, block_z))
			_add_tree(block, Vector3(block_x + 2.5, 0, block_z + 2.0))

	# Petit alignement de commerces sur l'axe central.
	_create_shop_row()


func _add_building(parent: Node3D, position: Vector3, index: int) -> void:
	var packed := _building_scenes[index % _building_scenes.size()]
	var building := packed.instantiate()
	if not building is Node3D:
		building.queue_free()
		return

	building.name = "Batiment_%02d" % index
	parent.add_child(building)
	building.owner = _root
	building.position = position
	building.rotation.y = float(_rng.randi_range(0, 3)) * PI * 0.5

	var bounds := _get_local_bounds(building, Transform3D.IDENTITY)
	if bounds.size.x > 0.01 and bounds.size.z > 0.01:
		var largest_footprint: float = maxf(bounds.size.x, bounds.size.z)
		var scale_factor := clampf(9.0 / largest_footprint, 0.35, 2.0)
		building.scale = Vector3.ONE * scale_factor

	# Collision simple et indépendante du maillage importé.
	var body := StaticBody3D.new()
	body.name = "Collision_batiment"
	building.add_child(body)
	body.owner = _root

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(8.0, 10.0, 8.0)
	collision.shape = shape
	collision.position = Vector3(0, 5.0, 0)
	body.add_child(collision)
	collision.owner = _root


func _get_local_bounds(node: Node, parent_transform: Transform3D) -> AABB:
	var combined := AABB()
	var has_bounds := false
	var current_transform := parent_transform
	if node is Node3D:
		current_transform = parent_transform * node.transform

	if node is MeshInstance3D and node.mesh != null:
		var mesh_bounds: AABB = node.mesh.get_aabb() * current_transform
		combined = mesh_bounds
		has_bounds = true

	for child in node.get_children():
		var child_bounds := _get_local_bounds(child, current_transform)
		if child_bounds.size.length_squared() > 0.0001:
			if has_bounds:
				combined = combined.merge(child_bounds)
			else:
				combined = child_bounds
				has_bounds = true

	return combined if has_bounds else AABB()


func _create_shop_row() -> void:
	var shop_positions := [
		Vector3(-5.5, 0.0, -20.0),
		Vector3(5.5, 0.0, -20.0),
		Vector3(-5.5, 0.0, 20.0),
		Vector3(5.5, 0.0, 20.0)
	]
	var shop_names := ["Alimentation", "Salon_de_coiffure", "Atelier", "Boutique"]
	for i in range(shop_positions.size()):
		var shop := Node3D.new()
		shop.name = shop_names[i]
		_root.add_child(shop)
		shop.owner = _root
		shop.position = shop_positions[i]
		_add_box(shop, "Facade_commerce", Vector3(0, 2.0, 0),
			Vector3(8.0, 4.0, 6.0), _materials["market"], true)
		_add_box(shop, "Auvent", Vector3(0, 4.15, -3.2),
			Vector3(8.5, 0.25, 1.0), _materials["blue"] if i % 2 == 0 else _materials["red"], false)
		var sign := Label3D.new()
		sign.name = "Enseigne"
		sign.text = shop_names[i].replace("_", " ")
		sign.font_size = 36
		sign.position = Vector3(0, 3.0, -3.08)
		sign.rotation.y = PI
		shop.add_child(sign)
		sign.owner = _root


func _create_public_spaces() -> void:
	# Place de quartier, terrain multisport et petit marché.
	_add_box(_root, "Place_du_quartier", Vector3(0, 0.16, 70),
		Vector3(24, 0.25, 20), _materials["concrete"], true)
	_add_box(_root, "Terrain_sportif", Vector3(0, 0.19, 70),
		Vector3(15, 0.08, 11), _materials["grass"], false)
	_add_box(_root, "Ligne_terrain", Vector3(0, 0.25, 70),
		Vector3(0.12, 0.025, 10), _materials["white"], false)
	_add_box(_root, "Marche_du_quartier", Vector3(70, 0.2, -70),
		Vector3(18, 0.3, 14), _materials["market"], true)

	for i in range(5):
		_add_box(_root, "Etal_marche_%02d" % i,
			Vector3(64.0 + float(i % 3) * 6.0, 1.5, -73.0 + float(i / 3) * 6.0),
			Vector3(4.5, 3.0, 3.5), _materials["market"], true)


func _create_street_furniture() -> void:
	for x in [-80.0, -40.0, 0.0, 40.0, 80.0]:
		for z in [-80.0, -40.0, 0.0, 40.0, 80.0]:
			_add_lamp(Vector3(x + 7.0, 0, z + 7.0))

	for x in [-72.0, -32.0, 8.0, 48.0, 72.0]:
		for z in [-72.0, -32.0, 8.0, 48.0, 72.0]:
			if _rng.randf() > 0.35:
				_add_tree(_root, Vector3(x, 0, z))

	# Bancs autour de la place.
	for x in [-8.0, 8.0]:
		_add_box(_root, "Banc", Vector3(x, 0.65, 60),
			Vector3(3.0, 0.25, 0.7), _materials["trunk"], false)


func _add_tree(parent: Node3D, position: Vector3) -> void:
	var tree := Node3D.new()
	tree.name = "Arbre"
	parent.add_child(tree)
	tree.owner = _root
	tree.position = position
	_add_cylinder(tree, "Tronc", Vector3(0, 1.8, 0), 0.28, 3.6, _materials["trunk"])
	_add_sphere(tree, "Feuillage", Vector3(0, 4.2, 0), 2.0, _materials["leaves"])


func _add_lamp(position: Vector3) -> void:
	var lamp := Node3D.new()
	lamp.name = "Lampadaire"
	_root.add_child(lamp)
	lamp.owner = _root
	lamp.position = position
	_add_cylinder(lamp, "Poteau", Vector3(0, 3.0, 0), 0.09, 6.0, _materials["metal"])
	_add_box(lamp, "Luminaire", Vector3(0, 6.0, 0), Vector3(0.7, 0.18, 0.35), _materials["white"], false)


func _create_spawn_marker() -> void:
	var spawn := Marker3D.new()
	spawn.name = "Spawn_Junior"
	spawn.position = Vector3(0, 0.5, -12)
	_root.add_child(spawn)
	spawn.owner = _root

	var label := Label3D.new()
	label.name = "Repere_spawn"
	label.text = "SPAWN JUNIOR"
	label.font_size = 32
	label.position = Vector3(0, 1.5, 0)
	spawn.add_child(label)
	label.owner = _root


func _create_environment() -> void:
	var world_environment := WorldEnvironment.new()
	world_environment.name = "Ambiance"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#b7c4d0")
	environment.ambient_light_energy = 0.65
	world_environment.environment = environment
	_root.add_child(world_environment)
	world_environment.owner = _root

	var sun := DirectionalLight3D.new()
	sun.name = "Soleil"
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	_root.add_child(sun)
	sun.owner = _root


func _add_box(parent: Node, node_name: String, position: Vector3, size: Vector3,
		material: Material, with_collision: bool) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	mesh_instance.position = position
	parent.add_child(mesh_instance)
	mesh_instance.owner = _root

	if with_collision:
		var body := StaticBody3D.new()
		body.name = node_name + "_StaticBody"
		parent.add_child(body)
		body.owner = _root
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		collision.position = position
		body.add_child(collision)
		collision.owner = _root

	return mesh_instance


func _add_cylinder(parent: Node, node_name: String, position: Vector3, radius: float,
		height: float, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	parent.add_child(instance)
	instance.owner = _root


func _add_sphere(parent: Node, node_name: String, position: Vector3, radius: float,
		material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	parent.add_child(instance)
	instance.owner = _root
