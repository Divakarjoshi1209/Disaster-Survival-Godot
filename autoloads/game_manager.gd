extends Node

signal game_paused(is_paused: bool)
signal game_over
signal victory

var is_playing: bool = false
var player: Node3D = null
var paused: bool = false

func start_game() -> void:
	is_playing = true
	paused = false
	ScoreManager.reset()
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func return_to_menu() -> void:
	is_playing = false
	set_pause(false)
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func set_pause(p: bool) -> void:
	if not is_playing: 
		return
	paused = p
	get_tree().paused = paused
	game_paused.emit(paused)

func trigger_game_over() -> void:
	if not is_playing: 
		return
	is_playing = false
	set_pause(false)
	SaveManager.check_high_score(ScoreManager.score)
	game_over.emit()
	get_tree().change_scene_to_file("res://scenes/game_over.tscn")

func trigger_victory() -> void:
	if not is_playing: 
		return
	is_playing = false
	set_pause(false)
	SaveManager.check_high_score(ScoreManager.score)
	victory.emit()
	get_tree().change_scene_to_file("res://scenes/victory.tscn")
