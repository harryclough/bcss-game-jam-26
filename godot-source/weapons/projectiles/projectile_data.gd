class_name ProjectileData extends Resource


@export var scene: PackedScene
@export var speed: float = 250
@export var lifetime: float = 4
@export var impact_sound: AudioStream

var payload: Payload

func modified(mods: Array[StatModifier]) -> ProjectileData:
	var copy := duplicate() as ProjectileData
	copy.speed = StatModifier.apply_mods(StatModifier.Stats.PROJECTILE_SPEED, speed, mods)
	return copy

func launch(team: TeamData, units_root: Node, position: Vector2, rotation: float,
		payload: Payload, target: Targetable = null) -> Projectile:
	var projectile := scene.instantiate() as Projectile
	self.payload = payload
	projectile.setup(self, position, rotation, team, target)
	units_root.add_child(projectile)
	return projectile
