class_name TargetingBehaviour extends Resource

var unit: Unit

func setup(unit: Unit):
	self.unit = unit

func find_target(delta: float):
	var closest = INF
	for target in unit.units_root.get_children():
		var is_valid_target = (
			target is Unit and
			unit.is_hostile(target) and
			unit.weapon.can_target(target)
		)
		if is_valid_target:
			var dist_sqr = unit.position.distance_squared_to(target.position)
			if dist_sqr < closest:
				unit.target = target
				closest = dist_sqr
