extends Area3D
# Dans la maison : toit caché et caméra vue de haut

var camera: Camera3D
var vue_dehors: Transform3D
var tween: Tween

func _ready() -> void:
	body_entered.connect(_entrer)
	body_exited.connect(_sortir)

func _entrer(corps: Node3D) -> void:
	if corps.name != "Junior":
		return
	if not camera:
		camera = corps.find_children("*", "Camera3D", true, false)[0]
		vue_dehors = camera.transform
	get_node("../Toit").visible = false
	var vue_dedans := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-62)), Vector3(0, 6.0, 3.2))
	_bouger(vue_dedans)

func _sortir(corps: Node3D) -> void:
	if corps.name != "Junior" or not camera:
		return
	get_node("../Toit").visible = true
	_bouger(vue_dehors)

func _bouger(cible: Transform3D) -> void:
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(camera, "transform", cible, 0.6)
