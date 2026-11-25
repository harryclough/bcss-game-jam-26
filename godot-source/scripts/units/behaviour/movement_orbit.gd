class_name MovementOrbit extends MovementBehaviour

@export var orbit_radius: float = 250
@export var orbit_radians: float = 0

func setup(unit: Unit):
	super.setup(unit)
	unit.position = unit.planet.position
	
func move(delta: float):
	orbit_radians += delta * speed / orbit_radius
	
	unit.position = unit.planet.position + orbit_radius * Vector2.UP.rotated(orbit_radians)
	unit.body.rotation = orbit_radians
