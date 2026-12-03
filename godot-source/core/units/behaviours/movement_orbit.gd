class_name OrbitMovement extends MovementBehaviour

var orbit_radius: float = 250
var orbit_radians: float = 0

var combat_cooldown := 0.0

@export_range(0, 1) var combat_slow_factor: float = 0.35

func setup(unit: Unit) -> void:
	super.setup(unit)
	var offset := unit.position - unit.planet.position
	if offset == Vector2.ZERO:
		push_warning("Orbital radius set to 0")
		offset = Vector2.UP
	orbit_radius = offset.length()
	orbit_radians = Vector2.UP.angle_to(offset)
	unit.damaged.connect(_on_damaged)
	
func move(delta: float) -> void:
	if unit.planet and is_instance_valid(unit.planet):
		if unit.target and unit.in_range():
			unit.body.look_at(unit.target.position)
			unit.body.rotation += PI/2
			reset_cooldown()
		else:
			unit.body.rotation = orbit_radians

		var slowdown := 1.0
		if combat_cooldown > 0:
			slowdown = combat_slow_factor
		
		orbit_radians += delta * slowdown * speed / orbit_radius
		unit.position = unit.planet.position + orbit_radius * Vector2.UP.rotated(orbit_radians)
	else:
		unit.position += delta * speed * Vector2.RIGHT.rotated(orbit_radians)
	
	combat_cooldown -= delta

func reset_cooldown() -> void:
	combat_cooldown = Config.orbit_slow_cooldown

func _on_damaged(_amount: float) -> void:
	reset_cooldown()
