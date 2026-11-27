class_name UnitData extends Resource

@export var cost := 10.
@export var body_scene: PackedScene
@export var target_data: TargetData

@export_group("Combat")
@export var weapon: Weapon
@export var targeting: TargetingBehaviour
@export var movement: MovementBehaviour
