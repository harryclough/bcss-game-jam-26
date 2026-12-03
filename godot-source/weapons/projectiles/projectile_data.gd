class_name ProjectileData extends Placeable


@export var scene: PackedScene
@export var payload: Payload
@export var speed: float = 250
@export var lifetime: float = 4
@export var impact_sound: AudioStream

func spawn(team: TeamData, units_root: Node, position: Vector2, rotation: float) -> void:
	launch(team, units_root, position, rotation - PI/2)

func launch(team: TeamData, units_root: Node, position: Vector2, rotation: float,
		target: Targetable = null, payload_override: Payload = null) -> void:
	var projectile := scene.instantiate() as Projectile
	if payload_override:
		payload = payload_override
	projectile.setup(self, position, rotation, team, target)
	projectile.scale = Vector2.ONE * size
	units_root.add_child(projectile)
