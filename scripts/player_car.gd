extends CharacterBody3D

@export var acceleration: float = 17.0
@export var max_speed: float = 30.0
@export var brake_strength: float = 24.0
@export var steering_strength: float = 1.7
@export var drag: float = 5.0

var drive_steer: float = 0.0
var drive_throttle: float = 0.0
var drive_brake: bool = false
var speed: float = 0.0

func _physics_process(delta: float) -> void:
	if drive_throttle > 0.0:
		speed = move_toward(speed, max_speed, acceleration * delta)
	elif drive_brake:
		speed = move_toward(speed, 0.0, brake_strength * delta)
	else:
		speed = move_toward(speed, 0.0, drag * delta)

	var turn_factor: float = clampf(abs(speed) / 8.0, 0.0, 1.0)
	rotate_y(-drive_steer * steering_strength * turn_factor * delta)
	var forward: Vector3 = -global_transform.basis.z
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	velocity.y -= 22.0 * delta
	move_and_slide()
