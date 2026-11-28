class_name DirectWeapon extends Weapon

@export var payload: Payload

func _fire(): # Override in subclasses
	payload.apply(unit.target)
