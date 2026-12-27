extends Node

signal health_changed(amount: float)
signal died

var max_health: float = 100.0
var current_health: float = 100.0
var is_safe: bool = false

func take_damage(amount: float, ignore_safe: bool = false) -> void:
	if is_safe and amount > 0 and not ignore_safe:
		return
		
	current_health -= amount
	if current_health > max_health:
		current_health = max_health
		
	health_changed.emit(current_health)
	
	if amount > 0:
		if has_node("/root/AudioManager"):
			get_node("/root/AudioManager").play_sound("damage")
	
	if current_health <= 0.0:
		current_health = 0.0
		died.emit()
		if has_node("/root/AudioManager"):
			get_node("/root/AudioManager").play_sound("game_over")
		GameManager.trigger_game_over()
