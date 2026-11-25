class_name Unit extends Node2D

signal state_changed(state: StringName)
signal died(unit: Unit)

@export var stats: UnitData

var movement: MovementBehaviour
var targeting: TargetingBehaviour
var body: UnitBody
var hp: float
var cooldown: float
var target: Unit
var planet: Planet

var state: StringName
const STATE_IDLE   := &"idle"
const STATE_MOVE   := &"move"
const STATE_ATTACK := &"attack"
const STATE_DIE    := &"die"


func setup(data: UnitData, planet: Planet, upgrades=[]):
	stats = data.duplicate()
	self.planet = planet
	
	movement = stats.movement.duplicate()
	movement.setup(self)
	targeting = stats.targeting.duplicate()
	targeting.setup(self)
	
	body = stats.body_scene.instantiate()
	add_child(body)
	if body is not UnitBody:
		push_error("Body is not an instance of UnitBody")
	body.setup(self)
	
	hp = stats.max_hp
	cooldown = stats.attack_cooldown

func _physics_process(delta):
	cooldown -= delta
	if not is_instance_valid(target):
		target = targeting.find_target(owner, delta)
	if target == null:
		state = &"idle"
	elif global_position.distance_to(target.global_position) > stats.attack_range:
		state = &"move"
	else:
		if cooldown <= 0.0:
			attack()
	movement.move(delta)

func attack():
	cooldown = stats.attack_cooldown
	state = &"attack"
	target.take_damage(stats.damage, stats.damage_type)

func take_damage(amount: float, type: Hurtbox.DamageType):
	hp -= max(amount - stats.armor, 1)
	if hp <= 0:
		died.emit(self)
		queue_free()
