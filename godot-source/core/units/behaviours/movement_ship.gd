class_name ShipMovement extends MovementBehaviour

const DESIRED_RANGE = 0.95

func move(delta: float):
	if !unit.target:
		return
	var target: Targetable = unit.target
	
	unit.body.look_at(target.position)
	unit.body.rotation += PI/2
	
	var target_dist = unit.position.distance_to(target.position)
	var desired_range = DESIRED_RANGE * unit.weapon.range
	if target is Planet:
		desired_range += target.outer_radius()
	if target_dist >= desired_range:
		var effective_speed = min(speed * delta, target_dist - desired_range)
		unit.position += effective_speed * unit.position.direction_to(target.position)
		
