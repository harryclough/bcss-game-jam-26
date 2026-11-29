extends Control

var level_data: LevelData
var completed: bool

func setup(index: int, level_data: LevelData, completed: bool):
	self.level_data = level_data
	self.completed = completed
	%Name.text = "%s.  %s" % [index, level_data.level_name]
	%Played.text = "Completed." if completed else "Not completed!"
	
	%Button.pressed.connect(load_level)

func load_level():
	Game.start_level(level_data)
