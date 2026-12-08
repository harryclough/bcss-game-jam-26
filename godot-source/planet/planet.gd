class_name Planet extends Targetable

signal shield_damaged(amount: float)
signal shield_broken(remaining: int)

@export var rotation_speed := 0.1

@export var shield_die_sound: AudioStream
@export var planet_die_sound: AudioStream

@onready var collision: CollisionShape2D = %CollisionCircle
@onready var hurtbox: Hurtbox = %Hurtbox
@onready var health_bar: PlanetHealthBar = %HealthBar
@onready var body: Node2D = %Body

var collision_circle: CircleShape2D
var radius: float
var shields: Array[ShieldData] = []
var shield_nodes: Array[Node2D] = []
var shield_armor: Armor

func setup(data: PlanetData, units_root: Node, upgrades: UpgradeSet) -> void:
	# Give this planet its own shape so resizing doesn't affect others
	collision_circle = collision.shape.duplicate() as CircleShape2D
	collision.shape = collision_circle
	radius = collision_circle.radius
	rotation_speed = data.rotation_speed
	shield_armor = data.shield_armor
	
	shield_die_sound = data.shield_die_sound
	planet_die_sound = data.planet_die_sound

	hurtbox.setup(self)
	setup_target_data(data.target_data)

	var generator_data: UnitData = null
	if data.generator_unit:
		generator_data = upgrades.apply(data.generator_unit) as UnitData

	var shield_radius := radius
	for i in range(data.shields.size()):
		var shield_data: ShieldData = data.shields[i].duplicate()
		shield_radius += shield_data.extra_radius
		shield_data.actual_radius = shield_radius
		shield_data.index = i
		shields.append(shield_data)

		var shield := data.shield_scene.instantiate() as AnimatedSprite2D
		shield.scale = Vector2.ONE * (shield_radius / data.shield_sprite_radius)
		add_child(shield)
		shield.position = position
		shield.play(Unit.STATE_IDLE)
		
		if generator_data:
			var gen_rad := shield_radius - shield_data.extra_radius + data.generator_radius
			var pos := position + gen_rad * Vector2.UP
			var generator := generator_data.spawn(self, units_root, pos, 0)
			generator.died.connect(_on_generator_died.bind(shield_data))
			generator.damaged.connect(func(d: float)->void: take_damage(d / 2.0))
			shield_broken.connect(func(r: int)->void: if r <= i: _damage_generator(generator))
		shield_nodes.append(shield)

	collision_circle.radius = outer_radius()
	health_bar.setup(self, data.base_hp_color, data.shield_hp_color)

func _process(delta: float) -> void:
	body.rotate(delta * rotation_speed)

func _draw() -> void:
	if shield_depth() > 0:
		var color := Color.AQUAMARINE
		color.a = 0.1
		draw_circle(position, outer_radius(), color)

func damage_mult(type: Weapon.DamageType) -> float:
	return shield_armor.mult(type) if shield_depth() > 0 else data.armor.mult(type)

func rotation() -> float:
	return body.rotation

func outer_hp() -> float:
	return hp if shields.is_empty() else shields[-1].hp

func outer_radius() -> float:
	return radius if shields.is_empty() else shields[-1].actual_radius

func radius_at_depth(depth: int) -> float:
	if depth >= shields.size():
		return radius
	return shields[shields.size() - 1 - depth].actual_radius

func shield_depth() -> int:
	return shields.size()

func target_shield_depth(target: Targetable) -> int:
	if target == self:
		return 0
	if target.team.team_id != team.team_id:
		return 0
	return point_shield_depth(target.global_position)

func point_shield_depth(point: Vector2) -> int:
	var dist_sqr := global_position.distance_squared_to(point)
	# shields are ordered inner -> outer; count the ones containing the point
	for i in shields.size():
		var r := shields[i].actual_radius
		if dist_sqr <= r * r:
			return shields.size() - i
	return 0

func target_types() -> int:
	if shields.is_empty():
		return TargetType.PLANET
	else:
		return TargetType.SHIELD

func take_damage(amount: float) -> void:
	if not shields.is_empty():
		damage_shield(amount)
		return

	if hp <= 0:
		return
	hp -= amount
	damaged.emit.call_deferred(amount)
	if hp <= 0:
		Sound.play_at(planet_die_sound, global_position, true)
		died.emit(self)
		_die.call_deferred()

func damage_shield(amount: float) -> void:
	var shield := shields[-1]
	shield.hp -= amount
	shield_damaged.emit.call_deferred(amount)
	if shield.hp <= 0:
		_remove_shield(shields.size() - 1)

func _remove_shield(index: int) -> void:
	shields.remove_at(index)
	var shield_node: Node2D = shield_nodes.pop_at(index)
	shield_node.queue_free()
	collision_circle.set_deferred("radius", outer_radius())
	shield_broken.emit.call_deferred(shields.size())
	
	Sound.play_at(shield_die_sound, global_position, true)
	queue_redraw()

func _on_generator_died(_generator: Targetable, shield_data: ShieldData) -> void:
	var i := shields.find(shield_data)
	if i == -1:
		return
	_remove_shield(i)

func _damage_generator(_generator: Targetable) -> void:
	_generator.take_damage(_generator.data.max_hp / 2.0)
