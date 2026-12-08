class_name AppliedUpgrade extends Resource

@export var upgrade: Upgrade
@export var target: Placeable   # null = every unit


func applies_to(placeable: Placeable) -> bool:
	return target == null or target == placeable
