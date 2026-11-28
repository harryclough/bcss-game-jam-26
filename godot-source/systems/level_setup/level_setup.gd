extends Node

@export var planet: Planet
@export var planet_data: TargetData
@export var player_data: PlayerData
@export var enemies: LevelEnemies

@onready var placer: PlayerPlacer = $PlayerPlacer
@onready var combatants: Node = $Combatants

func _ready():
	planet.setup(planet_data)
	placer.setup(player_data.placeables, planet, combatants, player_data.player_team)
	enemies.spawn_all(planet, combatants)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		placer.place()
	if event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
		placer.next()
