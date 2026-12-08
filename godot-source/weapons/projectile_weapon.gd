class_name ProjectileWeapon extends Weapon

@export var data: ProjectileData

func modified(mods: Array[StatModifier]) -> Weapon:
	var copy := super(mods) as ProjectileWeapon
	copy.data = data.modified(mods)
	return copy

func _fire() -> void:
	var rot := (unit.target.position - unit.position).angle() + PI/2
	data.launch(unit.team, unit.units_root, unit.position, rot,
			payload, unit.target)
