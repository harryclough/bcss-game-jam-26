extends Node

@export var planet: Planet
@export var player_data: PlayerData

@onready var placer: PlayerPlacer = $UnitPlacer

func _ready():
	placer.setup(player_data.placeables, planet, $Combatants, player_data.player_team)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		placer.place()
	if event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
		placer.next()
