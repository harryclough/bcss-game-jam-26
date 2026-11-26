class_name PlayerController
extends Node2D

@onready var placementIndicator: Node2D = $PlacementIndicator
@export var indicatorDiameter = 592
@export var placementRadius = 400

@export var planet: Node2D

@export var player_team: TeamData
@export var missile: PackedScene
@export var payload: Payload
@export var ship: PackedScene

func _ready():
	position = planet.position
	var indicator_scale = 2.0 * placementRadius / indicatorDiameter
	placementIndicator.scale = indicator_scale * Vector2.ONE

func _process(delta: float):
	var mouse_pos = get_global_mouse_position()
	placementIndicator.look_at(mouse_pos)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		fire()

func fire():
	var placement_rot = placementIndicator.rotation
	var spawn_offset = placementRadius * Vector2.RIGHT.rotated(placement_rot)
	var inward_rot = placement_rot + PI
	spawn_missile(spawn_offset, inward_rot)

func spawn_missile(pos: Vector2, rot: float):
	var new_missile: Projectile = missile.instantiate()
	add_child(new_missile)
	new_missile.setup(pos, rot + PI / 2, payload, player_team)
