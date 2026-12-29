extends Area3D

var parent = null


func _process(delta: float) -> void:
	for body in get_overlapping_bodies():
		if body.is_in_group("kart") and body != parent:
			body.explode()
			queue_free()
