class_name MobileControls
extends CanvasLayer

## On-screen touch buttons that feed real key events into Godot's input map, so
## the existing keyboard code keeps working unchanged. Configure which buttons
## appear per mode via the exported flags.

@export var show_dpad: bool = false
@export var show_jump: bool = false
@export var show_shoot: bool = false
@export var show_melee: bool = false
@export var show_duck: bool = false

## Key codes matching res://project.godot [input] map.
const KEY_JUMP := 32        # KEY_SPACE
const KEY_LEFT := 4194319   # KEY_LEFT
const KEY_RIGHT := 4194321  # KEY_RIGHT
const KEY_SHOOT := 4194309  # KEY_ENTER
const KEY_ATTACK := 4194325 # KEY_SHIFT
const KEY_SLIDE := 4194322  # KEY_DOWN
const KEY_S := 83           # KEY_S

var _btn_size: float = 90.0


var container: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()


func _process(_delta: float) -> void:
	if container != null:
		container.mouse_filter = Control.MOUSE_FILTER_IGNORE if get_tree().paused else Control.MOUSE_FILTER_STOP


func _build_ui() -> void:
	var vp: Rect2 = Rect2(Vector2.ZERO, get_viewport().size)
	var control_layer: CanvasLayer = CanvasLayer.new()
	control_layer.layer = 200
	add_child(control_layer)

	container = Control.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.mouse_filter = Control.MOUSE_FILTER_STOP
	control_layer.add_child(container)

	if show_dpad:
		var pad_w: float = 220.0
		var pad_h: float = 170.0
		var pad_x: float = 50.0
		var pad_y: float = vp.size.y - pad_h - 60.0

		var left_btn: Button = _make_button("L", Vector2(pad_x + pad_w * 0.5 - _btn_size * 0.5 - 45.0, pad_y + pad_h * 0.5 - _btn_size * 0.5 + 55.0), Vector2(_btn_size, _btn_size), container)
		left_btn.button_down.connect(func(_ev): _key_down(KEY_LEFT))
		left_btn.button_up.connect(func(_ev): _key_up(KEY_LEFT))

		var right_btn: Button = _make_button("R", Vector2(pad_x + pad_w * 0.5 - _btn_size * 0.5 + 45.0, pad_y + pad_h * 0.5 - _btn_size * 0.5 + 55.0), Vector2(_btn_size, _btn_size), container)
		right_btn.button_down.connect(func(_ev): _key_down(KEY_RIGHT))
		right_btn.button_up.connect(func(_ev): _key_up(KEY_RIGHT))

	if show_duck:
		var dx: float = 50.0
		var dy: float = vp.size.y - _btn_size * 1.1 - 60.0
		var duck_btn: Button = _make_button("DUCK", Vector2(dx, dy), Vector2(_btn_size * 1.1, _btn_size * 1.1), container)
		duck_btn.button_down.connect(func(_ev): _key_down(KEY_SLIDE))
		duck_btn.button_up.connect(func(_ev): _key_up(KEY_SLIDE))

	if show_jump:
		var duck_right: float = 50.0 + _btn_size * 1.1 + 20.0 if show_duck else vp.size.x * 0.30
		var jx: float = duck_right
		var jy: float = vp.size.y - _btn_size * 1.1 - 60.0
		var jump_btn: Button = _make_button("JUMP", Vector2(jx, jy), Vector2(_btn_size * 1.1, _btn_size * 1.1), container)
		jump_btn.button_down.connect(func(_ev): _key_down(KEY_JUMP))
		jump_btn.button_up.connect(func(_ev): _key_up(KEY_JUMP))

	# Right side: horizontal line — Melee then Shoot.
	var right_base_x: float = vp.size.x - _btn_size * 1.1 - 40.0
	var right_y: float = vp.size.y - _btn_size * 1.1 - 60.0
	var right_gap: float = _btn_size * 1.1 + 20.0

	if show_melee:
		var melee_btn: Button = _make_button("MELEE", Vector2(right_base_x - right_gap, right_y), Vector2(_btn_size * 1.1, _btn_size * 1.1), container)
		melee_btn.button_down.connect(func(_ev): _key_down(KEY_ATTACK))
		melee_btn.button_up.connect(func(_ev): _key_up(KEY_ATTACK))

	if show_shoot:
		var shoot_btn: Button = _make_button("SHOOT", Vector2(right_base_x, right_y), Vector2(_btn_size * 1.1, _btn_size * 1.1), container)
		shoot_btn.button_down.connect(func(_ev): _key_down(KEY_SHOOT))
		shoot_btn.button_up.connect(func(_ev): _key_up(KEY_SHOOT))


func _make_button(label: String, pos: Vector2, size: Vector2, parent: Control) -> Button:
	var btn: Button = Button.new()
	btn.text = label
	btn.position = pos
	btn.size = size
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	btn.add_theme_font_size_override("font_size", 20)
	btn.add_theme_color_override("font_color", Color(1, 1, 1))
	btn.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	btn.add_theme_color_override("font_pressed_color", Color(0.9, 0.9, 0.9))

	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = Color(1, 1, 1, 0.20)
	normal.set_border_width_all(2)
	normal.border_color = Color(1, 1, 1, 0.50)
	normal.set_corner_radius_all(14)
	btn.add_theme_stylebox_override("normal", normal)

	var pressed: StyleBoxFlat = StyleBoxFlat.new()
	pressed.bg_color = Color(1, 1, 1, 0.45)
	pressed.set_border_width_all(2)
	pressed.border_color = Color(1, 1, 1, 0.80)
	pressed.set_corner_radius_all(14)
	btn.add_theme_stylebox_override("pressed", pressed)

	var hover: StyleBoxFlat = StyleBoxFlat.new()
	hover.bg_color = Color(1, 1, 1, 0.30)
	hover.set_border_width_all(2)
	hover.border_color = Color(1, 1, 1, 0.65)
	hover.set_corner_radius_all(14)
	btn.add_theme_stylebox_override("hover", hover)

	parent.add_child(btn)
	return btn


func _key_down(key: int) -> void:
	var ev: InputEventKey = InputEventKey.new()
	ev.pressed = true
	ev.keycode = key as Key
	ev.physical_keycode = key as Key
	Input.parse_input_event(ev)


func _key_up(key: int) -> void:
	var ev: InputEventKey = InputEventKey.new()
	ev.pressed = false
	ev.keycode = key as Key
	ev.physical_keycode = key as Key
	Input.parse_input_event(ev)
