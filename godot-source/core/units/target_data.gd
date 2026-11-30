class_name TargetData extends Resource

@export var team: TeamData
@export var max_hp := 10.0
@export var armor_type: Targetable.ArmorType
@export_flags("Ship", "Platform", "Planet", "Shield", "Shield Generator")
var classed_as: int = 0
