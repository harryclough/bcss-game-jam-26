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

func _ready() -> void:
	new_run()

func goto_main_menu() -> void:
	_load_packed_level(MAIN_MENU)

func goto_tutorial_menu() -> void:
	_load_packed_level(TUTORIAL_MENU)
	
func goto_levels_menu() -> void:
	_load_packed_level(LEVELS_MENU)

func load_tutorial_level(level: PackedScene) -> void:
	_load_packed_level(level, true)

func start_level(level: LevelData) -> void:
	current_level_data = level
	_load_packed_level(LEVEL)

func restart_level() -> void:
	if is_tutorial:
		_load_packed_level(current_level_scene)
	else:
		start_level(current_level_data)

func new_run() -> void:
	player_data = DEFAULT_PLAYER.duplicate(true)

func _load_packed_level(level: PackedScene, is_tutorial := false) -> void:
	current_level_scene = level
	self.is_tutorial = is_tutorial
	get_tree().change_scene_to_packed(level)
