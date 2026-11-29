extends Node


const DEFAULT_PLAYER := preload("res://content/default_player_data.tres")
const MAIN_MENU      := preload("res://ui/main_menu/main_menu.tscn")
const TUTORIAL_MENU  := preload("res://ui/main_menu/tutorial_menu.tscn")
const LEVEL          := preload("res://core/level/level.tscn")

var player_data: PlayerData
var current_level: LevelData

func _ready():
	new_run()

func goto_main_menu():
	get_tree().change_scene_to_packed(MAIN_MENU)

func goto_tutorial_menu():
	get_tree().change_scene_to_packed(TUTORIAL_MENU)

func start_level(level: LevelData):
	current_level = level
	get_tree().change_scene_to_packed(LEVEL)

func new_run():
	player_data = DEFAULT_PLAYER.duplicate(true)
