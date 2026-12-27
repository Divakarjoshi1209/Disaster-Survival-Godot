extends "res://scripts/disasters/disaster.gd"

var fires = []

func start() -> void:
	super.start()
	
	var fire_mat = StandardMaterial3D.new()
	fire_mat.albedo_color = Color(1.0, 0.3, 0.0, 0.8)
	fire_mat.emission_enabled = true
	fire_mat.emission = Color(1.0, 0.2, 0.0)
	fire_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	
	# Spawn 15 fire hazards around the map
	for i in range(15):
		var fire_zone = Area3D.new()
		var col = CollisionShape3D.new()
		col.shape = SphereShape3D.new()
		col.shape.radius = 5.0
		fire_zone.add_child(col)
		
		# Visual placeholder for fire (since we don't have particle textures)
		var visual = CSGSphere3D.new()
		visual.radius = 5.0
		visual.material = fire_mat
		fire_zone.add_child(visual)
		
		# Add lightweight particle flames
		var pm = ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		pm.emission_sphere_radius = 4.0
		pm.direction = Vector3(0, 1, 0)
		pm.spread = 15.0
		pm.initial_velocity_min = 3.0
		pm.initial_velocity_max = 6.0
		pm.gravity = Vector3(0, 0, 0)
		pm.scale_min = 0.5
		pm.scale_max = 1.5
		pm.color = Color(1.0, 0.5, 0.0)
		
		var qm = QuadMesh.new()
		qm.size = Vector2(0.6, 0.6)
		var p_mat = StandardMaterial3D.new()
		p_mat.albedo_color = Color(1.0, 0.4, 0.0)
		p_mat.emission_enabled = true
		p_mat.emission = Color(1.0, 0.3, 0.0)
		p_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		p_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.surface_set_material(0, p_mat)
		
		var parts = GPUParticles3D.new()
		parts.process_material = pm
		parts.draw_pass_1 = qm
		parts.amount = 40
		parts.lifetime = 1.2
		fire_zone.add_child(parts)
		
		# Add a glowing omni light for danger indication
		var light = OmniLight3D.new()
		light.light_color = Color(1.0, 0.3, 0.0)
		light.light_energy = 2.0
		light.omni_range = 15.0
		light.position.y = 2.0
		fire_zone.add_child(light)
		
		var px = randf_range(-40, 40)
		var pz = randf_range(-40, 40)
		fire_zone.global_position = Vector3(px, 1.0, pz)
		
		add_child(fire_zone)
		fires.append(fire_zone)

func tick(delta: float) -> void:
	if GameManager.player:
		if GameManager.player.health.is_safe:
			return
			
		# Check if player is inside any fire zone
		var taking_fire_damage = false
		for f in fires:
			if f.global_position.distance_to(GameManager.player.global_position) < 5.0:
				taking_fire_damage = true
				break
				
		if taking_fire_damage:
			GameManager.player.health.take_damage(15.0 * delta)
			
		# Pulse the fire visuals
		for f in fires:
			var visual = f.get_child(1)
			visual.radius = 5.0 + sin(_elapsed * 5.0 + f.global_position.x) * 0.5
