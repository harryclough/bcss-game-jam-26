class_name Armor extends Resource

@export var _damage_multipliers: Dictionary[Weapon.DamageType, float]

func mult(type: Weapon.DamageType) -> float:
	return _damage_multipliers.get(type, 1.0)
