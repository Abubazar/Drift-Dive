extends CharacterBody3D


@export var SPEED := 15
@export var FRICTION := 8
@export var SIDE_FRICTION := 30
@export var ACCELERATION := 15
@export var TURNSPEED := 2
@export var TURN_ACCELERATION := 4
@export var TURN_FRICTION := 18

@export var FLW:Node3D
@export var FRW:Node3D
@export var BLW:MeshInstance3D
@export var BRW:MeshInstance3D

@onready var FLWmesh = FLW.get_node("wheel")
@onready var FRWmesh = FRW.get_node("wheel")


var turn_velocity = 0


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	
	var input_dir := Input.get_axis("ui_up", "ui_down")
	var direction := -transform.basis.z * input_dir

	var target_velocity := direction * SPEED

	var horizontal_velocity := Vector3(velocity.x, 0, velocity.z)

	if input_dir != 0:
		horizontal_velocity = horizontal_velocity.move_toward(
			target_velocity,
			ACCELERATION * delta
		)
	else:
		var forward := -transform.basis.z
		var sideways := transform.basis.x
		
		var forward_speed := horizontal_velocity.dot(forward)
		var sideways_speed := horizontal_velocity.dot(sideways)
		
		forward_speed = move_toward(forward_speed, 0.0, FRICTION * delta)
		sideways_speed = move_toward(sideways_speed, 0.0, SIDE_FRICTION * delta)
		
		horizontal_velocity = forward * forward_speed + sideways * sideways_speed
	
	var movement_change: float = horizontal_velocity.length() * delta
	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z

	

	var turn_dir := Input.get_axis("ui_right", "ui_left")
	if turn_dir != 0:
		FRW.rotation.y = lerp_angle(
		FRW.rotation.y,
		deg_to_rad(25 * turn_dir),
		20.0 * delta
		)
		FLW.rotation.y = FRW.rotation.y
		
	if horizontal_velocity == Vector3.ZERO:
		turn_dir=0

	if turn_dir != 0:
		turn_velocity = move_toward(
			turn_velocity,
			turn_dir * TURNSPEED,
			TURN_ACCELERATION * delta
		)
	else:
		turn_velocity = move_toward(
			turn_velocity,
			0.0,
			TURN_FRICTION * delta
		)
		FRW.rotation.y = lerp_angle(
		FRW.rotation.y,
		0,
		20.0 * delta
		)
		FLW.rotation.y = FRW.rotation.y
	
	rotation.y += turn_velocity * delta
	
	FRWmesh.rotation.x +=movement_change*SPEED*0.8
	FLWmesh.rotation.x +=movement_change*SPEED*0.8
	BRW.rotation.x +=movement_change*SPEED*0.8
	BLW.rotation.x +=movement_change*SPEED*0.8
	
	
	move_and_slide()
