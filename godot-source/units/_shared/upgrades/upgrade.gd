class_name Upgrade extends Resource

@export var modifiers: Array[StatModifier]

@export_group("Display")
@export var display_name: String
@export_multiline var description: String
@export var icon: Texture2D

# Override in child - allows for bespoke upgrades
func apply_to(_placeable: Placeable) -> void:
	pass
