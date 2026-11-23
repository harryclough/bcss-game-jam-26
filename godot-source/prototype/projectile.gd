class_name Projectile
extends Node2D


@export var speed: float = 10.0
@export var damage: float = 10.0

var velocity = Vector2()

func _ready():
	$Collider.area_entered.connect(on_collision)

func init(position: Vector2, rotation: float):
	self.position = position
	self.rotation = rotation
	velocity = Vector2.UP.rotated(rotation) * speed

func on_collision(area: Area2D):
	if area is Hurtbox:
		area.take_damage(damage, Hurtbox.DamageType.STANDARD)
		queue_free()

func _physics_process(delta: float) -> void:
	position += delta * velocity
