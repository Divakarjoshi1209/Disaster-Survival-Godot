extends Node

signal score_changed(new_score: int)

var score: int = 0
var rounds_survived: int = 0
var supplies_collected: int = 0

func reset() -> void:
	score = 0
	rounds_survived = 0
	supplies_collected = 0
	score_changed.emit(score)

func add_score(amount: int) -> void:
	score += amount
	score_changed.emit(score)
