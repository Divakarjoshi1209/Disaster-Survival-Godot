extends CanvasLayer

@onready var resume_btn: Button = $VBoxContainer/ResumeBtn
@onready var restart_btn: Button = $VBoxContainer/RestartBtn
@onready var menu_btn: Button = $VBoxContainer/MenuBtn

func _ready() -> void:
	hide()
	resume_btn.pressed.connect(_on_resume)
	restart_btn.pressed.connect(_on_restart)
	menu_btn.pressed.connect(_on_menu)
	GameManager.game_paused.connect(_on_pause_changed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and GameManager.is_playing:
		GameManager.set_pause(not GameManager.paused)
		get_viewport().set_input_as_handled()

func _on_pause_changed(p: bool) -> void:
	visible = p
	if p:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _on_resume() -> void:
	GameManager.set_pause(false)

func _on_restart() -> void:
	GameManager.set_pause(false)
	GameManager.start_game()

func _on_menu() -> void:
	GameManager.return_to_menu()
