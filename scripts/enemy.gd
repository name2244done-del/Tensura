extends Node3D

var health := 55.0
var player
var body_mesh: MeshInstance3D
var label: Label3D
var attack_timer := 0.0

func _ready() -> void:
	add_to_group("enemies")
	_create_body()
	player = get_tree().get_first_node_in_group("player") as Node3D

func _create_body() -> void:
	body_mesh = MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.85
	mesh.height = 1.5
	body_mesh.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.48, 0.22, 0.72)
	material.emission_enabled = true
	material.emission = Color(0.18, 0.05, 0.35)
	body_mesh.material_override = material
	body_mesh.position.y = 0.8
	add_child(body_mesh)
	label = Label3D.new()
	label.text = "WILD SLIME  |  55 HP"
	label.position.y = 2.0
	label.font_size = 32
	label.modulate = Color(0.9, 0.85, 1.0)
	add_child(label)

func _process(delta: float) -> void:
	body_mesh.position.y = 0.8 + sin(Time.get_ticks_msec() * 0.003 + position.x) * 0.10
	body_mesh.rotation.y += delta * 0.8
	if player != null and is_instance_valid(player) and global_position.distance_to(player.global_position) < 2.4:
		attack_timer -= delta
		if attack_timer <= 0.0:
			attack_timer = 1.4
			player.set("health", maxf(0.0, float(player.get("health")) - 4.0))
			player.call("_update_hud")

func take_damage(amount: float) -> void:
	health -= amount
	label.text = "WILD SLIME  |  %d HP" % maxi(0, int(health))
	body_mesh.scale = Vector3.ONE * 0.8
	var tween := create_tween()
	tween.tween_property(body_mesh, "scale", Vector3.ONE, 0.18)
	if health <= 0.0:
		if player != null and is_instance_valid(player):
			player.gain_essence(2)
		queue_free()
