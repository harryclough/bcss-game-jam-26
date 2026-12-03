class_name LevelCard extends Control

@export var completed_font_color: Color

signal level_selected(index: int)

@onready var name_label: Label = %Name
@onready var played_label: Label = %Played
@onready var button: Button = %Button

var level: LevelData
var completed: bool
var index: int

func setup(index: int, level: LevelData, completed: bool) -> void:
	self.level = level
	self.completed = completed
	self.index = index
	name_label.text = "%s: %s" % [(index + 1), level.name]
	played_label.text = "Completed!" if completed else "Click to play level"
	if completed:
		played_label.add_theme_color_override("font_color", completed_font_color)
	button.pressed.connect(load_level)

func load_level() -> void:
	level_selected.emit(index)
	Game.start_level(level)
