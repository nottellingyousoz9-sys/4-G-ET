extends CharacterBody3D

@export var acceleration := 17.0
@export var max_speed := 30.0
@export var brake_strength := 24.0
@export var steering_strength := 1.7
@export var drag := 5.0

var drive_steer := 0.0
var drive_throttle := 0.0
var drive_brake := false
var speed := 0.0

func _physics_process(delta: float) -> void:
	if drive_throttle > 0.0:
		speed = move_toward(speed, max_speed, acceleration * delta)
	elif drive_brake:
		speed = move_toward(speed, 0.0, brake_strength * delta)
	else:
		speed = move_toward(speed, 0.0, drag * delta)

	var turn_factor := clamp(abs(speed) / 8.0, 0.0, 1.0)
	rotate_y(-drive_steer * steering_strength * turn_factor * delta)
	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	velocity.y -= 22.0 * delta
	move_and_slide()
