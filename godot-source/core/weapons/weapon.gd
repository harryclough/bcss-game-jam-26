class_name Weapon extends Resource

@export var range := 50.0
@export var base_cooldown := 2.0
@export var payload: Payload

var cooldown: float
var unit: Unit


@export_flags("Ship", "Platform", "Planet", "Barrier")
var preferred_targets: int = 0xFFFFFF

func is_preferred(target: Targetable) -> bool:
	return (target.target_types & preferred_targets) != 0


func setup(unit: Unit):
	self.unit = unit
	cooldown = base_cooldown / 2.0

func tick(delta: float):
	cooldown -= delta

func can_fire() -> bool:
	return cooldown <= 0.0

func fire():
	cooldown = base_cooldown
	if is_instance_valid(unit.target):
		_fire()

func _fire(): # Override in subclasses
	payload.apply(unit.target)
