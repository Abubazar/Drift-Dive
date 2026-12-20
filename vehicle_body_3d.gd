extends VehicleBody3D

const MAX_RPM = 450
const MAX_TORQUE = 300
const TURN_AMOUNT = 0.3
const TURN_SPEED = 2.5

@export var cam_arm: SpringArm3D

func _physics_process(delta: float) -> void:
	#cam_arm.position = position

	var direction = Input.get_action_strength("forward") - Input.get_action_strength("back")
	var steering_direction = Input.get_action_strength("left") - Input.get_action_strength("right")

	var rpm_left = abs($"wheel-back-left".get_rpm())
	var rpm_right = abs($"wheel-back-right".get_rpm())
	var rpm = (rpm_left + rpm_right) / 2.0

	engine_force = direction * MAX_TORQUE * (1.0 - rpm / MAX_RPM)
	steering = lerp(steering, steering_direction * TURN_AMOUNT, TURN_SPEED * delta)

	if direction == 0:
		brake = 2.0
	else:
		brake = 0.0
