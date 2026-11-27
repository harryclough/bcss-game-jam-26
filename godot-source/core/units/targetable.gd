class_name Targetable extends Node2D

signal damaged(amount: float)
signal died(unit: Unit)

var hp: float
var team: TeamData
var target_types: int = 0

enum TargetType {
	SHIP      = 1 << 0,  # 1
	PLATFORM  = 1 << 1,  # 2
	STRUCTURE = 1 << 2,  # 4
	#SHIELDED  = 1 << 3,  # 8
	#UNDEAD    = 1 << 4,  # 16
}

func take_damage(amount: float, type: Payload.DamageType):
	hp -= amount
	damaged.emit.call_deferred(amount)
	if hp <= 0:
		died.emit(self)
		_die.call_deferred()
		
func _die():
	queue_free()
