class_name ColliderProjectile extends Projectile

var velocity = Vector2()

func setup(data: ProjectileData, pos: Vector2, rot: float, team: TeamData,
		at: Targetable = null):
	super.setup(data, pos, rot, team, at)
	velocity = Vector2.UP.rotated(rot) * speed
	$Collider.area_entered.connect(on_collision)
	$Collider.collision_layer = team.collision_layer
	$Collider.collision_mask = team.collision_mask

func on_collision(area: Area2D):
	if area is Hurtbox:
		_play_impact()
		payload.apply(area.target)
		queue_free()

func _physics_process(delta: float) -> void:
	position += delta * velocity
	lifetime -= delta
	if lifetime <= 0:
		queue_free()
