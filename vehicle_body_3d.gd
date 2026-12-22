extends VehicleBody3D

const MAX_RPM = 1850
const MAX_TORQUE = 780
const TURN_AMOUNT = 0.3
const TURN_SPEED = 2.5

@export var cam_arm: SpringArm3D

func _physics_process(delta: float) -> void:
	#cam_arm.position = position

	var direction = Input.get_action_strength("ui_up") - Input.get_action_strength("ui_down")
	var steering_direction = Input.get_action_strength("ui_left") - Input.get_action_strength("ui_right")

	var rpm_left = abs($"wheel-back-left".get_rpm())
	var rpm_right = abs($"wheel-back-right".get_rpm())
	var rpm = (rpm_left + rpm_right) / 2.0

	engine_force = direction * MAX_TORQUE * (1.0 - rpm / MAX_RPM)
	steering = lerp(steering, steering_direction * TURN_AMOUNT, TURN_SPEED * delta)

	if direction == 0:
		brake = 2.0
	else:
		brake = 0.0
