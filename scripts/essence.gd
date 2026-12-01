extends Area3D

func _ready() -> void:
	var orb := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.28
	mesh.height = 0.56
	orb.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.18, 0.78, 1.0)
	material.emission_enabled = true
	material.emission = Color(0.08, 0.45, 1.0)
	material.emission_energy_multiplier = 1.8
	orb.material_override = material
	add_child(orb)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.1
	collision.shape = shape
	add_child(collision)
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	rotation.y += 1.4 * delta
	position.y = 1.0 + sin(Time.get_ticks_msec() * 0.002 + position.x) * 0.18

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		body.call("gain_essence", 1)
		queue_free()
