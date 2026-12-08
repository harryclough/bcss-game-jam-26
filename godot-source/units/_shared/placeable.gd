class_name Placeable extends Resource

signal cost_change(amount: float)

@export var cost: float = 10.0
@export var size: float = 1.0
var current_cost: float

@export_category("Display (Player only)")
@export var display_name: String = "Name"
@export var preview: SpriteFrames = null

func modified(mods: Array[StatModifier]) -> Placeable:
	var copy := duplicate() as Placeable
	copy.cost = StatModifier.apply_mods(StatModifier.Stats.COST, copy.cost, mods)
	copy.size = StatModifier.apply_mods(StatModifier.Stats.SIZE, copy.size, mods)
	return copy
