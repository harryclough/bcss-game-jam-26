class_name MovementBehaviour extends Resource

@export var speed: float = 40.0
var unit: Unit

func setup(unit: Unit):
	self.unit = unit
	unit.state_changed.connect(_on_state)
	speed *=  1 + randf_range(-1, 1) * Config.speed_variance

func move(delta: float):
	pass

func _on_state(state: StringName):
	pass
	
