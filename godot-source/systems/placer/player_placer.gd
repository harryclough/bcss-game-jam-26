class_name PlayerPlacer extends Node2D

@onready var indicator: Node2D = $Indicator
@export var indicatorDiameter = 592
@export var placementRadius = 400

var placeables: Array[Placeable]
var selected_index = 0
var planet: Planet
var units_root: Node
var player_team: TeamData


func setup(placeables: Array[Placeable], planet: Planet, units_root: Node, player_team: TeamData):
	self.placeables = placeables
	self.planet = planet
	position = planet.position
	var indicator_scale = 2.0 * placementRadius / indicatorDiameter
	indicator.scale = indicator_scale * Vector2.ONE
	self.units_root = units_root
	self.player_team = player_team
	
	# TEMP
	for child in units_root.get_children():
		if child is Unit:
			var unit: Unit = child
			unit.setup(unit.stats, planet, units_root)

func _process(delta: float):
	var mouse_pos = get_global_mouse_position()
	indicator.look_at(mouse_pos)

func place():
	var current = placeables[selected_index]
	var rot = indicator.rotation
	var pos = planet.position + placementRadius * Vector2.RIGHT.rotated(rot)
	if current is UnitData:
		current.spawn(planet, units_root, pos, rot)
	if current is ProjectileData:
		current.spawn(player_team, units_root, pos, rot)

func next():
	if not placeables.is_empty():
		selected_index = (selected_index + 1) % placeables.size()
