extends Node

func _ready() -> void:
	Engine.set_max_fps(30)
	
func _process(delta: float) -> void:
	$"..".up_down = Input.get_axis("ui_down", "ui_up")
	$"..".left_right = Input.get_axis("ui_right", "ui_left")
	if Input.is_action_pressed("power"):
		$"..".use_power = 1
	else:
		$"..".use_power = 0
