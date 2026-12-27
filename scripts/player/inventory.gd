extends Node

var food: int = 0
var water: int = 0
var medkits: int = 0

signal inventory_updated

func add_item(item_type: String) -> void:
	match item_type:
		"Food":
			food += 1
			GameManager.player.health.take_damage(-15.0) # Heal
		"Water":
			water += 1
			GameManager.player.stamina.current_stamina = GameManager.player.stamina.max_stamina
		"Medkit":
			medkits += 1
			GameManager.player.health.take_damage(-40.0)
			
	ScoreManager.supplies_collected += 1
	ScoreManager.add_score(25)
	inventory_updated.emit()
	
	if ObjectiveManager.type == "collect":
		ObjectiveManager.update_progress(1)
	
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_sound("pickup")
