extends Area3D

var sender = null
@export var speed := 30

func _process(delta: float) -> void:
	if sender:
		translate(Vector3(0, 0, speed * delta))
	for body in get_overlapping_bodies():
		if body.is_in_group("kart") and body != sender:
			body.explode()
			queue_free()
