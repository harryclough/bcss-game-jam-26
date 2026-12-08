class_name PlaceableProjectile extends Placeable

@export var damage := 10.0
@export var damage_type := Weapon.DamageType.MISSILE
@export var payload: Payload
@export var projectile_data: ProjectileData

func spawn(team: TeamData, units_root: Node, position: Vector2, rotation: float) -> void:
	var projectile := projectile_data.launch(
		team, units_root, position, rotation - PI/2, payload)
	payload.setup(damage, damage_type)
	projectile.scale = size * Vector2.ONE

func modified(mods: Array[StatModifier]) -> Placeable:
	var copy := super(mods) as PlaceableProjectile
	copy.damage = StatModifier.apply_mods(StatModifier.Stats.DAMAGE, damage, mods)
	copy.projectile_data = projectile_data.modified(mods)
	# spawn() writes damage into the payload, so the copy needs its own
	if payload:
		copy.payload = payload.duplicate()
	return copy
