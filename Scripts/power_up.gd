extends Area3D

@onready var coll: CollisionShape3D = $CollisionShape3D
@onready var particles: CPUParticles3D = $CPUParticles3D

var gotten = false

func _physics_process(delta: float) -> void:
	for body in get_overlapping_bodies():
		if body.is_in_group("kart") and not gotten and not body.power_popup.pick_a_power:
			particles.emitting = true
			coll.hide()
			gotten = true
			body.get_power_up()


func _on_cpu_particles_3d_finished() -> void:
	queue_free()
