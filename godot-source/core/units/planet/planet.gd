class_name Planet extends Targetable

signal shield_damaged(amount: float)
signal shield_broken(remaining: int)

@export var rotation_speed := 0.1

@export var shield_die_sound: AudioStream
@export var planet_die_sound: AudioStream

@onready var collision: CollisionShape2D = %CollisionCircle
@onready var hurtbox: Hurtbox = %Hurtbox

var collision_circle: CircleShape2D
var radius: float
var shields: Array[ShieldData] = []
var shield_nodes: Array[Node2D] = []

func setup(data: PlanetData, units_root: Node) -> void:
	# Give this planet its own shape so resizing doesn't affect others
	collision_circle = collision.shape.duplicate()
	collision.shape = collision_circle
	radius = collision_circle.radius
	rotation_speed = data.rotation_speed
	
	shield_die_sound = data.shield_die_sound
	planet_die_sound = data.planet_die_sound

	hurtbox.setup(self)
	setup_target_data(data.target_data)

	var shield_radius := radius
	for template in data.shields:
		var shield_data: ShieldData = template.duplicate()
		shield_radius += shield_data.extra_radius
		shield_data.actual_radius = shield_radius
		shields.append(shield_data)

		var shield = data.shield_scene.instantiate() as AnimatedSprite2D
		shield.scale = Vector2.ONE * (shield_radius / data.shield_sprite_radius)
		add_child(shield)
		shield.position = position
		shield.play(Unit.STATE_IDLE)
		
		if data.generator_unit:
			var gen_rad = shield_radius - shield_data.extra_radius + data.generator_radius
			var pos = position + gen_rad * Vector2.UP
			var generator = data.generator_unit.spawn(self, units_root, pos, 0)
			generator.died.connect(_on_generator_died.bind(shield_data))
		shield_nodes.append(shield)

	collision_circle.radius = outer_radius()
	update_target_class()
	%HealthBar.setup(self, data.base_hp_color, data.shield_hp_color)

func _process(delta: float):
	%Body.rotate(delta * rotation_speed)

func _draw():
	if shield_depth() > 0:
		var color = Color.AQUAMARINE
		color.a = 0.1
		draw_circle(position, outer_radius(), color)

func rotation() -> float:
	return %Body.rotation

func outer_hp() -> float:
	return hp if shields.is_empty() else shields.back().hp

func outer_radius() -> float:
	return radius if shields.is_empty() else shields.back().actual_radius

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

func update_target_class():
	if shields.is_empty():
		target_types = TargetType.PLANET
		armor_type = ArmorType.PLANET
	else:
		target_types = TargetType.SHIELD
		armor_type = ArmorType.SHIELD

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
	var shield: ShieldData = shields.back()
	shield.hp -= amount
	shield_damaged.emit.call_deferred(amount)
	if shield.hp <= 0:
		_remove_shield(shields.size() - 1)

func _remove_shield(index: int):
	shields.remove_at(index)
	shield_nodes.pop_at(index).queue_free()
	collision_circle.set_deferred("radius", outer_radius())
	shield_broken.emit.call_deferred(shields.size())
	update_target_class()
	
	Sound.play_at(shield_die_sound, global_position, true)
	queue_redraw()

func _on_generator_died(_generator: Targetable, shield_data: ShieldData) -> void:
	var i := shields.find(shield_data)
	if i == -1:
		return
	_remove_shield(i)
