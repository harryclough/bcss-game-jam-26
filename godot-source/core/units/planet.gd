class_name Planet extends Targetable


@onready var radius = $Hurtbox/CollisionShape2D.shape.radius
@export var target_data: TargetData

@onready var hurtbox: Hurtbox = $Hurtbox

func _ready():
	hurtbox.setup(self)
	setup_target_data(target_data)
	$HealthBar.setup(self)
