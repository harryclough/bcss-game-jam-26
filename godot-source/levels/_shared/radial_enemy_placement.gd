class_name RadialEnemyPlacement extends EnemyPlacement

@export var radius: int = 100
@export_range(0, 360, 1, "radians_as_degrees") var initial_angle: float = 0.0
@export var count: int = 1
@export var enemy_data: UnitData

func spawn(planet: Planet, units_root: Node, upgrades: UpgradeSet) -> void:
	if count <= 0:
		return
	var data := upgrades.apply(enemy_data) as UnitData
	for i in count:
		var angle := initial_angle + i * TAU / count
		var offset := (planet.radius + radius) * Vector2.UP.rotated(angle)
		var pos := planet.position + offset
		data.spawn(planet, units_root, pos, 0)
