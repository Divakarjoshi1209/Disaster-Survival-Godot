extends Node3D

var supply_scene = preload("res://scenes/supply_item.tscn")
var safe_zone_scene = preload("res://scenes/safe_zone.tscn")

func _ready() -> void:
	GameManager.is_playing = true
	RoundManager.reset()
	
	_build_lighting()
	_build_designed_level()
	
	# Place the SafeZone exactly on the High Ground platform
	var sz = safe_zone_scene.instantiate()
	sz.position = Vector3(0, 6.0, -30)
	add_child(sz)
	
	# Add visually obvious signage
	_create_sign("SAFE ZONE", Vector3(0, 9.0, -29), Color(0.2, 1.0, 0.3))
	_create_sign("WEST SUPPLY DEPOT", Vector3(-25, 4.5, 0), Color(0.9, 0.8, 0.2))
	_create_sign("EAST SUPPLY DEPOT", Vector3(25, 4.5, 0), Color(0.9, 0.8, 0.2))
	_create_sign("TRAINING COMPOUND", Vector3(0, 8.5, 15), Color(0.8, 0.8, 0.8))
	
	# Spawn supplies explicitly in the safe courtyards
	var supply_types = ["Food", "Water", "Medkit"]
	for i in range(25):
		var s = supply_scene.instantiate()
		s.position = _get_safe_spawn_point()
		s.item_name = supply_types[randi() % supply_types.size()]
		add_child(s)

func _create_sign(text: String, pos: Vector3, color: Color) -> void:
	var lbl = Label3D.new()
	lbl.text = text
	lbl.font_size = 120
	lbl.outline_size = 10
	lbl.modulate = color
	lbl.position = pos
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(lbl)

func _build_lighting() -> void:
	# Directional Sunlight
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -30, 0)
	sun.shadow_enabled = true
	sun.light_color = Color(1.0, 0.95, 0.8)
	sun.light_energy = 1.2
	add_child(sun)
	
	# Environment Polish
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.5, 0.7, 0.9)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.4, 0.5, 0.6)
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_strength = 1.0
	env.fog_enabled = true
	env.fog_density = 0.005
	env.fog_light_color = Color(0.5, 0.6, 0.7)
	
	var we = WorldEnvironment.new()
	we.environment = env
	add_child(we)

func _build_designed_level() -> void:
	# 1. Base Ground (Open Survival Area)
	var floor_mat = StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.15, 0.2, 0.15)
	
	var ground = CSGBox3D.new()
	ground.use_collision = true
	ground.size = Vector3(100, 1, 100)
	ground.position = Vector3(0, -0.5, 0)
	ground.material = floor_mat
	add_child(ground)
	
	# 2. Perimeter Walls (Prevent falling off the map)
	var wall_mat = StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.1, 0.1, 0.1)
	
	var w1 = CSGBox3D.new(); w1.use_collision = true; w1.size = Vector3(100, 12, 2); w1.position = Vector3(0, 5, -50); w1.material = wall_mat; add_child(w1)
	var w2 = CSGBox3D.new(); w2.use_collision = true; w2.size = Vector3(100, 12, 2); w2.position = Vector3(0, 5, 50); w2.material = wall_mat; add_child(w2)
	var w3 = CSGBox3D.new(); w3.use_collision = true; w3.size = Vector3(2, 12, 100); w3.position = Vector3(-50, 5, 0); w3.material = wall_mat; add_child(w3)
	var w4 = CSGBox3D.new(); w4.use_collision = true; w4.size = Vector3(2, 12, 100); w4.position = Vector3(50, 5, 0); w4.material = wall_mat; add_child(w4)

	# 3. High Ground Platform (North - For Flood/Fire Survival)
	var hq_mat = StandardMaterial3D.new()
	hq_mat.albedo_color = Color(0.2, 0.25, 0.3)
	
	var high_ground = CSGBox3D.new()
	high_ground.use_collision = true
	high_ground.size = Vector3(60, 6, 20)
	high_ground.position = Vector3(0, 3.0, -30)
	high_ground.material = hq_mat
	add_child(high_ground)

	# 4. Grand Staircase (Direct path from Center to High Ground)
	for i in range(20):
		var step = CSGBox3D.new()
		step.use_collision = true
		step.size = Vector3(20, 0.3, 1.2) # Very wide, very gentle steps
		
		var progress = float(i) / 19.0
		var pz = lerpf(-10.0, -20.0, progress)
		var py = lerpf(0.15, 5.85, progress)
		
		step.position = Vector3(0, py, pz)
		step.material = hq_mat
		add_child(step)
		
		# Glowing green safety lights to guide the player exactly where to go
		if i % 4 == 0 or i == 19:
			var light = OmniLight3D.new()
			light.light_color = Color(0.1, 1.0, 0.3)
			light.light_energy = 2.0
			light.omni_range = 15.0
			light.position = Vector3(0, py + 1.5, pz)
			add_child(light)

	# 5. Distinct Cover Blocks (East and West)
	var cover_mat = StandardMaterial3D.new()
	cover_mat.albedo_color = Color(0.35, 0.3, 0.2)
	
	var c1 = CSGBox3D.new(); c1.use_collision = true; c1.size = Vector3(10, 4, 10); c1.position = Vector3(-25, 2, 0); c1.material = cover_mat; add_child(c1)
	var c2 = CSGBox3D.new(); c2.use_collision = true; c2.size = Vector3(10, 4, 10); c2.position = Vector3(25, 2, 0); c2.material = cover_mat; add_child(c2)
	
	# Central Landmark Pillar
	var p1 = CSGCylinder3D.new(); p1.use_collision = true; p1.radius = 3.0; p1.height = 8.0; p1.position = Vector3(0, 4, 15); p1.material = cover_mat; add_child(p1)

func _get_safe_spawn_point() -> Vector3:
	# Specifically spawn supplies only in open, completely unobstructed courtyards
	var area = randi() % 3
	var px = 0.0
	var pz = 0.0
	
	if area == 0:
		# West Courtyard
		px = randf_range(-35, -15)
		pz = randf_range(10, 30)
	elif area == 1:
		# East Courtyard
		px = randf_range(15, 35)
		pz = randf_range(10, 30)
	else:
		# Front/South Plaza
		px = randf_range(-15, 15)
		pz = randf_range(20, 40)
		
	return Vector3(px, 0.5, pz)
