extends Marker3D

@onready var kart: RigidBody3D = $".."

const LAND_MINE = preload("uid://64jkyqyfltcj")
const MISSILE = preload("uid://osg0tisc3g4c")
const SPEED = preload("uid://cn1mvymnyy42u")

const all_textures:Array = [LAND_MINE, MISSILE, SPEED]

@export var anim_speed := 1.0
@export var anim_amount := 10

var anim_am = anim_amount

var pick_a_power = false
var timer = 0.0
var section = 1

var send_body = null
@onready var image: Sprite3D = $image


func _process(delta: float) -> void:
	if pick_a_power :
		if timer <= 0.0 and anim_am > 0:
			section = fmod(section+1,all_textures.size())
			timer = anim_speed/9
			anim_am-=1
			image.texture = all_textures[section-1]
		if anim_am <= 0 :
			var ran = randi_range(1,all_textures.size())
			print(ran)
			anim_am = anim_amount
			pick_a_power = false
			image.texture = all_textures[ran-1]
			kart.power_up = ran
		timer-=delta*1.5
