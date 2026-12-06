class_name Payload extends Resource

var damage: float
var damage_type: Weapon.DamageType

func setup(damage: float, type: Weapon.DamageType) -> void:
	self.damage = damage
	self.damage_type = type

func apply(target: Targetable) -> void:
	target.take_damage(damage * target.damage_mult(damage_type))
