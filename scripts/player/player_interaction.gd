extends RayCast3D

var current_target: Node3D = null

func _physics_process(_delta: float) -> void:
	if not GameManager.is_playing or GameManager.paused:
		return
		
	if is_colliding():
		var col = get_collider()
		if col.has_method("collect"):
			current_target = col
		elif col.get_parent() and col.get_parent().has_method("collect"):
			current_target = col.get_parent()
		else:
			current_target = null
	else:
		current_target = null
		
	if current_target and Input.is_action_just_pressed("interact"):
		current_target.collect(owner)
		current_target = null
