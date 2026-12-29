class_name ToKnowHud
extends CanvasLayer

var level: ToKnowLevel
var health_label: Label
var ankh_label: Label
var damage_label: Label
var status_label: Label
var overlay: ColorRect
var overlay_title: Label
var overlay_hint: Label
var finish_ready: bool = false


func _ready() -> void:
	add_to_group("hud")
	_build_ui()
	set_ankhs(0)
	set_damage_taken(0)


func set_health(value: int) -> void:
	if health_label != null:
		var shown_health: int = clampi(value, 0, level.player.max_health if level != null and is_instance_valid(level.player) else 5)
		health_label.text = "HP  %d / %d" % [shown_health, level.player.max_health if level != null and is_instance_valid(level.player) else 5]
		health_label.add_theme_color_override("font_color", Color(1.0, 0.24, 0.18) if shown_health <= 2 else Color(1.0, 0.68, 0.58))


func set_ankhs(value: int) -> void:
	if ankh_label != null:
		ankh_label.text = "ANKHS COLLECTED  %d" % value


func set_damage_taken(value: int) -> void:
	if damage_label != null:
		damage_label.text = "DAMAGE TAKEN  %d" % value


func show_game_over() -> void:
	_show_overlay("MANETHO HAS FALLEN", "R — RETRY     M — MAIN MENU     ENTER — RETURN TO STORY")
	finish_ready = false


func show_finish() -> void:
	finish_ready = true
	_show_overlay("MYSTERY COMPLETE", "ENTER — RETURN TO THE SPHINX")


func show_status(message: String) -> void:
	status_label.text = message
	status_label.visible = true
	var tween: Tween = create_tween()
	tween.tween_interval(1.6)
	tween.tween_callback(func() -> void:
		if is_instance_valid(status_label):
			status_label.visible = false
	)


func _process(_delta: float) -> void:
	if overlay == null:
		return
	if not finish_ready and level != null and level.player != null and level.player.dead and not overlay.visible:
		_show_overlay("MANETHO HAS FALLEN", "R — RETRY     M — MAIN MENU     ENTER — RETURN TO STORY")
	if not overlay.visible:
		return
	if Input.is_key_pressed(KEY_R):
		get_tree().paused = false
		get_tree().reload_current_scene()
	elif Input.is_key_pressed(KEY_M):
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
	elif (Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("attack")) and (finish_ready or (level != null and level.player != null and level.player.dead)):
		get_tree().paused = false
		if finish_ready:
			StoryMode.return_to_level_select = true
		get_tree().change_scene_to_file("res://scenes/levels/story_mode.tscn")


func _show_overlay(title: String, hint: String) -> void:
	overlay_title.text = title
	overlay_hint.text = hint
	overlay.visible = true


func _build_ui() -> void:
	var panel: ColorRect = ColorRect.new()
	panel.position = Vector2(18.0, 82.0)
	panel.size = Vector2(260.0, 124.0)
	panel.color = Color(0.035, 0.025, 0.045, 0.76)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	var stage_label: Label = _make_label("STAGE 1 / 4  •  TO KNOW", Vector2(28.0, 88.0), 19, Color(1.0, 0.84, 0.42))
	stage_label.name = "StageLabel"
	health_label = _make_label("HP  5 / 5", Vector2(28.0, 120.0), 22, Color(1.0, 0.68, 0.58))
	ankh_label = _make_label("ANKHS  0", Vector2(28.0, 150.0), 18, Color(1.0, 0.83, 0.36))
	damage_label = _make_label("DAMAGE  0", Vector2(28.0, 176.0), 17, Color(1.0, 0.56, 0.40))
	status_label = _make_label("", Vector2(24.0, 212.0), 18, Color(0.95, 0.92, 0.82))
	status_label.visible = false
	overlay = ColorRect.new()
	overlay.color = Color(0.025, 0.02, 0.04, 0.88)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	add_child(overlay)
	overlay_title = Label.new()
	overlay_title.add_theme_font_size_override("font_size", 42)
	overlay_title.add_theme_color_override("font_color", Color(1.0, 0.83, 0.36))
	overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_title.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	overlay_title.offset_left = -500.0
	overlay_title.offset_right = 500.0
	overlay_title.offset_top = -72.0
	overlay_title.offset_bottom = -12.0
	overlay_hint = Label.new()
	overlay_hint.add_theme_font_size_override("font_size", 24)
	overlay_hint.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78))
	overlay_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	overlay_hint.offset_left = -500.0
	overlay_hint.offset_right = 500.0
	overlay_hint.offset_top = 10.0
	overlay_hint.offset_bottom = 54.0
	overlay.add_child(overlay_title)
	overlay.add_child(overlay_hint)


func _make_label(text_value: String, at: Vector2, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text_value
	label.position = at
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.06))
	label.add_theme_constant_override("outline_size", 5)
	add_child(label)
	return label
