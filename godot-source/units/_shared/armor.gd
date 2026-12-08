class_name Armor extends Resource

@export var _damage_multipliers: Dictionary[Weapon.DamageType, float]

func mult(type: Weapon.DamageType) -> float:
	return _damage_multipliers.get(type, 1.0)

# Positive armour points reduce damage taken: +1 halves it, -1 doubles it.
# Negating the points inverts the multiplier exactly, so armour mirrors other stats.
func modified(mods: Array[StatModifier]) -> Armor:
	var copy := duplicate() as Armor
	copy._damage_multipliers = _damage_multipliers.duplicate()  # don't share the dictionary
	for type: Weapon.DamageType in Weapon.DamageType.values():
		var points := StatModifier.total_scale(StatModifier.armor_stat(type), mods)
		if points != 0.0:
			copy._damage_multipliers[type] = mult(type) * StatModifier.scale_to_mult(-points)
	return copy
