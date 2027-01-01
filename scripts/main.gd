extends Node3D

const PLAYER_SCRIPT := preload("res://scripts/player.gd")

var player: CharacterBody3D
var status_label: Label
var power_restored := false

func _ready() -> void:
	_setup_input()
	_build_environment()
	_spawn_player()
	_build_hud()

func _setup_input() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("interact", KEY_E)

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action_name, event)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.42, 0.48, 0.62)
	environment.ambient_light_energy = 0.55
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_energy = 0.8
	add_child(sun)

	_add_box("Street", Vector3(0, -0.25, 0), Vector3(42, 0.5, 42), Color(0.12, 0.14, 0.17))
	_add_box("Central plaza", Vector3(0, 0.02, -5), Vector3(13, 0.08, 10), Color(0.24, 0.27, 0.3))

	_add_building(Vector3(-10, 0, -10), Vector3(7, 12, 7), Color(0.12, 0.2, 0.28))
	_add_building(Vector3(10, 0, -12), Vector3(8, 17, 7), Color(0.16, 0.18, 0.24))
	_add_building(Vector3(-12, 0, 9), Vector3(8, 9, 8), Color(0.18, 0.2, 0.22))
	_add_building(Vector3(12, 0, 10), Vector3(7, 13, 8), Color(0.12, 0.22, 0.25))
	_add_building(Vector3(0, 0, -20), Vector3(11, 22, 6), Color(0.09, 0.15, 0.22))

	_add_box("Power station", Vector3(0, 0.8, 8), Vector3(3.5, 1.6, 3.5), Color(0.72, 0.43, 0.12))
	_add_box("Power beacon", Vector3(0, 2.0, 8), Vector3(0.35, 2.4, 0.35), Color(0.1, 0.8, 1.0))

func _add_box(node_name: String, position: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _add_building(position: Vector3, size: Vector3, color: Color) -> void:
	_add_box("Building", position + Vector3(0, size.y / 2.0, 0), size, color)

func _spawn_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Kaveh"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.2, 14)
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	player.add_child(collision)
	var body_mesh := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.42
	mesh.height = 1.8
	body_mesh.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.55, 0.72)
	body_mesh.material_override = mat
	player.add_child(body_mesh)

	var pivot := Node3D.new()
	pivot.name = "CameraPivot"
	pivot.position = Vector3(0, 1.1, 0)
	player.add_child(pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 3.2, 7.5)
	camera.rotation_degrees = Vector3(-18, 180, 0)
	camera.current = true
	pivot.add_child(camera)
	add_child(player)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(340, 96)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "شهر خاموش | منطقه مرکزی"
	title.add_theme_font_size_override("font_size", 21)
	column.add_child(title)
	status_label = Label.new()
	status_label.text = "مأموریت: به ایستگاه برق نارنجی‌رنگ برو."
	column.add_child(status_label)

	var controls := HBoxContainer.new()
	controls.anchor_left = 0.0
	controls.anchor_top = 1.0
	controls.anchor_right = 1.0
	controls.anchor_bottom = 1.0
	controls.offset_left = 18
	controls.offset_top = -92
	controls.offset_right = -18
	controls.offset_bottom = -18
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	layer.add_child(controls)
	_add_touch_button(controls, "◀", "move_left")
	_add_touch_button(controls, "▲", "move_forward")
	_add_touch_button(controls, "▼", "move_back")
	_add_touch_button(controls, "▶", "move_right")
	_add_touch_button(controls, "پرش", "jump")
	var interact := Button.new()
	interact.text = "وصل برق"
	interact.custom_minimum_size = Vector2(110, 58)
	interact.pressed.connect(_restore_power)
	controls.add_child(interact)

func _add_touch_button(parent: HBoxContainer, caption: String, action_name: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(58, 58)
	button.button_down.connect(func(): Input.action_press(action_name))
	button.button_up.connect(func(): Input.action_release(action_name))
	parent.add_child(button)

func _restore_power() -> void:
	if power_restored:
		return
	if player.global_position.distance_to(Vector3(0, 0, 8)) > 5.0:
		status_label.text = "هنوز دوری! به ایستگاه نارنجی‌رنگ نزدیک شو."
		return
	power_restored = true
	status_label.text = "برق منطقه وصل شد! مأموریت اول کامل شد."
	var beacon := get_node_or_null("Power station/Power beacon")
	if beacon is MeshInstance3D:
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.1, 1.0, 0.45)
		material.emission_enabled = true
		material.emission = Color(0.05, 0.8, 0.3)
		beacon.material_override = material
