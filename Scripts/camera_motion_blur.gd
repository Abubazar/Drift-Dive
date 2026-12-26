extends Camera3D
@export_range(0.0, 1.0) var strength: float = .3
@export_range(4, 32) var blur_samples: int = 16
@export_range(0.0, 1.0) var smoothing: float = .9
var prev_pos := Vector3.ZERO
var prev_basis := Basis()
var current_blur := Vector2.ZERO  
var blur_overlay: ColorRect

func _ready() -> void:
	blur_overlay = ColorRect.new()
	blur_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blur_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var mat = ShaderMaterial.new()
	mat.shader = load("res://Scripts/Shaders/motion_blur.gdshader")
	mat.set_shader_parameter("samples", blur_samples)
	blur_overlay.material = mat
	
	var canvas = CanvasLayer.new()
	add_child(canvas)
	canvas.add_child(blur_overlay)
