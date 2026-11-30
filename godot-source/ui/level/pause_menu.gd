class_name PauseMenu extends Node

var paused = false
var disabled = false:
	set(value):
		disabled = value
		on_resume()

func _ready():
	%ResumeBtn.pressed.connect(on_resume)
	%MenuBtn.pressed.connect(on_menu_pressed)
	%CornerBtn.pressed.connect(on_pause)
	%Popover.hide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		toggle_pause()

func toggle_pause():
	if paused:
		on_resume()
	else:
		on_pause()

func on_pause():
	if disabled:
		return
	%Popover.show()
	paused = true
	get_tree().paused = paused

func on_resume():
	%Popover.hide()
	paused = false
	get_tree().paused = paused

func on_menu_pressed():
	paused = false
	get_tree().paused = false
	if Game.is_tutorial:
		Game.goto_tutorial_menu()
	else:
		Game.goto_main_menu()
