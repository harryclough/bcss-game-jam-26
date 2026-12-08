extends Node

@export var level_data: LevelData

@onready var placer: PlayerPlacer = $PlayerPlacer
@onready var combatants: Node = $Combatants

var pause_menu     := preload("uid://bfqbjxv2gokil")  # pause_menu.tscn
var victory_popup  := preload("uid://cc05r46fc36av")  # victory_popover.tscn
var default_player: PlayerData = preload("uid://bcxhqo4utjga7")  # default_player_data.tres

var menu_node: PauseMenu
var victory_node: VictoryPopup

func _ready() -> void:
	if not Game.is_tutorial:
		if Game.current_level_data:
			level_data = Game.current_level_data
		else:
			Game.current_level_data = level_data
	
	var planet_data := level_data.planet_data
	var player_data: PlayerData = level_data.player_data if level_data.player_data else default_player
	var enemies := level_data.enemies
	# A missing UpgradeSet means no upgrades
	var player_upgrades: UpgradeSet = player_data.upgrades if player_data.upgrades else UpgradeSet.new()
	var level_enemy_upgrades: UpgradeSet = level_data.enemy_upgrades if level_data.enemy_upgrades else UpgradeSet.new()
	# Enemies get the level's own upgrades plus the bonuses granted by the player's upgrades.
	# Derived here, never stored, so removing a player upgrade also removes its enemy bonus.
	var enemy_upgrades := level_enemy_upgrades.with_untargeted(player_upgrades.enemy_modifiers())

	var planet := planet_data.spawn(combatants, enemy_upgrades)
	placer.setup(player_data, player_upgrades, planet, combatants, level_data.budget_override)
	enemies.spawn_all(planet, combatants, enemy_upgrades)
	
	menu_node = pause_menu.instantiate() as PauseMenu
	add_child(menu_node)
	victory_node = victory_popup.instantiate() as VictoryPopup
	add_child(victory_node)
	planet.died.connect(_on_victory)
	
	get_tree().paused = false

func _on_victory(_t: Targetable) -> void:
	menu_node.disabled = true
	victory_node.victory()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("next_selection"):
		placer.next()
	if event.is_action_pressed("place"):
		placer.place()
