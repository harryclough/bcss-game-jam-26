class_name Unit extends Targetable

signal state_changed(state: StringName)


@export var stats: UnitData

var movement: MovementBehaviour
var targeting: TargetingBehaviour
var weapon: Weapon
var body: UnitBody
var planet: Planet
var units_root: Node
var sounds: UnitAudioData

var target: Targetable

const STATE_IDLE   := &"idle"
const STATE_MOVE   := &"move"
const STATE_ATTACK := &"attack"
const STATE_DIE    := &"die"

var state := STATE_IDLE:
	set(v):
		if v != state:
			state = v
			state_changed.emit(v)

func setup(data: UnitData, planet: Planet, units_root: Node, _upgrades: Array = []) -> void:
	setup_target_data(data.target_data)
	stats = data.duplicate()
	self.planet = planet
	self.units_root = units_root
	self.sounds = data.sounds
	
	movement = stats.movement.duplicate()
	movement.setup(self)
	targeting = stats.targeting.duplicate()
	targeting.setup(self)
	
	weapon = stats.weapon.duplicate()
	weapon.setup(self)
	
	# Called before entering the tree, so @onready vars aren't available yet
	var health_bar: HealthBar = %HealthBar
	var hp_height: Control = %HpHeight
	health_bar.setup(self, data.size)
	hp_height.custom_minimum_size *= Vector2(1.0, data.size)
	
	body = stats.body_scene.instantiate() as UnitBody
	if body == null:
		push_error("Body is not an instance of UnitBody")
	add_child(body)
	body.attack_finished.connect(_on_attack_finished)
	body.attack_hit.connect(weapon.fire)
	body.attack_hit.connect(_play_attack_sound)
	body.setup(self, self.team)
	body.scale = Vector2.ONE * data.size

func _enter_tree() -> void:
	if !stats:
		push_error("Stats not assigned to Unit ", name)
	elif !stats.target_data:
		push_error("Target data not added to Unit", name)
	elif !stats.target_data.team:
		push_error("Team not assigned to Unit ", name)
	elif !stats.movement:
		push_error("Movement behaviour not added to Unit ", name)
	elif !stats.targeting:
		push_error("Targeting behaviour not added to Unit ", name)

func _play_attack_sound() -> void:
	if sounds and sounds.attack:
		Sound.play_at(sounds.attack, position)

func is_hostile(target: Targetable) -> bool:
	return target.team.team_id != team.team_id

func can_reach(t: Targetable) -> bool:
	var offset := (t as Planet).outer_radius() if t is Planet else 0.0
	return position.distance_to(t.position) <= weapon.range + offset

func in_range() -> bool:
	return can_reach(target)

func _physics_process(delta: float) -> void:
	if state != STATE_ATTACK:
		weapon.tick(delta)
	targeting.update(delta)
	if target == null:
		state = STATE_IDLE
	elif !in_range() and state != STATE_ATTACK:
		state = STATE_MOVE
	elif weapon.can_fire():
		state = STATE_ATTACK
	movement.move(delta)

func _on_attack_finished() -> void:
	state = STATE_IDLE

func _die() -> void:
	body.become_corpse(units_root)
	if sounds and sounds.die:
		Sound.play_at(sounds.die, position)
	queue_free()
