extends "res://scripts/disasters/disaster.gd"

var debris_timer: float = 0.0
var dust_particles: GPUParticles3D

func start() -> void:
	super.start()
	
	# Add global dust effect
	var pm = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(40, 10, 40)
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 180.0
	pm.initial_velocity_min = 1.0
	pm.initial_velocity_max = 3.0
	pm.gravity = Vector3(0, 0.5, 0)
	pm.color = Color(0.6, 0.5, 0.4, 0.3)
	
	var qm = QuadMesh.new()
	qm.size = Vector2(0.8, 0.8)
	var p_mat = StandardMaterial3D.new()
	p_mat.albedo_color = Color(0.6, 0.5, 0.4)
	p_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	p_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.surface_set_material(0, p_mat)
	
	dust_particles = GPUParticles3D.new()
	dust_particles.process_material = pm
	dust_particles.draw_pass_1 = qm
	dust_particles.amount = 300
	dust_particles.lifetime = 2.0
	dust_particles.position = Vector3(0, 5, 0)
	add_child(dust_particles)
	
func tick(delta: float) -> void:
	if GameManager.player:
		var is_safe = GameManager.player.health.is_safe
		
		# Camera shake
		var shake_amount = 0.01 if is_safe else 0.06
		var cam = GameManager.player.camera
		if cam:
			cam.h_offset = randf_range(-shake_amount, shake_amount)
			cam.v_offset = randf_range(-shake_amount, shake_amount)
			
		# Damage over time if not in safe zone
		if not is_safe:
			GameManager.player.health.take_damage(2.0 * delta)
			
		debris_timer -= delta
		if debris_timer <= 0.0:
			_spawn_debris()
			debris_timer = randf_range(0.5, 1.5)

func _spawn_debris() -> void:
	var rb = RigidBody3D.new()
	rb.mass = 50.0
	var shape = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	var mesh = CSGBox3D.new()
	mesh.size = Vector3(1, 1, 1)
	mesh.material = StandardMaterial3D.new()
	mesh.material.albedo_color = Color(0.4, 0.4, 0.4)
	
	rb.add_child(shape)
	rb.add_child(mesh)
	
	var px = GameManager.player.global_position.x + randf_range(-10, 10)
	var pz = GameManager.player.global_position.z + randf_range(-10, 10)
	rb.global_position = Vector3(px, 20.0, pz)
	
	add_child(rb)
	
	# Add an Area3D to detect when it crushes the player
	var damage_area = Area3D.new()
	var d_shape = CollisionShape3D.new()
	d_shape.shape = BoxShape3D.new()
	d_shape.shape.size = Vector3(1.2, 1.2, 1.2)
	damage_area.add_child(d_shape)
	rb.add_child(damage_area)
	
	damage_area.body_entered.connect(func(body: Node3D):
		if body == GameManager.player and not GameManager.player.health.is_safe:
			GameManager.player.health.take_damage(20.0)
	)

func end() -> void:
	if GameManager.player and GameManager.player.camera:
		GameManager.player.camera.h_offset = 0
		GameManager.player.camera.v_offset = 0
	super.end()
