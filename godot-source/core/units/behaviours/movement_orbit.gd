class_name OrbitMovement extends MovementBehaviour

#@export var orbit_radius: float = 250
var orbit_radius: float = 250
#@export var orbit_radians: float = 0
var orbit_radians: float = 0

@export_range(0, 1) var combat_slow_factor: float = 0.5

func setup(unit: Unit):
	super.setup(unit)
	var offset = unit.position - unit.planet.position
	if offset == Vector2.ZERO:
		push_warning("Orbital radius set to 0")
		offset = Vector2.UP
	orbit_radius = offset.length()
	orbit_radians = Vector2.UP.angle_to(offset)
	
func move(delta: float):
	if unit.planet and is_instance_valid(unit.planet):
		var slowdown = 1.0
		if unit.target and unit.in_range():
			unit.body.look_at(unit.target.position)
			unit.body.rotation += PI/2
			slowdown = combat_slow_factor
		else:
			unit.body.rotation = orbit_radians
		
		orbit_radians += delta * slowdown * speed / orbit_radius
		unit.position = unit.planet.position + orbit_radius * Vector2.UP.rotated(orbit_radians)
	else:
		unit.position += delta * speed * Vector2.RIGHT.rotated(orbit_radians)
