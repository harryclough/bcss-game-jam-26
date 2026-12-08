class_name PlanetData extends Resource

@export var scene: PackedScene
@export var target_data: TargetData
@export var rotation_speed: float = 0.5

@export var shield_die_sound: AudioStream
@export var planet_die_sound: AudioStream

@export_category("Shields")
@export var shield_armor: Armor

@export var shield_scene: PackedScene
@export var shield_sprite_radius: float = 336
@export var generator_unit: UnitData
@export var generator_radius: float = 50
@export_range(0, 360, 1, "radians_as_degrees")
var generator_angle: float = 0.0
@export var shields: Array[ShieldData] = []

@export var base_hp_color: Color
@export var shield_hp_color: Color

func spawn(units_root: Node, upgrades: UpgradeSet) -> Planet:
	var planet := scene.instantiate() as Planet
	units_root.add_child(planet)
	# The planet can't be targeted by upgrades, so it only gets untargeted ones.
	# The generator is a unit, so Planet.setup gives it the full UpgradeSet instead.
	var data := modified(upgrades.untargeted_modifiers())
	planet.setup(data, units_root, upgrades)
	return planet

# HP applies to the planet and every shield layer; armour stats apply to both armours
func modified(mods: Array[StatModifier]) -> PlanetData:
	var copy := duplicate() as PlanetData
	copy.target_data = target_data.modified(mods)
	if shield_armor:
		copy.shield_armor = shield_armor.modified(mods)
	var new_shields: Array[ShieldData] = []
	for shield in shields:
		new_shields.append(shield.modified(mods))
	copy.shields = new_shields
	return copy
