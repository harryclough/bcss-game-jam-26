class_name VictoryPopup extends Node

@onready var continue_btn: Button = %ContinueBtn
@onready var popover: CenterContainer = %Popover

func _ready() -> void:
	continue_btn.pressed.connect(_on_continue_pressed)
	popover.hide()

func _on_continue_pressed() -> void:
	#get_tree().paused = false
	if Game.is_tutorial:
		Game.goto_tutorial_menu()
	else:
		Game.goto_levels_menu()

func victory() -> void:
	#get_tree().paused = true
	popover.show()
