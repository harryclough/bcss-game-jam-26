extends ProgressBar

var planet: Planet

var sb: StyleBox
var shield_color: Color
var hp_color: Color

func setup(planet: Planet, hp_color: Color, shield_color: Color):
	self.planet = planet
	self.max_value = planet.outer_hp()
	self.value = planet.outer_hp()
	
	self.shield_color = shield_color
	self.hp_color = hp_color
	
	sb = StyleBoxFlat.new()
	add_theme_stylebox_override("fill", sb)
	recolor(planet.shield_depth() > 0)
	
	planet.damaged.connect(_on_damaged)
	planet.shield_damaged.connect(_on_damaged)
	planet.shield_broken.connect(_on_shield_destroyed)
	

func _on_damaged(amount: float):
	value = planet.outer_hp()

func _on_shield_destroyed(remaining: int):
	max_value = planet.outer_hp()
	value = planet.outer_hp()
	recolor(remaining > 0)

func recolor(has_shield: bool):
	sb.bg_color = shield_color if has_shield else hp_color
