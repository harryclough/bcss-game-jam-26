class_name Payload extends Resource

@export var damage: float = 5
@export var damage_type: DamageType = DamageType.STANDARD

enum DamageType {
	STANDARD,
}

func trigger(target):
	target.take_damage(damage, damage_type)
