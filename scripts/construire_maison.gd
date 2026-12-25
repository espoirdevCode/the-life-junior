@tool
extends EditorScript

const SORTIE := "res://scenes/maison.tscn"
var racine: Node3D

func _run() -> void:
	racine = Node3D.new()
	racine.name = "Maison"

	var soleil := DirectionalLight3D.new()
	soleil.rotation_degrees = Vector3(-55, 30, 0)
	soleil.shadow_enabled = true
	_ajouter(soleil, "Soleil")
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.75, 0.92)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.5, 0.5, 0.5)
	_ajouter(env, "Ciel")

	# nom, taille, position, couleur
	var terre := Color(0.62, 0.3, 0.18)
	var mur := Color(0.85, 0.72, 0.5)
	var bois := Color(0.4, 0.24, 0.12)
	_bloc("Cour", Vector3(20, 0.4, 20), Vector3(0, -0.25, 0), terre)
	_bloc("Sol", Vector3(8, 0.1, 8), Vector3(0, -0.05, 0), Color(0.55, 0.55, 0.52))
	_bloc("MurFondG", Vector3(3.2, 2.6, 0.2), Vector3(-2.4, 1.3, -4), mur)
	_bloc("MurFondD", Vector3(3.2, 2.6, 0.2), Vector3(2.4, 1.3, -4), mur)
	_bloc("MurGauche", Vector3(0.2, 2.6, 8), Vector3(-4, 1.3, 0), mur)
	_bloc("MurDroit", Vector3(0.2, 2.6, 8), Vector3(4, 1.3, 0), mur)
	_bloc("MuretAvant", Vector3(8, 0.5, 0.2), Vector3(0, 0.25, 4), mur)
	_bloc("Table", Vector3(1.6, 0.1, 0.9), Vector3(1.8, 0.75, -1), bois)
	_bloc("PiedTable", Vector3(0.2, 0.7, 0.2), Vector3(1.8, 0.35, -1), bois)
	_bloc("LitJunior", Vector3(1.1, 0.45, 2.1), Vector3(-3.2, 0.23, -2.7), Color(0.2, 0.35, 0.6))
	_bloc("Armoire", Vector3(0.6, 1.8, 1.2), Vector3(3.55, 0.9, 2), bois)

	_personne("Maman", 1.65, Vector3(2.8, 0, -2.6), Color(0.75, 0.2, 0.35))
	_personne("Papa", 1.8, Vector3(0.5, 0, -1), Color(0.25, 0.3, 0.45))
	_personne("Sarah", 1.25, Vector3(-1.8, 0, -1.5), Color(0.95, 0.7, 0.15))

	# Reprend Junior (modèle, caméra, script) depuis la scène de test
	var essai: Node = load("res://scenes/test_marche.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	var junior: Node3D = essai.get_node("Junior").duplicate()
	essai.free()
	junior.position = Vector3(0, 1.05, 1.5)
	_ajouter(junior, "Junior")
	for enfant in junior.get_children():
		enfant.owner = racine
	var corps: Node3D = junior.get_node("CorpsJunior")
	corps.scale = Vector3(0.5, 0.5, 0.5)
	for nom in ["Skeleton3D2", "AnimationPlayer2"]:
		var reste := corps.get_node_or_null(nom)
		if reste:
			corps.remove_child(reste)
			reste.free()

	var paquet := PackedScene.new()
	paquet.pack(racine)
	var erreur := ResourceSaver.save(paquet, SORTIE)
	racine.free()
	print("Maison construite." if erreur == OK else "Erreur : " + error_string(erreur))

func _ajouter(noeud: Node, nom: String, parent: Node = null) -> void:
	noeud.name = nom
	(parent if parent else racine).add_child(noeud)
	noeud.owner = racine

func _matiere(couleur: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = couleur
	return m

func _bloc(nom: String, taille: Vector3, pos: Vector3, couleur: Color) -> void:
	var corps := StaticBody3D.new()
	corps.position = pos
	_ajouter(corps, nom)
	var visuel := MeshInstance3D.new()
	var boite := BoxMesh.new()
	boite.size = taille
	visuel.mesh = boite
	visuel.material_override = _matiere(couleur)
	_ajouter(visuel, "Visuel", corps)
	var collision := CollisionShape3D.new()
	var forme := BoxShape3D.new()
	forme.size = taille
	collision.shape = forme
	_ajouter(collision, "Collision", corps)

# Silhouette provisoire, en attendant les vrais personnages
func _personne(nom: String, hauteur: float, pos: Vector3, couleur: Color) -> void:
	var corps := StaticBody3D.new()
	corps.position = pos + Vector3(0, hauteur / 2.0, 0)
	_ajouter(corps, nom)
	var capsule := CapsuleMesh.new()
	capsule.height = hauteur
	capsule.radius = 0.28
	var visuel := MeshInstance3D.new()
	visuel.mesh = capsule
	visuel.material_override = _matiere(couleur)
	_ajouter(visuel, "Visuel", corps)
	var forme := CapsuleShape3D.new()
	forme.height = hauteur
	forme.radius = 0.28
	var collision := CollisionShape3D.new()
	collision.shape = forme
	_ajouter(collision, "Collision", corps)
	var etiquette := Label3D.new()
	etiquette.text = nom
	etiquette.font_size = 64
	etiquette.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	etiquette.position = Vector3(0, hauteur / 2.0 + 0.3, 0)
	_ajouter(etiquette, "Nom", corps)
