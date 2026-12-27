extends Node

const SAVE_PATH = "user://save_game.dat"

var high_score: int = 0

func _ready() -> void:
	load_game()

func save_game() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_32(high_score)

func load_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			high_score = file.get_32()

func check_high_score(score: int) -> void:
	if score > high_score:
		high_score = score
		save_game()
