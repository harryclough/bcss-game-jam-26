class_name Hurtbox
extends Area2D

enum DamageType {
	STANDARD,
}

signal damaged(amount: float, type: DamageType)

func take_damage(damage: float, type: DamageType):
	damaged.emit(damage, type)
