class_name Player
extends CharacterBody3D

@export var walk_speed: float = 5.0
@export var sprint_speed: float = 8.5
@export var jump_velocity: float = 5.0
@export var mouse_sensitivity: float = 0.002

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pitch: float = 0.0

@onready var camera: Camera3D = $Camera3D
@onready var stamina: Node = $PlayerStamina
@onready var health: Node = $PlayerHealth

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	GameManager.player = self

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pitch -= event.relative.y * mouse_sensitivity
		camera_pitch = clampf(camera_pitch, -1.4, 1.4)
		camera.transform.basis = Basis(Vector3.RIGHT, camera_pitch)

func _physics_process(delta: float) -> void:
	if GameManager.paused or not GameManager.is_playing:
		return

	if not is_on_floor():
		velocity.y -= gravity * delta

	var is_sprinting: bool = Input.is_action_pressed("sprint") and stamina.can_sprint()
	var current_speed: float = sprint_speed if is_sprinting else walk_speed
	
	if is_on_floor():
		if Input.is_action_just_pressed("jump") and stamina.try_spend(15.0):
			velocity.y = jump_velocity
		
		# Record sprinting for stamina drain
		if is_sprinting and velocity.length_squared() > 1.0:
			stamina.set_sprinting(true)
		else:
			stamina.set_sprinting(false)
	else:
		stamina.set_sprinting(false)

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	move_and_slide()
