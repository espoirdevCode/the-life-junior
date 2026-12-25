extends CharacterBody3D

const SPEED = 4.5
const JUMP_VELOCITY = 4.5

var vecteur_tactile := Vector2.ZERO
var saut_tactile := false
var anim_player: AnimationPlayer
var corps_junior: Node3D

func _ready() -> void:
	corps_junior = find_child("CorpsJunior", true, false)
	if not corps_junior:
		push_error("CorpsJunior introuvable sous " + name)
		return
	var squelettes := corps_junior.find_children("*", "Skeleton3D", true, false)
	if squelettes.is_empty():
		push_error("Squelette introuvable dans CorpsJunior")
		return
	var skel: Skeleton3D = squelettes[0]

	anim_player = AnimationPlayer.new()
	add_child(anim_player)  # sa racine est ce noeud (Junior)

	var biblio := AnimationLibrary.new()
	_charger_anim(biblio, "idle", "res://personnages/Junior_Happy_Idle.fbx", skel)
	_charger_anim(biblio, "walk", "res://personnages/Junior_Walking.fbx", skel)
	anim_player.add_animation_library("", biblio)
	print("Animations chargées : ", anim_player.get_animation_list())

	if anim_player.has_animation("idle"):
		anim_player.play("idle")

func _charger_anim(biblio: AnimationLibrary, nom: String, chemin_fbx: String, skel: Skeleton3D) -> void:
	if not ResourceLoader.exists(chemin_fbx):
		push_error("Fichier manquant : " + chemin_fbx)
		return
	var inst: Node = load(chemin_fbx).instantiate()
	var lecteurs := inst.find_children("*", "AnimationPlayer", true, false)
	if lecteurs.is_empty():
		push_error("Aucune animation dans " + chemin_fbx)
		inst.free()
		return
	var ap: AnimationPlayer = lecteurs[0]

	# Mixamo range le vrai mouvement dans "mixamo_com" ; "Take 001" est la pose figée en T
	var source: Animation = null
	if ap.has_animation("mixamo_com"):
		source = ap.get_animation("mixamo_com")
	else:
		push_error("Pas d'animation mixamo_com dans " + chemin_fbx)

	if source:
		var anim: Animation = source.duplicate()
		anim.loop_mode = Animation.LOOP_LINEAR
		var chemin_skel := String(get_path_to(skel))
		var trouves := 0
		var total := 0
		for i in range(anim.get_track_count()):
			var os_nom := String(anim.track_get_path(i).get_concatenated_subnames())
			if os_nom.is_empty():
				continue
			total += 1
			if skel.find_bone(os_nom) != -1:
				trouves += 1
				anim.track_set_path(i, NodePath(chemin_skel + ":" + os_nom))
			elif total == 1:
				print("Os non trouvé : ", os_nom, " | 1er os du modèle : ", skel.get_bone_name(0))
		print(nom, " : ", trouves, "/", total, " pistes reliées au squelette")
		_marcher_sur_place(anim)
		biblio.add_animation(nom, anim)
	inst.free()

# Bloque le déplacement horizontal des hanches (le script déplace déjà Junior)
func _marcher_sur_place(anim: Animation) -> void:
	for i in range(anim.get_track_count()):
		if anim.track_get_type(i) != Animation.TYPE_POSITION_3D:
			continue
		if not String(anim.track_get_path(i)).ends_with("Hips"):
			continue
		var depart: Vector3 = anim.track_get_key_value(i, 0)
		for k in range(anim.track_get_key_count(i)):
			var pos: Vector3 = anim.track_get_key_value(i, k)
			anim.track_set_key_value(i, k, Vector3(depart.x, pos.y, depart.z))

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if (Input.is_action_just_pressed("ui_accept") or saut_tactile) and is_on_floor():
		velocity.y = JUMP_VELOCITY
	saut_tactile = false

	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if vecteur_tactile.length() > 0.1:
		input_dir = vecteur_tactile

	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		if corps_junior:
			var angle_cible := atan2(direction.x, direction.z)
			corps_junior.rotation.y = lerp_angle(corps_junior.rotation.y, angle_cible, delta * 10.0)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
	_mettre_a_jour_animation()

func _mettre_a_jour_animation() -> void:
	if not anim_player:
		return
	var vitesse := Vector2(velocity.x, velocity.z).length()
	if vitesse > 0.2 and anim_player.has_animation("walk"):
		if anim_player.current_animation != "walk":
			anim_player.play("walk")
	elif anim_player.has_animation("idle"):
		if anim_player.current_animation != "idle":
			anim_player.play("idle")
