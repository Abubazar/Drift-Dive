extends Camera3D

@export var target :Node3D
@export var smooth_speed = 3

var direction = Vector3.FORWARD

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	var current_velocity = target.linear_velocity
	current_velocity.y = 0
	direction = lerp(direction, -current_velocity.normalized(), smooth_speed * delta)
	global_transform.basis = _get_relations_from_direction(direction)
	
func _get_relations_from_direction(look_direction: Vector3):
	look_direction = look_direction.normalized()
	var x_axis = look_direction.cross(Vector3.UP)
	return Basis(x_axis, Vector3.UP, -look_direction)
