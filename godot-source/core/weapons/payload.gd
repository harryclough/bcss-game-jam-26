class_name Payload extends Resource

@export var damage: float = 5
@export var damage_type: DamageType = DamageType.STANDARD

enum DamageType {
	STANDARD,
	LASER,
	EXPLOSIVE,
	DROP,
	BOMBARD,
}

const VHIGH  := 2.5
const HIGH   := 1.5
const MED    := 1.0
const LOW    := 0.67
const VLOW   := 0.4


func apply(target: Targetable) -> void:
	var mult := 1 + randf_range(-1, 1) * Config.damage_variance
	mult *= damage_mult(target.armor_type, damage_type)
	target.take_damage(damage * mult)


static func damage_mult(armor_type: Unit.ArmorType, damage_type: DamageType) -> float:
	var effect := 1.0
	match damage_type:
		DamageType.LASER:
			match armor_type:
				Unit.ArmorType.SMALL_SHIP:
					effect *= HIGH
				Unit.ArmorType.PLATFORM:
					effect *= MED
				Unit.ArmorType.PLANET:
					effect *= VLOW
				Unit.ArmorType.SHIELD:
					effect *= VLOW
		DamageType.EXPLOSIVE:
			match armor_type:
				Unit.ArmorType.SMALL_SHIP:
					effect *= MED
				Unit.ArmorType.PLATFORM:
					effect *= HIGH
				Unit.ArmorType.PLANET:
					effect *= LOW
				Unit.ArmorType.SHIELD:
					effect *= MED
		DamageType.DROP:
			match armor_type:
				Unit.ArmorType.SMALL_SHIP:
					effect *= VLOW
				Unit.ArmorType.PLATFORM:
					effect *= HIGH
				Unit.ArmorType.PLANET:
					effect *= VHIGH
				Unit.ArmorType.SHIELD:
					effect *= VLOW
		DamageType.BOMBARD:
			match armor_type:
				Unit.ArmorType.SMALL_SHIP:
					effect *= LOW
				Unit.ArmorType.PLATFORM:
					effect *= HIGH
				Unit.ArmorType.PLANET:
					effect *= HIGH
				Unit.ArmorType.SHIELD:
					effect *= HIGH
	return effect
