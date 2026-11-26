class_name Rocket extends Projectile

@export var speed: float = 10.0
@export var lifetime: float = 4.0

var velocity = Vector2()

func setup(pos: Vector2, rot: float, payload: Payload, team: TeamData,
		at: Unit = null):
	super.setup(pos, rot, payload, team, at)
	velocity = Vector2.UP.rotated(rot) * speed
	$Collider.area_entered.connect(on_collision)
	$Collider.collision_layer = team.collision_layer
	$Collider.collision_mask = team.collision_mask

func on_collision(area: Area2D):
	if area is Hurtbox:
		payload.trigger(area)
		queue_free()

func _physics_process(delta: float) -> void:
	position += delta * velocity
	lifetime -= delta
	if lifetime <= 0:
		queue_free()
