class_name UnitData extends Placeable

@export var body_scene: PackedScene
@export var target_data: TargetData
@export var sounds: UnitAudioData

@export var weapon: Weapon
@export var targeting: TargetingBehaviour
@export var movement: MovementBehaviour

var unit_base_scene := preload("uid://dukixkyce1m22")  # unit.tscn

func spawn(planet: Planet, units_root: Node, position: Vector2, rotation: float) -> Unit:
	var unit := unit_base_scene.instantiate() as Unit
	if unit == null:
		push_error("Unit scene is not an instance of a unit.")
		return null
	unit.position = position
	unit.setup(self, planet, units_root)
	unit.body.rotation = rotation
	units_root.add_child(unit)
	return unit

func modified(mods: Array[StatModifier]) -> UnitData:
	var copy := super(mods) as UnitData
	copy.target_data = target_data.modified(mods)
	copy.weapon = weapon.modified(mods)
	copy.targeting = targeting.modified(mods)
	copy.movement = movement.modified(mods)
	return copy
