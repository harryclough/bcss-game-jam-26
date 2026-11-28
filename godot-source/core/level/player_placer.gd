class_name PlayerPlacer extends Node2D

signal not_enough_funds()
signal budget_spent(remaining: float)
signal new_selection(index: int)

@onready var indicator: Node2D = $Indicator
@export var indicatorDiameter = 592
@export var placementRadius = 400

var placeables: Array[Placeable]
var selected_index = 0
var planet: Planet
var units_root: Node
var player_team: TeamData
var budget: float
var cost_mult: float
var current_mult: float = 1.0


func setup(player_data: PlayerData, planet: Planet, units_root: Node, placement_radius: float = -1):
	self.placeables = player_data.placeables
	self.planet = planet
	position = planet.position
	var indicator_scale = 2.0 * placementRadius / indicatorDiameter
	indicator.scale = indicator_scale * Vector2.ONE
	self.units_root = units_root
	self.player_team = player_data.player_team
	self.budget = player_data.budget
	self.cost_mult = player_data.cost_mult
	
	if placement_radius > 0:
		self.placementRadius = placement_radius
	
	$CanvasLayer/PlacementUI.setup(self)

func _process(delta: float):
	var mouse_pos = get_global_mouse_position()
	indicator.look_at(mouse_pos)

func place():
	var current = placeables[selected_index]
	
	var cost = current.cost * current_mult
	if cost > budget:
		return
	budget -= cost
	current_mult *= cost_mult
	budget_spent.emit(budget)
	
	var rot = indicator.rotation
	var pos = planet.position + placementRadius * Vector2.RIGHT.rotated(rot)
	if current is UnitData:
		current.spawn(planet, units_root, pos, rot)
	if current is ProjectileData:
		current.spawn(player_team, units_root, pos, rot)

func next():
	if not placeables.is_empty():
		selected_index = (selected_index + 1) % placeables.size()
		new_selection.emit(selected_index)
