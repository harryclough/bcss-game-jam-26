class_name UnitPreview extends Control

signal pressed()

@export var default_color: Color
@export var selected_color: Color

@onready var sprite: AnimatedSprite2D = %AnimatedSprite2D
@onready var name_label: Label = %Name
@onready var button: Button = %Button
@onready var key_label: Label = %KeyLabel
@onready var cost_label: Label = %CostValue
@onready var sprite_container: PanelContainer = %SpriteContainer

var sb: StyleBoxFlat
var selected: bool:
	set(value):
		selected = value
		update_bg()

func setup(placeable: Placeable, selected: bool, slot: int) -> void:
	name_label.text = placeable.display_name
	button.pressed.connect(pressed.emit)
	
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
	ev.physical_keycode = (KEY_1 + slot) as Key
	var sc := Shortcut.new()
	sc.events = [ev]
	button.shortcut = sc
	key_label.text = "[%s]" % (slot + 1)

func _on_cost_change(placeable: Placeable) -> void:
	update_cost(placeable.current_cost)

func update_cost(cost: float) -> void:
	cost_label.text = str(int(roundi(cost)))

func update_bg() -> void:
	if selected:
		sb.bg_color = selected_color
	else:
		sb.bg_color = default_color

func fit_sprite() -> void:
	var texture := sprite.sprite_frames.get_frame_texture(
		sprite.animation,
		0
	)

	if texture == null:
		return

	var texture_size := texture.get_size()
	var available_size := sprite_container.size

	var scale_factor := minf(
		available_size.x / texture_size.x,
		available_size.y / texture_size.y
	)
	sprite.scale = Vector2.ONE * scale_factor
	sprite.position = available_size / 2.0
