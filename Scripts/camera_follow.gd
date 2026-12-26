extends Node3D

@export_group("Properties")
@export var target: Node3D

@onready var camera: Camera3D = $Camera3D


func _physics_process(delta: float) -> void:

	global_position = global_position.lerp(target.global_position, delta * 4.0)

	var speed_factor = clamp(target.linear_velocity.length() / 30.0, 0.0, 1.0)
	var target_z = remap(speed_factor, 0.0, 1.0, 10.0, 20.0)

	camera.position.z = lerp(camera.position.z, target_z, delta * 0.5)
