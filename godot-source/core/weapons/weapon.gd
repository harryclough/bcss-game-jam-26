class_name Weapon extends Resource

@export var payload: Payload
@export var range := 50.0
@export var base_cooldown := 2.0
@export var shield_pen := 0

var cooldown: float
var unit: Unit

@export_flags("Ship", "Platform", "Planet", "Shield", "Shield Generator")
var preferred_targets: int = 0xFFFFFF

func is_preferred(target: Targetable) -> bool:
	return (target.target_types & preferred_targets) != 0

func can_pen_shield(target: Targetable) -> bool:
	if not unit.planet or not is_instance_valid(unit.planet):
		return true
	var target_depth := unit.planet.target_shield_depth(target)
	return target_depth <= shield_pen

func setup(unit: Unit) -> void:
	self.unit = unit
	cooldown = randf() * base_cooldown

func tick(delta: float) -> void:
	cooldown -= delta

func can_fire() -> bool:
	return cooldown <= 0.0

func fire() -> void:
	var variance := 1 + randf_range(-1, 1) * Config.cooldown_variance
	cooldown = base_cooldown * variance
	if is_instance_valid(unit.target):
		_fire()

func _fire() -> void: # Override in subclasses
	pass
