extends Control

@export var levels: Array[PackedScene] = []
static var completed: Array[bool] = []
var level_card = preload("res://ui/main_menu/tutorial_card.tscn")

func _ready():
	while levels.size() > completed.size():
		completed.append(false)
	
	for i in range(levels.size()):
		var level = levels[i]
		var card = level_card.instantiate() as TutorialCard
		%LevelsList.add_child(card)
		card.level_selected.connect(_on_completed)
		card.setup(i, level, completed[i])
	
	%ReturnButton.pressed.connect(Game.goto_main_menu)

func _on_completed(index: int):
	completed[index] = true
