extends RigidBody3D

@export var path: Path3D
@export var speed := 20.0
@export var turn_speed := 2.5            # max turning rate, radians per second
@export var reach_distance := 3       # how close counts as "reached" (keep above the turn radius)
@export var forward_is_plus_z := true    # false if your model faces -Z

@onready var curve: Curve3D = path.curve
@onready var total_points := curve.point_count

var next_point := 0
var finished := false


func _ready() -> void:
	axis_lock_angular_x = true    # stay upright
	axis_lock_angular_z = true
	can_sleep = false


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var vy := state.linear_velocity.y   # keep gravity / falling untouched

	if finished:
		state.linear_velocity = Vector3(0.0, vy, 0.0)
		state.angular_velocity = Vector3.ZERO
		return

	# Flat vector from me to the target point
	var target := path.to_global(curve.get_point_position(next_point))
	var to_target := target - state.transform.origin
	to_target.y = 0.0
	var distance := to_target.length()

	# Reached it: move on, or finish at the last point
	if distance < reach_distance:
		if next_point >= total_points - 1:
			finished = true
		else:
			next_point += 1
		return

	# My flat forward direction
	var car_basis := state.transform.basis.orthonormalized()
	var forward := car_basis.z if forward_is_plus_z else -car_basis.z
	forward.y = 0.0
	forward = forward.normalized()

	# Signed angle to the target, in radians (positive = target is to the left)
	var direction := to_target / distance
	var angle := atan2(forward.cross(direction).y, forward.dot(direction))

	# Turn toward the target
	state.angular_velocity = Vector3(0.0, clampf(angle * 4.0, -turn_speed, turn_speed), 0.0)

	# Drive forward; slow down while still facing away from the target
	var alignment := clampf(forward.dot(direction), 0.0, 1.0)
	var move := forward * speed * alignment
	state.linear_velocity = Vector3(move.x, vy, move.z)
