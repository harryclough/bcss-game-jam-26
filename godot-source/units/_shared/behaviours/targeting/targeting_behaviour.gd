class_name TargetingBehaviour extends Resource

var unit: Unit


func setup(unit: Unit) -> void:
	self.unit = unit

func update(_delta: float) -> void:
	if not is_instance_valid(unit.target):
		unit.target = null
	if should_retarget():
		var target := find_best()
		unit.target = target
		if target is Planet:
			(target as Planet).shield_broken.connect(_on_shield_broken)

func deselect_target() -> void:
	if unit.target is Planet:
		(unit.target as Planet).shield_broken.disconnect(_on_shield_broken)
	unit.target = null

func _on_shield_broken(_remaining: int) -> void:
	if is_instance_valid(unit):
		deselect_target()

# Override points
func should_retarget() -> bool:
	return unit.target == null

func is_candidate(t: Targetable) -> bool:
	return unit.is_hostile(t) and t.is_targetable() and unit.weapon.can_pen_shield(t)

# We will always go for our priority targets first
# After that, scale distance by our damage multiplier
func find_best() -> Targetable:
	var noise := Config.targeting_distance_noise
	
	var best: Targetable = null
	var best_preferred := false
	var best_dist_2 := INF
	for child in unit.units_root.get_children():
		var node := child as Targetable
		if node == null or not is_candidate(node):
			continue
		var preferred := unit.weapon.is_preferred(node)
		var dist_2 := unit.position.distance_squared_to(node.position)
		
		dist_2 *= 1 + randf_range(-noise, 2 * noise)
		if unit.weapon.payload:
			var damage_mult := node.damage_mult(unit.weapon.damage_type)
			dist_2 /= damage_mult * damage_mult
		
		if (preferred and not best_preferred) or (preferred == best_preferred and dist_2 < best_dist_2):
			best = node
			best_preferred = preferred
			best_dist_2 = dist_2
	return best

func modified(_mods: Array[StatModifier]) -> TargetingBehaviour:
	# No stats yet
	return duplicate()
