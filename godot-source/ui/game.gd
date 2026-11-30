extends Node


const DEFAULT_PLAYER := preload("res://content/default_player_data.tres")
const MAIN_MENU      := preload("res://ui/main_menu/main_menu.tscn")
const TUTORIAL_MENU  := preload("res://ui/main_menu/tutorial_menu.tscn")
const LEVELS_MENU    := preload("res://ui/main_menu/levels_menu.tscn")
const LEVEL          := preload("res://core/level/level.tscn")

var player_data: PlayerData
var is_tutorial := false
var current_level_data: LevelData
var current_level_scene: PackedScene

func _ready():
	new_run()

func goto_main_menu():
	_load_packed_level(MAIN_MENU)

func goto_tutorial_menu():
	_load_packed_level(TUTORIAL_MENU)
	
func goto_levels_menu():
	_load_packed_level(LEVELS_MENU)

func load_tutorial_level(level: PackedScene):
	_load_packed_level(level, true)

func start_level(level: LevelData):
	current_level_data = level
	_load_packed_level(LEVEL)

func restart_level():
	if is_tutorial:
		_load_packed_level(current_level_scene)
	else:
		start_level(current_level_data)

func new_run():
	player_data = DEFAULT_PLAYER.duplicate(true)

func _load_packed_level(level: PackedScene, is_tutorial=false):
	current_level_scene = level
	self.is_tutorial = is_tutorial
	get_tree().change_scene_to_packed(level)
