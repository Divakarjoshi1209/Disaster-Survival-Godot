extends Control

@onready var restart_btn: Button = $VBoxContainer/RestartBtn
@onready var menu_btn: Button = $VBoxContainer/MenuBtn
@onready var score_label: Label = $ScoreLabel

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	restart_btn.pressed.connect(_on_restart)
	menu_btn.pressed.connect(_on_menu)
	score_label.text = "FINAL SCORE: " + str(ScoreManager.score) + "\nROUNDS SURVIVED: " + str(ScoreManager.rounds_survived)

func _on_restart() -> void:
	GameManager.start_game()

func _on_menu() -> void:
	GameManager.return_to_menu()
