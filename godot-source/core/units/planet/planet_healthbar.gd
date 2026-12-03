class_name PlanetHealthBar extends ProgressBar

var planet: Planet

var sb: StyleBoxFlat
var shield_color: Color
var hp_color: Color

func setup(planet: Planet, hp_color: Color, shield_color: Color) -> void:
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
	

func _on_damaged(_amount: float) -> void:
	value = planet.outer_hp()

func _on_shield_destroyed(remaining: int) -> void:
	max_value = planet.outer_hp()
	value = planet.outer_hp()
	recolor(remaining > 0)

func recolor(has_shield: bool) -> void:
	sb.bg_color = shield_color if has_shield else hp_color
