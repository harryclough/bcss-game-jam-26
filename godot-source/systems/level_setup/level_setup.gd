extends Node

@export var planet_data: PlanetData
@export var player_data: PlayerData
@export var enemies: LevelEnemies

@onready var placer: PlayerPlacer = $PlayerPlacer
@onready var combatants: Node = $Combatants

func _ready():
	var planet = planet_data.scene.instantiate() as Planet
	combatants.add_child(planet)
	planet.setup(planet_data)
	placer.setup(player_data.placeables, planet, combatants, player_data.player_team)
	enemies.spawn_all(planet, combatants)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		placer.place()
	if event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
		placer.next()
