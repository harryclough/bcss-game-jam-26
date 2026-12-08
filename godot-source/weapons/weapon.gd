class_name Weapon extends Resource

enum DamageType {
	GUN     = 0,
	CANNON  = 1,
	MISSILE = 2,
	ROCKET  = 3,
	DROPPOD = 4,
}

@export var damage      := 10.0
@export var damage_type := DamageType.GUN
@export var fire_rate   := 0.5
@export var range       := 50.0
@export var shield_pen  := 0
@export var payload: Payload

var cooldown: float
var unit: Unit

@export_flags("Ship", "Platform", "Planet", "Shield", "Shield Generator")
var preferred_targets: int = 0xFFFFFF

func is_preferred(target: Targetable) -> bool:
	return (target.target_types() & preferred_targets) != 0

func can_pen_shield(target: Targetable) -> bool:
	if not unit.planet or not is_instance_valid(unit.planet):
		return true
	var target_depth := unit.planet.target_shield_depth(target)
	return target_depth <= shield_pen

func setup(unit: Unit) -> void:
	self.unit = unit
	if not payload:
		payload = Payload.new()
	payload.damage = damage
	payload.damage_type = damage_type
	cooldown = randf() / fire_rate

func tick(delta: float) -> void:
	cooldown -= delta

func can_fire() -> bool:
	return cooldown <= 0.0

func fire() -> void:
	var variance := 1 + randf_range(-1, 1) * Config.cooldown_variance
	cooldown = variance / fire_rate
	if is_instance_valid(unit.target):
		_fire()

func _fire() -> void: # Override in subclasses
	pass

func modified(mods: Array[StatModifier]) -> Weapon:
	var copy := duplicate() as Weapon
	copy.damage    = StatModifier.apply_mods(StatModifier.Stats.DAMAGE, damage, mods)
	copy.fire_rate = StatModifier.apply_mods(StatModifier.Stats.FIRE_RATE, fire_rate, mods)
	copy.range     = StatModifier.apply_mods(StatModifier.Stats.RANGE, range, mods)
	# setup() writes damage into the payload, so the copy needs its own
	if payload:
		copy.payload = payload.duplicate()
	return copy
