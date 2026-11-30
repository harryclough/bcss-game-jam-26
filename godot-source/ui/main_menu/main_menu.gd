extends Control

func _ready() -> void:
	%TutorialBtn.pressed.connect(Game.goto_tutorial_menu)
	%LevelsBtn.pressed.connect(Game.goto_levels_menu)
	
	for sprite in $Sprites.get_children():
		if sprite is AnimatedSprite2D:
			sprite.play(Unit.STATE_IDLE)
