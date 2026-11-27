extends ProgressBar

var unit: Targetable
var initial_rotation: float

func setup(unit: Targetable):
	self.unit = unit
	self.max_value = unit.hp
	self.value = unit.hp
	self.initial_rotation = rotation
	
	var sb = StyleBoxFlat.new()
	sb.bg_color = unit.team.secondary_color
	add_theme_stylebox_override("fill", sb)
	
	unit.damaged.connect(_on_damaged)

#func _process(delta: float) -> void:
	#rotation = initial_rotation

func _on_damaged(amount: float):
	value = unit.hp
  
