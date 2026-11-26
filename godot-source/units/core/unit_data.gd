class_name UnitData extends Resource

@export_group("Identity")
@export var display_name := "Unit"
@export var cost := 10.
@export var team_data: TeamData

@export_group("Survival")
@export var max_hp := 10.
@export var armor := 0.

@export_group("Movement")
@export var movement: MovementBehaviour

@export_group("Combat")
@export_flags("Ship", "Platform", "Structure")
var target_types: int = 0
@export var weapon: Weapon
@export var targeting: TargetingBehaviour

@export_group("Visuals")
@export var body_scene: PackedScene
