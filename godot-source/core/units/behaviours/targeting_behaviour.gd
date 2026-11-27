class_name TargetingBehaviour extends Resource

var unit: Unit

func setup(unit: Unit):
	self.unit = unit

func find_target(delta: float):
	var closest = INF
	var current_preferred = false
	for target in unit.units_root.get_children():
		var is_valid_target = (
			target is Targetable and
			unit.is_hostile(target)
		)
		if !is_valid_target:
			continue
		var target_preferred = unit.weapon.is_preferred(target)
		if current_preferred and not target_preferred:
			continue
			
		var dist_sqr = unit.position.distance_squared_to(target.position)
		if dist_sqr < closest or (target_preferred and not current_preferred):
			unit.target = target
			closest = dist_sqr
			current_preferred = target_preferred
