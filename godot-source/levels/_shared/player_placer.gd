class_name PlayerPlacer extends Node2D

signal not_enough_funds()
signal budget_spent(remaining: float)
signal new_selection(index: int)

@onready var indicator: Sprite2D = $Indicator
@onready var placement_ui: PlacementUI = $CanvasLayer/PlacementUI
@export var indicatorDiameter := 592
@export var placementRadius := 400
@export var placement_sound: AudioStream

var placeables: Array[Placeable]
var selected_index := 0
var planet: Planet
var units_root: Node
var player_team: TeamData
var budget: float
var cost_increase: float


func setup(player_data: PlayerData, upgrades: UpgradeSet, planet: Planet, units_root: Node,
		budget_override: int = -1) -> void:
	placeables.clear()
	for placeable in player_data.placeables:
		placeables.append(upgrades.apply(placeable))
	self.planet = planet
	position = planet.position
	var indicator_scale := 2.0 * placementRadius / indicatorDiameter
	indicator.scale = indicator_scale * Vector2.ONE
	self.units_root = units_root
	self.player_team = player_data.player_team
	self.budget = player_data.budget if budget_override <= 0 else float(budget_override)
	self.cost_increase = player_data.cost_increase
	
	for placeable in self.placeables:
		placeable.current_cost = placeable.cost
	
	placement_ui.setup(self)

func _process(_delta: float) -> void:
	var mouse_pos := get_global_mouse_position()
	indicator.look_at(mouse_pos)

func place() -> void:
	var placeable := placeables[selected_index]
	
	var cost := placeable.current_cost
	if cost > budget:
		return
	budget -= cost
	placeable.current_cost += placeable.cost * cost_increase
	placeable.cost_change.emit(placeable)
	budget_spent.emit(budget)
	
	var rot := indicator.rotation
	var pos := planet.position + placementRadius * Vector2.RIGHT.rotated(rot)
	if placeable is UnitData:
		(placeable as UnitData).spawn(planet, units_root, pos, rot)
	if placeable is PlaceableProjectile:
		(placeable as PlaceableProjectile).spawn(player_team, units_root, pos, rot)
	
	if placement_sound:
		Sound.play_at(placement_sound, to_global(pos))

func select(index: int) -> void:
	selected_index = index
	new_selection.emit(selected_index)

func next() -> void:
	if not placeables.is_empty():
		selected_index = (selected_index + 1) % placeables.size()
		new_selection.emit(selected_index)
