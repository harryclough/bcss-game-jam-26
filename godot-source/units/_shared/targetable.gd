class_name Targetable extends Node2D

signal damaged(amount: float)
signal died(t: Targetable)

var hp: float
var team: TeamData
var target_types: int = 0
var armor_type: ArmorType = ArmorType.NONE
var targetable := true

enum TargetType {
	SHIP       = 1 << 0,  # 1
	PLATFORM   = 1 << 1,  # 2
	PLANET     = 1 << 2,  # 4
	SHIELD     = 1 << 3,  # 8
	SHIELD_GEN = 1 << 4,  # 16
}

enum ArmorType {
	NONE,
	SMALL_SHIP,
	PLATFORM,
	PLANET,
	SHIELD,
}

func setup_target_data(target_data: TargetData) -> void:
	hp = target_data.max_hp
	team = target_data.team
	target_types = target_data.classed_as
	armor_type = target_data.armor_type

func take_damage(amount: float) -> void:
	if hp <= 0:
		return
	hp -= amount
	damaged.emit.call_deferred(amount)
	if hp <= 0:
		died.emit(self)
		_die.call_deferred()

func is_targetable() -> bool:
	return targetable

func kill() -> void:
	died.emit(self)
	_die.call_deferred()

func _die() -> void:
	queue_free()
