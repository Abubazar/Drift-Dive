extends Node

var move = false
var laps = 3

var position = 4
var all_cars = 3
var finished = false

@onready var canvas_layer: CanvasLayer = $"../cam_holder/camera/CanvasLayer"



func _ready() -> void:
	Engine.set_max_fps(60)
	var label = canvas_layer.get_node("countdown")
	move = false
	
	for i in range(3, 0, -1):
		label.text = str(i)
		label.modulate.a = 1.0
		var tween = create_tween()
		tween.tween_property(label, "modulate:a", 0.0, 1.0)
		await tween.finished
		await get_tree().create_timer(0.5).timeout
	
	label.text = "GO!"
	label.modulate.a = 1.0
	var tween = create_tween()
	tween.tween_property(label, "modulate:a", 0.0, 1.0)
	move = true
	GBL.start_game = true
	
	
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("esc"):
		get_tree().change_scene_to_file("res://Scenes/Menu.tscn")
	if finished:
		var label = canvas_layer.get_node("countdown")
		label.text = "You came in as " + str(position) + " Position!"
		label.add_theme_font_size_override("font_size", 50)
		label.modulate.a = 1.0
		await get_tree().create_timer(2.5).timeout
		get_tree().change_scene_to_file("res://Scenes/Menu.tscn")
		
		return
	if not move:
		return
	$"..".up_down = Input.get_axis("ui_down", "ui_up")
	$"..".left_right = Input.get_axis("ui_right", "ui_left")
	if Input.is_action_pressed("power"):
		$"..".use_power = 1
	else:
		$"..".use_power = 0
	if finished:
		$"..".up_down = 0
		$"..".left_right = 0
	
	var pos_label = canvas_layer.get_node("position")
	var lap_label = canvas_layer.get_node("laps")
	var lab_txt = ""
	match position:
		1: lab_txt = "1st"
		2: lab_txt = "2nd"
		3: lab_txt = "3rd"
		4: lab_txt = "4th"
	pos_label.text = lab_txt + " out of " + str(all_cars)
	lap_label.text = "laps left: " + str(laps)
