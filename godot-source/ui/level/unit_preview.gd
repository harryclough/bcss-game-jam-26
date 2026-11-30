class_name UnitPreview extends Control

signal pressed()

@export var default_color: Color
@export var selected_color: Color

var sprite: AnimatedSprite2D

var sb: StyleBox
var selected: bool:
	set(value):
		selected = value
		update_bg()

func setup(placeable: Placeable, selected: bool, slot: int):
	sprite = %AnimatedSprite2D
	%Name.text = placeable.display_name
	%Button.pressed.connect(pressed.emit)
	
	placeable.cost_change.connect(_on_cost_change)
	update_cost(placeable.current_cost)
	
	if placeable.preview:
		sprite.sprite_frames = placeable.preview
		sprite.play(Unit.STATE_IDLE)
		fit_sprite()
	
	sb = StyleBoxFlat.new()
	sb.set_corner_radius_all(8)
	add_theme_stylebox_override("panel", sb)
	self.selected = selected
	
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_1 + slot
	var sc := Shortcut.new()
	sc.events = [ev]
	%Button.shortcut = sc
	%KeyLabel.text = "[%s]" % (slot + 1)

func _on_cost_change(placeable: Placeable):
	update_cost(placeable.current_cost)

func update_cost(cost: float):
	%CostValue.text = str(int(round(cost)))

func update_bg():
	if selected:
		sb.bg_color = selected_color
	else:
		sb.bg_color = default_color

func fit_sprite() -> void:
	var texture = sprite.sprite_frames.get_frame_texture(
		sprite.animation,
		0
	)

	if texture == null:
		return

	var texture_size = texture.get_size()
	var available_size = %SpriteContainer.size

	var scale_factor = min(
		available_size.x / texture_size.x,
		available_size.y / texture_size.y
	)
	sprite.scale = Vector2.ONE * scale_factor
	sprite.position = available_size / 2.0
