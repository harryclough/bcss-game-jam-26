class_name LevelEnemies extends Resource

@export var placements: Array[EnemyPlacement] = []

func spawn_all(planet: Planet, units_root: Node, upgrades: UpgradeSet) -> void:
	for placement in placements:
		placement.spawn(planet, units_root, upgrades)
