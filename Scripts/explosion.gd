extends Node3D

var parti_count = 0

var parent = null

func _ready() -> void:
	for part in get_children():
		part.emitting = true

func _process(delta: float) -> void:
	if parti_count == get_child_count() :
		queue_free()
		if parent: parent.finish_explode()




func _on_explosion_finished() -> void:
	parti_count+=1


func _on_smoke_finished() -> void:
	parti_count+=1


func _on_debris_finished() -> void:
	parti_count+=1
