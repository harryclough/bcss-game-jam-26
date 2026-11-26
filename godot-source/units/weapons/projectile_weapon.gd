class_name ProjectileWeapon extends Weapon

@export var projectile_scene: PackedScene

func _fire():
	var proj_inst: Projectile = projectile_scene.instantiate()
	var rot = unit.position.angle_to(unit.target.position)
	proj_inst.setup(unit.position, rot, payload, unit.stats.team_data, unit.target)
	unit.units_root.add_child(proj_inst)
