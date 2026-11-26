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
@export var damage := 1.
@export var damage_type := Hurtbox.DamageType.STANDARD
@export var attack_range := 32.0
@export var attack_cooldown := 1.0
#@export var sight_range := 200.0
@export var targeting: TargetingBehaviour
@export var projectile: PackedScene

@export_group("Visuals")
@export var body_scene: PackedScene
