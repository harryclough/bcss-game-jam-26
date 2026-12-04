class_name PlaceableProjectile extends Placeable

@export var payload: Payload
@export var projectile_data: ProjectileData

func spawn(team: TeamData, units_root: Node, position: Vector2, rotation: float) -> void:
	var projectile := projectile_data.launch(
		team, units_root, position, rotation - PI/2, payload)
	projectile.scale = size * Vector2.ONE
