extends Control

@export var levels: Array[PackedScene] = []
static var completed: Array[bool] = []
var level_card := preload("uid://btoljtnulh7b8")  # tutorial_card.tscn

@onready var levels_list: VBoxContainer = %LevelsList
@onready var return_button: Button = %ReturnButton

func _ready() -> void:
	while levels.size() > completed.size():
		completed.append(false)
	
	for i in range(levels.size()):
		var level := levels[i]
		var card := level_card.instantiate() as TutorialCard
		levels_list.add_child(card)
		card.level_selected.connect(_on_completed)
		card.setup(i, level, completed[i])
	
	return_button.pressed.connect(Game.goto_main_menu)

func _on_completed(index: int) -> void:
	completed[index] = true
