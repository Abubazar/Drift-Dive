extends Node

@onready var car: RigidBody3D = $".."

@export var path: Path3D
@export var loop := true
@export var move := false

@export_group("Steering")
@export var look_ahead := 8.0
@export var steer_deadzone := 0.08

@export_group("Speed")
@export var corner_look_ahead := 20.0
@export var straight_speed := 32.0
@export var corner_speed := 14.0
@export var reverse_margin := 8.0


func _ready() -> void:
	car.cam_holder.queue_free()


func _physics_process(_delta: float) -> void:
	if not move:
		return
	var curve := path.curve
	var here := curve.get_closest_offset(path.to_local(car.global_position))

	var forward := _flat(car.global_basis.z)
	var to_target := _flat(_path_point(here + look_ahead) - car.global_position)
	var angle := forward.signed_angle_to(to_target, Vector3.UP)

	if angle > steer_deadzone:
		car.left_right = 1
	elif angle < -steer_deadzone:
		car.left_right = -1
	else:
		car.left_right = 0

	var near_dir := _flat(_path_point(here + 2.0) - _path_point(here))
	var far_dir := _flat(_path_point(here + corner_look_ahead + 2.0)
			- _path_point(here + corner_look_ahead))
	var bend := maxf(near_dir.angle_to(far_dir), absf(angle))

	var wanted := lerpf(straight_speed, corner_speed, clampf(bend / (PI / 2.0), 0.0, 1.0))
	var speed: float = car.linear_velocity.dot(car.global_basis.z)

	if speed > wanted + reverse_margin:
		car.up_down = -1
	elif speed > wanted:
		car.up_down = 0
	else:
		car.up_down = 1


func _path_point(offset: float) -> Vector3:
	var length := path.curve.get_baked_length()
	offset = wrapf(offset, 0.0, length) if loop else clampf(offset, 0.0, length)
	return path.to_global(path.curve.sample_baked(offset))


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z).normalized()
