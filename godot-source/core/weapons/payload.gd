class_name Payload extends Resource

@export var damage: float = 5
@export var damage_type: DamageType = DamageType.STANDARD

enum DamageType {
	STANDARD,     
	FLAK,
	PENETRATING,
	BOARDING,
}

const DEVASTATING = 3.0
const STRONG      = 2.0
const STANDARD    = 1.0
const WEAK        = 0.5
const FEEBLE      = 0.3
const NEGLIGABLE  = 0.05


func apply(target: Targetable):
	var effective_damage = damage * damage_mult(target)
	print(effective_damage)
	target.take_damage(effective_damage)

func damage_mult(target: Targetable):
	var effect = 1.0
	match target.armor_type:
		Targetable.ArmorType.SMALL_SHIP:
			match damage_type:
				DamageType.FLAK:
					effect *= STRONG
				DamageType.PENETRATING:
					effect *= WEAK
				DamageType.BOARDING:
					effect *= FEEBLE
		Targetable.ArmorType.PLATFORM:
			match damage_type:
				DamageType.FLAK:
					effect *= WEAK
				DamageType.PENETRATING:
					effect *= STRONG
		Targetable.ArmorType.BARRIER:
			match damage_type:
				DamageType.STANDARD:
					effect *= STANDARD
				DamageType.PENETRATING:
					effect *= STRONG
				_:
					effect *= NEGLIGABLE
		Targetable.ArmorType.PLANET:
			match damage_type:
				DamageType.STANDARD:
					effect *= FEEBLE
				DamageType.FLAK:
					effect *= NEGLIGABLE
				DamageType.BOARDING:
					effect *= DEVASTATING
				DamageType.PENETRATING:
					effect *= STRONG
	return effect
