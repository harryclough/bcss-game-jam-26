extends ProgressBar

var unit: Targetable

func setup(unit: Targetable, size: float):
	self.unit = unit
	self.max_value = unit.hp
	self.value = unit.hp
	
	var sb = StyleBoxFlat.new()
	sb.bg_color = unit.team.secondary_color
	add_theme_stylebox_override("fill", sb)
	
	visible = false
	unit.damaged.connect(_on_damaged)
	custom_minimum_size *= Vector2(size, 1.0)

func _on_hide():
	visible = false

func _on_damaged(amount: float):
	value = unit.hp
	visible = true
