extends Area3D


func _process(delta: float) -> void:
	for body in get_overlapping_bodies():
		if body.is_in_group("kart"):
			print("end")
			body.finish_line()
