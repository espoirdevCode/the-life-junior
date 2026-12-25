extends CharacterBody3D

const SPEED = 4.5
const JUMP_VELOCITY = 4.5

var vecteur_tactile := Vector2.ZERO
var saut_tactile := false
var anim_player: AnimationPlayer
var corps_junior: Node3D

func _ready() -> void:
	corps_junior = find_child("CorpsJunior", true, false)
	var skel: Skeleton3D = null
	for n in find_children("*", "Skeleton3D", true, false):
		skel = n
		break

	if skel:
		skel.unique_name_in_owner = true
		anim_player = AnimationPlayer.new()
		add_child(anim_player)

		var biblio := AnimationLibrary.new()
		if ResourceLoader.exists("res://personnages/anim_idle.res"):
			biblio.add_animation("idle", load("res://personnages/anim_idle.res"))
		if ResourceLoader.exists("res://personnages/anim_walk.res"):
			biblio.add_animation("walk", load("res://personnages/anim_walk.res"))

		anim_player.add_animation_library("", biblio)
		if anim_player.has_animation("idle"):
			anim_player.play("idle")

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
