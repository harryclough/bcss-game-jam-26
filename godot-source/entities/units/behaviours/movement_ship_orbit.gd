class_name ShipOrbitMovement extends MovementBehaviour

const DESIRED_RANGE = 0.95

func move(delta: float):
	print("bang")
	if !unit.target:
		return
	var target: Unit = unit.target
	
	unit.body.look_at(target.position)
	unit.body.rotation += PI/2
	
	var theta = unit.planet.get_angle_to(unit.position)
	var t = sin(theta)
	print(theta)
	var tangent = sign(t) * Vector2((-target.position.y + unit.position.y), target.position.x - unit.position.x)
	#var direction = lerp()
	unit.position += speed * delta * tangent.normalized()
		
