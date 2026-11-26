class_name Planet

extends Node2D


@export var hp: float = 100
@onready var hurtbox: Hurtbox = $Hurtbox

var target_types = Weapon.TargetType.STRUCTURE

func _ready():
	hurtbox.damaged.connect(take_damage)

func take_damage(damage: float, damage_type: Payload.DamageType):
	hp = hp - damage
	if hp <= 0:
		print("I dieded :(")
		queue_free()
