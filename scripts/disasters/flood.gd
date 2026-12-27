extends "res://scripts/disasters/disaster.gd"

var water_node: CSGBox3D
var water_level: float = -2.0

func start() -> void:
	super.start()
	water_node = CSGBox3D.new()
	water_node.size = Vector3(200, 1, 200)
	
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.1, 0.5, 0.9, 0.85)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.1
	mat.metallic = 0.3
	mat.refraction_enabled = true
	mat.refraction_scale = 0.05
	water_node.material = mat
	
	add_child(water_node)

func tick(delta: float) -> void:
	var peak = 3.5
	water_level = lerpf(-2.0, peak, clampf(_elapsed / 15.0, 0.0, 1.0))
	water_node.global_position.y = water_level
	
	if GameManager.player:
		var p_y = GameManager.player.global_position.y
		if p_y < water_level:
			# Submerged
			GameManager.player.health.take_damage(10.0 * delta)
			GameManager.player.walk_speed = 2.0
			GameManager.player.sprint_speed = 3.0
		else:
			GameManager.player.walk_speed = 5.0
			GameManager.player.sprint_speed = 8.5
			
func end() -> void:
	if GameManager.player:
		GameManager.player.walk_speed = 5.0
		GameManager.player.sprint_speed = 8.5
	super.end()
