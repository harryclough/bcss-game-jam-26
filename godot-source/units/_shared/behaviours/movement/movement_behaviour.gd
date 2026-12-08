class_name MovementBehaviour extends Resource

@export var speed: float = 40.0
var unit: Unit

func setup(unit: Unit) -> void:
	self.unit = unit
	unit.state_changed.connect(_on_state)

func move(_delta: float) -> void:
	pass

func _on_state(_state: StringName) -> void:
	pass
	
func modified(mods: Array[StatModifier]) -> MovementBehaviour:
	var copy := duplicate() as MovementBehaviour
	copy.speed = StatModifier.apply_mods(StatModifier.Stats.SPEED, speed, mods)
	return copy
