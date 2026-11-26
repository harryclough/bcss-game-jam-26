extends ProgressBar

var unit: Unit

func setup(unit: Unit):
	self.unit = unit
	self.max_value = unit.stats.max_hp
	
	var sb = StyleBoxFlat.new()
	sb.bg_color = unit.stats.team_data.secondary_color
	add_theme_stylebox_override("fill", sb)
	
	unit.damaged.connect(_on_damaged)

func _process(delta: float) -> void:
	rotation = 0

func _on_damaged(amount: float):
	value = unit.hp
