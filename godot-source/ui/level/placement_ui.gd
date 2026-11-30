extends Control

@export var preview_scene: PackedScene

var previews: Array[UnitPreview]

func setup(placer: PlayerPlacer):
	%BudgetValue.text = str(int(placer.budget))
	placer.budget_spent.connect(on_budget_spent)
	placer.new_selection.connect(on_new_selection)
	
	for i in range(placer.placeables.size()):
		var p = placer.placeables[i]
		var preview = preview_scene.instantiate() as UnitPreview
		%Previews.add_child(preview)
		preview.setup(p, i == placer.selected_index, i)
		preview.pressed.connect(func(): placer.select(i))
		previews.append(preview)

func on_new_selection(index: int):
	for i in range(previews.size()):
		previews[i].selected = i == index
	
func on_budget_spent(remaining: float):
	%BudgetValue.text = str(int(remaining))
