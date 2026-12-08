class_name ShieldData extends Resource

@export var extra_radius: float = 200
@export var hp: float = 150

var actual_radius: float
var index: int

func modified(mods: Array[StatModifier]) -> ShieldData:
	var copy := duplicate() as ShieldData
	copy.hp = StatModifier.apply_mods(StatModifier.Stats.HP, hp, mods)
	return copy
