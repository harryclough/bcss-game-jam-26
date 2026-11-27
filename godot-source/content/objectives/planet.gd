class_name Planet extends Targetable

@export var _hp := 100.0
@export var _team: TeamData

@export var radius = 64

@export_flags("Ship", "Platform", "Structure")
var _target_types: int = TargetType.STRUCTURE

@onready var hurtbox: Hurtbox = $Hurtbox


func _ready():
	hurtbox.damaged.connect(take_damage)
	hp = _hp
	team = _team
	target_types = _target_types
