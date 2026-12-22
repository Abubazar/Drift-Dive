extends Node

func _process(delta: float) -> void:
	$"..".up_down = Input.get_axis("ui_down", "ui_up")
	$"..".left_right = Input.get_axis("ui_right", "ui_left")
