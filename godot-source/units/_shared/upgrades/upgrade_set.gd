class_name UpgradeSet extends Resource

@export var upgrades: Array[AppliedUpgrade] = []

# Returns an upgraded copy of original. The original is never changed.
func apply(original: Placeable) -> Placeable:
	var matching := upgrades.filter(func(a: AppliedUpgrade) -> bool:
		return a.upgrade and a.applies_to(original))
	var mods: Array[StatModifier] = []
	for a: AppliedUpgrade in matching:
		mods.append_array(a.upgrade.modifiers)
	var copy := original.modified(mods)
	for a: AppliedUpgrade in matching:
		a.upgrade.apply_to(copy)
	return copy

# Modifiers from untargeted upgrades only (target = null).
# For things that aren't Placeables and so can't be targeted, like the planet.
func untargeted_modifiers() -> Array[StatModifier]:
	var mods: Array[StatModifier] = []
	for a in upgrades:
		if a.upgrade and a.target == null:
			mods.append_array(a.upgrade.modifiers)
	return mods
