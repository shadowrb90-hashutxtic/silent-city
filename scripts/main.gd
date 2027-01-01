extends Node3D

const PLAYER_SCRIPT := preload("res://scripts/player.gd")

var player: CharacterBody3D
var status_label: Label
var stats_label: Label
var power_beacon: MeshInstance3D
var power_restored := false
var oracle_unlocked := false
var alpha_core_found := false
var nexus_shutdown := false
var alpha_beacon: MeshInstance3D
var nexus_beacon: MeshInstance3D
var oracle_beacon: MeshInstance3D
var budget := 12000000
var public_trust := 60
var vehicles: Array[Node3D] = []
var simulation_clock := 0.0
const SAVE_PATH := "user://silent_city_save.cfg"

func _ready() -> void:
	_setup_input()
	_build_environment()
	_spawn_player()
	_build_hud()
	_build_city_life()
	_load_game(false)

func _setup_input() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("sprint", KEY_SHIFT)
	_add_key_action("interact", KEY_E)
	_add_key_action("save_game", KEY_F5)
	_add_key_action("load_game", KEY_F9)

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
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.025, 0.055, 0.11)
	sky_material.sky_horizon_color = Color(0.18, 0.23, 0.3)
	sky_material.ground_bottom_color = Color(0.025, 0.03, 0.045)
	sky_material.ground_horizon_color = Color(0.12, 0.14, 0.18)
	environment.sky.sky_material = sky_material
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.16, 0.2, 0.3)
	environment.ambient_light_energy = 0.24
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.045, 0.065, 0.1)
	environment.fog_density = 0.018
	environment.glow_enabled = true
	environment.glow_intensity = 0.7
	environment.glow_strength = 0.85
	environment.glow_bloom = 0.12
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 0.91
	environment.adjustment_contrast = 1.2
	environment.adjustment_saturation = 0.78
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-32.0, -28.0, 0.0)
	sun.light_energy = 0.16
	sun.shadow_enabled = true
	add_child(sun)

	_add_box("Road", Vector3(0, -0.3, 0), Vector3(46, 0.5, 46), Color(0.055, 0.065, 0.08))
	_add_box("Central plaza", Vector3(0, 0.0, -5), Vector3(13, 0.12, 10), Color(0.19, 0.22, 0.26))
	_add_box("West sidewalk", Vector3(-7.2, 0.02, 0), Vector3(2.0, 0.18, 42), Color(0.28, 0.3, 0.32))
	_add_box("East sidewalk", Vector3(7.2, 0.02, 0), Vector3(2.0, 0.18, 42), Color(0.28, 0.3, 0.32))
	_add_road_markings()
	_add_building(Vector3(-13, 0, -12), Vector3(9, 15, 9), Color(0.075, 0.13, 0.2), 3, 3)
	_add_building(Vector3(13, 0, -13), Vector3(9, 19, 9), Color(0.1, 0.12, 0.18), 4, 3)
	_add_building(Vector3(-13, 0, 12), Vector3(9, 11, 9), Color(0.11, 0.15, 0.18), 2, 3)
	_add_building(Vector3(13, 0, 12), Vector3(9, 14, 9), Color(0.07, 0.17, 0.19), 3, 3)
	_add_building(Vector3(0, 0, -23), Vector3(12, 25, 7), Color(0.07, 0.1, 0.16), 5, 3)
	_add_street_lamp(Vector3(-5.7, 0, 5))
	_add_street_lamp(Vector3(5.7, 0, 5))
	_add_street_lamp(Vector3(-5.7, 0, -12))
	_add_street_lamp(Vector3(5.7, 0, -12))
	_add_tree(Vector3(-5.8, 0, -4))
	_add_tree(Vector3(5.8, 0, -4))
	_add_tree(Vector3(-5.8, 0, 14))
	_add_tree(Vector3(5.8, 0, 14))
	_add_power_station()
	_add_oracle_terminal()
	_add_alpha_archive()
	_add_nexus_terminal()
	_add_district_detail()

func _add_box(node_name: String, position: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return body

func _add_building(position: Vector3, size: Vector3, color: Color, floors: int, columns: int) -> void:
	var body := _add_box("Office Tower", position + Vector3(0, size.y / 2.0, 0), size, color)
	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = Color(0.12, 0.32, 0.42)
	window_material.emission_enabled = true
	window_material.emission = Color(0.025, 0.09, 0.13)
	window_material.roughness = 0.28
	for floor_index in range(floors):
		for column_index in range(columns):
			var window := MeshInstance3D.new()
			var pane := BoxMesh.new()
			pane.size = Vector3(1.05, 0.85, 0.08)
			window.mesh = pane
			window.material_override = window_material
			var x := -size.x * 0.34 + float(column_index) * (size.x * 0.34)
			var y: float = -size.y * 0.38 + float(floor_index) * (size.y * 0.76 / float(max(1, floors - 1)))
			window.position = Vector3(x, y, size.z * 0.505)
			body.add_child(window)

func _add_road_markings() -> void:
	for i in range(7):
		_add_box("Lane marking", Vector3(0, -0.025, -17.0 + float(i) * 5.0), Vector3(0.16, 0.025, 2.1), Color(0.65, 0.68, 0.7))

func _add_street_lamp(position: Vector3) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.07
	pole_mesh.bottom_radius = 0.1
	pole_mesh.height = 4.2
	pole.mesh = pole_mesh
	pole.position = position + Vector3(0, 2.1, 0)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.12, 0.15, 0.19)
	pole.material_override = metal
	add_child(pole)
	var lamp := OmniLight3D.new()
	lamp.position = position + Vector3(0, 4.1, 0)
	lamp.light_color = Color(0.35, 0.72, 1.0)
	lamp.light_energy = 0.0
	lamp.omni_range = 7.0
	lamp.set_meta("power_on_energy", 1.1)
	add_child(lamp)

func _add_tree(position: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.16
	trunk_mesh.bottom_radius = 0.22
	trunk_mesh.height = 1.8
	trunk.mesh = trunk_mesh
	trunk.position = position + Vector3(0, 0.9, 0)
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.19, 0.13, 0.09)
	trunk.material_override = bark
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.05
	crown_mesh.height = 1.8
	crown.mesh = crown_mesh
	crown.position = position + Vector3(0, 2.2, 0)
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.035, 0.16, 0.13)
	crown.material_override = leaves
	add_child(crown)

func _add_power_station() -> void:
	var station := _add_box("Power station", Vector3(0, 0.8, 8), Vector3(3.5, 1.6, 3.5), Color(0.32, 0.2, 0.12))
	var beacon_mesh := BoxMesh.new()
	beacon_mesh.size = Vector3(0.38, 2.5, 0.38)
	power_beacon = MeshInstance3D.new()
	power_beacon.name = "Power beacon"
	power_beacon.mesh = beacon_mesh
	power_beacon.position = Vector3(0, 2.05, 8)
	var beacon_material := StandardMaterial3D.new()
	beacon_material.albedo_color = Color(1.0, 0.38, 0.06)
	beacon_material.emission_enabled = true
	beacon_material.emission = Color(0.8, 0.12, 0.015)
	power_beacon.material_override = beacon_material
	add_child(power_beacon)
	var sign_label := Label3D.new()
	sign_label.text = "POWER / B-7"
	sign_label.position = Vector3(0, 3.7, 8)
	sign_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign_label.font_size = 42
	sign_label.modulate = Color(1.0, 0.62, 0.25)
	add_child(sign_label)


func _add_oracle_terminal() -> void:
	var terminal := _add_box("ORACLE terminal", Vector3(0, 1.0, -6.5), Vector3(1.8, 2.0, 1.1), Color(0.045, 0.09, 0.15))
	var screen := BoxMesh.new()
	screen.size = Vector3(1.35, 0.85, 0.06)
	oracle_beacon = MeshInstance3D.new()
	oracle_beacon.name = "ORACLE screen"
	oracle_beacon.mesh = screen
	oracle_beacon.position = Vector3(0, 1.15, -5.91)
	var screen_material := StandardMaterial3D.new()
	screen_material.albedo_color = Color(0.02, 0.48, 0.7)
	screen_material.emission_enabled = true
	screen_material.emission = Color(0.01, 0.22, 0.42)
	oracle_beacon.material_override = screen_material
	add_child(oracle_beacon)
	var terminal_label := Label3D.new()
	terminal_label.text = "ORACLE // ACCESS"
	terminal_label.position = Vector3(0, 2.55, -5.8)
	terminal_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	terminal_label.font_size = 34
	terminal_label.modulate = Color(0.25, 0.8, 1.0)
	add_child(terminal_label)

func _add_alpha_archive() -> void:
	_add_box("ALPHA archive", Vector3(0, 1.2, -19.0), Vector3(2.8, 2.4, 1.5), Color(0.055, 0.065, 0.1))
	var core_mesh := SphereMesh.new()
	core_mesh.radius = 0.48
	core_mesh.height = 0.96
	alpha_beacon = MeshInstance3D.new()
	alpha_beacon.name = "ALPHA core"
	alpha_beacon.mesh = core_mesh
	alpha_beacon.position = Vector3(0, 1.5, -18.1)
	var core_material := StandardMaterial3D.new()
	core_material.albedo_color = Color(0.45, 0.08, 0.75)
	core_material.emission_enabled = true
	core_material.emission = Color(0.28, 0.025, 0.65)
	alpha_beacon.material_override = core_material
	add_child(alpha_beacon)
	var archive_label := Label3D.new()
	archive_label.text = "ALPHA CORE // RESTRICTED"
	archive_label.position = Vector3(0, 3.0, -18.0)
	archive_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	archive_label.font_size = 30
	archive_label.modulate = Color(0.72, 0.42, 1.0)
	add_child(archive_label)


func _add_nexus_terminal() -> void:
	_add_box("NEXUS uplink", Vector3(4.0, 1.1, -19.0), Vector3(2.0, 2.2, 1.5), Color(0.08, 0.035, 0.12))
	var uplink_mesh := BoxMesh.new()
	uplink_mesh.size = Vector3(1.25, 1.0, 0.08)
	nexus_beacon = MeshInstance3D.new()
	nexus_beacon.name = "NEXUS uplink screen"
	nexus_beacon.mesh = uplink_mesh
	nexus_beacon.position = Vector3(4.0, 1.35, -18.2)
	var uplink_material := StandardMaterial3D.new()
	uplink_material.albedo_color = Color(0.45, 0.08, 0.12)
	uplink_material.emission_enabled = true
	uplink_material.emission = Color(0.45, 0.025, 0.06)
	nexus_beacon.material_override = uplink_material
	add_child(nexus_beacon)
	var uplink_label := Label3D.new()
	uplink_label.text = "NEXUS // UPLINK"
	uplink_label.position = Vector3(4.0, 2.8, -18.1)
	uplink_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	uplink_label.font_size = 30
	uplink_label.modulate = Color(1.0, 0.3, 0.42)
	add_child(uplink_label)


func _add_visual_overhaul() -> void:
	# A layered skyline gives the small playable district a stronger sense of scale.
	_add_building(Vector3(-23.0, 0.0, -4.0), Vector3(7.0, 31.0, 8.0), Color(0.045, 0.075, 0.12), 6, 3)
	_add_building(Vector3(23.0, 0.0, -5.0), Vector3(7.0, 27.0, 8.0), Color(0.055, 0.085, 0.13), 5, 3)
	_add_building(Vector3(-22.0, 0.0, 17.0), Vector3(8.0, 18.0, 7.0), Color(0.07, 0.09, 0.14), 4, 3)
	_add_building(Vector3(22.0, 0.0, 17.0), Vector3(8.0, 21.0, 7.0), Color(0.055, 0.1, 0.13), 4, 3)
	var cyan := _make_emission_material(Color(0.02, 0.65, 0.9), Color(0.02, 0.45, 0.85))
	var violet := _make_emission_material(Color(0.42, 0.08, 0.75), Color(0.28, 0.025, 0.6))
	var amber := _make_emission_material(Color(0.95, 0.34, 0.07), Color(0.75, 0.12, 0.015))
	_add_neon_strip(Vector3(-13.0, 7.5, -7.42), Vector3(7.8, 0.12, 0.12), cyan)
	_add_neon_strip(Vector3(13.0, 9.5, -8.42), Vector3(7.8, 0.12, 0.12), violet)
	_add_neon_strip(Vector3(-13.0, 5.5, 16.58), Vector3(7.8, 0.1, 0.1), amber)
	_add_neon_strip(Vector3(13.0, 7.0, 16.58), Vector3(7.8, 0.1, 0.1), cyan)
	_add_neon_strip(Vector3(0.0, 0.12, -5.0), Vector3(10.5, 0.035, 0.035), cyan)
	_add_neon_strip(Vector3(0.0, 0.12, -9.8), Vector3(10.5, 0.035, 0.035), violet)
	_add_hologram_ring(Vector3(0.0, 0.18, -5.0), 4.1, cyan)
	_add_hologram_ring(Vector3(0.0, 0.2, -5.0), 2.9, violet)
	_add_hologram_ring(Vector3(0.0, 0.24, -5.0), 1.7, cyan)
	_add_city_sign(Vector3(-13.0, 13.0, -7.25), "NOVA DISTRICT", cyan)
	_add_city_sign(Vector3(13.0, 16.0, -8.25), "ATLAS SYSTEMS", violet)
	_add_city_sign(Vector3(0.0, 5.0, -18.0), "SECTOR B-7", amber)
	for i in range(5):
		var bollard_x := -4.8 + float(i) * 2.4
		_add_neon_strip(Vector3(bollard_x, 0.48, 1.8), Vector3(0.08, 0.72, 0.08), cyan)
	var accent_light := OmniLight3D.new()
	accent_light.position = Vector3(0.0, 3.2, -5.0)
	accent_light.light_color = Color(0.05, 0.45, 1.0)
	accent_light.light_energy = 0.48
	accent_light.omni_range = 12.0
	add_child(accent_light)

func _make_emission_material(base_color: Color, glow_color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = base_color
	material.emission_enabled = true
	material.emission = glow_color
	material.emission_energy_multiplier = 1.25
	material.roughness = 0.38
	return material

func _add_neon_strip(position: Vector3, size: Vector3, material: StandardMaterial3D) -> void:
	var strip := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	strip.mesh = mesh
	strip.position = position
	strip.material_override = material
	add_child(strip)

func _add_hologram_ring(position: Vector3, radius: float, material: StandardMaterial3D) -> void:
	var ring := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - 0.035
	mesh.outer_radius = radius + 0.035
	mesh.rings = 48
	mesh.ring_segments = 12
	ring.mesh = mesh
	ring.position = position
	ring.material_override = material
	add_child(ring)

func _add_city_sign(position: Vector3, caption: String, material: StandardMaterial3D) -> void:
	var sign := Label3D.new()
	sign.text = caption
	sign.position = position
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.font_size = 42
	sign.outline_size = 8
	sign.modulate = material.albedo_color
	sign.pixel_size = 0.008
	add_child(sign)


func _spawn_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Kaveh"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.2, 17)
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	player.add_child(collision)
	_add_character_model()
	var pivot := Node3D.new()
	pivot.name = "CameraPivot"
	pivot.position = Vector3(0, 1.0, 0)
	player.add_child(pivot)
	var camera := Camera3D.new()
	camera.name = "Camera"
	camera.position = Vector3(0, 2.7, 7.2)
	camera.rotation_degrees = Vector3(-14, 0, 0)
	camera.current = true
	camera.fov = 72.0
	pivot.add_child(camera)
	add_child(player)


func _add_character_model() -> void:
	var jacket := StandardMaterial3D.new()
	jacket.albedo_color = Color(0.035, 0.22, 0.32)
	jacket.metallic = 0.18
	jacket.roughness = 0.48
	var dark_fabric := StandardMaterial3D.new()
	dark_fabric.albedo_color = Color(0.035, 0.045, 0.06)
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.55, 0.34, 0.23)
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.29
	torso_mesh.height = 1.05
	torso.mesh = torso_mesh
	torso.position = Vector3(0, 0.12, 0)
	torso.material_override = jacket
	player.add_child(torso)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head.mesh = head_mesh
	head.position = Vector3(0, 0.91, 0)
	head.material_override = skin
	player.add_child(head)
	for side in [-1.0, 1.0]:
		var arm := MeshInstance3D.new()
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.13
		arm_mesh.height = 0.78
		arm.mesh = arm_mesh
		arm.position = Vector3(side * 0.39, 0.16, 0)
		arm.rotation.z = deg_to_rad(90.0)
		arm.material_override = jacket
		player.add_child(arm)
		var leg := MeshInstance3D.new()
		var leg_mesh := CapsuleMesh.new()
		leg_mesh.radius = 0.145
		leg_mesh.height = 0.72
		leg.mesh = leg_mesh
		leg.position = Vector3(side * 0.17, -0.57, 0)
		leg.material_override = dark_fabric
		player.add_child(leg)
	var backpack := MeshInstance3D.new()
	var pack_mesh := BoxMesh.new()
	pack_mesh.size = Vector3(0.48, 0.55, 0.2)
	backpack.mesh = pack_mesh
	backpack.position = Vector3(0, 0.22, 0.27)
	backpack.material_override = dark_fabric
	player.add_child(backpack)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(350, 100)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "شهر خاموش  |  منطقه مرکزی"
	title.add_theme_font_size_override("font_size", 21)
	column.add_child(title)
	status_label = Label.new()
	status_label.text = "مأموریت ۰۱: برق ایستگاه B-7 را وصل کن."
	column.add_child(status_label)
	stats_label = Label.new()
	column.add_child(stats_label)
	_refresh_city_stats()
	var controls := GridContainer.new()
	controls.columns = 4
	controls.anchor_top = 1.0
	controls.anchor_right = 1.0
	controls.anchor_bottom = 1.0
	controls.offset_left = 12
	controls.offset_top = -116
	controls.offset_right = -12
	controls.offset_bottom = -12
	controls.add_theme_constant_override("h_separation", 6)
	controls.add_theme_constant_override("v_separation", 5)
	layer.add_child(controls)
	_add_touch_button(controls, "◀", "move_left")
	_add_touch_button(controls, "▲", "move_forward")
	_add_touch_button(controls, "▼", "move_back")
	_add_touch_button(controls, "▶", "move_right")
	_add_touch_button(controls, "پرش", "jump")
	_add_touch_button(controls, "دویدن", "sprint")
	var interact := Button.new()
	interact.text = "تعامل"
	interact.custom_minimum_size = Vector2(92, 48)
	interact.pressed.connect(_interact)
	controls.add_child(interact)

func _add_touch_button(parent: Container, caption: String, action_name: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(48, 48)
	button.button_down.connect(func(): Input.action_press(action_name))
	button.button_up.connect(func(): Input.action_release(action_name))
	parent.add_child(button)


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		_interact()
	simulation_clock += delta
	for index in range(vehicles.size()):
		var vehicle := vehicles[index]
		if not is_instance_valid(vehicle):
			continue
		vehicle.position.z += delta * (2.2 + float(index) * 0.35)
		if vehicle.position.z > 23.0:
			vehicle.position.z = -23.0

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("save_game"):
		_save_game()
	elif event.is_action_pressed("load_game"):
		_load_game(true)

func _build_city_life() -> void:
	_add_car(Vector3(-3.2, 0.25, -18.0), Color(0.12, 0.34, 0.52))
	_add_car(Vector3(3.2, 0.25, -7.0), Color(0.48, 0.16, 0.12))
	_add_car(Vector3(-3.2, 0.25, 8.0), Color(0.22, 0.3, 0.22))
	_add_citizen(Vector3(-5.7, 0.95, -1.0), Color(0.52, 0.32, 0.2))
	_add_citizen(Vector3(5.7, 0.95, 11.0), Color(0.28, 0.42, 0.58))
	_add_citizen(Vector3(-5.7, 0.95, 17.0), Color(0.48, 0.42, 0.24))

func _add_car(position: Vector3, paint: Color) -> void:
	var car := Node3D.new()
	car.position = position
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.65, 0.62, 3.0)
	body.mesh = body_mesh
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = paint
	body_material.metallic = 0.42
	body_material.roughness = 0.34
	body.material_override = body_material
	car.add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.35, 0.52, 1.45)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 0.53, -0.12)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.025, 0.09, 0.13)
	glass.metallic = 0.25
	cabin.material_override = glass
	car.add_child(cabin)
	for side in [-1.0, 1.0]:
		for axle in [-1.0, 1.0]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.29
			wheel_mesh.bottom_radius = 0.29
			wheel_mesh.height = 0.18
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90.0
			wheel.position = Vector3(side * 0.82, -0.13, axle * 0.95)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.012, 0.015, 0.02)
			wheel.material_override = rubber
			car.add_child(wheel)
	add_child(car)
	vehicles.append(car)

func _add_citizen(position: Vector3, clothing_color: Color) -> void:
	var citizen := Node3D.new()
	citizen.position = position
	var outfit := StandardMaterial3D.new()
	outfit.albedo_color = clothing_color
	var skin_material := StandardMaterial3D.new()
	skin_material.albedo_color = Color(0.48, 0.29, 0.2)
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.24
	torso_mesh.height = 0.9
	torso.mesh = torso_mesh
	torso.material_override = outfit
	citizen.add_child(torso)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.18
	head_mesh.height = 0.36
	head.mesh = head_mesh
	head.position.y = 0.58
	head.material_override = skin_material
	citizen.add_child(head)
	add_child(citizen)

func _refresh_city_stats() -> void:
	if stats_label != null:
		stats_label.text = "بودجه: %s  |  اعتماد مردم: %d%%" % [str(budget), public_trust]

func _apply_city_state_visuals() -> void:
	if power_restored:
		for child in get_children():
			if child is OmniLight3D:
				child.light_energy = float(child.get_meta("power_on_energy", 0.0))
		if is_instance_valid(power_beacon):
			var active_material := StandardMaterial3D.new()
			active_material.albedo_color = Color(0.1, 1.0, 0.45)
			active_material.emission_enabled = true
			active_material.emission = Color(0.05, 0.8, 0.3)
			power_beacon.material_override = active_material
	if nexus_shutdown and is_instance_valid(nexus_beacon):
		var nexus_active := StandardMaterial3D.new()
		nexus_active.albedo_color = Color(0.1, 0.95, 0.5)
		nexus_active.emission_enabled = true
		nexus_active.emission = Color(0.04, 0.8, 0.28)
		nexus_beacon.material_override = nexus_active
	if alpha_core_found and is_instance_valid(alpha_beacon):
		var alpha_active := StandardMaterial3D.new()
		alpha_active.albedo_color = Color(0.7, 0.2, 1.0)
		alpha_active.emission_enabled = true
		alpha_active.emission = Color(0.45, 0.05, 0.9)
		alpha_beacon.material_override = alpha_active
	if oracle_unlocked and is_instance_valid(oracle_beacon):
		var revealed := StandardMaterial3D.new()
		revealed.albedo_color = Color(0.1, 0.95, 1.0)
		revealed.emission_enabled = true
		revealed.emission = Color(0.05, 0.65, 0.9)
		oracle_beacon.material_override = revealed

func _save_game() -> void:
	var save := ConfigFile.new()
	save.set_value("city", "power_restored", power_restored)
	save.set_value("city", "oracle_unlocked", oracle_unlocked)
	save.set_value("city", "alpha_core_found", alpha_core_found)
	save.set_value("city", "nexus_shutdown", nexus_shutdown)
	save.set_value("city", "budget", budget)
	save.set_value("city", "public_trust", public_trust)
	save.set_value("player", "position", player.global_position)
	var error := save.save(SAVE_PATH)
	if error == OK:
		status_label.text = "پیشرفت بازی ذخیره شد. (F5)"
	else:
		status_label.text = "ذخیره‌سازی انجام نشد؛ دوباره تلاش کن."

func _load_game(show_message: bool) -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) != OK:
		if show_message:
			status_label.text = "فایل ذخیره قابل خواندن نیست."
		return
	power_restored = bool(save.get_value("city", "power_restored", false))
	oracle_unlocked = bool(save.get_value("city", "oracle_unlocked", false))
	alpha_core_found = bool(save.get_value("city", "alpha_core_found", false))
	nexus_shutdown = bool(save.get_value("city", "nexus_shutdown", false))
	budget = int(save.get_value("city", "budget", 12000000))
	public_trust = clampi(int(save.get_value("city", "public_trust", 60)), 0, 100)
	budget = maxi(budget, 0)
	if is_instance_valid(player):
		var saved_position: Variant = save.get_value("player", "position", Vector3(0, 1.2, 17))
		if saved_position is Vector3 and absf(saved_position.x) <= 100.0 and absf(saved_position.z) <= 100.0 and saved_position.y >= -5.0 and saved_position.y <= 50.0:
			player.global_position = saved_position
		else:
			player.global_position = Vector3(0, 1.2, 17)
	_apply_city_state_visuals()
	_refresh_city_stats()
	_refresh_mission_status()
	if show_message:
		status_label.text = "ذخیرهٔ قبلی بارگذاری شد. (F9)"

func _refresh_mission_status() -> void:
	if nexus_shutdown:
		status_label.text = "پایان فصل اول: شهر دوباره به شبکهٔ امن متصل شد."
	elif not power_restored:
		status_label.text = "مأموریت ۰۱: برق ایستگاه B-7 را وصل کن."
	elif not oracle_unlocked:
		status_label.text = "مأموریت ۰۲: پایانهٔ ORACLE را فعال کن."
	elif not alpha_core_found:
		status_label.text = "مأموریت ۰۳: آرشیو ALPHA را بررسی کن."
	else:
		status_label.text = "مأموریت ۰۴: ارتباط NEXUS را در پایگاه کناری قطع کن."

func _interact() -> void:
	if not power_restored:
		if player.global_position.distance_to(Vector3(0, 0, 8)) > 5.0:
			status_label.text = "هدف: به ایستگاه برق B-7 نزدیک شو."
			return
		power_restored = true
		budget -= 250000
		_refresh_city_stats()
		status_label.text = "برق وصل شد. حالا به پایانه ORACLE در میدان مرکزی برو."
		_apply_city_state_visuals()
		return
	if not oracle_unlocked:
		if player.global_position.distance_to(Vector3(0, 0, -6.5)) > 4.5:
			status_label.text = "هدف: به پایانهٔ آبی ORACLE در میدان نزدیک شو."
			return
		oracle_unlocked = true
		public_trust += 5
		_refresh_city_stats()
		status_label.text = "ORACLE هشدار پروژه ALPHA را نشان داد. آرشیو برج مرکزی را بررسی کن."
		_apply_city_state_visuals()
		return
	if not alpha_core_found:
		if player.global_position.distance_to(Vector3(0, 0, -19.0)) > 5.0:
			status_label.text = "هدف: به آرشیو بنفش ALPHA در پای برج مرکزی برو."
			return
		alpha_core_found = true
		budget -= 500000
		public_trust += 10
		_refresh_city_stats()
		status_label.text = "هسته ALPHA پیدا شد: فرمان خاموشی از شبکه NEXUS آمده است."
		_apply_city_state_visuals()
		return
	if player.global_position.distance_to(Vector3(4.0, 0.0, -19.0)) > 4.5:
		status_label.text = "هدف: به پایانهٔ قرمز NEXUS در کنار آرشیو برو."
		return
	nexus_shutdown = true
	public_trust = mini(public_trust + 15, 100)
	budget += 1000000
	_refresh_city_stats()
	_apply_city_state_visuals()
	status_label.text = "فصل اول تمام شد: ارتباط NEXUS قطع شد و شبکهٔ شهر ایمن شد. (F5 برای ذخیره)"

func _add_district_detail() -> void:
	# Architectural depth: podiums, roof machinery, facade ribs and street furniture.
	var concrete := _make_surface_material(Color(0.075, 0.09, 0.115), 0.92)
	var steel := _make_surface_material(Color(0.035, 0.045, 0.06), 0.62, 0.55)
	var glass := _make_surface_material(Color(0.025, 0.055, 0.075), 0.18, 0.72)
	var warm_window := _make_emission_material(Color(0.28, 0.19, 0.095), Color(0.12, 0.055, 0.012))
	var dim_window := _make_emission_material(Color(0.035, 0.075, 0.095), Color(0.008, 0.025, 0.04))
	# Building podiums and facade fins break up the primitive tower silhouettes.
	for x in [-13.0, 13.0, -23.0, 23.0]:
		for z in [-12.0, 12.0, -4.0, 17.0]:
			var fin := MeshInstance3D.new()
			var fin_mesh := BoxMesh.new()
			fin_mesh.size = Vector3(0.22, 9.0, 0.28)
			fin.mesh = fin_mesh
			fin.position = Vector3(x - 3.9, 5.0, z + 4.58)
			fin.material_override = steel
			add_child(fin)
	# Rooftop HVAC units and service structures.
	for roof in [Vector3(-13.0, 15.0, -12.0), Vector3(13.0, 19.0, -13.0), Vector3(-13.0, 11.0, 12.0), Vector3(13.0, 14.0, 12.0), Vector3(0.0, 25.0, -23.0)]:
		_add_box("Rooftop machinery", roof + Vector3(0.0, 0.65, 0.0), Vector3(2.2, 1.3, 1.8), concrete)
		_add_box("Vent housing", roof + Vector3(0.0, 1.42, 0.0), Vector3(1.25, 0.22, 1.15), steel)
	# Raised curbs and drains give the streets a more finished scale.
	for side in [-1.0, 1.0]:
		_add_box("Raised curb", Vector3(side * 6.05, 0.12, 0.0), Vector3(0.22, 0.24, 43.0), concrete)
		for i in range(8):
			_add_box("Drain grate", Vector3(side * 5.88, 0.245, -18.0 + float(i) * 5.0), Vector3(0.34, 0.025, 0.72), steel)
	# Subtle warm pools of light, not saturated neon.
	for lamp_pos in [Vector3(-5.7, 0.0, 5.0), Vector3(5.7, 0.0, 5.0), Vector3(-5.7, 0.0, -12.0), Vector3(5.7, 0.0, -12.0)]:
		var glow := OmniLight3D.new()
		glow.position = lamp_pos + Vector3(0.0, 3.7, 0.0)
		glow.light_color = Color(0.72, 0.62, 0.43)
		glow.light_energy = 0.42
		glow.omni_range = 8.5
		glow.shadow_enabled = false
		add_child(glow)
	# Utility cabinets, bollards and traffic-control details.
	for p in [Vector3(-5.1, 0.0, -2.0), Vector3(5.1, 0.0, -2.0), Vector3(-5.1, 0.0, 13.0), Vector3(5.1, 0.0, 13.0)]:
		_add_box("Street utility cabinet", p + Vector3(0.0, 0.72, 0.0), Vector3(0.72, 1.44, 0.62), steel)
		_add_box("Cabinet label", p + Vector3(0.0, 0.95, 0.326), Vector3(0.38, 0.18, 0.018), dim_window)
	for i in range(6):
		var bx := -4.6 + float(i) * 1.84
		var bollard := MeshInstance3D.new()
		var bollard_mesh := CylinderMesh.new()
		bollard_mesh.top_radius = 0.09
		bollard_mesh.bottom_radius = 0.13
		bollard_mesh.height = 0.82
		bollard.mesh = bollard_mesh
		bollard.position = Vector3(bx, 0.41, 2.2)
		bollard.material_override = steel
		add_child(bollard)
	# A restrained pattern of occupied windows adds life to the skyline.
	for building in get_children():
		if building is StaticBody3D and building.name == "Office Tower":
			var tower := building as StaticBody3D
			for floor_index in range(5):
				for column_index in range(3):
					if (floor_index * 3 + column_index) % 3 == 0:
						var pane := MeshInstance3D.new()
						var pane_mesh := BoxMesh.new()
						pane_mesh.size = Vector3(0.34, 0.48, 0.035)
						pane.mesh = pane_mesh
						pane.position = Vector3(-3.0 + float(column_index) * 2.8, 2.0 + float(floor_index) * 2.15, 4.62)
						pane.material_override = warm_window if (floor_index + column_index) % 2 == 0 else dim_window
						tower.add_child(pane)

func _make_surface_material(color: Color, roughness_value: float, metallic_value: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_value
	material.metallic = metallic_value
	return material

