extends Node3D

var car: CharacterBody3D
var camera: Camera3D
var steering := 0.0
var throttle := 0.0
var braking := false

func _ready() -> void:
	_build_world()
	_build_car()
	_build_camera()
	_build_touch_ui()

func _build_world() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.1
	add_child(sun)

	var ground := StaticBody3D.new()
	var ground_mesh := MeshInstance3D.new()
	var plane := BoxMesh.new()
	plane.size = Vector3(180, 1, 180)
	ground_mesh.mesh = plane
	ground_mesh.position.y = -0.5
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.16, 0.19, 0.2)
	ground_mesh.material_override = ground_material
	ground.add_child(ground_mesh)
	var ground_collision := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = plane.size
	ground_collision.shape = ground_shape
	ground_collision.position.y = -0.5
	ground.add_child(ground_collision)
	add_child(ground)

	for x in range(-3, 4):
		for z in range(-3, 4):
			if x == 0 and z == 0:
				continue
			var building := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			var height := 3.0 + float(abs(x * 7 + z * 3) % 6)
			mesh.size = Vector3(7, height, 7)
			building.mesh = mesh
			building.position = Vector3(x * 18.0, height * 0.5, z * 18.0)
			var material := StandardMaterial3D.new()
			material.albedo_color = Color(0.22 + float(abs(x) % 3) * 0.04, 0.25 + float(abs(z) % 3) * 0.035, 0.3)
			building.material_override = material
			add_child(building)

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.name = "PlayerCar"
	car.position = Vector3(0, 1, 0)
	car.set_script(preload("res://scripts/player_car.gd"))
	add_child(car)

	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.0, 0.7, 4.0)
	body.mesh = body_mesh
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.85, 0.19, 0.12)
	body.material_override = paint
	body.position.y = 0.15
	car.add_child(body)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.65, 0.65, 1.8)
	cabin.mesh = cabin_mesh
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.08, 0.15, 0.2)
	cabin.material_override = glass
	cabin.position = Vector3(0, 0.78, -0.25)
	car.add_child(cabin)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.1, 4.0)
	collision.shape = shape
	collision.position.y = 0.25
	car.add_child(collision)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0, 5.5, 10)
	camera.current = true
	add_child(camera)

func _process(delta: float) -> void:
	if is_instance_valid(car):
		var target := car.global_position + Vector3(0, 4.2, 8.5).rotated(Vector3.UP, car.rotation.y)
		camera.global_position = camera.global_position.lerp(target, min(delta * 5.0, 1.0))
		camera.look_at(car.global_position + Vector3(0, 0.8, 0), Vector3.UP)
		car.drive_steer = steering
		car.drive_throttle = throttle
		car.drive_brake = braking

func _build_touch_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := Control.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(panel)
	_add_button(panel, "◀", Vector2(28, -118), Vector2(92, 82), "left", false)
	_add_button(panel, "▶", Vector2(128, -118), Vector2(92, 82), "right", false)
	_add_button(panel, "GAS", Vector2(-132, -118), Vector2(104, 82), "gas", true)
	_add_button(panel, "BRAKE", Vector2(-252, -118), Vector2(104, 82), "brake", true)

func _add_button(parent: Control, caption: String, offset: Vector2, button_size: Vector2, action: String, right_side: bool) -> void:
	var button := Button.new()
	button.text = caption
	button.size = button_size
	button.anchor_left = 1.0 if right_side else 0.0
	button.anchor_right = 1.0 if right_side else 0.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_right = offset.x + button_size.x
	button.offset_top = offset.y
	button.offset_bottom = offset.y + button_size.y
	button.add_theme_font_size_override("font_size", 20)
	button.modulate = Color(1, 1, 1, 0.85)
	parent.add_child(button)
	button.button_down.connect(func(): _set_action(action, true))
	button.button_up.connect(func(): _set_action(action, false))

func _set_action(action: String, pressed: bool) -> void:
	match action:
		"left":
			steering = -1.0 if pressed else (0.0 if steering < 0.0 else steering)
		"right":
			steering = 1.0 if pressed else (0.0 if steering > 0.0 else steering)
		"gas":
			throttle = 1.0 if pressed else 0.0
		"brake":
			braking = pressed
