@tool
extends EditorScript
# Génère res://scenes/quartier.tscn (Fichier > Exécuter)

const PACK := "res://decors/city/Exports/glTF (Godot)/"
const SORTIE := "res://scenes/quartier.tscn"
const MUR := Color(0.85, 0.72, 0.5)
const BOIS := Color(0.4, 0.24, 0.12)
const TERRE := Color(0.62, 0.3, 0.18)
const TOLE := Color(0.55, 0.58, 0.6)
const BETON := Color(0.55, 0.55, 0.52)
const VERT := Color(0.18, 0.42, 0.16)

var racine: Node3D
var matieres := {}

func _run() -> void:
	racine = Node3D.new()
	racine.name = "Quartier"
	_ciel()
	_sol_et_rues()
	_maison()
	_parcelle()
	_voisinage()
	_ville()
	_personnages()
	var cine := Node.new()
	cine.set_script(load("res://scripts/cinematique_reveil.gd"))
	_ajouter(cine, "CinematiqueReveil")
	var paquet := PackedScene.new()
	paquet.pack(racine)
	var erreur := ResourceSaver.save(paquet, SORTIE)
	racine.free()
	if erreur == OK:
		EditorInterface.get_resource_filesystem().scan()
		print("Quartier construit : ", SORTIE)
	else:
		push_error(error_string(erreur))

func _ciel() -> void:
	var soleil := DirectionalLight3D.new()
	soleil.rotation_degrees = Vector3(-55, 30, 0)
	soleil.shadow_enabled = true
	_ajouter(soleil, "Soleil")
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.75, 0.92)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.55, 0.55, 0.55)
	_ajouter(env, "Ciel")

# Rue principale le long de X (z = 12), rue transversale en x = -30
func _sol_et_rues() -> void:
	_bloc(Vector3(96, 0.2, 90), Vector3(-6, -0.25, 0), Color.BLACK, true, false) # collision des routes
	for bande in [[-45.0, 6.0], [18.0, 45.0]]:
		for tranche in [[-54.0, -36.0], [-24.0, 42.0]]:
			var t := Vector3(tranche[1] - tranche[0], 0.3, bande[1] - bande[0])
			_bloc(t, Vector3((tranche[0] + tranche[1]) / 2.0, -0.155, (bande[0] + bande[1]) / 2.0), TERRE)
	for x in [-51, -45, -39, -21, -15, -9, -3, 3, 9, 15, 21, 27, 33, 39]:
		_modele("Street_2Lane", Vector3(x, 0, 12))
	for z in [-39, -33, -27, -21, -15, -9, -3, 3, 21, 27, 33, 39]:
		_modele("Street_2Lane", Vector3(-30, 0, z), 90)
	# Carrefour
	_modele("Street_2Lane_noSidewalk", Vector3(-30, 0, 12))
	for d in [-4.5, 4.5]:
		_modele("Street_2Lane_noSidewalk", Vector3(-30 + d, 0, 12)).scale.x = 0.5
		_modele("Street_2Lane_noSidewalk", Vector3(-30, 0, 12 + d)).scale.z = 0.5
		for e in [-4.5, 4.5]:
			_bloc(Vector3(3, 0.15, 3), Vector3(-30 + d, -0.077, 12 + e), BETON)
	# Collisions des trottoirs
	for z in [7.5, 16.5]:
		_bloc(Vector3(18, 0.15, 3), Vector3(-45, -0.075, z), BETON, true, false)
		_bloc(Vector3(66, 0.15, 3), Vector3(9, -0.075, z), BETON, true, false)
	for x in [-34.5, -25.5]:
		_bloc(Vector3(3, 0.15, 51), Vector3(x, -0.075, -19.5), BETON, true, false)
		_bloc(Vector3(3, 0.15, 27), Vector3(x, -0.075, 31.5), BETON, true, false)
	# Limites invisibles
	for x in [-54.0, 130.0]:
		_bloc(Vector3(0.5, 4, 90), Vector3(x, 2, 0), Color.BLACK, true, false)
	for z in [-45.0, 45.0]:
		_bloc(Vector3(184, 4, 0.5), Vector3(38, 2, z), Color.BLACK, true, false)

# Mur de a vers b (aligné sur X ou Z) avec des ouvertures [distance depuis a, largeur]
func _mur(a: Vector2, b: Vector2, h: float, couleur: Color, trous: Array = []) -> void:
	var sens := (b - a).normalized()
	var debut := 0.0
	for trou in trous + [[a.distance_to(b), 0.0]]:
		var fin: float = trou[0] - trou[1] / 2.0
		if fin - debut > 0.05:
			var c := a + sens * (debut + fin) / 2.0
			var taille := Vector3(fin - debut, h, 0.2) if sens.x != 0 else Vector3(0.2, h, fin - debut)
			_bloc(taille, Vector3(c.x, h / 2.0, c.y), couleur)
		debut = trou[0] + trou[1] / 2.0

# Maison 12 x 8 : salon, cuisine, chambres Parents / Junior / Sarah
func _maison() -> void:
	_bloc(Vector3(12, 0.04, 8), Vector3(0, 0.0, -4), BETON, false)
	_mur(Vector2(-6, 0), Vector2(6, 0), 2.6, MUR, [[5.0, 1.3]])
	_mur(Vector2(-6, -8), Vector2(6, -8), 2.6, MUR)
	_mur(Vector2(-6, -8), Vector2(-6, 0), 2.6, MUR)
	_mur(Vector2(6, -8), Vector2(6, 0), 2.6, MUR)
	_mur(Vector2(-6, -4), Vector2(6, -4), 2.6, MUR, [[2.0, 1.3], [6.0, 1.3], [10.0, 1.3]])
	_mur(Vector2(2, -4), Vector2(2, 0), 2.6, MUR, [[2.0, 1.3]])
	for x in [-2.0, 2.0]:
		_mur(Vector2(x, -8), Vector2(x, -4), 2.6, MUR)
	for charniere in [Vector3(-0.35, 0, 0), Vector3(-3.35, 0, -4), Vector3(0.65, 0, -4), Vector3(4.65, 0, -4)]:
		_modele("Door_1", charniere, 90) # portes ouvertes
	for p in [Vector3(-4, 1.4, 0.12), Vector3(4, 1.4, 0.12), Vector3(-4, 1.4, -8.12), Vector3(0, 1.4, -8.12), Vector3(4, 1.4, -8.12)]:
		_bloc(Vector3(1.2, 1, 0.05), p, Color(0.15, 0.35, 0.45), false) # volets
	# Salon
	_bloc(Vector3(0.8, 0.45, 2.2), Vector3(-5.4, 0.23, -2), Color(0.45, 0.12, 0.12))
	_bloc(Vector3(0.25, 0.9, 2.2), Vector3(-5.75, 0.45, -2), Color(0.45, 0.12, 0.12))
	_bloc(Vector3(1.2, 0.08, 0.8), Vector3(-3.6, 0.45, -2), BOIS)
	_bloc(Vector3(1.0, 0.5, 0.5), Vector3(1.35, 0.25, -3.5), BOIS)
	_bloc(Vector3(0.9, 0.6, 0.1), Vector3(1.4, 0.8, -3.55), Color(0.05, 0.05, 0.07))
	# Cuisine et table
	_bloc(Vector3(0.7, 0.9, 2.6), Vector3(5.5, 0.45, -2), BOIS)
	_bloc(Vector3(1.2, 0.75, 0.8), Vector3(3.6, 0.38, -1.2), BOIS)
	# Lits et armoires
	for x in [-5.2, -1.2, 5.2]:
		var large := 1.5 if x == -5.2 else 1.0
		_bloc(Vector3(large, 0.45, 2.1), Vector3(x, 0.23, -6.8), Color(0.2, 0.35, 0.6))
		_bloc(Vector3(large - 0.2, 0.12, 0.4), Vector3(x, 0.51, -7.55), Color.WHITE, false)
	for x in [-2.45, 1.55, 2.45]:
		_bloc(Vector3(0.6, 1.8, 1.0), Vector3(x, 0.9, -7.2), BOIS)
	# Toit en tôle, caché quand Junior entre
	var toit := Node3D.new()
	_ajouter(toit, "Toit")
	for cote in [-1.0, 1.0]:
		var pan := _bloc(Vector3(12.6, 0.08, 4.5), Vector3(0, 3.15, -4 + cote * 2.15), TOLE, false, true, toit)
		pan.rotation_degrees.x = cote * 15.0
	var zone := Area3D.new()
	zone.position = Vector3(0, 1.3, -4)
	zone.set_script(load("res://scripts/interieur_maison.gd"))
	_ajouter(zone, "Interieur")
	_forme(Vector3(11.8, 2.6, 7.8), zone)

func _parcelle() -> void:
	_mur(Vector2(-9, 6), Vector2(9, 6), 1.6, BETON, [[8.0, 2.4]]) # portail
	_mur(Vector2(-9, -12), Vector2(9, -12), 1.8, BETON)
	_mur(Vector2(-9, -12), Vector2(-9, 6), 1.8, BETON)
	_mur(Vector2(9, -12), Vector2(9, 6), 1.8, BETON)
	_mur(Vector2(6.6, -9.5), Vector2(9, -9.5), 2.0, MUR, [[0.7, 1.0]]) # douche / WC
	_arbre(Vector3(-6.5, 0, 3))
	_bloc(Vector3(0.7, 1.0, 0.7), Vector3(7.8, 0.5, 1), Color(0.1, 0.3, 0.6)) # fût d'eau
	for x in [-6.0, -2.0]:
		_bloc(Vector3(0.1, 1.8, 0.1), Vector3(x, 0.9, -10), BOIS)
	_bloc(Vector3(4, 0.03, 0.03), Vector3(-4, 1.75, -10), Color.BLACK, false) # corde à linge

func _voisinage() -> void:
	var teintes := [Color(0.7, 0.5, 0.35), Color(0.55, 0.7, 0.65), Color(0.9, 0.85, 0.7)]
	var i := 0
	for x in [-17.0, 17.0, 29.0]:
		_bloc(Vector3(8, 2.6, 6), Vector3(x, 1.3, -4), teintes[i])
		_bloc(Vector3(8.6, 0.15, 6.8), Vector3(x, 2.7, -4), TOLE, false)
		_bloc(Vector3(1, 2.1, 0.05), Vector3(x, 1.05, -0.97), BOIS, false)
		_arbre(Vector3(x + 3, 0, 3))
		i += 1
	var noms := ["Building_Small_1", "Building_Medium_2_001", "Building_Large_2"]
	var xs := [-13.0, 7.0, 26.0]
	for k in 3:
		_immeuble(noms[k], Vector3(xs[k], 0, 27), 180) # en face
		_immeuble(noms[2 - k], Vector3(xs[k], 0, -28), 0) # fond
	for x in [-18, -8, 8, 18, 28]:
		_collision_exacte(_modele("Prop_Planter_Single", Vector3(x, 0, 19.5)))
	for x in [-21, -13, -5, 5, 13, 21]:
		_collision_exacte(_modele("Prop_Bollard", Vector3(x, 0, 8.7)))

func _personnages() -> void:
	var ancienne: Node = load("res://scenes/maison.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	for infos in [["Maman", Vector3(4.3, 0.83, -2.6)], ["Papa", Vector3(-4, 0.9, -1)], ["Sarah", Vector3(3.6, 0.63, -5.5)]]:
		var p: Node3D = ancienne.get_node(infos[0]).duplicate()
		p.position = infos[1]
		_ajouter(p, infos[0])
		for enfant in p.get_children():
			enfant.owner = racine
	var junior: CharacterBody3D = ancienne.get_node("Junior").duplicate()
	ancienne.free()
	junior.position = Vector3(-1, 0.75, 3)
	junior.floor_max_angle = deg_to_rad(50) # pour monter sur les trottoirs
	_ajouter(junior, "Junior")
	for enfant in junior.get_children():
		enfant.owner = racine
		if enfant is CollisionShape3D: # capsule plus fine pour passer les portes
			var capsule := CapsuleShape3D.new()
			capsule.radius = 0.25
			capsule.height = 1.4
			enfant.shape = capsule
	junior.get_node("CorpsJunior").position.y = -0.7
	var hud := CanvasLayer.new()
	_ajouter(hud, "InterfaceTactile")
	var joy := Control.new()
	joy.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joy.offset_left = 30
	joy.offset_top = -210
	joy.offset_right = 210
	joy.offset_bottom = -30
	joy.set_script(load("res://scripts/joystick_tactile.gd"))
	_ajouter(joy, "Joystick", hud)

func _ajouter(n: Node, nom: String = "", parent: Node = null) -> void:
	if nom != "":
		n.name = nom
	(parent if parent else racine).add_child(n, true)
	n.owner = racine

func _forme(taille: Vector3, parent: Node) -> void:
	var c := CollisionShape3D.new()
	if is_equal_approx(taille.y, 0.15): # trottoir : bords en pente
		var pente := ConvexPolygonShape3D.new()
		var points := PackedVector3Array()
		var demi := taille / 2.0
		for x in [-1.0, 1.0]:
			for z in [-1.0, 1.0]:
				points.append(Vector3(x * demi.x, demi.y, z * demi.z))
				points.append(Vector3(x * (demi.x + 0.3), -demi.y, z * (demi.z + 0.3)))
		pente.points = points
		c.shape = pente
	else:
		var f := BoxShape3D.new()
		f.size = taille
		c.shape = f
	_ajouter(c, "Collision", parent)

func _bloc(taille: Vector3, pos: Vector3, couleur: Color, solide := true, visible := true, parent: Node = null) -> Node3D:
	var n: Node3D = StaticBody3D.new() if solide else Node3D.new()
	n.position = pos
	_ajouter(n, "Bloc", parent)
	if visible:
		if not matieres.has(couleur):
			var m := StandardMaterial3D.new()
			m.albedo_color = couleur
			matieres[couleur] = m
		var v := MeshInstance3D.new()
		var boite := BoxMesh.new()
		boite.size = taille
		v.mesh = boite
		v.material_override = matieres[couleur]
		_ajouter(v, "Visuel", n)
	if solide:
		_forme(taille, n)
	return n

func _modele(nom: String, pos: Vector3, angle := 0.0) -> Node3D:
	var scene: PackedScene = load(PACK + nom + ".gltf")
	var n: Node3D = scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	n.position = pos
	n.rotation_degrees.y = angle
	_ajouter(n, nom)
	return n

func _immeuble(nom: String, pos: Vector3, angle: float) -> void:
	_collision_exacte(_modele(nom, pos, angle))

func _arbre(pos: Vector3) -> void:
	var tronc := CylinderMesh.new()
	tronc.top_radius = 0.14
	tronc.bottom_radius = 0.22
	tronc.height = 2.4
	_maille(tronc, pos + Vector3(0, 1.2, 0), BOIS)
	_bloc(Vector3(0.35, 2.4, 0.35), pos + Vector3(0, 1.2, 0), BOIS, true, false)
	for f in [[0.0, 3.1, 0.0, 1.2], [-0.8, 2.8, 0.2, 0.8], [0.8, 2.9, -0.2, 0.85], [0.1, 3.9, 0.1, 0.8]]:
		var boule := SphereMesh.new()
		boule.radius = f[3]
		boule.height = f[3] * 1.7
		_maille(boule, pos + Vector3(f[0], f[1], f[2]), VERT)

func _maille(maillage: PrimitiveMesh, pos: Vector3, couleur: Color) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = couleur
	var v := MeshInstance3D.new()
	v.mesh = maillage
	v.material_override = m
	v.position = pos
	_ajouter(v, "Forme")

# Collision qui suit la vraie forme d'un modèle du pack
func _collision_exacte(modele: Node3D) -> void:
	for v in modele.find_children("*", "MeshInstance3D", true, false):
		var corps := StaticBody3D.new()
		var t: Transform3D = v.transform
		var p: Node = v.get_parent()
		while p != modele:
			t = p.transform * t
			p = p.get_parent()
		corps.transform = t
		_ajouter(corps, "Solide", modele)
		var c := CollisionShape3D.new()
		c.shape = v.mesh.create_trimesh_shape()
		_ajouter(c, "Collision", corps)

# ---------- Centre-ville, à l'est (x de 42 à 130) ----------
const STYLES := {
	"brique": ["Brick_Window_Trim", "Brick_Window_Square_Single", "Brick_Plain_3", "Cornice_Brick_Center", "Brick_Column_Small"],
	"pierre": ["Trim_FirstFloor_Window_001", "Trim_Window", "Trim_Plain_3", "Cornice_Trim_Center", "Trim_Column_Center"],
	"metal": ["Metal_FirstFloor_Window", "Metal_Window_Half", "Metal_Plain_3", "Cornice_Metal_Center", "Metal_Column_Center"],
}

func _ville() -> void:
	_bloc(Vector3(88, 0.2, 90), Vector3(86, -0.25, 0), Color.BLACK, true, false)
	for zone in [[42.0, 69.3, -45.0, 3.0], [87.3, 130.0, -45.0, 3.0], [42.0, 130.0, 21.0, 45.0]]:
		_bloc(Vector3(zone[1] - zone[0], 0.3, zone[3] - zone[2]), Vector3((zone[0] + zone[1]) / 2.0, -0.155, (zone[2] + zone[3]) / 2.0), BETON)
	# Avenue 4 voies, carrefour en T et rue vers le nord
	for x in [45.0, 51.0, 57.0, 63.0, 93.66, 99.66, 105.66, 111.66, 117.66, 123.66]:
		_modele("Street_4Lane", Vector3(x, 0, 12))
	_modele("Street_TIntersection", Vector3(78.33, 0, 12))
	for k in 7:
		_modele("Street_4Lane", Vector3(78.33, 0, -3.33 - 6 * k), 90)
	# Collisions des trottoirs
	for bande in [[42.0, 69.3, 4.5], [87.3, 130.0, 4.5], [42.0, 130.0, 19.5]]:
		_bloc(Vector3(bande[1] - bande[0], 0.15, 3), Vector3((bande[0] + bande[1]) / 2.0, -0.075, bande[2]), BETON, true, false)
	for x in [70.8, 85.8]:
		_bloc(Vector3(3, 0.15, 45), Vector3(x, -0.075, -19.5), BETON, true, false)
	# Marquages et accessoires
	for x in [62.0, 95.0]:
		_modele("Decal_Crosswalk_Wide", Vector3(x, 0, 12))
	_modele("Decal_Stop", Vector3(58, 0, 15), 90)
	_modele("Decal_ArrowStraight", Vector3(50, 0, 15), 90)
	_modele("Decal_ArrowTurnLeft", Vector3(104, 0, 9), -90)
	_modele("Decal_Only", Vector3(110, 0, 9), -90)
	for x in [48.0, 66.0, 96.0, 114.0]:
		_modele("Prop_ManholeCover", Vector3(x, -0.15, 10))
		_modele("Prop_Drain", Vector3(x + 3, -0.15, 17.5))
		_collision_exacte(_modele("Prop_Bollard", Vector3(x, 0, 20.5)))
		_collision_exacte(_modele("Sidewalk_Planter", Vector3(x + 5, 0, 19.5)))
	# Immeubles construits pièce par pièce, et immeubles du pack
	var styles := STYLES.keys()
	var i := 0
	for x in [49.0, 61.0, 95.0, 107.0, 119.0]:
		_modulaire(Vector3(x, 0, -3), 0, styles[i % 3], 3 + i % 2)
		_modulaire(Vector3(x, 0, 27), 180, styles[(i + 1) % 3], 4 - i % 2)
		i += 1
	_immeuble("Building_Large_2", Vector3(56, 0, -22), 0)
	_immeuble("Building_Medium_2_001", Vector3(100, 0, -22), 0)
	_immeuble("Building_Small_1", Vector3(118, 0, -22), 0)

# Immeuble de 8 x 8 m ; "angle" oriente la façade d'entrée
func _modulaire(centre: Vector3, angle: float, style: String, etages: int) -> void:
	var s: Array = STYLES[style]
	var bat := Node3D.new()
	bat.position = centre
	bat.rotation_degrees.y = angle
	_ajouter(bat, "Immeuble_" + style)
	var base := 1.0 if style == "brique" else 0.0 # perron surélevé
	for cote in 4:
		var tour := cote * 90.0
		var r := Basis(Vector3.UP, deg_to_rad(tour))
		for m in 4:
			var p := r * Vector3(-3 + 2 * m, 0, 4)
			if base > 0:
				_piece(bat, "Brick_Plain_1", p, tour)
			for e in etages:
				var nom: String = s[0] if e == 0 else s[1]
				if e == 0 and cote == 0 and m == 1:
					nom = "DoorFrame_Wooden"
				elif e == 0 and cote == 2:
					nom = s[2]
				_piece(bat, nom, p + Vector3(0, base + 3 * e, 0), tour)
			_piece(bat, s[3], p + Vector3(0, base + 3 * etages, 0), tour)
			if cote == 1 and m % 2 == 0:
				_piece(bat, "Prop_ACUnit", p + Vector3(0, base + 3.4, 0), tour)
		for e in etages:
			_piece(bat, s[4], r * Vector3(4, base + 3 * e, 4), tour)
	for x in [-2, 2]:
		for z in [-2, 2]:
			_piece(bat, "Roof_4x4", Vector3(x, base + 3 * etages + 0.2, z), 0)
	_piece(bat, "Door_2", Vector3(-0.5, base, 3.9), 0)
	if base > 0:
		_piece(bat, "Stairs_Entrance_Concrete", Vector3(-1, 0, 4), 0)
		_piece(bat, "Stairs_Rails_Metal", Vector3(-1, 0, 4), 0)
	if base > 0:
		_bloc(Vector3(2, 1, 2), Vector3(-1, 0.5, 5), Color.BLACK, true, false, bat)
	var h := base + 3 * etages
	_bloc(Vector3(8, h, 8), Vector3(0, h / 2.0, 0), Color.BLACK, true, false, bat)

func _piece(parent: Node, nom: String, pos: Vector3, angle: float) -> void:
	var scene: PackedScene = load(PACK + nom + ".gltf")
	var n: Node3D = scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	n.position = pos
	n.rotation_degrees.y = angle
	_ajouter(n, nom, parent)
