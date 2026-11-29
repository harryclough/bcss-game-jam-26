extends Control

@export var levels: Array[LevelData] = []
static var completed: Array[bool] = []
@onready var level_card = preload("res://ui/main_menu/level_card.tscn")

func _ready():
	while levels.size() > completed.size():
		completed.append(false)
	
	for i in range(levels.size()):
		var level = levels[i]
		var card = level_card.instantiate()
		%LevelsList.add_child(card)
		card.setup(i + 1, level, completed[i])
	
	%ReturnButton.pressed.connect(Game.goto_main_menu)
