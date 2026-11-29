extends Node


const DEFAULT_PLAYER := preload("res://content/default_player_data.tres")
const MAIN_MENU      := preload("res://ui/main_menu/main_menu.tscn")
const TUTORIAL_MENU  := preload("res://ui/main_menu/tutorial_menu.tscn")
const LEVEL          := preload("res://core/level/level.tscn")

var player_data: PlayerData
var current_level: LevelData
var is_tutorial := false

func _ready():
	new_run()

func goto_main_menu():
	_load_packed_level(MAIN_MENU)

func goto_tutorial_menu():
	_load_packed_level(TUTORIAL_MENU)

func load_tutorial_level(level: PackedScene):
	_load_packed_level(level, true)

func start_level(level: LevelData):
	current_level = level
	_load_packed_level(LEVEL)

func new_run():
	player_data = DEFAULT_PLAYER.duplicate(true)

func _load_packed_level(level: PackedScene, is_tutorial=false):
	self.is_tutorial = is_tutorial
	get_tree().change_scene_to_packed(level)
