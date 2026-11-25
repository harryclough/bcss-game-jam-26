extends Enemy

@export var orbital_radius = 200
@export var rotation_speed = TAU/10
@export var initial_rotation = 0.0

func _ready():
	super._ready()
	position = planet.position
	$Offset.position = orbital_radius * Vector2.UP
	rotation = initial_rotation

func _process(delta: float):
	rotation += rotation_speed * delta
