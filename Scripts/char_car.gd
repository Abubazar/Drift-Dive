extends RigidBody3D


const EXPLOSION = preload("uid://ckkwb2lok1mjg")
const MISSILE = preload("uid://ycw52ovcd6px")
const LAND_MINE = preload("uid://btvjl37crarx2")

@export var SPEED := 32.0
@export var FRICTION := 5.0
@export var SIDE_FRICTION := 60.0
@export var ACCELERATION := 30.0
@export var TURNSPEED := 1.8
@export var TURN_ACCELERATION := 6.0
@export var TURN_FRICTION := 12.0

var power_up = 0

var can_move = true

var left_right = 0
var up_down = 0
var use_power = 0

@export var FLW: Node3D
@export var FRW: Node3D
@export var BLW: MeshInstance3D
@export var BRW: MeshInstance3D

@export var cam_holder: Node3D

@onready var FLWmesh: Node3D = FLW.get_node("wheel")
@onready var FRWmesh: Node3D = FRW.get_node("wheel")

@onready var dust_left: CPUParticles3D = $"particles/dust-left"
@onready var dust_right: CPUParticles3D = $"particles/dust-right"
@onready var ground: RayCast3D = $ground
@onready var power_popup: Marker3D = $power_popup
@onready var mesh: MeshInstance3D = $mesh

var blur_intensity = 1

var speeding = false

@onready var horizontal = Vector3.ZERO

var turn_velocity := 0.0

func _ready() -> void:
	power_popup.hide()

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if not can_move:
		return
	var delta := state.step
	var car_basis := state.transform.basis.orthonormalized()
	var forward := car_basis.z
	var sideways := car_basis.x

	var velocity := state.linear_velocity
	horizontal = Vector3(velocity.x, 0.0, velocity.z)

	var throttle = up_down
	if throttle != 0.0 and ground.is_colliding():
		horizontal = horizontal.move_toward(forward * throttle * SPEED, ACCELERATION * delta)
	elif ground.is_colliding():
		var forward_speed := move_toward(horizontal.dot(forward), 0.0, FRICTION * delta)
		var side_speed := move_toward(horizontal.dot(sideways), 0.0, SIDE_FRICTION * delta)
		horizontal = forward * forward_speed + sideways * side_speed

	state.linear_velocity = Vector3(horizontal.x, velocity.y, horizontal.z)

	var turn_dir = left_right
	if horizontal.length() < 0.1 or not ground.is_colliding():
		turn_dir = 0.0
		dust_left.emitting = false
		dust_right.emitting = false
	elif ground.is_colliding() and throttle:
		dust_left.emitting = true
		dust_right.emitting = true

	var rate := TURN_ACCELERATION if turn_dir != 0.0 else TURN_FRICTION
	turn_velocity = move_toward(turn_velocity, turn_dir * TURNSPEED, rate * delta)
	state.angular_velocity = Vector3(angular_velocity.x, turn_velocity, angular_velocity.z)
	var turn := (global_basis.z.dot(linear_velocity)) * get_process_delta_time() * 2 * PI *0.3
	BLW.rotate_x(turn)
	BRW.rotate_x(turn)
	FLW.rotate_x(turn)
	FRW.rotate_x(turn)
	
	if cam_holder:
		cam_holder.get_child(0).look_at(position)
		
		cam_holder.rotation = Vector3.ZERO
		cam_holder.global_rotation = Vector3.ZERO
		cam_holder.global_rotation.y = global_rotation.y
		
		cam_holder.get_child(0).position.x = lerp(cam_holder.get_child(0).position.x, turn_dir*3, delta*TURNSPEED)
		var zoom = 4
		if speeding: zoom = 15 
		cam_holder.get_child(0).fov = lerpf(cam_holder.get_child(0).fov,75 + throttle*zoom,delta*20)
	
	if use_power:
		if not power_up:
			return
		
		#SPEED POWER
		if power_up == 3 and throttle:
			var old_speed = SPEED
			var old_accel = ACCELERATION
			SPEED = 45
			ACCELERATION = 60
			power_up = 0
			speeding = true
			power_popup.hide()
			if cam_holder:
				var tween = create_tween()
				tween.tween_property(cam_holder.get_node("camera/pre/shade"),"material:shader_parameter/intensity",4,1)
			
			await get_tree().create_timer(5.5).timeout
			var tween2 = create_tween()
			tween2.tween_property(cam_holder.get_node("camera/pre/shade"),"material:shader_parameter/intensity",0,1)
			SPEED = old_speed
			ACCELERATION = old_accel
			speeding = false
			
		#MISSILE
		if power_up == 2:
			var missile = MISSILE.instantiate()
			get_tree().current_scene.add_child(missile)
			missile.global_position = global_position
			missile.global_rotation = global_rotation
			missile.position.y+=0.4
			missile.sender = self
			power_up = 0
			power_popup.hide()
			
		if power_up == 1 and ground.is_colliding():
			var mine = LAND_MINE.instantiate()
			get_tree().current_scene.add_child(mine)
			mine.global_position = global_position
			mine.parent = self
			power_up = 0
			power_popup.hide()

func get_power_up():
	if cam_holder: power_popup.show()
	power_popup.pick_a_power = true

func explode():
	dust_left.emitting = false
	dust_right.emitting = false
	var expl = EXPLOSION.instantiate()
	expl.global_position = global_position
	get_tree().current_scene.add_child(expl)
	expl.parent = self
	freeze = true
	can_move = false
	await get_tree().create_timer(0.1).timeout
	mesh.hide()

func finish_explode():
	await get_tree().create_timer(2).timeout
	mesh.show()
	dust_left.emitting = false
	dust_right.emitting = false
	can_move = true
	freeze = false
