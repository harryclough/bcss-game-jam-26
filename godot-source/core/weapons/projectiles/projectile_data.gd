class_name ProjectileData extends Placeable


@export var scene: PackedScene
@export var payload: Payload
@export var speed: float = 250
@export var lifetime: float = 4

func spawn(team: TeamData, units_root: Node, position: Vector2, rotation: float):
	launch(team, units_root, position, rotation - PI/2)

func launch(team: TeamData, units_root: Node, position: Vector2, rotation: float, target: Targetable = null):
	var projectile = scene.instantiate() as Projectile
	if projectile == null:
		push_error("Projectile scene is not an instance of a projectile.")
		return
	projectile.speed = speed
	projectile.lifetime = lifetime
	projectile.setup(position, rotation, payload, team, target)
	projectile.scale = Vector2.ONE * size
	print(size)
	units_root.add_child(projectile)
