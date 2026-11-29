extends Control

func _ready() -> void:
	%TutorialBtn.pressed.connect(Game.goto_tutorial_menu)
	#%NewGameBtn.pressed.connect()
