extends Node

@onready var whole_body: RigidBody3D = $".."

@onready var ray: RayCast3D = $ray
@onready var ray2: RayCast3D = $ray2
@onready var ray3: RayCast3D = $ray3
@onready var ray4: RayCast3D = $ray4
@onready var ray5: RayCast3D = $ray5

@onready var moving = true

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	if not moving:
		return
	if not ray.is_colliding():
		whole_body.up_down =1
	elif ray.is_colliding() and ray2.is_colliding() and ray3.is_colliding():
		whole_body.up_down =-1
	
	if not ray2.is_colliding() and not ray3.is_colliding():
		whole_body.left_right = 0
	if ray2.is_colliding():
		whole_body.left_right = -1
	elif ray3.is_colliding():
		whole_body.left_right = 1
		
	if ray4.is_colliding() or ray5.is_colliding():
		whole_body.up_down = 0
		if whole_body.horizontal.length() < 0.2:
			whole_body.up_down = 1
	
