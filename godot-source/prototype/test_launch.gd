extends Node2D

@export var planet: Planet
@export var missile: PackedScene

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		spawn_missile()

func spawn_missile():
	if !planet:
		push_warning("No planet assigned to launcher.")
		return

	var new_missile: Projectile = missile.instantiate()
	add_child(new_missile)
	var mouse_pos = get_local_mouse_position()
	var delta = mouse_pos - planet.position
	new_missile.init(mouse_pos, atan2(delta.y, delta.x) - PI/2)
