class_name LevelCard extends Control

@export var completed_font_color: Color

signal level_selected(index: int)

var level: LevelData
var completed: bool
var index: int

func setup(index: int, level: LevelData, completed: bool):
	self.level = level
	self.completed = completed
	self.index = index
	%Name.text = "%s: %s" % [(index + 1), level.name]
	%Played.text = "Completed!" if completed else "Click to play level"
	if completed:
		%Played.add_theme_color_override("font_color", completed_font_color)
	%Button.pressed.connect(load_level)

func load_level():
	level_selected.emit(index)
	Game.start_level(level)
