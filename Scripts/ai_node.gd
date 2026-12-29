extends Node

const MINE := 1
const MISSILE := 2
const BOOST := 3

@onready var car: RigidBody3D = $".."

@export var path: Path3D
@export var loop := true
@export var move := false
@export var laps := 3

@export_group("Intelligence")
@export_range(0.0, 1.0) var intelligence := 0.5
@export_range(0.0, 0.3) var variation := 0.1

@export_group("Road")
@export var max_lane := 4.0
@export var steer_deadzone := 0.08
@export var reverse_margin := 8.0

var reaction := 0.2
var straight_speed := 32.0
var corner_speed := 14.0
var corner_look_ahead := 20.0
var wobble := 1.0
var power_delay := 1.5

var front_ray := RayCast3D.new()
var left_ray := RayCast3D.new()
var right_ray := RayCast3D.new()
var missile_ray := RayCast3D.new()
var rear_ray := RayCast3D.new()

var progress := 0.0
var travelled := 0.0
var laps_done := 0
var finished := false

var lane := 0.0
var think_time := 0.0
var stuck_time := 0.0
var reverse_time := 0.0
var power_time := 0.0
var preferred_lane := 0.0


func _ready() -> void:
	car.cam_holder.queue_free()

	var skill := clampf(intelligence + randf_range(-variation, variation), 0.0, 1.0)
	reaction = lerpf(0.35, 0.05, skill)
	straight_speed = lerpf(26.0, 32.0, skill)
	corner_speed = lerpf(10.0, 18.0, skill)
	corner_look_ahead = lerpf(12.0, 28.0, skill)
	wobble = lerpf(2.0, 0.2, skill)
	power_delay = lerpf(3.0, 0.3, skill)

	_setup_ray(front_ray, 0.0, lerpf(5.0, 10.0, skill))
	_setup_ray(left_ray, 30.0, 6.0)
	_setup_ray(right_ray, -30.0, 6.0)
	_setup_ray(missile_ray, 0.0, 20.0)
	_setup_ray(rear_ray, 0.0, -10.0)

	progress = path.curve.get_closest_offset(path.to_local(car.global_position))


func _setup_ray(ray: RayCast3D, angle_deg: float, length: float) -> void:
	ray.position = Vector3(0, 0.4, 0)
	ray.target_position = Vector3(0, 0, length)
	ray.rotation_degrees.y = angle_deg
	ray.collision_mask = car.collision_mask
	car.add_child.call_deferred(ray)


func _physics_process(delta: float) -> void:
	straight_speed = car.SPEED
	if not move:
		return
	_update_progress()

	if finished:
		car.use_power = false
	else:
		_use_power_up(delta)

	if reverse_time > 0.0:
		reverse_time -= delta
		car.up_down = -1
		return
	stuck_time = stuck_time + delta if car.linear_velocity.length() < 1.0 and not finished else 0.0
	if stuck_time > 1.2:
		stuck_time = 0.0
		reverse_time = 1.0
		car.left_right = -car.left_right
		return

	think_time -= delta
	if think_time <= 0.0:
		think_time = reaction
		_think()


func _update_progress() -> void:
	var length := path.curve.get_baked_length()
	var car_pos := path.to_local(car.global_position)
	var best_step := 0.0
	var best_dist := INF

	for i in 16:
		var offset := progress + i
		offset = wrapf(offset, 0.0, length) if loop else minf(offset, length)
		var dist := car_pos.distance_squared_to(path.curve.sample_baked(offset))
		if dist < best_dist:
			best_dist = dist
			best_step = i

	progress += best_step
	progress = wrapf(progress, 0.0, length) if loop else minf(progress, length)
	travelled += best_step

	if loop:
		laps_done = int(travelled / length)
		finished = laps_done >= laps
	else:
		finished = progress >= length - 1.0


func _think() -> void:
	var here := progress
	var speed: float = car.linear_velocity.dot(car.global_basis.z)

	var near_dir := _flat(_path_point(here + 2.0) - _path_point(here))
	var far_dir := _flat(_path_point(here + corner_look_ahead + 2.0)
			- _path_point(here + corner_look_ahead))
	var bend := near_dir.angle_to(far_dir)
	var wanted := lerpf(straight_speed, corner_speed, clampf(bend / (PI / 2.0), 0.0, 1.0))

	if randf() < 0.05:
		preferred_lane = randf_range(-wobble, wobble)
	var target_lane := preferred_lane

	if _hits_wall(left_ray):
		target_lane = lane + 2.0
	if _hits_wall(right_ray):
		target_lane = lane - 2.0
	if _hits_wall(front_ray):
		wanted = minf(wanted, corner_speed * 0.7)

	for other in get_tree().get_nodes_in_group("kart"):
		if other == car:
			continue
		var p: Vector3 = car.to_local(other.global_position)
		if p.z > 0.0 and p.z < 8.0 and absf(p.x) < 2.0:
			target_lane = lane + (2.5 if p.x > 0.0 else -2.5)

	lane = move_toward(lane, clampf(target_lane, -max_lane, max_lane), 12.0 * reaction)

	var look := clampf(speed * 0.5, 7.0, 18.0)
	var ahead := _path_point(here + look)
	var road_dir := _flat(_path_point(here + look + 1.0) - ahead)
	var target := ahead + road_dir.cross(Vector3.UP) * lane

	var angle := _flat(car.global_basis.z).signed_angle_to(
			_flat(target - car.global_position), Vector3.UP)
	if angle > steer_deadzone:
		car.left_right = 1
	elif angle < -steer_deadzone:
		car.left_right = -1
	else:
		car.left_right = 0

	if finished:
		car.up_down = 0
	elif speed > wanted + reverse_margin:
		car.up_down = -1
	elif speed > wanted:
		car.up_down = 0
	else:
		car.up_down = 1


func _use_power_up(delta: float) -> void:
	var good_moment := false

	match car.power_up:
		MINE:
			good_moment = (rear_ray.is_colliding()
					and rear_ray.get_collider().is_in_group("kart"))
		MISSILE:
			good_moment = (missile_ray.is_colliding()
					and missile_ray.get_collider().is_in_group("kart"))
		BOOST:
			good_moment = absi(car.left_right) == 0 and not front_ray.is_colliding()

	power_time = power_time + delta if good_moment else 0.0
	car.use_power = power_time >= power_delay * 0.3 if good_moment else false


func _hits_wall(ray: RayCast3D) -> bool:
	return ray.is_colliding() and not ray.get_collider().is_in_group("kart")


func _path_point(offset: float) -> Vector3:
	var length := path.curve.get_baked_length()
	offset = wrapf(offset, 0.0, length) if loop else clampf(offset, 0.0, length)
	return path.to_global(path.curve.sample_baked(offset))


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z).normalized()
