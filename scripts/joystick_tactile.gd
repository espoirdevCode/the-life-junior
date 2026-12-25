extends Control

var junior: CharacterBody3D
var index_doigt := -1
var centre := Vector2(90, 90)
var rayon := 70.0
var position_stick := Vector2.ZERO

func _ready() -> void:
	junior = get_tree().current_scene.find_child("Junior", true, false)

func _draw() -> void:
	draw_circle(centre, rayon, Color(1, 1, 1, 0.25))
	draw_circle(centre + position_stick, 30.0, Color(1, 1, 1, 0.7))

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.distance_to(global_position + centre) <= rayon * 1.5:
			index_doigt = event.index
			_mettre_a_jour(event.position)
		elif not event.pressed and event.index == index_doigt:
			index_doigt = -1
			position_stick = Vector2.ZERO
			if junior:
				junior.vecteur_tactile = Vector2.ZERO
			queue_redraw()
	elif event is InputEventScreenDrag and event.index == index_doigt:
		_mettre_a_jour(event.position)

func _mettre_a_jour(pos_globale: Vector2) -> void:
	var decalage := pos_globale - (global_position + centre)
	position_stick = decalage.limit_length(rayon)
	if junior:
		junior.vecteur_tactile = position_stick / rayon
	queue_redraw()
