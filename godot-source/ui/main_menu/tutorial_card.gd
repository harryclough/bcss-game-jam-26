class_name TutorialCard extends Control

@export var completed_font_color: Color

signal level_selected(index: int)

var level: PackedScene
var completed: bool
var index: int

func setup(index: int, level: PackedScene, completed: bool):
	self.level = level
	self.completed = completed
	self.index = index
	%Name.text = "Tutorial %s" % (index + 1)
	%Played.text = "Completed!" if completed else "Tutorial not completed"
	if completed:
		%Played.add_theme_color_override("font_color", completed_font_color)
	%Button.pressed.connect(load_level)

func load_level():
	level_selected.emit(index)
	Game.load_tutorial_level(level)
