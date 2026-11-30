class_name VictoryPopup extends Node

func _ready():
	%ContinueBtn.pressed.connect(_on_continue_pressed)
	%Popover.hide()

func _on_continue_pressed():
	#get_tree().paused = false
	if Game.is_tutorial:
		Game.goto_tutorial_menu()
	else:
		Game.goto_main_menu() # TODO

func victory():
	#get_tree().paused = true
	%Popover.show()
