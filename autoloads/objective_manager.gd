extends Node

signal objective_completed
signal objective_failed
signal progress_updated(current: int, target: int)

var type: String = "" # Options: "collect", "reach_safe_zone", "survive"
var target_amount: int = 0
var current_amount: int = 0
var is_completed: bool = false
var current_objective_text: String = ""

func set_objective(obj_type: String, amount: int, text: String) -> void:
	type = obj_type
	target_amount = amount
	current_amount = 0
	is_completed = false
	current_objective_text = text
	progress_updated.emit(current_amount, target_amount)

func update_progress(amount: int = 1) -> void:
	if is_completed: return
	
	current_amount += amount
	progress_updated.emit(current_amount, target_amount)
	
	if current_amount >= target_amount:
		complete_objective()

func complete_objective() -> void:
	if is_completed: return
	is_completed = true
	current_objective_text = "OBJECTIVE COMPLETE"
	objective_completed.emit()
	
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_sound("victory") # Placeholder for positive chime

func fail_objective() -> void:
	if is_completed: return
	is_completed = true
	current_objective_text = "OBJECTIVE FAILED"
	objective_failed.emit()
	GameManager.trigger_game_over()
