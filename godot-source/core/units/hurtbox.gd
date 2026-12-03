class_name Hurtbox
extends Area2D

enum DamageType {
	STANDARD,
}

var target: Targetable
func setup(target: Targetable) -> void:
	self.target = target
