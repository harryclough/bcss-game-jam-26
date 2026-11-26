class_name TargetingBehaviour extends Resource

var unit: Unit

func setup(unit: Unit):
	self.unit = unit

func find_target(delta: float):
	var closest = INF
	for other in unit.units_root.get_children():
		if other is Unit and unit.is_hostile(other):
			var dist_sqr = unit.position.distance_squared_to(other.position)
			if dist_sqr < closest:
				unit.target = other
				closest = dist_sqr
