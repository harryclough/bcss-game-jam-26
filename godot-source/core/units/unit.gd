class_name Unit extends Targetable

signal state_changed(state: StringName)


@export var stats: UnitData

var movement: MovementBehaviour
var targeting: TargetingBehaviour
var weapon: Weapon
var body: UnitBody
var target: Targetable
var planet: Planet
var units_root: Node

const STATE_IDLE   := &"idle"
const STATE_MOVE   := &"move"
const STATE_ATTACK := &"attack"
const STATE_DIE    := &"die"

var state := STATE_IDLE:
	set(v):
		if v != state:
			state = v
			state_changed.emit(v)

func setup(data: UnitData, planet: Planet, units_root: Node, upgrades=[]):
	stats = data.duplicate()
	self.planet = planet
	self.units_root = units_root
	self.team = stats.team_data
	
	movement = stats.movement.duplicate()
	movement.setup(self)
	targeting = stats.targeting.duplicate()
	targeting.setup(self)
	target_types = stats.target_types
	weapon = stats.weapon.duplicate()
	weapon.setup(self)
	
	$HealthBar.setup(self)
	
	body = stats.body_scene.instantiate()
	if body is not UnitBody:
		push_error("Body is not an instance of UnitBody")
	add_child(body)
	body.attack_finished.connect(_on_attack_finished)
	body.attack_hit.connect(weapon.fire)
	body.setup(self, self.team)
	
	hp = stats.max_hp

func _enter_tree():
	if !stats:
		push_error("Stats not assigned to Unit ", name)
	elif !stats.team_data:
		push_error("Team not assigned to Unit ", name)
	elif !stats.movement:
		push_error("Movement behaviour not added to Unit ", name)
	elif !stats.targeting:
		push_error("Targeting behaviour not added to Unit ", name)
	elif stats.target_types == 0:
		push_error("Unit ", name, " has no valid targets")

func is_hostile(target: Targetable) -> bool:
	return target.team.team_id != team.team_id

func in_range() -> bool:
	var offset = 0
	if target is Planet:
		offset = target.radius
	return position.distance_to(target.position) <= weapon.range + offset

func _physics_process(delta):
	if state != STATE_ATTACK:
		weapon.tick(delta)
	if not is_instance_valid(target):
		target = null
	if target == null:
		state = STATE_IDLE
		targeting.find_target(delta)
	elif !in_range() and state != STATE_ATTACK:
		state = STATE_MOVE
	else:
		if weapon.can_fire():
			state = STATE_ATTACK
			# This will active the attack animation
	movement.move(delta)

func _on_attack_finished():
	state = STATE_IDLE

func _die():
	body.become_corpse()
	queue_free()
