extends Area3D

const EXPLOSION = preload("uid://ckkwb2lok1mjg")

var sender = null
@export var speed := 45

func _ready() -> void:
	rotation.x = 0
	await get_tree().create_timer(2).timeout
	var exp = EXPLOSION.instantiate()
	exp.position = position
	get_tree().current_scene.add_child(exp)
	queue_free()

func _process(delta: float) -> void:
	if sender:
		translate(Vector3(0, 0, speed * delta))
	for body in get_overlapping_bodies():
		if body.is_in_group("kart") and body != sender:
			body.explode()
			queue_free()
