class_name EnemyPlacement extends Resource

func spawn(_planet: Planet, _units_root: Node, _upgrades: UpgradeSet) -> void:
	push_error("Abstract method called.")
