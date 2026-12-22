extends RigidBody3D


@export var SPEED := 30.0
@export var FRICTION := 15.0
@export var SIDE_FRICTION := 60.0
@export var ACCELERATION := 30.0
@export var TURNSPEED := 1.8
@export var TURN_ACCELERATION := 6.0
@export var TURN_FRICTION := 12.0

var left_right = 0
var up_down = 0

@export var FLW: Node3D
@export var FRW: Node3D
@export var BLW: MeshInstance3D
@export var BRW: MeshInstance3D

@export var spring_arm: SpringArm3D

@onready var FLWmesh: Node3D = FLW.get_node("wheel")
@onready var FRWmesh: Node3D = FRW.get_node("wheel")

@onready var dust_left: CPUParticles3D = $"particles/dust-left"
@onready var dust_right: CPUParticles3D = $"particles/dust-right"

@onready var horizontal = Vector3.ZERO

var turn_velocity := 0.0


func _ready() -> void:
	var mat := PhysicsMaterial.new()
	mat.friction = 0.0
	physics_material_override = mat
	linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	linear_damp = 0.0
	angular_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	angular_damp = 0.0


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var delta := state.step
	var car_basis := state.transform.basis.orthonormalized()
	var forward := car_basis.z
	var sideways := car_basis.x

	var velocity := state.linear_velocity
	horizontal = Vector3(velocity.x, 0.0, velocity.z)

	var throttle = up_down

	if throttle != 0.0:
		horizontal = horizontal.move_toward(forward * throttle * SPEED, ACCELERATION * delta)
	else:
		var forward_speed := move_toward(horizontal.dot(forward), 0.0, FRICTION * delta)
		var side_speed := move_toward(horizontal.dot(sideways), 0.0, SIDE_FRICTION * delta)
		horizontal = forward * forward_speed + sideways * side_speed

	state.linear_velocity = Vector3(horizontal.x, velocity.y, horizontal.z)

	var turn_input = left_right
	var turn_dir = turn_input
	if horizontal.length() < 0.1:
		turn_dir = 0.0
		dust_left.emitting = false
		dust_right.emitting = false
	else:
		dust_left.emitting = true
		dust_right.emitting = true

	var rate := TURN_ACCELERATION if turn_dir != 0.0 else TURN_FRICTION
	turn_velocity = move_toward(turn_velocity, turn_dir * TURNSPEED, rate * delta)
	state.angular_velocity = Vector3(0.0, turn_velocity, 0.0)

	FRW.rotation.y = lerp_angle(FRW.rotation.y, deg_to_rad(25.0 * turn_input), 20.0 * delta)
	FLW.rotation.y = FRW.rotation.y

	var spin := horizontal.dot(forward) * delta * SPEED * 0.8
	for wheel in [FLWmesh, FRWmesh, BLW, BRW]:
		wheel.rotate_object_local(Vector3.RIGHT, spin)
	
	if spring_arm:
		spring_arm.global_rotation.z = 0.0
	
