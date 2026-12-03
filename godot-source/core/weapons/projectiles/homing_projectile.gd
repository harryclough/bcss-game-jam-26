class_name HomingProjectile extends Projectile 

func _physics_process(delta: float) -> void:
	if lifetime < 0:
		queue_free()
	lifetime -= delta
	
	if !is_instance_valid(target):
		position += delta * speed * Vector2.UP.rotated(rotation)
		return
	
	look_at(target.position)
	rotation += PI/2
	
	var diff := target.position - position
	var dist := diff.length()
	var offset := (target as Planet).outer_radius() if target is Planet else 0.0
	if (dist - offset) < delta * speed:
		_play_impact()
		payload.apply(target)
		queue_free()
		return
	position += delta * speed * (diff / dist)


func _ready() -> void:
	if self.target == null:
		push_error("Homing projectile spawned without target")
