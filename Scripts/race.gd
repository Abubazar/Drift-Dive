extends Node3D

const KART = preload("uid://pee0nonmh0bj")
const AI_NODE = preload("uid://c2if2f1kpei83")
const PLAYER_NODE = preload("uid://sc4ov201ck11")

const MAP_1 = preload("uid://cysw5uo87b628")
const MAP_2 = preload("uid://dk6pdu62tvpb1")


const SKYBOX_DAY = preload("uid://b51rq7gwgn5s7")
const SKYBOX_MORNING = preload("uid://cbxeaonav4dar")
const SKYBOX_SPACE = preload("uid://dsldkgesgwksu")
const SKYBOX_NIGHT = preload("uid://dq3hxacrg3xk0")
const SKYBOX_ALIEN = preload("uid://ca4vfme8paob7")

@onready var env: WorldEnvironment = $Environment

var karts = []
var next_point = 0

var game_path = null

func _ready() -> void:
	var set_sky = [SKYBOX_DAY, SKYBOX_MORNING, SKYBOX_SPACE, SKYBOX_NIGHT, SKYBOX_ALIEN]
	env.environment.sky.sky_material.panorama = set_sky[GBL.time]
	
	var set_map = [MAP_1,MAP_2]
	var game_map = set_map[GBL.map].instantiate()
	game_path = game_map.get_node("path")
	add_child(game_map)
	
	var player_added = false
	var shift_size = 7.5 / GBL.karts
	var shift_to = shift_size
	for kart in GBL.karts:
		karts.push_front(KART.instantiate())
		karts[0].position.x += 3.747
		karts[0].rotation.y = deg_to_rad(180)
		karts[0].KART = randi_range(1,5)
		if player_added:
			var node = AI_NODE.instantiate()
			node.path = game_map.get_node("path")
			node.move = false
			node.laps = GBL.laps
			karts[0].add_child(node)
			karts[0].position.x +=shift_to
			shift_to += shift_size
		else:
			var node = PLAYER_NODE.instantiate()
			node.all_cars = GBL.karts
			node.laps = GBL.laps
			karts[0].add_child(node)
			player_added = true
		add_child(karts[0])
		

var scores := {}
var finished: Array = []
func _process(delta: float) -> void:
	if GBL.start_game:
		for kart in karts:
			kart.get_node("node").move = true
	
	if game_path:
		for kart in karts:
			var place = _check_path(kart, game_path)
			scores[kart] = place[1]
			if place[0] and kart.get_node("node").laps > 0:
				kart.get_node("node").laps -= 1
			if kart.get_node("node").laps <= 0 : kart.get_node("node").finished = true
			kart.get_node("node").position = _get_race_position(kart)
			
			if kart in finished:
				kart.finished = true


func _get_race_position(kart) -> int:
	if kart in finished:
		return finished.find(kart) + 1
	var race_position := finished.size() + 1
	for other in karts:
		if other not in finished and scores.get(other, 0.0) > scores.get(kart, 0.0):
			race_position += 1
	return race_position


var _race := {}
func _check_path(kart: RigidBody3D, path: Path3D) -> Array:
	var curve := path.curve
	var length := curve.get_baked_length()
	var pos := path.to_local(kart.global_position)

	if not _race.has(kart):
		var start := curve.get_closest_offset(pos)
		if start > length / 2.0:
			start -= length
		_race[kart] = {"travelled": start, "laps": 0}
	var data: Dictionary = _race[kart]

	var last := wrapf(data.travelled, 0.0, length)
	var best_step := 0
	var best_dist := INF
	for step in range(-10, 11):
		var dist := pos.distance_squared_to(curve.sample_baked(wrapf(last + step, 0.0, length)))
		if dist < best_dist:
			best_dist = dist
			best_step = step
	data.travelled += best_step
	
	var lap := floori(data.travelled / length)
	var lap_done: bool = lap > data.laps
	if lap_done:
		data.laps = lap

	var offset := wrapf(data.travelled, 0.0, length)
	var segments := curve.point_count - 1
	var point_progress := 0.0
	var from := 0.0
	for i in segments:
		var to := length if i == segments - 1 else curve.get_closest_offset(curve.get_point_position(i + 1))
		if offset <= to:
			point_progress = i + inverse_lerp(from, to, offset)
			break
		from = to

	var bar := kart.get_node_or_null("ProgressBar") as ProgressBar
	if bar:
		bar.value = offset / length * bar.max_value

	return [lap_done, lap * segments + point_progress]
