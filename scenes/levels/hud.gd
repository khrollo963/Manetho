class_name RunnerHUD
extends CanvasLayer

## The endless run's HUD.
##
## Distance is the score: `metres` is derived straight from how far Manetho has
## run, and kills and pickups feed a separate `bonus`. Kept in a CanvasLayer that
## keeps processing while the tree is paused, so the game-over panel stays alive.

const SAVE_PATH := "user://manetho_scores.cfg"
const PIXELS_PER_METRE := 50.0

const TITLE_SIZE := 40
const BODY_SIZE := 26
const BUTTON_SIZE := 24

const POPUP_OFFSET := Vector2(96.0, 146.0)
const POPUP_RISE := 26.0
const POPUP_TIME := 0.7

# --- the name AMUN -----------------------------------------------------------
const LETTERS := ["A", "M", "U", "N"]
const LETTER_DIM := Color(0.40, 0.35, 0.22)
const LETTER_LIT := Color(1.0, 0.84, 0.28)
const LETTER_SIZE := 38
const DUPLICATE_LETTER_POINTS := 120
const AMUN_REWARD := 700
const AMUN_INVINCIBLE := 9.0
const AMUN_HEAL := 4
const AMUN_HOMING_TIME := 10.0
const DEFLECT_POINTS := 50
const LANDING_REWARD := 30
const LANDING_REWARD_COOLDOWN := 0.65

@onready var health_label: Label = $HealthLabel
@onready var distance_label: Label = $DistanceLabel
@onready var score_label: Label = $ScoreLabel
@onready var kills_label: Label = $KillsLabel

var metres := 0
var bonus := 0
var kills := 0
var ankhs := 0
var shots_fired := 0
var shots_hit := 0
var projectiles_deflected := 0
var best_metres := 0
var game_over := false
var landing_reward_cooldown: float = 0.0

var panel: ColorRect
var distance_result: Label
var score_result: Label
var best_result: Label
var kills_result: Label
var ankhs_result: Label
var gems_result: Label
var deflected_result: Label
var accuracy_result: Label
var gems := 0
var resurrections := 0
var letters: Dictionary = {}
var letter_labels: Dictionary = {}
var letter_strip: HBoxContainer
var res_label: Label
var buff_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("hud")
	best_metres = _load_best()
	set_health(3)
	metres = 0
	distance_label.text = "0 M"
	score_label.text = "SCORE: 0"
	kills_label.text = "KILLS: 0"
	_build_game_over_panel()
	_build_letter_strip()
	_build_resurrection_label()
	_build_buff_label()


## Runs every frame so the buff strip can count down. PROCESS_MODE_ALWAYS is set
## above, so it keeps ticking even on the game over screen.
func _process(delta: float) -> void:
	landing_reward_cooldown = maxf(landing_reward_cooldown - delta, 0.0)
	if buff_label == null:
		return
	var player: Node = get_tree().get_first_node_in_group("player")
	if player == null or not player.has_method("active_buffs"):
		buff_label.text = ""
		return
	buff_label.text = "\n".join(player.active_buffs())


func _build_buff_label() -> void:
	buff_label = Label.new()
	buff_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	buff_label.offset_top = -104.0
	buff_label.offset_bottom = -18.0
	buff_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	buff_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	buff_label.add_theme_font_size_override("font_size", 22)
	buff_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.34))
	buff_label.add_theme_color_override("font_outline_color", Color(0.055, 0.043, 0.098))
	buff_label.add_theme_constant_override("outline_size", 6)
	buff_label.text = ""
	add_child(buff_label)


## A big two-line flash naming what was just picked up.
func announce_buff(title: String, effect: String) -> void:
	var label := Label.new()
	label.text = "%s\n%s" % [title, effect]
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 54)
	label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.36))
	label.add_theme_color_override("font_outline_color", Color(0.055, 0.043, 0.098))
	label.add_theme_constant_override("outline_size", 12)
	label.modulate.a = 0.0
	add_child(label)
	var tween := create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.16)
	tween.tween_interval(0.85)
	tween.tween_property(label, "modulate:a", 0.0, 0.6)
	tween.tween_callback(label.queue_free)


# --- the name AMUN -----------------------------------------------------------

## Four cartouches across the top. A mummy or a wizard leaves one behind now and
## then, and the matching letter lights up gold.
func _build_letter_strip() -> void:
	letter_strip = HBoxContainer.new()
	letter_strip.add_theme_constant_override("separation", 14)
	letter_strip.position = Vector2(452, 14)
	add_child(letter_strip)
	for letter: String in LETTERS:
		var label := Label.new()
		label.text = letter
		label.pivot_offset = Vector2(LETTER_SIZE * 0.5, LETTER_SIZE * 0.6)
		label.add_theme_font_size_override("font_size", LETTER_SIZE)
		label.add_theme_color_override("font_color", LETTER_DIM)
		label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.10))
		label.add_theme_constant_override("outline_size", 7)
		letter_strip.add_child(label)
		letter_labels[letter] = label


func _build_resurrection_label() -> void:
	res_label = Label.new()
	res_label.anchor_left = 1.0
	res_label.anchor_right = 1.0
	res_label.offset_left = -340.0
	res_label.offset_top = 74.0
	res_label.offset_right = -24.0
	res_label.offset_bottom = 110.0
	res_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	res_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	res_label.add_theme_font_size_override("font_size", 24)
	res_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.3))
	res_label.text = ""
	add_child(res_label)


## Called by a cartouche dropped by a mummy or a wizard.
func collect_letter(letter: String) -> void:
	if game_over or not letter_labels.has(letter):
		return
	if letters.get(letter, false):
		# a run can hand out the same cartouche twice; it still pays
		add_points(DUPLICATE_LETTER_POINTS)
		show_popup(DUPLICATE_LETTER_POINTS)
		return
	letters[letter] = true
	var label: Label = letter_labels[letter]
	label.add_theme_color_override("font_color", LETTER_LIT)
	var tween := create_tween()
	tween.tween_property(label, "scale", Vector2(1.5, 1.5), 0.12)
	tween.tween_property(label, "scale", Vector2.ONE, 0.20)
	if letters.size() >= LETTERS.size():
		_speak_the_name()


## All four letters: the name is whole. He is healed, wreathed in power, and the
## cartouches go dark so the name can be spelled out all over again.
func _speak_the_name() -> void:
	letters.clear()
	add_points(AMUN_REWARD)
	var player: Node = get_tree().get_first_node_in_group("player")
	if player != null:
		if player.has_method("heal"):
			player.heal(AMUN_HEAL)
		if player.has_method("start_invincible"):
			player.start_invincible(AMUN_INVINCIBLE)
		if player.has_method("start_homing_shots"):
			player.start_homing_shots(AMUN_HOMING_TIME)
	_banner("AMUN")
	announce_buff("AMUN COMPLETE", "700 POINTS  ·  HOMING SHOTS")
	var tween := create_tween()
	tween.tween_interval(1.0)
	tween.tween_callback(_dim_letters)


func _dim_letters() -> void:
	for letter: String in LETTERS:
		(letter_labels[letter] as Label).add_theme_color_override("font_color", LETTER_DIM)


## A big centred word that swells in and fades.
func _banner(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 104)
	label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.32))
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.10))
	label.add_theme_constant_override("outline_size", 16)
	label.modulate.a = 0.0
	add_child(label)
	var tween := create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.18)
	tween.tween_interval(0.7)
	tween.tween_property(label, "modulate:a", 0.0, 1.1)
	tween.tween_callback(label.queue_free)


func add_gem(_kind: String) -> void:
	gems += 1


## How many free comebacks the red ruby has banked.
func set_resurrections(value: int) -> void:
	resurrections = value
	if res_label != null:
		res_label.text = ("RESURRECTION x%d" % value) if value > 0 else ""


# --- live readouts -----------------------------------------------------------

## Called by the level every frame with the raw pixel distance travelled.
func set_distance(pixels: float) -> void:
	if game_over:
		return
	metres = int(maxf(pixels, 0.0) / PIXELS_PER_METRE)
	distance_label.text = str(metres) + " M"
	_refresh_score()


func set_health(value: int) -> void:
	health_label.text = "HEALTH: " + str(maxi(value, 0))


## Called by mummies (15) and wizards (250).
func add_kill(points: int = 15) -> void:
	if game_over:
		return
	kills += 1
	kills_label.text = "KILLS: " + str(kills)
	add_points(points)
	show_popup(points)


## Called by the ankh and by anything else worth points.
func add_points(amount: int) -> void:
	if game_over:
		return
	bonus += amount
	_refresh_score()


## Rewards clean, committed landings after a meaningful jump. A short cooldown
## prevents tiny rapid hops from becoming an exploit.
func add_landing_reward(precision: float) -> void:
	if game_over or landing_reward_cooldown > 0.0:
		return
	var points: int = roundi(float(LANDING_REWARD) * clampf(precision, 0.0, 1.0))
	if points <= 0:
		return
	landing_reward_cooldown = LANDING_REWARD_COOLDOWN
	add_points(points)
	show_popup(points)


func add_ankh() -> void:
	if game_over:
		return
	ankhs += 1


## Player projectiles count as hits only when they damage a target.
func record_shot_fired() -> void:
	shots_fired += 1


func record_shot_hit() -> void:
	shots_hit += 1


## Deflected wizard bolts give a small score reward as well as the game-over stat.
func record_projectile_deflected() -> void:
	if game_over:
		return
	projectiles_deflected += 1
	add_points(DEFLECT_POINTS)
	show_popup(DEFLECT_POINTS)


func _refresh_score() -> void:
	score_label.text = "SCORE: " + str(metres + bonus)


func show_popup(amount: int) -> void:
	var popup := Label.new()
	popup.text = "+" + str(amount)
	popup.position = POPUP_OFFSET
	popup.add_theme_font_size_override("font_size", BODY_SIZE)
	popup.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	add_child(popup)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(popup, "position:y", popup.position.y - POPUP_RISE, POPUP_TIME)
	tween.tween_property(popup, "modulate:a", 0.0, POPUP_TIME)
	tween.chain().tween_callback(popup.queue_free)


# --- game over ---------------------------------------------------------------

## Called by the player when health runs out, and by the level on a fatal fall.
func show_game_over() -> void:
	if game_over:
		return
	game_over = true

	var new_best := metres > best_metres
	if new_best:
		best_metres = metres
		_save_best(best_metres)

	distance_result.text = "DISTANCE: " + str(metres) + " M"
	score_result.text = "SCORE: " + str(metres + bonus)
	best_result.text = ("NEW BEST: " if new_best else "BEST: ") + str(best_metres) + " M"
	kills_result.text = "KILLS: " + str(kills)
	ankhs_result.text = "ANKHS: " + str(ankhs)
	gems_result.text = "JEWELS: " + str(gems)
	deflected_result.text = "PROJECTILES DEFLECTED: " + str(projectiles_deflected)
	var misses: int = maxi(shots_fired - shots_hit, 0)
	var accuracy: float = 100.0 * float(shots_hit) / float(shots_fired) if shots_fired > 0 else 0.0
	accuracy_result.text = "ACCURACY: %d HIT / %d MISSED  (%.0f%%)" % [shots_hit, misses, accuracy]
	panel.visible = true
	get_tree().paused = true


func _build_game_over_panel() -> void:
	panel = ColorRect.new()
	panel.color = Color(0, 0, 0, 0.82)
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	panel.visible = false
	add_child(panel)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	center.add_child(box)

	box.add_child(_make_label("GAME OVER", TITLE_SIZE))

	distance_result = _make_label("", BODY_SIZE)
	box.add_child(distance_result)

	score_result = _make_label("", BODY_SIZE)
	box.add_child(score_result)

	best_result = _make_label("", BODY_SIZE)
	box.add_child(best_result)

	kills_result = _make_label("", BODY_SIZE)
	box.add_child(kills_result)

	ankhs_result = _make_label("", BODY_SIZE)
	box.add_child(ankhs_result)

	gems_result = _make_label("", BODY_SIZE)
	box.add_child(gems_result)

	deflected_result = _make_label("", BODY_SIZE)
	box.add_child(deflected_result)

	accuracy_result = _make_label("", BODY_SIZE)
	box.add_child(accuracy_result)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 14)
	box.add_child(gap)

	var hint := _make_label("Space to jump   Down to slide   Enter to shoot", 18)
	hint.modulate = Color(1, 1, 1, 0.65)
	box.add_child(hint)

	var restart := _make_button("Run again")
	restart.pressed.connect(_on_restart_pressed)
	box.add_child(restart)

	var menu := _make_button("Main Menu")
	menu.pressed.connect(_on_menu_pressed)
	box.add_child(menu)


func _make_label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	return label


func _make_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(280, 56)
	button.process_mode = Node.PROCESS_MODE_ALWAYS
	button.add_theme_font_size_override("font_size", BUTTON_SIZE)
	return button


func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")


func _load_best() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		return cfg.get_value("scores", "best_metres", 0)
	return 0


func _save_best(value: int) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("scores", "best_metres", value)
	cfg.save(SAVE_PATH)
