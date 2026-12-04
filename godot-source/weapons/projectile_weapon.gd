class_name ProjectileWeapon extends Weapon

@export var data: ProjectileData

func _fire() -> void:
	var rot := (unit.target.position - unit.position).angle() + PI/2
	data.launch(unit.team, unit.units_root, unit.position, rot,
			payload, unit.target)
