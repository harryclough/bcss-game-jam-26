class_name DirectWeapon extends Weapon

func _fire():
	payload.apply(unit.target)
