class_name Enemy
extends Node


@export var hp: float = 10

func _ready():
	add_to_group("enemies")

func take_damage(damage: float, damage_type: Hurtbox.DamageType):
	hp = hp - damage
	if hp < 0:
		destroy()

func destroy():
	queue_free()
