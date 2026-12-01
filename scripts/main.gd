extends Node3D

const PLAYER_SCRIPT := preload("res://scripts/player.gd")
const TOUCH_SCRIPT := preload("res://scripts/touch_controls.gd")
const ENEMY_SCRIPT := preload("res://scripts/enemy.gd")
const ESSENCE_SCRIPT := preload("res://scripts/essence.gd")

var status_label: Label

func _ready() -> void:
	_create_environment()
	_create_island()
	_create_player()
	_create_enemies()
	_create_essence()
	_create_hud()

func _create_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.48, 0.62, 0.72)
	environment.fog_density = 0.0012
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)

func _create_island() -> void:
	_add_box("Island ground", Vector3(0.0, -1.0, 0.0), Vector3(100.0, 2.0, 100.0), Color(0.16, 0.31, 0.19))
	_add_box("Golden beach", Vector3(0.0, -0.15, 39.0), Vector3(100.0, 0.5, 16.0), Color(0.78, 0.68, 0.46))
	_add_box("Ocean", Vector3(0.0, -2.5, 0.0), Vector3(260.0, 1.0, 260.0), Color(0.025, 0.20, 0.36))

	for i in range(15):
		var x := -38.0 + float((i * 13) % 76)
		var z := -32.0 + float((i * 19) % 62)
		if Vector2(x, z).length() < 12.0:
			z -= 17.0
		_create_tree(Vector3(x, 0.0, z), 0.8 + float(i % 4) * 0.12)

	for i in range(10):
		var rock := MeshInstance3D.new()
		var rock_mesh := SphereMesh.new()
		rock_mesh.radius = 1.0
		rock_mesh.height = 1.3
		rock.mesh = rock_mesh
		rock.position = Vector3(-42.0 + float(i) * 9.0, -0.1, 22.0 + float(i % 2) * 3.0)
		rock.scale = Vector3(1.4, 0.8, 1.1)
		rock.material_override = _material(Color(0.31, 0.36, 0.38))
		add_child(rock)

	_add_box("Ancient awakening dais", Vector3(0.0, 0.05, -12.0), Vector3(12.0, 0.5, 12.0), Color(0.30, 0.34, 0.42))
	_add_box("Ruined pillar left", Vector3(-5.0, 1.6, -12.0), Vector3(1.0, 3.2, 1.0), Color(0.39, 0.42, 0.48))
	_add_box("Ruined pillar right", Vector3(5.0, 1.6, -12.0), Vector3(1.0, 3.2, 1.0), Color(0.39, 0.42, 0.48))

func _create_tree(at: Vector3, size: float) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.20
	trunk_mesh.bottom_radius = 0.32
	trunk_mesh.height = 2.8
	trunk.mesh = trunk_mesh
	trunk.position = at + Vector3(0.0, 1.4 * size, 0.0)
	trunk.scale = Vector3.ONE * size
	trunk.material_override = _material(Color(0.25, 0.14, 0.08))
	add_child(trunk)

	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.8
	crown_mesh.height = 3.2
	crown.mesh = crown_mesh
	crown.position = at + Vector3(0.0, 3.4 * size, 0.0)
	crown.scale = Vector3(1.0, 1.2, 1.0) * size
	crown.material_override = _material(Color(0.07, 0.25, 0.16))
	add_child(crown)

func _add_box(label: String, at: Vector3, dimensions: Vector3, tint: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = at
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(tint)
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _material(tint: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.82
	return material

func _create_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0.0, 1.5, 8.0)
	add_child(player)

func _create_enemies() -> void:
	for i in range(3):
		var enemy := Node3D.new()
		enemy.name = "Wild Slime %d" % (i + 1)
		enemy.set_script(ENEMY_SCRIPT)
		enemy.position = Vector3(-12.0 + float(i) * 12.0, 0.0, -22.0 - float(i % 2) * 5.0)
		add_child(enemy)

func _create_essence() -> void:
	for i in range(8):
		var orb := Area3D.new()
		orb.name = "EssenceOrb%d" % i
		orb.set_script(ESSENCE_SCRIPT)
		orb.position = Vector3(-28.0 + float((i * 17) % 56), 1.0, -5.0 - float((i * 11) % 34))
		add_child(orb)

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var title := Label.new()
	title.text = "TENSURA  |  FIRST AWAKENING"
	title.position = Vector2(24.0, 16.0)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.82, 0.92, 1.0))
	layer.add_child(title)

	status_label = Label.new()
	status_label.text = "SLIME FORM   |   LV. 1   |   ESSENCE 0"
	status_label.position = Vector2(24.0, 48.0)
	status_label.add_theme_font_size_override("font_size", 16)
	status_label.add_theme_color_override("font_color", Color(0.45, 0.88, 1.0))
	layer.add_child(status_label)

	var controls := Control.new()
	controls.name = "TouchControls"
	controls.set_script(TOUCH_SCRIPT)
	controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(controls)

func update_status(form_name: String, level: int, essence: int, health: float, max_health: float) -> void:
	if is_instance_valid(status_label):
		status_label.text = "%s FORM   |   LV. %d   |   ESSENCE %d   |   HP %d/%d" % [form_name, level, essence, int(health), int(max_health)]
