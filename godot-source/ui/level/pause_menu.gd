class_name PauseMenu extends Node

var paused := false:
	set(value):
		paused = value
		get_tree().paused = value
	
var disabled := false:
	set(value):
		disabled = value
		on_resume()

@onready var resume_btn: Button = %ResumeBtn
@onready var restart_btn: Button = %RestartBtn
@onready var menu_btn: Button = %MenuBtn
@onready var corner_btn: Button = %CornerBtn
@onready var popover: CenterContainer = %Popover

func _ready() -> void:
	resume_btn.pressed.connect(on_resume)
	restart_btn.pressed.connect(on_restart_pressed)
	menu_btn.pressed.connect(on_menu_pressed)
	corner_btn.pressed.connect(on_pause)
	popover.hide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		toggle_pause()

func toggle_pause() -> void:
	if paused:
		on_resume()
	else:
		on_pause()

func on_pause() -> void:
	if disabled:
		return
	popover.show()
	paused = true

func on_resume() -> void:
	popover.hide()
	paused = false

func on_restart_pressed() -> void:
	popover.hide()
	paused = false
	Game.restart_level()

func on_menu_pressed() -> void:
	paused = false
	if Game.is_tutorial:
		Game.goto_tutorial_menu()
	else:
		Game.goto_levels_menu()
