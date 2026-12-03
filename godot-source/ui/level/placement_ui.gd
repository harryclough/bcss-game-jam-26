class_name PlacementUI extends Control

@export var preview_scene: PackedScene

@onready var budget_label: Label = %BudgetValue
@onready var previews_list: VBoxContainer = %Previews

var previews: Array[UnitPreview]

func setup(placer: PlayerPlacer) -> void:
	budget_label.text = str(int(placer.budget))
	placer.budget_spent.connect(on_budget_spent)
	placer.new_selection.connect(on_new_selection)
	
	for i in range(placer.placeables.size()):
		var p := placer.placeables[i]
		var preview := preview_scene.instantiate() as UnitPreview
		previews_list.add_child(preview)
		preview.setup(p, i == placer.selected_index, i)
		preview.pressed.connect(func() -> void: placer.select(i))
		previews.append(preview)

func on_new_selection(index: int) -> void:
	for i in range(previews.size()):
		previews[i].selected = i == index
	
func on_budget_spent(remaining: float) -> void:
	budget_label.text = str(int(remaining))
