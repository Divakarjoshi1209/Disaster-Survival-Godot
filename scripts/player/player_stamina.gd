extends Node

signal stamina_changed(amount: float)

var max_stamina: float = 100.0
var current_stamina: float = 100.0
var _is_sprinting: bool = false
var _exhausted: bool = false

func _process(delta: float) -> void:
	if not GameManager.is_playing or GameManager.paused:
		return
		
	if _is_sprinting and not _exhausted:
		current_stamina -= 20.0 * delta
		if current_stamina <= 0.0:
			current_stamina = 0.0
			_exhausted = true
	else:
		current_stamina += 15.0 * delta
		if current_stamina >= max_stamina:
			current_stamina = max_stamina
		elif _exhausted and current_stamina > 25.0:
			_exhausted = false
			
	stamina_changed.emit(current_stamina)

func set_sprinting(sprinting: bool) -> void:
	_is_sprinting = sprinting

func can_sprint() -> bool:
	return current_stamina > 0.0 and not _exhausted

func try_spend(amount: float) -> bool:
	if current_stamina >= amount:
		current_stamina -= amount
		stamina_changed.emit(current_stamina)
		return true
	return false
