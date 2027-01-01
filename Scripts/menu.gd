extends CanvasLayer

@onready var karts_visual: Label = $VBoxContainer/VBoxContainer2/HBoxContainer3/karts_visual
@onready var laps_visual: Label = $VBoxContainer/VBoxContainer2/HBoxContainer4/laps_visual
@onready var time_optn: OptionButton = $VBoxContainer/VBoxContainer2/HBoxContainer/time_optn
@onready var map_optn: OptionButton = $VBoxContainer/VBoxContainer2/HBoxContainer2/map_optn

@onready var info_panel: PanelContainer = $PanelContainer


func _on_button_pressed() -> void:
	GBL.time = time_optn.get_selected_id()
	GBL.map = map_optn.get_selected_id()
	GBL.karts = int(karts_visual.text)
	GBL.laps = int(laps_visual.text)
	GBL.start_game = false
	get_tree().change_scene_to_file("res://Scenes/Main Game.tscn")


func _on_h_slider_value_changed(value: float) -> void:
	karts_visual.text = str(int(value))


func _on_h_slider_2_value_changed(value: float) -> void:
	laps_visual.text = str(int(value))


func _on_cancel_pressed() -> void:
	info_panel.hide()


func _on_info_pressed() -> void:
	info_panel.show()
