class_name StoryMode
extends Control

const PLAYER_SCENE: PackedScene = preload("res://scenes/characters/player/player.tscn")
const SPHINX_TEXTURE: Texture2D = preload("res://sprites/characters/player/Sphinx.png")
const SOUL_FIRE_TEXTURE: Texture2D = preload("res://assets/Story_Mode_Assets/Ancient_Egypt_Pixel_VFX/02_Curses_Undead/soul_fire/soul_fire_strip_1x.png")
const TEMPLE_OBELISK: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Monuments/sand_monuments_obelisk_01.png")
const TEMPLE_ARCH: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Ruins/sand_ruins_ruined_archway_01.png")
const TEMPLE_MASK: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Relics/sand_relics_golden_mask_01.png")
const TEMPLE_MUSIC: AudioStreamOggVorbis = preload("res://audio/2. Scorchlight Mirage.ogg")
const DIALOGUE_TEXT: String = "Welcome, young priest, to the temple of the Sphinx. I am the Sphinx, the great bearer of mysteries. To proceed to the treasure of the Pharaoh, you must complete all four of my mysteries."
const LEVEL_NAMES: Array[String] = ["Level 1: To Know", "Level 2: To Dare", "Level 3: To Will", "Level 4: To Keep Silent"]
const GREEK_EASTER_EGGS: Array[String] = ["Ὑδροχόος", "Λέων", "Ταῦρος", "Σκορπίος"]
const SPHINX_REGION: Rect2 = Rect2(38.0, 8.0, 330.0, 320.0)
const GRAVITY: float = 1500.0
const PLAYER_SPEED: float = 210.0

static var return_to_level_select: bool = false

@onready var back_button: Button = $Content/Stack/BackButton

var player: Player
var temple: Node2D
var sphinx: Sprite2D
var prompt_label: Label
var dialogue_panel: PanelContainer
var dialogue_label: Label
var level_panel: PanelContainer
var music_player: AudioStreamPlayer
var dialogue_active: bool = false
var level_select_active: bool = false
var can_interact: bool = false
var dialogue_finished: bool = false
var interaction_radius: float = 360.0


func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	back_button.visible = false
	_build_temple_chamber()
	_start_temple_music()
	$Content.visible = false
	_build_dialogue_ui()
	_build_level_selection()
	dialogue_panel.visible = false
	level_panel.visible = false
	prompt_label.visible = false
	if return_to_level_select:
		return_to_level_select = false
		dialogue_finished = true
		level_select_active = true
		level_panel.visible = true
		_set_story_ui(true)


func _physics_process(delta: float) -> void:
	if player == null or not player.is_inside_tree() or dialogue_active or level_select_active:
		return
	var move_direction: float = Input.get_axis("move_left", "move_right")
	if move_direction == 0.0:
		move_direction = float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
	player.velocity.x = move_direction * PLAYER_SPEED
	if move_direction != 0.0:
		player.sprite.flip_h = move_direction < 0.0
	player.velocity.y += GRAVITY * delta
	player.move_and_slide()
	player.global_position.x = clampf(player.global_position.x, 70.0, 1000.0)
	if player.global_position.y > 558.0:
		player.global_position.y = 558.0
		player.velocity.y = 0.0


func _process(_delta: float) -> void:
	if level_select_active:
		return
	if dialogue_finished:
		prompt_label.visible = false
		return
	if dialogue_active:
		if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("attack"):
			_finish_dialogue()
		return
	can_interact = player.global_position.distance_to(sphinx.global_position) <= interaction_radius
	prompt_label.visible = can_interact
	if can_interact and Input.is_action_just_pressed("attack"):
		_begin_dialogue()


func _start_temple_music() -> void:
	var looping_music: AudioStreamOggVorbis = TEMPLE_MUSIC.duplicate() as AudioStreamOggVorbis
	looping_music.loop = true
	music_player = AudioStreamPlayer.new()
	music_player.name = "TempleMusic"
	music_player.stream = looping_music
	music_player.bus = "Master"
	music_player.autoplay = true
	add_child(music_player)
	music_player.play()


func _build_temple_chamber() -> void:
	temple = Node2D.new()
	temple.name = "TempleChamber"
	add_child(temple)
	move_child(temple, 2)
	var wall_line: ColorRect = ColorRect.new()
	wall_line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wall_line.color = Color(0.07, 0.055, 0.10, 0.32)
	temple.add_child(wall_line)
	var back_wall: ColorRect = ColorRect.new()
	back_wall.position = Vector2(0, 430)
	back_wall.size = Vector2(1152, 218)
	back_wall.color = Color(0.14, 0.095, 0.08)
	temple.add_child(back_wall)
	var floor_line: ColorRect = ColorRect.new()
	floor_line.position = Vector2(0, 558)
	floor_line.size = Vector2(1152, 90)
	floor_line.color = Color(0.32, 0.22, 0.13)
	temple.add_child(floor_line)
	for pillar_x: float in [90.0, 1062.0]:
		var pillar: ColorRect = ColorRect.new()
		pillar.position = Vector2(pillar_x, 90)
		pillar.size = Vector2(62, 420)
		pillar.color = Color(0.49, 0.34, 0.20)
		temple.add_child(pillar)
		var painted_shaft: ColorRect = ColorRect.new()
		painted_shaft.position = Vector2(pillar_x + 10.0, 112.0)
		painted_shaft.size = Vector2(42.0, 354.0)
		painted_shaft.color = Color(0.61, 0.43, 0.25)
		temple.add_child(painted_shaft)
		var band: ColorRect = ColorRect.new()
		band.position = Vector2(pillar_x - 3.0, 176.0)
		band.size = Vector2(68.0, 18.0)
		band.color = Color(0.13, 0.54, 0.58)
		temple.add_child(band)
		var gold_band: ColorRect = ColorRect.new()
		gold_band.position = Vector2(pillar_x - 4.0, 334.0)
		gold_band.size = Vector2(70.0, 14.0)
		gold_band.color = Color(0.91, 0.69, 0.31)
		temple.add_child(gold_band)
		var capital: ColorRect = ColorRect.new()
		capital.position = Vector2(pillar_x - 14, 78)
		capital.size = Vector2(90, 24)
		capital.color = Color(0.76, 0.56, 0.29)
		temple.add_child(capital)
		_add_temple_flame(Vector2(pillar_x + 30.0, 118.0))
		_add_temple_flame(Vector2(pillar_x + 30.0, 402.0))
	var dais: ColorRect = ColorRect.new()
	dais.position = Vector2(615, 494)
	dais.size = Vector2(480, 64)
	dais.color = Color(0.38, 0.25, 0.14)
	dais.z_index = 4
	temple.add_child(dais)
	var dais_top: ColorRect = ColorRect.new()
	dais_top.position = Vector2(600, 484)
	dais_top.size = Vector2(510, 18)
	dais_top.color = Color(0.77, 0.57, 0.29)
	dais_top.z_index = 5
	temple.add_child(dais_top)
	var dais_front: ColorRect = ColorRect.new()
	dais_front.position = Vector2(615.0, 502.0)
	dais_front.size = Vector2(480.0, 56.0)
	dais_front.color = Color(0.29, 0.19, 0.13)
	dais_front.z_index = 5
	temple.add_child(dais_front)
	# Physical barrier matches the visible dais front: Manetho stays in the
	# player area rather than walking into/through the Sphinx's raised podium.
	var dais_blocker: StaticBody2D = StaticBody2D.new()
	dais_blocker.name = "SphinxPodiumBlocker"
	dais_blocker.position = Vector2(855.0, 531.0)
	dais_blocker.collision_layer = 1
	dais_blocker.collision_mask = 1
	var blocker_shape: CollisionShape2D = CollisionShape2D.new()
	var blocker_rect: RectangleShape2D = RectangleShape2D.new()
	blocker_rect.size = Vector2(480.0, 54.0)
	blocker_shape.shape = blocker_rect
	dais_blocker.add_child(blocker_shape)
	temple.add_child(dais_blocker)
	for trim_y: float in [514.0, 542.0]:
		var trim: ColorRect = ColorRect.new()
		trim.position = Vector2(615.0, trim_y)
		trim.size = Vector2(480.0, 5.0)
		trim.color = Color(0.69, 0.48, 0.24)
		temple.add_child(trim)
	# Decorative false arch behind the Sphinx frames the dais without blocking the player.
	var rear_arch: Sprite2D = Sprite2D.new()
	rear_arch.texture = TEMPLE_ARCH
	rear_arch.position = Vector2(860.0, 410.0)
	rear_arch.scale = Vector2(1.05, 1.05)
	rear_arch.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rear_arch.z_index = -1
	temple.add_child(rear_arch)
	for ornament_x: float in [250.0, 405.0, 545.0, 1080.0]:
		var mask: Sprite2D = Sprite2D.new()
		mask.texture = TEMPLE_MASK
		mask.position = Vector2(ornament_x, 300.0 if int(ornament_x) % 2 == 0 else 330.0)
		mask.scale = Vector2(0.30, 0.30)
		mask.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mask.z_index = 2
		temple.add_child(mask)
	for obelisk_x: float in [180.0, 1080.0]:
		var obelisk: Sprite2D = Sprite2D.new()
		obelisk.texture = TEMPLE_OBELISK
		obelisk.position = Vector2(obelisk_x, 425.0)
		obelisk.scale = Vector2(0.32, 0.32)
		obelisk.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		obelisk.z_index = 1
		temple.add_child(obelisk)
	var player_instance: Node = PLAYER_SCENE.instantiate()
	player = player_instance as Player
	player.name = "Manetho"
	player.auto_run = false
	player.run_speed = PLAYER_SPEED
	player.set_physics_process(false)
	player.visible = true
	player.position = Vector2(245, 468)
	temple.add_child(player)
	var sphinx_region: AtlasTexture = AtlasTexture.new()
	sphinx_region.atlas = SPHINX_TEXTURE
	sphinx_region.region = SPHINX_REGION
	sphinx_region.filter_clip = true
	sphinx = Sprite2D.new()
	sphinx.name = "Sphinx"
	sphinx.texture = sphinx_region
	sphinx.position = Vector2(895, 346)
	sphinx.scale = Vector2(0.86, 0.86)
	sphinx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	temple.add_child(sphinx)
	var prompt_wrap: CenterContainer = CenterContainer.new()
	prompt_wrap.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	prompt_wrap.offset_left = -120
	prompt_wrap.offset_right = 120
	prompt_wrap.offset_top = 150
	prompt_wrap.offset_bottom = 196
	prompt_label = Label.new()
	prompt_label.text = "[SHIFT] SPEAK"
	prompt_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.43))
	prompt_label.add_theme_font_size_override("font_size", 22)
	prompt_wrap.add_child(prompt_label)
	add_child(prompt_wrap)


func _add_temple_flame(at: Vector2) -> void:
	var flame_frames: SpriteFrames = SpriteFrames.new()
	flame_frames.add_animation("idle")
	flame_frames.set_animation_speed("idle", 10.0)
	flame_frames.set_animation_loop("idle", true)
	for frame_index: int in range(8):
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = SOUL_FIRE_TEXTURE
		frame.region = Rect2(float(frame_index) * 64.0, 0.0, 64.0, 128.0)
		flame_frames.add_frame("idle", frame)
	var flame: AnimatedSprite2D = AnimatedSprite2D.new()
	flame.name = "SoulFireTorch"
	flame.sprite_frames = flame_frames
	flame.animation = "idle"
	flame.position = at
	flame.scale = Vector2(0.55, 0.55)
	flame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	flame.z_index = 4
	temple.add_child(flame)
	flame.play()


func _build_dialogue_ui() -> void:
	dialogue_panel = PanelContainer.new()
	dialogue_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	dialogue_panel.offset_left = 76
	dialogue_panel.offset_right = -76
	dialogue_panel.offset_top = -192
	dialogue_panel.offset_bottom = -24
	dialogue_panel.z_index = 20
	var dialogue_style: StyleBoxFlat = StyleBoxFlat.new()
	dialogue_style.bg_color = Color(0.035, 0.027, 0.06, 0.96)
	dialogue_style.border_color = Color(0.80, 0.61, 0.25)
	dialogue_style.set_border_width_all(3)
	dialogue_style.set_corner_radius_all(6)
	dialogue_panel.add_theme_stylebox_override("panel", dialogue_style)
	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	dialogue_label = Label.new()
	dialogue_label.text = DIALOGUE_TEXT
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.78))
	dialogue_label.add_theme_font_size_override("font_size", 24)
	margin.add_child(dialogue_label)
	dialogue_panel.add_child(margin)
	add_child(dialogue_panel)


func _build_level_selection() -> void:
	level_panel = PanelContainer.new()
	level_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	level_panel.offset_left = -280
	level_panel.offset_right = 280
	level_panel.offset_top = -264
	level_panel.offset_bottom = 264
	level_panel.z_index = 30
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.027, 0.06, 0.97)
	style.border_color = Color(0.82, 0.65, 0.30)
	style.set_border_width_all(3)
	style.set_corner_radius_all(6)
	level_panel.add_theme_stylebox_override("panel", style)
	var stack: VBoxContainer = VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 11)
	var title: Label = Label.new()
	title.text = "THE FOUR MYSTERIES"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1.0, 0.83, 0.34))
	title.add_theme_font_size_override("font_size", 30)
	stack.add_child(title)
	for index: int in LEVEL_NAMES.size():
		var level_button: Button = Button.new()
		level_button.custom_minimum_size = Vector2(480, 58)
		level_button.add_theme_font_size_override("font_size", 22)
		if index == 0:
			level_button.text = LEVEL_NAMES[index] + " (" + GREEK_EASTER_EGGS[index] + ")"
			level_button.pressed.connect(_on_to_know_pressed)
		else:
			level_button.text = LEVEL_NAMES[index] + " (" + GREEK_EASTER_EGGS[index] + ")  —  LOCKED"
			level_button.disabled = true
			level_button.add_theme_color_override("font_color", Color(0.62, 0.58, 0.50))
		stack.add_child(level_button)
	var back: Button = Button.new()
	back.text = "RETURN TO TEMPLE"
	back.custom_minimum_size = Vector2(480, 54)
	back.pressed.connect(_close_level_selection)
	stack.add_child(back)
	level_panel.add_child(stack)
	add_child(level_panel)


func _begin_dialogue() -> void:
	dialogue_active = true
	prompt_label.visible = false
	dialogue_panel.visible = true


func _finish_dialogue() -> void:
	if not dialogue_active:
		return
	dialogue_active = false
	dialogue_finished = true
	level_select_active = true
	dialogue_panel.visible = false
	level_panel.visible = true
	_set_story_ui(true)


func _on_to_know_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/to_know.tscn")


func _close_level_selection() -> void:
	level_select_active = false
	level_panel.visible = false
	back_button.visible = true
	$Content.visible = true
	back_button.grab_focus()


func _set_story_ui(showing: bool) -> void:
	$Sky.visible = not showing
	$Glow.visible = not showing
	$Content.visible = not showing
	if showing:
		back_button.release_focus()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
