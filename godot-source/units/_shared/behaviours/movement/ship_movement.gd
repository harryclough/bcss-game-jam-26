class_name ShipMovement extends MovementBehaviour

const SLOW_RADIUS   := 20.0

@export var separation_radius := 25.0
var separation_strength := 1.5

var planet_margin := 16.0
var planet_strength := 3.0
var planet_tangent_strength := 1.0

var _orbit_side := 0  # Which side should we be pushed round

func setup(unit: Unit) -> void:
	super.setup(unit)
	speed *=  1 + randf_range(-1, 1) * Config.speed_variance

func move(delta: float) -> void:
	var seek_dir := Vector2.ZERO
	var velocity := Vector2.ZERO
	
	if !unit.target:
		return
	var target: Targetable = unit.target
	
	seek_dir = unit.position.direction_to(unit.target.position)
	var target_dist := unit.position.distance_to(target.position)
	var desired_range := unit.weapon.range - SLOW_RADIUS
	if target is Planet:
		target_dist -= (target as Planet).outer_radius()
	
	var diff: float = target_dist - desired_range
	var seek_speed := speed * clampf(diff / SLOW_RADIUS, 0.0, 1.0)
	
	if target_dist >= desired_range:
		velocity = seek_speed * seek_dir
	velocity += _separation() * seek_speed * separation_strength
	velocity += _planet_push(seek_dir) * seek_speed
	unit.position += velocity.limit_length(speed) * delta
	
	if target_dist < unit.weapon.range or _orbit_side == 0:
		unit.body.look_at(target.position)
		unit.body.rotation += PI/2
	else:
		var offset := unit.position - unit.planet.position
		unit.body.rotation = offset.orthogonal().angle() + PI/2 * _orbit_side


func _planet_push(seek_dir: Vector2) -> Vector2:
	var planet := unit.planet
	if planet == null or planet.team.team_id == unit.team.team_id:
		return Vector2.ZERO
	var offset: Vector2 = unit.position - planet.position
	var d := offset.length()
	var surface := planet.radius_at_depth(unit.weapon.shield_pen)
	if d >= surface + planet_margin:
		_orbit_side = 0
		return Vector2.ZERO
	if d < 0.01:
		offset = Vector2.RIGHT.rotated(randf() * TAU)
		d = 1.0
	var out := offset / d
	var depth := clampf((surface + planet_margin - d) / planet_margin, 0.0, 1.0)
	var push := out * depth * planet_strength

	# Tangential nudge: only if we're trying to go *through* the planet,
	# and not when the planet is the target itself.
	var heading_in := seek_dir.dot(-out) > 0.0
	if heading_in and unit.target != planet:
		var tangent := out.orthogonal()
		if _orbit_side == 0:
			var to_target := unit.target.position - planet.position
			_orbit_side = 1 if tangent.dot(to_target) >= 0.0 else -1
		push += tangent * _orbit_side * planet_tangent_strength
	return push

func _separation() -> Vector2:
	var push := Vector2.ZERO
	var rad_2 := separation_radius * separation_radius
	for node: Node in unit.units_root.get_children():
		var other := node as Unit
		if other == null or other == unit:
			continue
		
		var offset := unit.position - other.position
		var dist_2 := offset.length_squared()
		if dist_2 >= rad_2:
			continue
		if dist_2 < 0.01:   # exactly stacked, e.g. spawned on the same spot
			offset = Vector2.RIGHT.rotated(randf() * TAU)
			dist_2 = 1.0
		push += offset / sqrt(dist_2) * (1.0 - dist_2 / rad_2)   # stronger when closer
	return push
