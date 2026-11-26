extends Node

@export var planet: Planet

func _ready():
	for child in get_children():
		if child is Unit:
			var unit: Unit = child
			unit.setup(unit.stats, planet, self)
