extends CharacterBody3D

const MOVE_SPEED_SLIME := 6.2
const MOVE_SPEED_HUMAN := 7.0
const TURN_SPEED := 11.0
const CAMERA_DISTANCE := 8.0
const CAMERA_HEIGHT := 3.4

var gravity: float = 9.8
var camera_pivot: Node3D
var camera: Camera3D
var visual: Node3D
var touch_controls
var is_human_form := false
var essence := 0
var level := 1
var health := 100.0
var max_health := 100.0
var skill_cooldown := 0.0
var jump_requested := false

func _ready() -> void:
	add_to_group("player")
	_setup_input()
	_create_visual()
	_create_camera()
	touch_controls = get_node_or_null("/root/Main/TouchControls")
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _setup_input() -> void:
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_left", KEY_LEFT)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_right", KEY_RIGHT)
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_forward", KEY_UP)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_back", KEY_DOWN)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("skill", KEY_F)
	_add_key_action("transform", KEY_Q)

func _add_key_action(action_name: String, key_code: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var key_event := InputEventKey.new()
	key_event.physical_keycode = key_code
	InputMap.action_add_event(action_name, key_event)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative)
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_camera(delta_pixels: Vector2) -> void:
	rotate_y(-delta_pixels.x * 0.003)
	camera_pivot.rotate_x(-delta_pixels.y * 0.003)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, -0.65, 0.5)

func _physics_process(delta: float) -> void:
	skill_cooldown = maxf(0.0, skill_cooldown - delta)
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if touch_controls != null:
		if touch_controls.move_vector.length() > 0.05:
			input_vector = touch_controls.move_vector
		if touch_controls.camera_delta.length() > 0.0:
			_rotate_camera(touch_controls.camera_delta)
			touch_controls.camera_delta = Vector2.ZERO
		if touch_controls.jump_pressed:
			jump_requested = true
			touch_controls.jump_pressed = false
		if touch_controls.skill_pressed:
			_use_skill()
			touch_controls.skill_pressed = false
		if touch_controls.transform_pressed:
			_toggle_form()
			touch_controls.transform_pressed = false

	if Input.is_action_just_pressed("jump"):
		jump_requested = true
	if Input.is_action_just_pressed("skill"):
		_use_skill()
	if Input.is_action_just_pressed("transform"):
		_toggle_form()

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif jump_requested:
		velocity.y = 6.2 if is_human_form else 7.0
	jump_requested = false

	var direction := (global_transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	var move_speed := MOVE_SPEED_HUMAN if is_human_form else MOVE_SPEED_SLIME
	if direction.length() > 0.01:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(direction.x, direction.z), TURN_SPEED * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
	move_and_slide()

func _create_visual() -> void:
	visual = Node3D.new()
	visual.name = "PlayerVisual"
	add_child(visual)
	_build_form_mesh()

	var collision := CollisionShape3D.new()
	collision.name = "BodyCollision"
	var shape := CapsuleShape3D.new()
	shape.radius = 0.48
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

func _build_form_mesh() -> void:
	for child in visual.get_children():
		child.queue_free()
	if is_human_form:
		var body := MeshInstance3D.new()
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.42
		capsule.height = 1.8
		body.mesh = capsule
		body.position.y = 0.9
		body.material_override = _mat(Color(0.10, 0.12, 0.20))
		visual.add_child(body)
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.38
		head_mesh.height = 0.76
		head.mesh = head_mesh
		head.position = Vector3(0.0, 1.95, 0.0)
		head.material_override = _mat(Color(0.70, 0.82, 0.92))
		visual.add_child(head)
		var hair := MeshInstance3D.new()
		var hair_mesh := SphereMesh.new()
		hair_mesh.radius = 0.42
		hair_mesh.height = 0.42
		hair.mesh = hair_mesh
		hair.position = Vector3(0.0, 2.20, -0.04)
		hair.material_override = _mat(Color(0.18, 0.29, 0.48))
		visual.add_child(hair)
		var aura := MeshInstance3D.new()
		var aura_mesh := SphereMesh.new()
		aura_mesh.radius = 0.72
		aura_mesh.height = 2.5
		aura.mesh = aura_mesh
		aura.position.y = 1.1
		aura.material_override = _mat(Color(0.10, 0.55, 1.0, 0.18), true)
		visual.add_child(aura)
	else:
		var slime := MeshInstance3D.new()
		var slime_mesh := SphereMesh.new()
		slime_mesh.radius = 0.72
		slime_mesh.height = 1.35
		slime.mesh = slime_mesh
		slime.position.y = 0.68
		slime.scale = Vector3(1.0, 0.88, 1.0)
		slime.material_override = _mat(Color(0.12, 0.72, 0.96))
		visual.add_child(slime)
		var eye_left := _make_eye(Vector3(-0.23, 0.83, -0.57))
		var eye_right := _make_eye(Vector3(0.23, 0.83, -0.57))
		visual.add_child(eye_left)
		visual.add_child(eye_right)

func _make_eye(at: Vector3) -> MeshInstance3D:
	var eye := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.09
	mesh.height = 0.18
	eye.mesh = mesh
	eye.position = at
	eye.material_override = _mat(Color(0.025, 0.08, 0.16))
	return eye

func _mat(tint: Color, transparent := false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.35
	if transparent:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material

func _create_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0.0, CAMERA_HEIGHT, 0.0)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0.0, 0.0, CAMERA_DISTANCE)
	camera.rotation_degrees.x = -14.0
	camera.current = true
	camera_pivot.add_child(camera)

func _toggle_form() -> void:
	is_human_form = not is_human_form
	_build_form_mesh()
	var collision := get_node_or_null("BodyCollision") as CollisionShape3D
	if collision != null:
		var shape := CapsuleShape3D.new()
		shape.radius = 0.42 if is_human_form else 0.55
		shape.height = 1.8 if is_human_form else 1.3
		collision.shape = shape
		collision.position.y = 0.9 if is_human_form else 0.65
	_update_hud()

func _use_skill() -> void:
	if skill_cooldown > 0.0:
		return
	skill_cooldown = 1.1
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and global_position.distance_to(enemy.global_position) < 8.0:
			enemy.take_damage(25 if is_human_form else 18)
	_update_hud()

func gain_essence(amount: int) -> void:
	essence += amount
	if essence >= level * 3:
		essence -= level * 3
		level += 1
		max_health += 10.0
		health = max_health
	_update_hud()

func _update_hud() -> void:
	var main := get_node_or_null("/root/Main")
	if main != null and main.has_method("update_status"):
		main.call("update_status", "HUMAN" if is_human_form else "SLIME", level, essence, health, max_health)
