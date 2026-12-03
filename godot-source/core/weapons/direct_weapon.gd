class_name DirectWeapon extends Weapon

func _fire() -> void:
	payload.apply(unit.target)
