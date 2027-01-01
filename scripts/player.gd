extends CharacterBody3D

@export var move_speed: float = 5.0
@export var sprint_multiplier: float = 1.65
@export var acceleration: float = 18.0
@export var gravity: float = 18.0
@export var jump_velocity: float = 5.5
@export var look_sensitivity: float = 0.004

var camera_pivot: Node3D
var follow_camera: Camera3D

func _ready() -> void:
	camera_pivot = get_node_or_null("CameraPivot")
	if camera_pivot != null:
		follow_camera = camera_pivot.get_node_or_null("Camera") as Camera3D

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3.ZERO
	if camera_pivot != null:
		direction = camera_pivot.global_basis.x * input_dir.x + (-camera_pivot.global_basis.z) * -input_dir.y
	else:
		direction = Vector3(input_dir.x, 0.0, -input_dir.y)
	direction.y = 0.0
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	var current_speed := move_speed
	if Input.is_action_pressed("sprint"):
		current_speed *= sprint_multiplier
	var target_velocity := direction * current_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	if direction.length_squared() > 0.01:
		var target_angle := atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, 10.0 * delta)
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		var screen_width := get_viewport().get_visible_rect().size.x
		if event.position.x > screen_width * 0.42:
			_rotate_camera(event.relative)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_rotate_camera(event.relative)

func _rotate_camera(relative_motion: Vector2) -> void:
	if camera_pivot == null or follow_camera == null:
		return
	camera_pivot.rotate_y(-relative_motion.x * look_sensitivity)
	follow_camera.rotation.x = clampf(
		follow_camera.rotation.x - relative_motion.y * look_sensitivity,
		deg_to_rad(-35.0),
		deg_to_rad(12.0)
	)
