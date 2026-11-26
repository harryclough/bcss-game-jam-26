class_name Weapon extends Resource

@export var range := 50.0
@export var base_cooldown := 2.0
@export var payload: Payload

var cooldown: float
var unit: Unit


@export_flags("Ship", "Platform", "Structure")
var valid_target_types: int = 0xFFFFFF

enum TargetType {
	SHIP      = 1 << 0,  # 1
	PLATFORM  = 1 << 1,  # 2
	STRUCTURE = 1 << 2,  # 4
	#SHIELDED  = 1 << 3,  # 8
	#UNDEAD    = 1 << 4,  # 16
}

func can_target(target: Node) -> bool:
	if not "target_types" in target:
		return false
	return (target.target_types & valid_target_types) != 0


func setup(unit: Unit):
	self.unit = unit
	cooldown = base_cooldown

func tick(delta: float):
	cooldown -= delta

func can_fire() -> bool:
	return cooldown <= 0.0

func fire():
	cooldown = base_cooldown
	if is_instance_valid(unit.target):
		_fire()

func _fire(): # Override in subclasses
	payload.trigger(unit.target)
