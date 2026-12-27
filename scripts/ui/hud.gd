extends CanvasLayer

@onready var health_bar: ColorRect = $PlayerPanel/VBoxContainer/HealthBarBg/HealthBar
@onready var stamina_bar: ColorRect = $PlayerPanel/VBoxContainer/StaminaBarBg/StaminaBar
@onready var score_label: Label = $TopPanel/HBoxContainer/ScoreLabel
@onready var round_label: Label = $TopPanel/HBoxContainer/RoundInfo/RoundLabel
@onready var timer_label: Label = $TopPanel/HBoxContainer/RoundInfo/TimerPhaseBox/TimerLabel
@onready var phase_label: Label = $TopPanel/HBoxContainer/RoundInfo/TimerPhaseBox/PhaseLabel
@onready var objective_label: Label = $TopPanel/HBoxContainer/ObjectiveLabel
@onready var objective_progress: Label = $TopPanel/HBoxContainer/ObjectiveProgress
@onready var safe_indicator: Label = $CenterAlerts/SafeIndicator
@onready var interact_label: Label = $CenterAlerts/InteractLabel
@onready var damage_flash: ColorRect = $DamageFlash

# Inventory Labels
@onready var food_label: Label = $PlayerPanel/VBoxContainer/FoodLabel
@onready var water_label: Label = $PlayerPanel/VBoxContainer/WaterLabel
@onready var medkit_label: Label = $PlayerPanel/VBoxContainer/MedkitLabel

var flash_alpha: float = 0.0

func _ready() -> void:
	if GameManager.player:
		GameManager.player.health.health_changed.connect(_on_health_changed)

func _process(delta: float) -> void:
	if GameManager.player == null: 
		return
	
	health_bar.scale.x = GameManager.player.health.current_health / GameManager.player.health.max_health
	stamina_bar.scale.x = GameManager.player.stamina.current_stamina / GameManager.player.stamina.max_stamina
	
	var target = GameManager.player.get_node("Camera3D/InteractionRay").current_target
	if target != null:
		interact_label.text = "[ E ] COLLECT " + target.item_name
		interact_label.show()
	else:
		interact_label.hide()
		
	score_label.text = "SCORE: " + str(ScoreManager.score)
	
	# Update Inventory
	if GameManager.player.has_node("Inventory"):
		var inv = GameManager.player.get_node("Inventory")
		food_label.text = "Food: " + str(inv.food)
		water_label.text = "Water: " + str(inv.water)
		medkit_label.text = "Medkits: " + str(inv.medkits)
	
	if has_node("/root/RoundManager"):
		var rm = get_node("/root/RoundManager")
		round_label.text = "ROUND " + str(rm.current_round) + " / 5"
		timer_label.text = "- %02d SEC" % int(rm.phase_timer)
		phase_label.text = rm.get_phase_name()
		
		if rm.current_phase == 1:
			phase_label.add_theme_color_override("font_color", Color(1.0, 0.7, 0.2)) # Warning Orange
		elif rm.current_phase == 2:
			phase_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3)) # Danger Red
		else:
			phase_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9)) # Normal
		
	if has_node("/root/ObjectiveManager"):
		var om = get_node("/root/ObjectiveManager")
		objective_label.text = om.current_objective_text
		if om.is_completed:
			objective_label.add_theme_color_override("font_color", Color.GREEN)
			objective_progress.hide()
		else:
			objective_label.add_theme_color_override("font_color", Color.WHITE)
			if om.type == "collect":
				objective_progress.text = "( " + str(om.current_amount) + " / " + str(om.target_amount) + " )"
				objective_progress.show()
			else:
				objective_progress.hide()
	
	if GameManager.player.health.is_safe:
		safe_indicator.text = "SAFE ZONE"
		safe_indicator.add_theme_color_override("font_color", Color(0.2, 0.9, 0.3))
		safe_indicator.show()
	else:
		safe_indicator.hide()
	
	if flash_alpha > 0:
		flash_alpha = max(0.0, flash_alpha - delta * 2.0)
		damage_flash.color = Color(1, 0, 0, flash_alpha)

func _on_health_changed(_new_health: float) -> void:
	flash_alpha = 0.5
