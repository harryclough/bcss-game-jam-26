class_name TargetData extends Resource

@export var team: TeamData

@export var max_hp := 10.0
@export var armor: Armor

@export_flags("Ship", "Platform", "Planet", "Shield", "Shield Generator")
var classed_as: int = 0

func modified(mods: Array[StatModifier]) -> TargetData:
	var copy := duplicate() as TargetData
	copy.max_hp = StatModifier.apply_mods(StatModifier.Stats.HP, max_hp, mods)
	# Armor is shared between unit types, so it must be copied before changing
	if armor:
		copy.armor = armor.modified(mods)
	return copy
