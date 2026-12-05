class_name PlanetData extends Resource

@export var scene: PackedScene
@export var target_data: TargetData
@export var rotation_speed: float = 0.5

@export var shield_die_sound: AudioStream
@export var planet_die_sound: AudioStream

@export_category("Shields")
@export var shield_dmg_mults: Dictionary[Weapon.DamageType, float]

@export var shield_scene: PackedScene
@export var shield_sprite_radius: float = 336
@export var generator_unit: UnitData
@export var generator_radius: float = 50
@export_range(0, 360, 1, "radians_as_degrees")
var generator_angle: float = 0.0
@export var shields: Array[ShieldData] = []

@export var base_hp_color: Color
@export var shield_hp_color: Color

func spawn(units_root: Node) -> Planet:
	var planet := scene.instantiate() as Planet
	units_root.add_child(planet)
	planet.setup(self, units_root)
	return planet
