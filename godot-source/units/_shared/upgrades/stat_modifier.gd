class_name StatModifier extends Resource

enum Stats {
	COST             = 1,
	SIZE             = 2,
	HP               = 3,
	SPEED            = 4,
	DAMAGE           = 5,
	FIRE_RATE        = 6,
	RANGE            = 7,
	PROJECTILE_SPEED = 8,
	# Armour against a damage type: positive points mean less damage taken (see Armor.modified)
	GUN_ARMOR        = 9,
	CANNON_ARMOR     = 10,
	MISSILE_ARMOR    = 11,
	ROCKET_ARMOR     = 12,
	DROPPOD_ARMOR    = 13,
 }

@export var stat: Stats = Stats.DAMAGE
@export var flat := 0.0
@export var scale := 0.0 

static func make(stat: Stats, flat := 0.0, scale := 0.0) -> StatModifier:
	var m := StatModifier.new()
	m.stat = stat
	m.flat = flat
	m.scale = scale
	return m

# The armour stat for each damage type. Keep in step with Weapon.DamageType.
static func armor_stat(type: Weapon.DamageType) -> Stats:
	match type:
		Weapon.DamageType.GUN:     return Stats.GUN_ARMOR
		Weapon.DamageType.CANNON:  return Stats.CANNON_ARMOR
		Weapon.DamageType.MISSILE: return Stats.MISSILE_ARMOR
		Weapon.DamageType.ROCKET:  return Stats.ROCKET_ARMOR
		Weapon.DamageType.DROPPOD: return Stats.DROPPOD_ARMOR
	push_error("No armour stat for damage type ", type)
	return Stats.GUN_ARMOR

# Sum of the scale points for one stat (ignores flat)
static func total_scale(stat: Stats, mods: Array[StatModifier]) -> float:
	var total := 0.0
	for mod in mods:
		if mod.stat == stat:
			total += mod.scale
	return total

static func apply_mods(stat: Stats, value: float, mods: Array[StatModifier]) -> float:
	var total_scale := 0.0
	for mod in mods:
		if mod.stat == stat:
			value += mod.flat
			total_scale += mod.scale
	return value * scale_to_mult(total_scale)

static func scale_to_mult(scale: float) -> float:
	return (1.0 + scale) if scale > 0.0 else 1.0 / (1.0 - scale)
