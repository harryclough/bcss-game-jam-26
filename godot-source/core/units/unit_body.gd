class_name UnitBody extends Targetable

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurtbox: Hurtbox = $Area2D

@export var hit_frame: int = 1

signal attack_hit
signal attack_finished

func setup(unit: Unit, team_data: TeamData):
	unit.state_changed.connect(_on_state)
	hurtbox.damaged.connect(unit.take_damage)
	hurtbox.collision_layer = team_data.collision_layer
	hurtbox.collision_mask = team_data.collision_mask
	
	sprite.frame_changed.connect(_on_frame)
	sprite.animation_finished.connect(_on_anim_finished)
	sprite.play(Unit.STATE_IDLE)

func play_state(state: StringName):
	sprite.play(state)
	_on_frame.call_deferred() # The first frame doesn't trigger this otherwise

func _on_state(state: StringName):
	if sprite.sprite_frames.has_animation(state):
		play_state(state)
	elif state == Unit.STATE_ATTACK: # no art yet: hit instantly
		attack_hit.emit.call_deferred()
		attack_finished.emit.call_deferred()
	else:
		play_state(Unit.STATE_IDLE)

func _on_frame():
	if sprite.animation == Unit.STATE_ATTACK and sprite.frame == hit_frame:
		attack_hit.emit()

func _on_anim_finished():
	if sprite.animation == Unit.STATE_ATTACK:
		attack_finished.emit()

func become_corpse():
	hurtbox.monitorable = false
	reparent(get_tree().current_scene)   # keeps its global position
	if sprite.sprite_frames.has_animation(Unit.STATE_DIE):
		play_state(Unit.STATE_DIE)
		await sprite.animation_finished
	queue_free()
