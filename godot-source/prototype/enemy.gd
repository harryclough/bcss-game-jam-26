class_name Enemy
extends Node2D


@export var hp: float = 10

@export var planet: Planet
@export var hurtbox: Hurtbox

func _ready():
	add_to_group("enemies")
	if !planet:
		push_warning("No planet assigned to enemy ", name)
	if hurtbox:
		hurtbox.damaged.connect(take_damage)
	else:
		push_warning("No hurtbox assigned to enemy ", name)


func take_damage(damage: float, damage_type: Hurtbox.DamageType):
	hp = hp - damage
	if hp <= 0:
		destroy()

func destroy():
	queue_free()
