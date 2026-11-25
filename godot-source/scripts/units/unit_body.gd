class_name UnitBody extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurtbox: Hurtbox = $Area2D

func setup(unit: Unit):
	unit.state_changed.connect(_on_state)
	hurtbox.damaged.connect(unit.take_damage)

func _on_state(s: StringName):
	if sprite.sprite_frames.has_animation(s):
		sprite.play(s)
	else:
		sprite.play(Unit.STATE_IDLE)
