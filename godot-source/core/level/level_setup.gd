extends Node

@export var level_data: LevelData

@onready var placer: PlayerPlacer = $PlayerPlacer
@onready var combatants: Node = $Combatants

var pause_menu := preload("res://ui/level/pause_menu.tscn")

func _ready():
	if Game.current_level:
		level_data = Game.current_level
	
	var planet_data = level_data.planet_data
	var player_data = level_data.player_data
	var enemies = level_data.enemies
	
	var planet = planet_data.spawn(combatants)
	placer.setup(player_data, planet, combatants)
	enemies.spawn_all(planet, combatants)
	
	var menu_node = pause_menu.instantiate()
	add_child(menu_node)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		placer.place()
	if event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
		placer.next()
