extends Node

var active_disasters: Array = []

func warn_disaster(round_num: int) -> void:
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_sound("warning")

func start_disaster(round_num: int) -> void:
	for d in active_disasters:
		if is_instance_valid(d):
			d.queue_free()
	active_disasters.clear()
		
	var hazard_root = GameManager.player.get_parent()
	var am = get_node("/root/AudioManager") if has_node("/root/AudioManager") else null
	
	var d_types = []
	match round_num:
		1: d_types = ["earthquake"]
		2: d_types = ["fire"]
		3: d_types = ["flood"]
		4: d_types = ["meteor"]
		5: d_types = ["earthquake", "meteor"]
			
	for type in d_types:
		var d = load("res://scripts/disasters/" + type + ".gd").new()
		active_disasters.append(d)
		hazard_root.add_child(d)
		d.start()
		if am: am.play_sound(type)

func end_disaster() -> void:
	for d in active_disasters:
		if is_instance_valid(d):
			d.end()
			d.queue_free()
	active_disasters.clear()
