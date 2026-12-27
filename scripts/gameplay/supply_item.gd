extends StaticBody3D

@export var item_name: String = "Food"

func _ready() -> void:
	var tw = create_tween().set_loops()
	tw.tween_property($Visual, "position:y", 0.5, 1.0)
	tw.tween_property($Visual, "position:y", 0.0, 1.0)
	
	var mat = StandardMaterial3D.new()
	mat.emission_enabled = true
	mat.emission_energy_multiplier = 2.0
	if item_name == "Food":
		mat.albedo_color = Color(0.2, 0.8, 0.2)
		mat.emission = Color(0.2, 0.8, 0.2)
	elif item_name == "Water":
		mat.albedo_color = Color(0.2, 0.5, 1.0)
		mat.emission = Color(0.2, 0.5, 1.0)
	else:
		mat.albedo_color = Color(0.9, 0.2, 0.2)
		mat.emission = Color(0.9, 0.2, 0.2)
	
	if $Visual is CSGShape3D:
		$Visual.material = mat

func collect(player: Node3D) -> void:
	if player.has_node("Inventory"):
		player.get_node("Inventory").add_item(item_name)
	queue_free()
