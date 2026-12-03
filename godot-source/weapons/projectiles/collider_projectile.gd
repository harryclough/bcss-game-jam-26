class_name ColliderProjectile extends Projectile

var velocity := Vector2()

func setup(data: ProjectileData, pos: Vector2, rot: float, team: TeamData,
		at: Targetable = null) -> void:
	super.setup(data, pos, rot, team, at)
	velocity = Vector2.UP.rotated(rot) * speed
	# Called before entering the tree, so @onready vars aren't available yet
	var collider: Area2D = $Collider
	collider.area_entered.connect(on_collision)
	collider.collision_layer = team.collision_layer
	collider.collision_mask = team.collision_mask

func on_collision(area: Area2D) -> void:
	if area is Hurtbox:
		_play_impact()
		payload.apply((area as Hurtbox).target)
		queue_free()

func _physics_process(delta: float) -> void:
	position += delta * velocity
	lifetime -= delta
	if lifetime <= 0:
		queue_free()
