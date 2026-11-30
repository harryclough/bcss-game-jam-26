class_name GroundMovement extends MovementBehaviour

var planet: Planet
var initial_angle: float

func setup(unit: Unit):
	self.unit = unit
	self.planet = unit.planet
	planet.died.connect(_on_planet_die)
	planet.shield_broken.connect(_on_shield_break)
	initial_angle = planet.get_angle_to(unit.position)
	unit.targetable = false

func move(delta: float):
	if not planet or not is_instance_valid(planet):
		return
	var rot = initial_angle + planet.rotation()
	unit.position = planet.radius * Vector2.UP.rotated(rot)
	unit.body.rotation = rot

func _on_planet_die(t):
	unit.kill()

func _on_shield_break(remaining: int):
	if remaining == 0:
		if unit.weapon:
			unit.weapon.base_cooldown /= Config.ground_cdr_boost
			unit.weapon.cooldown /= Config.ground_cdr_boost

func _on_state(state: StringName):
	pass
