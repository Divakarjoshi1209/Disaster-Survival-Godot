extends Node

var _elapsed: float = 0.0
var _is_active: bool = false

func start() -> void:
	_is_active = true
	_elapsed = 0.0

func _process(delta: float) -> void:
	if not _is_active or GameManager.paused or not GameManager.is_playing:
		return
	_elapsed += delta
	tick(delta)

func tick(delta: float) -> void:
	pass

func end() -> void:
	_is_active = false
