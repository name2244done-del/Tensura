extends Node3D

const PLAYER_SCRIPT := preload("res://scripts/player.gd")

func _ready() -> void:
	_create_environment()
	_create_island()
	_create_player()
	_create_title_ui()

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
	environment.fog_density = 0.0015
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

func _create_island() -> void:
	_add_box("Island ground", Vector3(0.0, -1.0, 0.0), Vector3(80.0, 2.0, 80.0), Color(0.20, 0.34, 0.19))
	_add_box("Beach", Vector3(0.0, -0.2, 31.0), Vector3(80.0, 0.6, 18.0), Color(0.78, 0.68, 0.46))
	_add_box("Sea", Vector3(0.0, -2.4, 0.0), Vector3(240.0, 1.0, 240.0), Color(0.035, 0.24, 0.39))

	for i in range(9):
		var tree := MeshInstance3D.new()
		var trunk := CylinderMesh.new()
		trunk.top_radius = 0.22
		trunk.bottom_radius = 0.32
		trunk.height = 2.4
		tree.mesh = trunk
		tree.position = Vector3(-28.0 + float(i) * 7.0, 1.2, -12.0 - float(i % 3) * 6.0)
		tree.material_override = _material(Color(0.28, 0.16, 0.09))
		add_child(tree)

		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.8
		crown_mesh.height = 3.2
		crown.mesh = crown_mesh
		crown.position = tree.position + Vector3(0.0, 2.2, 0.0)
		crown.material_override = _material(Color(0.10, 0.29, 0.18))
		add_child(crown)

	_add_box("Ancient stone platform", Vector3(0.0, 0.05, -10.0), Vector3(10.0, 0.5, 10.0), Color(0.30, 0.33, 0.38))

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
	material.roughness = 0.88
	return material

func _create_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0.0, 1.5, 8.0)
	add_child(player)

func _create_title_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var title := Label.new()
	title.text = "TENSURA  |  FIRST AWAKENING"
	title.position = Vector2(24.0, 20.0)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.82, 0.91, 1.0))
	layer.add_child(title)

	var hint := Label.new()
	hint.text = "WASD / Arrow keys: Move     •     Mouse: Camera"
	hint.position = Vector2(24.0, 54.0)
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.72, 0.81, 0.9))
	layer.add_child(hint)
