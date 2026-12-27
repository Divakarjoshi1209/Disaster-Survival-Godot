extends Node

enum Phase { PREPARATION, WARNING, ACTIVE, ENDING }

var current_round: int = 1
var current_phase: Phase = Phase.PREPARATION
var phase_timer: float = 20.0

func _ready() -> void:
	ObjectiveManager.objective_completed.connect(_on_objective_completed)

func _process(delta: float) -> void:
	if not GameManager.is_playing or GameManager.paused:
		return
		
	# Dynamically check safe zone objective
	if current_phase == Phase.WARNING and ObjectiveManager.type == "reach_safe_zone" and not ObjectiveManager.is_completed:
		if GameManager.player and GameManager.player.health.is_safe:
			ObjectiveManager.complete_objective()
			
	phase_timer -= delta
	if phase_timer <= 0.0:
		_advance_phase()

func reset() -> void:
	current_round = 1
	current_phase = Phase.PREPARATION
	phase_timer = 20.0
	ObjectiveManager.set_objective("collect", 2, "PREPARE: COLLECT 2 SUPPLIES")

func _advance_phase() -> void:
	match current_phase:
		Phase.PREPARATION:
			if not ObjectiveManager.is_completed and ObjectiveManager.type != "survive":
				ObjectiveManager.fail_objective()
				return
				
			current_phase = Phase.WARNING
			phase_timer = 10.0
			DisasterManager.warn_disaster(current_round)
			ObjectiveManager.set_objective("reach_safe_zone", 1, "WARNING: REACH SAFE ZONE")
			
		Phase.WARNING:
			# If the warning timer expires and they haven't reached the safe zone -> FAIL
			if not ObjectiveManager.is_completed:
				ObjectiveManager.fail_objective()
				return
				
			current_phase = Phase.ACTIVE
			phase_timer = 24.0 + (current_round * 6.0)
			DisasterManager.start_disaster(current_round)
			ObjectiveManager.set_objective("survive", 1, "SURVIVE THE DISASTER")
			
		Phase.ACTIVE:
			if not ObjectiveManager.is_completed and ObjectiveManager.type != "survive":
				ObjectiveManager.fail_objective()
				return
				
			if ObjectiveManager.type == "survive":
				ObjectiveManager.complete_objective()
				
			current_phase = Phase.ENDING
			phase_timer = 4.0
			DisasterManager.end_disaster()
			
		Phase.ENDING:
			ScoreManager.add_score(200 + (current_round * 50))
			ScoreManager.rounds_survived += 1
			if current_round >= 5:
				GameManager.trigger_victory()
			else:
				current_round += 1
				current_phase = Phase.PREPARATION
				phase_timer = 15.0
				var required_supplies = 2 + int(current_round / 2)
				ObjectiveManager.set_objective("collect", required_supplies, "PREPARE: COLLECT " + str(required_supplies) + " SUPPLIES")

func get_phase_name() -> String:
	match current_phase:
		Phase.PREPARATION: return "PREPARE"
		Phase.WARNING: return "WARNING"
		Phase.ACTIVE: return "ACTIVE"
		Phase.ENDING: return "RECOVERY"
	return ""

func _on_objective_completed() -> void:
	ScoreManager.add_score(50)
	
	if current_phase == Phase.PREPARATION:
		# If they collect supplies early, advance the timer to just 3 seconds left
		if phase_timer > 3.0: 
			phase_timer = 3.0
	elif current_phase == Phase.WARNING:
		# Once safe zone is reached, instantly start the disaster!
		_advance_phase()
