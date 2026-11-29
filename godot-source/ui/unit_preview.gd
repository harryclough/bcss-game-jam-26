class_name UnitPreview extends Control

@export var default_color: Color
@export var selected_color: Color

@export var sprite: AnimatedSprite2D
@export var name_label: Label
@export var cost_value: Label
@export var sprite_panel: Container


var sb: StyleBox
var selected: bool:
	set(value):
		selected = value
		update_bg()

func setup(placeable: Placeable, selected: bool):
	name_label.text = placeable.display_name
	cost_value.text = str(int(placeable.cost))
	if placeable.preview:
		sprite.sprite_frames = placeable.preview
		sprite.play(Unit.STATE_IDLE)
		fit_sprite()
	sb = StyleBoxFlat.new()
	add_theme_stylebox_override("panel", sb)
	self.selected = selected
	
func update_cost(cost: float):
	cost_value.text = str(int(cost))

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
	var available_size = sprite_panel.size

	var scale_factor = min(
		available_size.x / texture_size.x,
		available_size.y / texture_size.y
	)
	sprite.scale = Vector2.ONE * scale_factor
	sprite.position = available_size / 2.0
