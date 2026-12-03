extends Control

@onready var tutorial_btn: Button = %TutorialBtn
@onready var levels_btn: Button = %LevelsBtn
@onready var sprites: Node = $Sprites

func _ready() -> void:
	tutorial_btn.pressed.connect(Game.goto_tutorial_menu)
	levels_btn.pressed.connect(Game.goto_levels_menu)
	
	for sprite in sprites.get_children():
		if sprite is AnimatedSprite2D:
			(sprite as AnimatedSprite2D).play(Unit.STATE_IDLE)
