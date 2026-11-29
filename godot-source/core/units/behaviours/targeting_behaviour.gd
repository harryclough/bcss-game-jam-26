class_name TargetingBehaviour extends Resource

var unit: Unit

const NEAR_THRESHOLD = 2.0
const NEAR_NOISE     = 0.25
const FAR_NOISE      = 1.5
const NOISE          = 0.5

func setup(unit: Unit):
	self.unit = unit

func update(delta: float):
	if not is_instance_valid(unit.target):
		unit.target = null
	if should_retarget():
		var target = find_best()
		unit.target = target
		if target is Planet:
			target.shield_broken.connect(_on_shield_broken)

func deselect_target():
	if unit.target is Planet:
		unit.target.shield_broken.disconnect(_on_shield_broken)
	unit.target = null

func _on_shield_broken(remaining: int):
	if is_instance_valid(unit):
		deselect_target()

# Override points
func should_retarget() -> bool:
	return unit.target == null

func is_candidate(t: Targetable) -> bool:
	return unit.is_hostile(t) and t.is_targetable() and unit.weapon.can_pen_shield(t)

func find_best() -> Targetable:
	var best: Targetable = null
	var best_preferred := false
	var best_dist := INF
	for node in unit.units_root.get_children():
		if node is not Targetable or not is_candidate(node):
			continue
		var preferred := unit.weapon.is_preferred(node)
		var dist := unit.position.distance_squared_to(node.position)
		
		# Add slight randomness
		#if dist < unit.weapon.range * NEAR_THRESHOLD:
			#dist = randf_range(NEAR_NOISE, FAR_NOISE) * (unit.weapon.range * NEAR_THRESHOLD)
		#else:
		dist *= 1 + randf_range(-NOISE, 2 * NOISE)
		
		if (preferred and not best_preferred) or (preferred == best_preferred and dist < best_dist):
			best = node
			best_preferred = preferred
			best_dist = dist
	return best
