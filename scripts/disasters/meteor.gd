extends "res://scripts/disasters/disaster.gd"

var indicators = []
var next_strike: float = 0.0

func start() -> void:
	super.start()
	next_strike = 1.0

func tick(delta: float) -> void:
	next_strike -= delta
	if next_strike <= 0:
		_spawn_indicator()
		next_strike = randf_range(1.0, 3.0)

func _spawn_indicator() -> void:
	if not GameManager.player: return
	
	var player_pos = GameManager.player.global_position
	var strike_pos = player_pos + Vector3(randf_range(-15, 15), 0, randf_range(-15, 15))
	strike_pos.y = player_pos.y + 0.1 # Align with whatever elevation the player is at
	
	# Create warning ring
	var indicator = CSGCylinder3D.new()
	indicator.radius = 6.0
	indicator.height = 0.2
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.8, 0.0, 0.5)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	indicator.material = mat
	add_child(indicator)
	indicator.global_position = strike_pos
	
	# Create falling meteor visual
	var falling_meteor = CSGSphere3D.new()
	falling_meteor.radius = 3.0
	var f_mat = StandardMaterial3D.new()
	f_mat.albedo_color = Color(1.0, 0.5, 0.0)
	f_mat.emission_enabled = true
	f_mat.emission = Color(1.0, 0.4, 0.0)
	f_mat.emission_energy_multiplier = 3.0
	falling_meteor.material = f_mat
	add_child(falling_meteor)
	
	var start_pos = strike_pos + Vector3(0, 80, 0)
	falling_meteor.global_position = start_pos
	
	# Animate the fall
	var fall_tw = create_tween()
	fall_tw.tween_property(falling_meteor, "global_position", strike_pos, 2.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	fall_tw.tween_callback(falling_meteor.queue_free)
	
	# Schedule actual strike damage and flash in 2 seconds, ensuring the timer pauses with the game tree
	var timer = get_tree().create_timer(2.0, false)
	timer.timeout.connect(func(): _strike_at(strike_pos, indicator))

func _strike_at(pos: Vector3, indicator: Node3D) -> void:
	if is_instance_valid(indicator):
		indicator.queue_free()
		
	var flash = CSGSphere3D.new()
	flash.radius = 6.0
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(1, 0.2, 0.0, 0.8)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flash.material = mat
	add_child(flash)
	flash.global_position = pos
	
	var tw = create_tween()
	tw.tween_property(flash, "radius", 10.0, 0.4)
	tw.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.4)
	tw.tween_callback(flash.queue_free)
	
	if GameManager.player:
		if pos.distance_to(GameManager.player.global_position) < 8.0:
			if not GameManager.player.health.is_safe:
				GameManager.player.health.take_damage(40.0)
