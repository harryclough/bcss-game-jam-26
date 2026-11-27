class_name HomingProjectile extends Projectile 

func _physics_process(delta: float) -> void:
	if !is_instance_valid(target):
		position += delta * speed * Vector2.UP.rotated(rotation)
		return
	
	look_at(target.position)
	rotation += PI/2
	
	var offset = target.position - position
	var dist = offset.length()
	if dist < delta * speed:
		payload.trigger(target)
		queue_free()
		return
	position += delta * speed * (offset / dist)
	
	if lifetime < 0:
		queue_free()
	lifetime -= delta

func _ready():
	if self.target == null:
		push_error("Homing projectile spawned without target")
