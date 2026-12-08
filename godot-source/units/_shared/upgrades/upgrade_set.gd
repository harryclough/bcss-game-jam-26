class_name UpgradeSet extends Resource

@export var upgrades: Array[AppliedUpgrade] = []

# Returns an upgraded copy of original. The original is never changed.
func apply(original: Placeable) -> Placeable:
	var matching: Array[AppliedUpgrade] = []
	for a in _filled():
		if a.applies_to(original):
			matching.append(a)
	var mods: Array[StatModifier] = []
	for a in matching:
		mods.append_array(a.upgrade.modifiers)
	var copy := original.modified(mods)
	for a in matching:
		a.upgrade.apply_to(copy)
	return copy

# Modifiers from untargeted upgrades only (target = null).
# For things that aren't Placeables and so can't be targeted, like the planet.
func untargeted_modifiers() -> Array[StatModifier]:
	var mods: Array[StatModifier] = []
	for a in _filled():
		if a.target == null:
			mods.append_array(a.upgrade.modifiers)
	return mods

# The enemy bonuses granted by PlayerUpgrades in this set, once per upgrade taken.
# Other upgrades grant nothing.
func enemy_modifiers() -> Array[StatModifier]:
	var mods: Array[StatModifier] = []
	for a in _filled():
		var player_upgrade := a.upgrade as PlayerUpgrade
		if player_upgrade:
			mods.append_array(player_upgrade.enemy_modifiers)
	return mods

# A new set: this one plus an untargeted upgrade holding mods. This set is unchanged.
func with_untargeted(mods: Array[StatModifier]) -> UpgradeSet:
	var extra := Upgrade.new()
	extra.display_name = "Untargeted bonus"
	extra.modifiers = mods
	var applied := AppliedUpgrade.new()
	applied.upgrade = extra

	var copy := UpgradeSet.new()
	copy.upgrades = upgrades.duplicate()
	copy.upgrades.append(applied)
	return copy

# The entries that are actually filled in: the inspector can leave empty slots
# (a null AppliedUpgrade, or one with no Upgrade), which are skipped.
func _filled() -> Array[AppliedUpgrade]:
	var result: Array[AppliedUpgrade] = []
	for a in upgrades:
		if a and a.upgrade:
			result.append(a)
	return result
