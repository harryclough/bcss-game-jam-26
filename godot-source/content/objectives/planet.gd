class_name Planet extends Targetable


@export var radius = 64
@export var target_data: TargetData

@onready var hurtbox: Hurtbox = $Hurtbox

func _ready():
	hurtbox.setup(self)
	setup_target_data(target_data)
