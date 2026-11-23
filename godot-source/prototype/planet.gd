class_name Planet

extends Node2D


@export var hp: float = 100

@onready var hurtbox: Hurtbox = $Hurtbox
func _ready():
	hurtbox.damaged.connect(take_damage)

func take_damage(damage: float, damage_type: Hurtbox.DamageType):
	hp = hp - damage
	print("Ouchies -", damage, " hp: ", hp)
	if hp <= 0:
		print("I dieded :(")
		queue_free()
