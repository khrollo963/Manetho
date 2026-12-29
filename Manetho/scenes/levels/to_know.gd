class_name ToKnowLevel
extends Node2D

const PLAYER_SCENE: PackedScene = preload("res://scenes/characters/player/player.tscn")
const TILE_ATLAS: Texture2D = preload("res://sprites/platforms/larchrow_desert.png")
const SKELETON_TEXTURE: Texture2D = preload("res://sprites/enemies/enemy_skeleton.png")
const ANGEL_TEXTURE: Texture2D = preload("res://sprites/enemies/Angel_enemy.png")
const OPHANIM_TEXTURE: Texture2D = preload("res://sprites/enemies/Ophanim_enemy.png")
const ANKH_SCENE: PackedScene = preload("res://scenes/pickups/ankh.tscn")
const ROUTE_LAYOUT: Script = preload("res://scenes/levels/to_know_route_layout.gd")
const CAMP_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Camp/sand_camp_bedouin_tent_01.png")
const OBELISK_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Monuments/sand_monuments_obelisk_01.png")
const ARCH_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Ruins/sand_ruins_ruined_archway_01.png")
const CHEST_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Relics/sand_relics_treasure_chest_gold_01.png")
const TENT_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Camp/sand_camp_bedouin_tent_01.png")
const SHRINE_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Relics/sand_relics_golden_mask_01.png")
const SAND_FLOOR_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Architecture/sand_architecture_floor_sand_rippled_01.png")
const GLYPH_FLOOR_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Architecture/sand_architecture_floor_hieroglyph_carved_01.png")
const WALL_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Ruins/sand_ruins_broken_wall_hieroglyph_01.png")
const PALM_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Flora/sand_flora_date_palm_01.png")
const REED_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Flora/sand_flora_papyrus_reed_cluster_01.png")
const OASIS_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Oasis/sand_oasis_palm_ringed_spring_01.png")
const WELL_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Camp/sand_camp_water_well_stone_01.png")
const STONE_WALL_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Architecture/sand_architecture_wall_sandstone_block_01.png")
const CACTUS_TEXTURE: Texture2D = preload("res://assets/More_Story_Assets/AncientEgyptDesert2DMegaPropsPack_Sample_v1.0/Tiles/Flora/sand_flora_cactus_tall_01.png")
const PORTAL_STRIP: Texture2D = preload("res://assets/Story_Mode_Assets/Ancient_Egypt_Pixel_VFX/01_Desert_Nile/sand_portal/sand_portal_strip_1x.png")
const CLOUDS_TEXTURE: Texture2D = preload("res://sprites/platforms/Clouds.png")
const SANDSTORM_STRIP: Texture2D = preload("res://assets/Story_Mode_Assets/Ancient_Egypt_Pixel_VFX/01_Desert_Nile/sand_tornado/sand_tornado_strip_1x.png")
const DUST_STRIP: Texture2D = preload("res://assets/Story_Mode_Assets/Ancient_Egypt_Pixel_VFX/01_Desert_Nile/tomb_dust/tomb_dust_strip_1x.png")
const CHAMBER_CLOUD_COLOR: Color = Color(0.45, 0.60, 0.73, 0.82)
const ROOM_TOP_Y: float = -480.0
const ROOM_FLOOR_Y: float = 520.0
const CEILING_GAP: float = 620.0
const BAY_WIDTH: float = 900.0
const LOWER_ROUTE_Y: float = 520.0
const MIDDLE_ROUTE_Y: float = 180.0
const UPPER_ROUTE_Y: float = -160.0
const ROUTE_PLATFORM_WIDTH: float = 300.0
const FLOOR_SEGMENTS: Array[Vector2] = [Vector2(210.0, 520.0), Vector2(690.0, 520.0), Vector2(1110.0, 520.0), Vector2(1590.0, 520.0), Vector2(2010.0, 520.0), Vector2(2490.0, 520.0), Vector2(2910.0, 520.0), Vector2(3390.0, 520.0), Vector2(3810.0, 520.0), Vector2(4290.0, 520.0), Vector2(4710.0, 520.0), Vector2(5190.0, 520.0), Vector2(5610.0, 520.0), Vector2(6090.0, 520.0), Vector2(6510.0, 520.0), Vector2(6990.0, 520.0), Vector2(7410.0, 520.0), Vector2(7890.0, 520.0)]
const FLOOR_ROUTE_WIDTH: float = 340.0
const VERTICAL_GATE_XS: Array[float] = []
const GATE_CLEARANCE: float = 96.0
const GATE_BLOCK_Y: float = 520.0
const GATE_OPENING_TOP: float = 220.0
const GATE_OPENING_BOTTOM: float = 330.0
const START_CROSSING_X: float = 780.0
const JUMP_PLATFORM_DATA: Array[Vector3] = []
const MID_LADDER_DATA: Array[Vector3] = []
const UPPER_LADDER_DATA: Array[Vector2] = []
const SKY_COLOR: Color = Color(0.10, 0.08, 0.20)
const CLOUD_REGIONS: Array[Rect2] = [Rect2(8.0, 13.0, 61.0, 36.0), Rect2(81.0, 24.0, 33.0, 21.0), Rect2(8.0, 55.0, 35.0, 24.0), Rect2(67.0, 54.0, 50.0, 29.0), Rect2(16.0, 87.0, 41.0, 28.0), Rect2(72.0, 93.0, 33.0, 26.0)]
const CAMERA_OFFSET: Vector2 = Vector2(400.0, -190.0)
const CAMERA_ZOOM: Vector2 = Vector2(0.82, 0.82)
const PLATFORM_TOP_REGION: Rect2 = Rect2(0.0, 16.0, 16.0, 16.0)
const PLATFORM_FILL_REGION: Rect2 = Rect2(16.0, 32.0, 16.0, 16.0)
const SKELETON_FRAME_SIZE: int = 64
const ANGEL_FRAME_SIZE: int = 64
const OPHANIM_FRAME_WIDTH: int = 355
const OPHANIM_FRAME_HEIGHT: int = 337
const TILE_SIZE: float = 16.0
const GRAVITY: float = 1500.0
const WALK_SPEED: float = 230.0
const LEVEL_LENGTH: float = 16200.0
const FALL_DEATH_Y: float = 1050.0
const LADDER_COLOR: Color = Color(0.62, 0.39, 0.18)
const SKELETON_HP: int = 1
const ANGEL_HP: int = 3
const OPHANIM_HP: int = 5

var player: Player
var enemies: Node2D
var world: Node2D
var camera: Camera2D
var hud: ToKnowHud
var header_layer: CanvasLayer
var shot_cooldowns: Dictionary = {}
var ankhs_collected: int = 0
var level_finished: bool = false
var climb_zones: Array[Area2D] = []
var player_climbing: bool = false
var total_damage_taken: int = 0
var last_player_health: int = 5
var death_fall_timer: float = 0.0
var portals: Array[AnimatedSprite2D] = []
var space_jump_held: bool = false
var pending_jump_press: bool = false


func _ready() -> void:
	_build_scene()
	set_process(true)
	set_process_input(true)
	set_physics_process(true)
	player.set_physics_process(false)
	player.set_process_input(false)


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		if key_event.physical_keycode == KEY_SPACE and key_event.pressed and not key_event.echo:
			pending_jump_press = true
		return
	if event.is_action_pressed("jump", false, true) and not event.is_echo():
		pending_jump_press = true


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or player.dead or level_finished:
		return
	if death_fall_timer > 0.0:
		death_fall_timer -= delta
		player.velocity.y += GRAVITY * delta
		player.move_and_slide()
		if death_fall_timer <= 0.0:
			player.kill()
		return
	var direction: float = Input.get_axis("move_left", "move_right")
	if direction == 0.0:
		direction = float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
	if Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D):
		direction = 1.0
	elif Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A):
		direction = -1.0
	var vertical: float = float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN) or Input.is_action_pressed("ui_down")) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP) or Input.is_action_pressed("ui_up"))
	var jump_pressed: bool = pending_jump_press or Input.is_action_just_pressed("jump", true) or Input.is_physical_key_pressed(KEY_SPACE) and not space_jump_held
	var nearby_ladder: Area2D = _nearest_ladder_zone()
	var jump_was_pressed: bool = jump_pressed
	pending_jump_press = false
	var jump_action_down: bool = Input.is_action_pressed("jump") or Input.is_physical_key_pressed(KEY_SPACE)
	player._tick_timers(delta)
	player._handle_attacks(delta)
	if player.health < last_player_health:
		total_damage_taken += last_player_health - player.health
		last_player_health = player.health
		hud.set_damage_taken(total_damage_taken)
	# Gate markers no longer apply a hidden movement clamp; solid collision geometry
	# is the sole source of truth for whether a route is blocked.
	if nearby_ladder != null and absf(vertical) > 0.01:
		player_climbing = true
	elif player_climbing and nearby_ladder != null and direction != 0.0:
		# Releasing vertical input at an endpoint allows walking off the ladder.
		player_climbing = false
	elif nearby_ladder == null:
		player_climbing = false
	var climbing: bool = player_climbing and nearby_ladder != null
	if climbing:
		var ladder_top: float = float(nearby_ladder.get_meta("ladder_top_y"))
		var ladder_bottom: float = float(nearby_ladder.get_meta("ladder_bottom_y"))
		player.velocity = Vector2(direction * WALK_SPEED * 0.45, vertical * 190.0)
		var ladder_center: float = nearby_ladder.global_position.x
		player.global_position.x = move_toward(player.global_position.x, ladder_center, WALK_SPEED * delta)
		if vertical == 0.0 and direction != 0.0 and player.global_position.y <= ladder_top + 0.5:
			player_climbing = false
			player.velocity = Vector2.ZERO
		if player.global_position.y <= ladder_top and vertical < 0.0:
			player.global_position.y = ladder_top
			player.velocity = Vector2.ZERO
			player_climbing = false
			player.jumps_used = 0
		elif player.global_position.y >= ladder_bottom and vertical > 0.0:
			player.global_position.y = ladder_bottom
			player.velocity = Vector2.ZERO
			player_climbing = false
	else:
		player.velocity.x = direction * WALK_SPEED
		player.velocity.y += GRAVITY * delta
		if player.is_on_floor():
			player.coyote = Player.COYOTE_TIME
			player.jumps_used = 0
		else:
			player.coyote = maxf(player.coyote - delta, 0.0)
		if jump_was_pressed:
			if player.is_on_floor() or player.coyote > 0.0:
				player.velocity.y = Player.JUMP_VELOCITY
				player.jumps_used = 1
				player.coyote = 0.0
			elif player.jumps_used < player.max_jumps:
				player.velocity.y = Player.AIR_JUMP_VELOCITY
				player.jumps_used += 1
		space_jump_held = jump_action_down
	if direction != 0.0:
		player.sprite.flip_h = direction < 0.0
	player.move_and_slide()
	if not climbing:
		camera.global_position = camera.global_position.lerp(player.global_position + CAMERA_OFFSET, 0.08)
	else:
		var vertical_camera_target: float = clampf(player.global_position.y + CAMERA_OFFSET.y, ROOM_TOP_Y + 285.0, ROOM_FLOOR_Y - 160.0)
		camera.global_position = camera.global_position.lerp(Vector2(player.global_position.x + CAMERA_OFFSET.x, vertical_camera_target), 0.12)
	camera.reset_smoothing()
	player.global_position.y = maxf(player.global_position.y, ROOM_TOP_Y + 92.0)
	player._update_aura_and_tint(delta)
	if not player.attacking and player.hurt_timer <= 0.0:
		player._update_animation()
	if player_climbing and nearby_ladder != null:
		var clamp_top: float = float(nearby_ladder.get_meta("ladder_top_y"))
		var clamp_bottom: float = float(nearby_ladder.get_meta("ladder_bottom_y"))
		player.global_position.y = clampf(player.global_position.y, clamp_top, clamp_bottom)
	elif not climbing:
		player.apply_floor_snap()
	player.global_position.x = clampf(player.global_position.x, 48.0, LEVEL_LENGTH - 80.0)
	if player.global_position.y > 820.0 and death_fall_timer <= 0.0:
		death_fall_timer = 0.65
		player.velocity.x = 0.0
		return
	if player.global_position.x >= LEVEL_LENGTH - 210.0 and player.global_position.y <= MIDDLE_ROUTE_Y:
		_finish_level()
	_update_enemies(delta)


func _build_scene() -> void:
	set_physics_process(true)
	world = Node2D.new()
	world.name = "World"
	add_child(world)
	var sky: ColorRect = ColorRect.new()
	sky.name = "LevelSky"
	sky.color = SKY_COLOR
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.z_index = -200
	sky.position = Vector2(-300.0, -650.0)
	sky.size = Vector2(LEVEL_LENGTH + 600.0, 2050.0)
	world.add_child(sky)
	_build_backdrop()
	_build_geometry()
	_build_room_envelope()
	_build_player()
	_build_enemy_roster()
	_build_ladders()
	_build_ankhs()
	_build_exit_gate()
	_build_header()
	_build_hud()


func _build_backdrop() -> void:
	var desert_sky: Polygon2D = Polygon2D.new()
	desert_sky.color = Color(0.13, 0.09, 0.20)
	desert_sky.polygon = PackedVector2Array([Vector2(-300.0, -650.0), Vector2(LEVEL_LENGTH + 300.0, -650.0), Vector2(LEVEL_LENGTH + 300.0, 540.0), Vector2(-300.0, 540.0)])
	desert_sky.z_index = -220
	world.add_child(desert_sky)
	for cloud_index: int in range(5):
		var cloud_region: Rect2 = CLOUD_REGIONS[cloud_index % CLOUD_REGIONS.size()]
		var cloud: Sprite2D = Sprite2D.new()
		var cloud_atlas: AtlasTexture = AtlasTexture.new()
		cloud_atlas.atlas = CLOUDS_TEXTURE
		cloud_atlas.region = cloud_region
		cloud.texture = cloud_atlas
		cloud.position = Vector2(200.0 + float(cloud_index) * 1800.0, -400.0 + float(cloud_index % 3) * 95.0)
		cloud.scale = Vector2(1.5, 1.15)
		cloud.modulate = CHAMBER_CLOUD_COLOR
		cloud.z_index = -190
		cloud.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		world.add_child(cloud)
	for x: float in [3000.0]:
		_add_prop(CAMP_TEXTURE, Vector2(x, 455.0), Vector2(0.34, 0.34), -18)
	# A few deliberately spaced floor landmarks orient the long route.
	for x: float in [450.0, 3150.0, 5850.0, 8550.0, 11250.0, 14850.0]:
		_add_prop(OBELISK_TEXTURE, Vector2(x, 445.0), Vector2(0.24, 0.24), -5)
	for bay_index: int in range(1, 18):
		var gate_x: float = float(bay_index) * BAY_WIDTH
		_add_prop(ARCH_TEXTURE, Vector2(gate_x, 270.0), Vector2(0.24, 0.24), -7)
	# Multi-level route dressing: cool blue sky in the upper vault, banners and
	# niche lights at mid-height, and carved lintels above the ground course.
	for bay: int in 18:
		var left: float = float(bay) * BAY_WIDTH
		if bay % 2 == 0:
			_add_arch_bay(left + BAY_WIDTH * 0.5, bay)
	# Repeating chamber rhythm: foundation bands and a single landmark per bay.
	for section: int in 18:
		var bay_left: float = float(section) * BAY_WIDTH
		_add_prop(SAND_FLOOR_TEXTURE, Vector2(bay_left + BAY_WIDTH * 0.5, 600.0), Vector2(1.12, 1.05), -14)
		# Surface coding: carved tiles mark reliable landing pads, while a paired
		# arch and its piers identify each vertical transition between galleries.
		if section % 3 == 0:
			_add_prop(GLYPH_FLOOR_TEXTURE, Vector2(bay_left + 170.0, 490.0), Vector2(0.68, 0.68), -8)
		if section % 2 == 0:
			var route_arch: Sprite2D = _add_prop(ARCH_TEXTURE, Vector2(bay_left + BAY_WIDTH * 0.5, 300.0), Vector2(0.20, 0.20), -7)
			route_arch.modulate = Color(0.92, 0.78, 0.52)
		_add_shelf_architecture(bay_left, section)
	# Architectural portal/reward use removed from the route: details now sit
	# on terraces and are grouped with the architecture they explain.


func _add_shelf_architecture(bay_left: float, section: int) -> void:
	# Each tier gets one stable, repeated visual grammar, with a single accent
	# rather than independent decorations scattered through the jump space.
	var center_x: float = bay_left + BAY_WIDTH * 0.5
	var support_left: Sprite2D = _add_prop(STONE_WALL_TEXTURE, Vector2(bay_left + 70.0, 365.0), Vector2(0.20, 0.55), -9)
	var support_right: Sprite2D = _add_prop(STONE_WALL_TEXTURE, Vector2(bay_left + BAY_WIDTH - 70.0, 365.0), Vector2(0.20, 0.55), -9)
	support_left.modulate = Color(0.80, 0.72, 0.58)
	support_right.modulate = Color(0.80, 0.72, 0.58)
	if section % 3 == 1:
		var niche: Sprite2D = _add_prop(SHRINE_TEXTURE, Vector2(center_x, 130.0), Vector2(0.12, 0.12), -8)
		niche.modulate = Color(0.84, 0.70, 0.40)


func _add_layer_marker(x: float, y: float, tint: Color, amount: int) -> void:
	var marker: Polygon2D = Polygon2D.new()
	marker.position = Vector2(x, y)
	marker.polygon = PackedVector2Array([Vector2(-12.0, -8.0), Vector2(12.0, -8.0), Vector2(0.0, 14.0)])
	marker.color = tint
	marker.z_index = 1
	world.add_child(marker)
	var glow: PointLight2D = PointLight2D.new()
	glow.color = tint
	glow.energy = 0.38
	glow.texture_scale = 0.32
	glow.position = Vector2(x, y)
	world.add_child(glow)
	if amount > 0 and (int(x) % 3 == 0):
		_add_prop(CHEST_TEXTURE, Vector2(x, y - 28.0), Vector2(0.12, 0.12), -3)


func _add_arch_bay(center_x: float, section: int) -> void:
	var arch_sprite: Sprite2D = _add_prop(ARCH_TEXTURE, Vector2(center_x, 286.0), Vector2(0.26, 0.26), -12)
	arch_sprite.z_index = -6
	arch_sprite.modulate = Color(0.86, 0.77, 0.61)
	var pier_left: Sprite2D = _add_prop(WALL_TEXTURE, Vector2(center_x - 245.0, 360.0), Vector2(0.34, 0.50), -11)
	var pier_right: Sprite2D = _add_prop(WALL_TEXTURE, Vector2(center_x + 245.0, 360.0), Vector2(0.34, 0.50), -11)
	pier_left.z_index = -6
	pier_right.z_index = -6
	pier_left.flip_h = true
	pier_right.flip_h = true
	if section % 2 == 1:
		var relief: Sprite2D = _add_prop(SHRINE_TEXTURE, Vector2(center_x, 285.0), Vector2(0.20, 0.20), -10)
		relief.modulate = Color(0.88, 0.72, 0.42)


func _add_scrolling_vfx(texture: Texture2D, at: Vector2, frame_size: float, fps: float, scale_value: Vector2, depth: int) -> void:
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation("loop")
	frames.set_animation_speed("loop", fps)
	frames.set_animation_loop("loop", true)
	for frame_index: int in range(8):
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = texture
		frame.region = Rect2(float(frame_index) * frame_size, 0.0, frame_size, frame_size)
		frames.add_frame("loop", frame)
	var effect: AnimatedSprite2D = AnimatedSprite2D.new()
	effect.sprite_frames = frames
	effect.animation = "loop"
	effect.position = at
	effect.scale = scale_value
	effect.z_index = depth
	effect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world.add_child(effect)
	effect.play()


func _add_prop(texture: Texture2D, at: Vector2, size: Vector2, depth: int) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = texture
	sprite.position = at
	sprite.scale = size
	sprite.z_index = depth
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world.add_child(sprite)
	return sprite


func _add_portal(at: Vector2) -> void:
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation("swirl")
	frames.set_animation_speed("swirl", 10.0)
	frames.set_animation_loop("swirl", true)
	for index: int in 8:
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = PORTAL_STRIP
		frame.region = Rect2(float(index) * 64.0, 0.0, 64.0, 64.0)
		frames.add_frame("swirl", frame)
	var portal: AnimatedSprite2D = AnimatedSprite2D.new()
	portal.sprite_frames = frames
	portal.animation = "swirl"
	portal.play()
	portal.position = at
	portal.scale = Vector2(2.2, 2.2)
	portal.z_index = -8
	world.add_child(portal)
	portals.append(portal)


func _build_geometry() -> void:
	# A continuous ground route is the guaranteed beatable path. Upper shelves
	# offer optional exploration, not mandatory gaps over the opening floor.
	_add_platform(0.0, LEVEL_LENGTH, LOWER_ROUTE_Y)
	# Each chamber offers a lower, middle and upper anchor in a rotating
	# configuration, with small alternate perches that don't favor one tier.
	for bay_index: int in 18:
		var bay_left: float = float(bay_index) * BAY_WIDTH
		var pattern: int = bay_index % 6
		# Opening routes begin nearby, so the higher route options are approachable
		# from the safe floor rather than requiring a blind jump across a gap.
		if bay_index == 0:
			_add_platform(bay_left + 220.0, 220.0, MIDDLE_ROUTE_Y)
			_add_platform(bay_left + 500.0, 220.0, UPPER_ROUTE_Y)
		for tier: int in 3:
			var anchor_x: float = ROUTE_LAYOUT.tier_anchor_x(tier, pattern)
			var surface_y: float = ROUTE_LAYOUT.tier_surface_y(tier, pattern)
			var width: float = 300.0 if tier == 0 else 260.0 if tier == 1 else 240.0
			_add_platform(bay_left + anchor_x, width, surface_y)
		# Always provide a floor bridge to the next bay; side ledges remain the
		# optional routes, not mandatory blind jumps over empty space.
		_add_platform(bay_left + 340.0, 580.0, LOWER_ROUTE_Y)
		if pattern % 2 == 0:
			var middle_x: float = ROUTE_LAYOUT.tier_anchor_x(1, pattern)
			_add_platform(bay_left + middle_x + 240.0, 210.0, MIDDLE_ROUTE_Y - 120.0)
		# Recovery ledge plus a route connector change sides and heights over the
		# six-chamber cycle rather than making an upper-only bypass.
		match bay_index % 3:
			0:
				_add_platform(bay_left + 80.0, 130.0, LOWER_ROUTE_Y - 205.0)
			1:
				_add_platform(bay_left + 410.0, 130.0, MIDDLE_ROUTE_Y - 190.0)
			2:
				_add_platform(bay_left + 730.0, 130.0, UPPER_ROUTE_Y + 160.0)
		match pattern:
			0:
				_add_platform(bay_left + 275.0, 130.0, LOWER_ROUTE_Y - 210.0)
			1:
				_add_platform(bay_left + 730.0, 130.0, MIDDLE_ROUTE_Y - 125.0)
			2:
				_add_platform(bay_left + 300.0, 130.0, UPPER_ROUTE_Y + 130.0)
			3:
				_add_platform(bay_left + 390.0, 130.0, LOWER_ROUTE_Y - 205.0)
			4:
				_add_platform(bay_left + 750.0, 130.0, MIDDLE_ROUTE_Y - 140.0)
			5:
				_add_platform(bay_left + 510.0, 130.0, UPPER_ROUTE_Y + 140.0)
		if bay_index % 3 == 2:
			_add_labyrinth_gate(bay_left + BAY_WIDTH - 24.0, bay_index % 2 == 0)
	# A distinct final ascent and an elevated landing protect the extended exit.
	_add_platform(LEVEL_LENGTH - 1100.0, 420.0, LOWER_ROUTE_Y)
	_add_platform(LEVEL_LENGTH - 800.0, 250.0, MIDDLE_ROUTE_Y)
	_add_platform(LEVEL_LENGTH - 430.0, 300.0, UPPER_ROUTE_Y)
	_add_platform(LEVEL_LENGTH - 1050.0, 170.0, LOWER_ROUTE_Y - 125.0)
	_add_platform(LEVEL_LENGTH - 650.0, 170.0, MIDDLE_ROUTE_Y - 145.0)


func _build_room_envelope() -> void:
	# A high, fully tiled vaulted ceiling: raised well above the platform puzzle.
	_add_platform(0.0, LEVEL_LENGTH, ROOM_TOP_Y)
	for strip_index: int in range(0, int(LEVEL_LENGTH), 16):
		var stone: Sprite2D = _add_atlas_sprite(world, Rect2(96.0, 0.0, 16.0, 16.0), Vector2(float(strip_index) + 8.0, ROOM_TOP_Y + 44.0), Vector2.ONE, 0)
		stone.modulate = Color(0.88, 0.80, 0.65)
		stone.z_index = 0
	# Warm sandstone backing fills the full play height without obscuring depth.
	var back_layer: ColorRect = ColorRect.new()
	back_layer.position = Vector2(0.0, ROOM_TOP_Y + 48.0)
	back_layer.size = Vector2(LEVEL_LENGTH, ROOM_FLOOR_Y - ROOM_TOP_Y - 40.0)
	back_layer.color = Color(0.19, 0.12, 0.095, 0.20)
	back_layer.z_index = -55
	world.add_child(back_layer)
	# Each chamber is framed by pale columns. Gate walls are above the floor
	# surface and remain collision obstacles with one high crossing arch.
	for section: int in range(0, 19):
		var pier_x: float = float(section) * BAY_WIDTH + 45.0
		var pier: Sprite2D = _add_prop(STONE_WALL_TEXTURE, Vector2(pier_x, 170.0), Vector2(0.26, 0.78), -6)
		pier.modulate = Color(0.75, 0.67, 0.56)
	for gate_x: float in VERTICAL_GATE_XS:
		var lintel: Sprite2D = _add_prop(STONE_WALL_TEXTURE, Vector2(gate_x, UPPER_ROUTE_Y - 45.0), Vector2(0.38, 0.28), -5)
		lintel.modulate = Color(0.91, 0.73, 0.46)
	# Subtle upper vault glyphs repeat at bay centers; maintain playable airspace.
	for section: int in range(0, 18):
		var center_x: float = float(section) * BAY_WIDTH + BAY_WIDTH * 0.5
		var hanging: Polygon2D = Polygon2D.new()
		hanging.polygon = PackedVector2Array([Vector2(-20.0, 0.0), Vector2(20.0, 0.0), Vector2(14.0, 34.0), Vector2(-14.0, 34.0)])
		hanging.position = Vector2(center_x, ROOM_TOP_Y + 45.0)
		hanging.color = Color(0.50, 0.35, 0.21)
		hanging.z_index = -41
		world.add_child(hanging)


func _add_chasm_marker(x: float, y: float) -> void:
	var marker: Polygon2D = Polygon2D.new()
	marker.polygon = PackedVector2Array([Vector2(-24.0, 0.0), Vector2(24.0, 0.0), Vector2(14.0, 10.0), Vector2(-14.0, 10.0)])
	marker.position = Vector2(x, y)
	marker.color = Color(1.0, 0.66, 0.12)
	marker.z_index = 4
	world.add_child(marker)


func _add_archway(center_x: float) -> void:
	# Decorative route marker. Traversal is governed by the ledges and gate frame.
	var arch: Sprite2D = _add_prop(ARCH_TEXTURE, Vector2(center_x, 155.0), Vector2(0.32, 0.32), -5)
	arch.modulate = Color(0.92, 0.81, 0.59)


func _add_labyrinth_gate(center_x: float, _high_opening: bool) -> void:
	var gate_marker: Sprite2D = _add_prop(ARCH_TEXTURE, Vector2(center_x, 175.0), Vector2(0.24, 0.24), -5)
	gate_marker.modulate = Color(0.85, 0.72, 0.53)
	var wall: StaticBody2D = StaticBody2D.new()
	wall.name = "LabyrinthGate"
	wall.position = Vector2(center_x, 0.0)
	wall.collision_layer = 1
	wall.collision_mask = 1
	# Gates remain passable at every route height. Their collision is limited to
	# decorative piers at the sides; the central passage is intentionally clear.
	var sections: Array[Rect2] = []
	for section: Rect2 in sections:
		if section.size.y <= 0.0:
			continue
		var collider: CollisionShape2D = CollisionShape2D.new()
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = section.size
		collider.shape = shape
		collider.position = section.position + section.size * 0.5
		wall.add_child(collider)
		var visual: ColorRect = ColorRect.new()
		visual.position = collider.position - shape.size * 0.5
		visual.size = shape.size
		visual.color = Color(0.52, 0.34, 0.20, 0.97)
		visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
		world.add_child(visual)
	wall.add_to_group("level_gate_walls")
	world.add_child(wall)


func _add_gate_wall(center_x: float) -> void:
	# Three solid sandstone sections leave a tall central arch passage. The
	# opening is above ground level so route progression requires climbing.
	var wall_body: StaticBody2D = StaticBody2D.new()
	wall_body.position = Vector2(center_x, 0.0)
	wall_body.collision_layer = 1
	wall_body.collision_mask = 1
	var wall_color: Color = Color(0.55, 0.34, 0.20, 0.96)
	var wall_sections: Array[Rect2] = [Rect2(-GATE_CLEARANCE * 0.5 - 18.0, ROOM_TOP_Y + 80.0, 18.0, ROOM_FLOOR_Y - ROOM_TOP_Y - 80.0)]
	for section: Rect2 in wall_sections:
		var shape_node: CollisionShape2D = CollisionShape2D.new()
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = section.size
		shape_node.shape = shape
		shape_node.position = section.position + section.size * 0.5
		wall_body.add_child(shape_node)
		var visual: ColorRect = ColorRect.new()
		visual.position = shape_node.position - shape.size * 0.5
		visual.size = shape.size
		visual.color = wall_color
		visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
		visual.z_index = -4
		world.add_child(visual)
	wall_body.add_to_group("level_gate_walls")
	world.add_child(wall_body)


func _add_platform(left: float, width: float, top: float) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.position = Vector2(left + width * 0.5, top + 20.0)
	body.z_index = 1
	body.collision_layer = 1
	body.collision_mask = 1
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(width, 40.0)
	collision.shape = shape
	collision.one_way_collision = true
	body.add_child(collision)
	var tiles: int = maxi(1, ceili(width / TILE_SIZE))
	for tile_index: int in tiles:
		var tile_left: float = -width * 0.5 + float(tile_index) * TILE_SIZE
		var tile_width: float = minf(TILE_SIZE, width - float(tile_index) * TILE_SIZE)
		_add_atlas_sprite(body, PLATFORM_TOP_REGION, Vector2(tile_left + tile_width * 0.5, -12.0), Vector2(tile_width / TILE_SIZE, 1.0), 1)
		_add_atlas_sprite(body, PLATFORM_FILL_REGION, Vector2(tile_left + tile_width * 0.5, 4.0), Vector2(tile_width / TILE_SIZE, 1.5), 0)
	body.add_to_group("level_platforms")
	world.add_child(body)


func _build_player() -> void:
	player = PLAYER_SCENE.instantiate() as Player
	player.name = "Manetho"
	player.add_to_group("player")
	player.set_physics_process(false)
	player.auto_run = false
	player.story_max_health = 5
	player.run_speed = WALK_SPEED
	player.max_jumps = 2
	player.jumps_used = 0
	# Start on the opening lower shelf with a clear buffer before the first guard.
	# Keep the player well away from the first ladder base and enemy patrol.
	player.position = Vector2(90.0, FLOOR_SEGMENTS[0].y - 20.0)
	player.set_physics_process(false)
	player.set_process_input(false)
	player.floor_snap_length = 8.0
	var camera_node: Camera2D = player.get_node_or_null("Camera2D") as Camera2D
	if camera_node == null:
		camera_node = Camera2D.new()
		player.add_child(camera_node)
	camera_node.position = CAMERA_OFFSET
	camera_node.position_smoothing_enabled = true
	camera_node.position_smoothing_speed = 2.0
	camera_node.zoom = CAMERA_ZOOM
	camera_node.limit_left = 0
	camera_node.limit_right = int(LEVEL_LENGTH)
	camera_node.limit_top = int(ROOM_TOP_Y - 170.0)
	camera_node.limit_bottom = 760
	camera = camera_node
	world.add_child(player)


func _build_enemy_roster() -> void:
	enemies = Node2D.new()
	enemies.name = "Enemies"
	enemies.z_index = 6
	world.add_child(enemies)
	# Guardians occupy landings just beyond dangerous jumps and patrol routes.
	# Their placements alternate by tier so each chamber asks for a new response.
	for section: int in 18:
		var bay_x: float = float(section) * BAY_WIDTH
		var tier_x: float = bay_x + (620.0 if section == 0 else 210.0 if section % 2 == 0 else 670.0)
		var tier_y: float = _ground_y_for_x(tier_x)
		_spawn_enemy(&"skeleton", Vector2(tier_x, tier_y))
		if section % 3 == 1:
			var secondary_x: float = bay_x + 460.0
			_spawn_enemy(&"skeleton", Vector2(secondary_x, _ground_y_for_x(secondary_x)))
		if section % 4 == 2:
			_spawn_enemy(&"angel", Vector2(bay_x + 450.0, UPPER_ROUTE_Y - 70.0))
		if section % 6 == 3:
			_spawn_enemy(&"ophanim", Vector2(bay_x + 450.0, MIDDLE_ROUTE_Y - 20.0))
	# Final gauntlet has two staggered guardians before the high exit terrace.
	_spawn_enemy(&"skeleton", Vector2(LEVEL_LENGTH - 1100.0, MIDDLE_ROUTE_Y))
	_spawn_enemy(&"angel", Vector2(LEVEL_LENGTH - 720.0, UPPER_ROUTE_Y - 65.0))


func _spawn_enemy(kind: StringName, spawn_position: Vector2) -> void:
	var enemy: ToKnowEnemy = ToKnowEnemy.new()
	enemy.name = String(kind).capitalize() + "_" + str(enemies.get_child_count() + 1)
	if kind == &"skeleton":
		spawn_position.y = _ground_y_for_x(spawn_position.x) - 2.0
	enemy.position = spawn_position
	enemy.patrol_origin_x = spawn_position.x
	enemy.collision_layer = 1
	enemy.collision_mask = 2
	enemy.add_to_group("enemies")
	enemy.kind = kind
	enemy.health = SKELETON_HP if kind == &"skeleton" else ANGEL_HP if kind == &"angel" else OPHANIM_HP
	enemy.level = self
	var sprite: AnimatedSprite2D = _build_enemy_sprite(kind)
	sprite.name = "AnimatedSprite2D"
	enemy.add_child(sprite)
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 22.0 if kind == &"skeleton" else 24.0 if kind == &"angel" else 30.0
	collision.shape = shape
	collision.position.y = -8.0
	enemy.add_child(collision)
	enemy.area_entered.connect(_on_enemy_area_entered.bind(enemy))
	enemy.body_entered.connect(_on_enemy_body_entered.bind(enemy))
	if kind != &"skeleton":
		var timer: Timer = Timer.new()
		timer.wait_time = 3.0 if kind == &"angel" else 2.5
		timer.autostart = true
		timer.timeout.connect(_on_enemy_fire_timer.bind(enemy, kind))
		enemy.add_child(timer)
	enemies.add_child(enemy)


func _build_enemy_sprite(kind: StringName) -> AnimatedSprite2D:
	var frames: SpriteFrames = SpriteFrames.new()
	var sprite: AnimatedSprite2D = AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	if kind == &"skeleton":
		sprite.offset = Vector2(0.0, 0.0)
		_add_animation_frames(frames, "walk", SKELETON_TEXTURE, 0, 12, SKELETON_FRAME_SIZE, 8.0, 128)
		_add_animation_frames(frames, "attack", SKELETON_TEXTURE, 0, 11, SKELETON_FRAME_SIZE, 18.0, 0)
		sprite.play("walk")
		sprite.scale = Vector2(2.0, 2.0)
	elif kind == &"angel":
		_add_animation_frames(frames, "idle", ANGEL_TEXTURE, 4, 4, ANGEL_FRAME_SIZE, 8.0)
		for frame_index: int in frames.get_frame_count("idle"):
			var angel_frame: AtlasTexture = frames.get_frame_texture("idle", frame_index) as AtlasTexture
			angel_frame.region = Rect2(float((frame_index + 4) * ANGEL_FRAME_SIZE), 0.0, float(ANGEL_FRAME_SIZE), 64.0)
		sprite.play("idle")
		sprite.scale = Vector2(2.15, 2.15)
	else:
		_add_animation_frames(frames, "idle", OPHANIM_TEXTURE, 0, 4, OPHANIM_FRAME_WIDTH, 6.0, 0, OPHANIM_FRAME_HEIGHT)
		sprite.play("idle")
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.scale = Vector2(0.22, 0.22)
	return sprite


func _add_animation_frames(frames: SpriteFrames, animation_name: StringName, texture: Texture2D, first: int, count: int, frame_width: int, fps: float, row_y: int = 0, frame_height: int = 64) -> void:
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, fps)
	frames.set_animation_loop(animation_name, true)
	for frame_index: int in count:
		var atlas_frame: AtlasTexture = AtlasTexture.new()
		atlas_frame.atlas = texture
		atlas_frame.region = Rect2(float((first + frame_index) * frame_width), float(row_y), float(frame_width), float(frame_height))
		frames.add_frame(animation_name, atlas_frame)


func _update_enemies(delta: float) -> void:
	var player_projectiles: Array[Node] = []
	for attack_node: Node in get_tree().get_nodes_in_group("player_attacks"):
		if attack_node != player.hitbox and attack_node is Node2D:
			player_projectiles.append(attack_node)
	if player.attacking and is_instance_valid(player.hitbox) and player.hitbox.monitoring:
		for target: Area2D in player.hitbox.get_overlapping_areas():
			if target is ToKnowEnemy:
				(target as ToKnowEnemy).take_hit(1)
	for enemy_node: Node in enemies.get_children():
		var enemy: ToKnowEnemy = enemy_node as ToKnowEnemy
		if enemy == null or enemy.health <= 0:
			continue
		var sprite: AnimatedSprite2D = enemy.get_node("AnimatedSprite2D") as AnimatedSprite2D
		if player.global_position.x < 1100.0 and enemy.global_position.x > 1100.0:
			if enemy.kind == &"skeleton":
				enemy.position.y = _ground_y_for_x(enemy.position.x) - 2.0
			enemy.damage_flash_timer = maxf(enemy.damage_flash_timer - delta, 0.0)
			continue
		if enemy.kind == &"skeleton":
			var next_x: float = enemy.position.x + enemy.patrol_direction * 54.0 * delta
			var floor_y: float = _ground_y_for_x(next_x)
			if floor_y >= ROOM_FLOOR_Y - 20.0 and _ground_y_for_x(enemy.patrol_origin_x) < ROOM_FLOOR_Y - 20.0:
				enemy.patrol_direction *= -1.0
			else:
				enemy.position.x = next_x
				floor_y = _ground_y_for_x(enemy.position.x)
			enemy.position.y = floor_y - 2.0
			if absf(enemy.position.x - enemy.patrol_origin_x) > 110.0:
				enemy.patrol_direction *= -1.0
				sprite.flip_h = enemy.patrol_direction < 0.0
			sprite.flip_h = enemy.patrol_direction < 0.0
			var enemy_distance_x: float = absf(player.global_position.x - enemy.global_position.x)
			var vertical_distance: float = absf(player.global_position.y - enemy.global_position.y)
			if enemy_distance_x <= 72.0 and vertical_distance <= 54.0:
				var skeleton_cooldown: float = maxf(float(shot_cooldowns.get(enemy.get_instance_id(), 0.0)) - delta, 0.0)
				shot_cooldowns[enemy.get_instance_id()] = skeleton_cooldown
				if skeleton_cooldown <= 0.0:
					player.take_damage(1)
					enemy.attack_animation_timer = 0.35
					shot_cooldowns[enemy.get_instance_id()] = 1.2
			if enemy.attack_animation_timer > 0.0:
				enemy.attack_animation_timer = maxf(enemy.attack_animation_timer - delta, 0.0)
				if sprite.animation != "attack":
					sprite.play("attack")
			elif sprite.animation != "walk":
				sprite.play("walk")
		else:
			var to_player: Vector2 = player.global_position - enemy.global_position
			var cooldown: float = maxf(float(shot_cooldowns.get(enemy.get_instance_id(), 0.0)) - delta, 0.0)
			shot_cooldowns[enemy.get_instance_id()] = cooldown
			if enemy.kind == &"angel":
				if cooldown <= 0.0 and absf(to_player.x) <= 900.0 and absf(to_player.y) <= 420.0:
					_fire_enemy_projectile(enemy, &"angel", 1)
					shot_cooldowns[enemy.get_instance_id()] = 3.0
			elif absf(to_player.x) < 700.0 and absf(to_player.y) < 420.0:
				enemy.rotation += delta * 0.8
				if cooldown <= 0.0:
					_fire_enemy_projectile(enemy, &"ophanim", 3)
					shot_cooldowns[enemy.get_instance_id()] = 2.7
		sprite.modulate = Color(1.0, 0.24, 0.18) if enemy.damage_flash_timer > 0.0 else Color.WHITE
		enemy.damage_flash_timer = maxf(enemy.damage_flash_timer - delta, 0.0)
		for projectile: Node in player_projectiles:
			if not is_instance_valid(projectile):
				continue
			var shot: Node2D = projectile as Node2D
			if shot.global_position.distance_to(enemy.global_position) <= 55.0:
				enemy.take_hit(1)
				shot.queue_free()
				break
		if enemy.kind == &"angel":
			var enemy_shots: Array[Node] = get_tree().get_nodes_in_group("enemy_projectiles")
			for enemy_shot_node: Node in enemy_shots:
				if not is_instance_valid(enemy_shot_node):
					continue
				var enemy_shot: Node2D = enemy_shot_node as Node2D
				for player_shot_node: Node in player_projectiles:
					if not is_instance_valid(player_shot_node):
						continue
					var player_shot: Node2D = player_shot_node as Node2D
					if player_shot.global_position.distance_to(enemy_shot.global_position) <= 22.0:
						enemy_shot.queue_free()
						player_shot.queue_free()
						break


func _on_enemy_fire_timer(enemy: Area2D, kind: StringName) -> void:
	if kind == &"angel":
		_fire_enemy_projectile(enemy, kind, 1)
	else:
		_fire_enemy_projectile(enemy, kind, 3)


func _fire_enemy_projectile(enemy: Area2D, kind: StringName, burst_count: int) -> void:
	if not is_instance_valid(enemy) or not is_instance_valid(player) or not is_instance_valid(world):
		return
	var target: Vector2 = player.global_position
	var projectile_scene: PackedScene = preload("res://scenes/levels/to_know_projectile.tscn")
	for shot_index: int in burst_count:
		var projectile: ToKnowProjectile = projectile_scene.instantiate() as ToKnowProjectile
		var spread: float = float(shot_index) - float(burst_count - 1) * 0.5
		var aim: Vector2 = (target - enemy.global_position).normalized().rotated(spread * 0.13)
		projectile.velocity = aim * (150.0 if kind == &"angel" else 205.0)
		projectile.add_to_group("enemy_projectiles")
		var visual: Polygon2D = Polygon2D.new()
		visual.polygon = PackedVector2Array([Vector2(-8, -5), Vector2(8, 0), Vector2(-8, 5)])
		visual.color = Color(0.52, 0.85, 1.0) if kind == &"angel" else Color(1.0, 0.38, 0.18)
		projectile.add_child(visual)
		world.add_child(projectile)
		projectile.global_position = enemy.global_position


func _on_projectile_body_entered(body: Node2D) -> void:
	if body == player:
		player.take_damage_story(1)


func _on_enemy_area_entered(area: Area2D, enemy: Area2D) -> void:
	if area.is_in_group("player_attacks") or area.name == "AttackHitbox":
		if enemy is ToKnowEnemy:
			(enemy as ToKnowEnemy).take_hit(1)


func _on_enemy_body_entered(body: Node2D, _enemy: Area2D) -> void:
	if body == player:
		player.take_damage(1)


func register_enemy_defeat(kind: StringName) -> void:
	if hud != null:
		hud.show_status("%s defeated" % String(kind).capitalize())


func _blocking_gate_wall_ahead(direction: float) -> StaticBody2D:
	if absf(direction) < 0.01:
		return null
	var best_wall: StaticBody2D
	var best_distance: float = INF
	for node: Node in get_tree().get_nodes_in_group("level_gate_walls"):
		var wall: StaticBody2D = node as StaticBody2D
		if wall == null:
			continue
		var delta_x: float = wall.global_position.x - player.global_position.x
		if signf(delta_x) != signf(direction):
			continue
		if absf(delta_x) < best_distance and absf(delta_x) < 100.0:
			best_wall = wall
			best_distance = absf(delta_x)
	return best_wall


func _nearest_ladder_zone() -> Area2D:
	var nearest_zone: Area2D = null
	var nearest_distance: float = 220.0
	for zone: Area2D in climb_zones:
		if not is_instance_valid(zone):
			continue
		var distance: float = absf(player.global_position.x - zone.global_position.x)
		var ladder_bottom: float = float(zone.get_meta("ladder_bottom_y"))
		var ladder_top: float = float(zone.get_meta("ladder_top_y"))
		var inside_ladder_bounds: bool = player.global_position.y >= ladder_top - 64.0 and player.global_position.y <= ladder_bottom + 64.0
		var same_active_ladder: bool = player_climbing and zone == nearest_zone
		if inside_ladder_bounds and distance <= nearest_distance and (distance < nearest_distance or same_active_ladder):
			nearest_zone = zone
			nearest_distance = distance
	return nearest_zone


func _build_ladders() -> void:
	# Ladders are aligned with actual shelf edges; each reaches down to the
	# lower gallery and has a visible foot/landing instead of ending in midair.
	for bay_index: int in 18:
		var bay_left: float = float(bay_index) * BAY_WIDTH
		match bay_index % 6:
			0:
				_add_ladder(bay_left + 220.0, LOWER_ROUTE_Y, 340.0)
				_add_ladder(bay_left + 440.0, LOWER_ROUTE_Y - 120.0, 125.0)
			1:
				_add_ladder(bay_left + 140.0, MIDDLE_ROUTE_Y + 90.0, 90.0)
				_add_ladder(bay_left + 760.0, LOWER_ROUTE_Y, 340.0)
			2:
				_add_ladder(bay_left + 180.0, LOWER_ROUTE_Y, 130.0)
				_add_ladder(bay_left + 690.0, MIDDLE_ROUTE_Y - 85.0, 90.0)
			3:
				_add_ladder(bay_left + 140.0, MIDDLE_ROUTE_Y + 115.0, 115.0)
				_add_ladder(bay_left + 680.0, MIDDLE_ROUTE_Y, 340.0)
			4:
				_add_ladder(bay_left + 140.0, LOWER_ROUTE_Y, 170.0)
				_add_ladder(bay_left + 680.0, MIDDLE_ROUTE_Y - 85.0, 75.0)
			5:
				_add_ladder(bay_left + 120.0, LOWER_ROUTE_Y, 340.0)
				_add_ladder(bay_left + 660.0, MIDDLE_ROUTE_Y - 40.0, 300.0)
		# One direct climb enters the upper gallery; the alternating shelves above
		# it force varied jump choices and upper-level enemy encounters.
		if bay_index % 3 == 0:
			_add_ladder(bay_left + 710.0, UPPER_ROUTE_Y + 35.0, 210.0)
	_add_ladder(LEVEL_LENGTH - 1080.0, LOWER_ROUTE_Y, LOWER_ROUTE_Y - MIDDLE_ROUTE_Y)
	_add_ladder(LEVEL_LENGTH - 650.0, MIDDLE_ROUTE_Y, MIDDLE_ROUTE_Y - UPPER_ROUTE_Y)


func _add_ladder(x: float, y: float, height: float) -> void:
	var ladder: Node2D = Node2D.new()
	ladder.name = "ClimbLadder"
	ladder.position = Vector2(x, y)
	ladder.z_index = 3
	world.add_child(ladder)
	for rail_x: float in [-15.0, 15.0]:
		var rail: Line2D = Line2D.new()
		rail.points = PackedVector2Array([Vector2(rail_x, -6.0), Vector2(rail_x, -height)])
		rail.width = 7.0
		rail.default_color = LADDER_COLOR
		ladder.add_child(rail)
	for rung_index: int in range(0, int(height / 22.0) + 1):
		var rung: Line2D = Line2D.new()
		var rung_y: float = -float(rung_index) * 22.0
		rung.z_index = 1
		rung.points = PackedVector2Array([Vector2(-15.0, rung_y), Vector2(15.0, rung_y)])
		rung.width = 5.0
		rung.default_color = Color(0.83, 0.62, 0.34)
		ladder.add_child(rung)
	# Set exact player-root clamps: top rests on the upper route and bottom on
	# the lower route, correcting for the player origin at the feet.
	var ladder_foot: Polygon2D = Polygon2D.new()
	ladder_foot.polygon = PackedVector2Array([Vector2(-26.0, -4.0), Vector2(26.0, -4.0), Vector2(26.0, 9.0), Vector2(-26.0, 9.0)])
	ladder_foot.position = Vector2(x, y + 3.0)
	ladder_foot.color = Color(0.42, 0.28, 0.17)
	ladder_foot.z_index = 2
	world.add_child(ladder_foot)
	var zone: Area2D = Area2D.new()
	zone.position = Vector2(x, y - height * 0.5)
	zone.set_meta("ladder_top_y", y - height - 4.0)
	zone.set_meta("ladder_bottom_y", y + 4.0)
	zone.set_meta("ladder_height", height)
	zone.collision_layer = 0
	zone.collision_mask = 1
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(92.0, height)
	collision.shape = shape
	zone.add_child(collision)
	world.add_child(zone)
	climb_zones.append(zone)


func _build_ankhs() -> void:
	for pickup_data: Array in [[780.0, 440.0], [1650.0, 285.0], [2550.0, 180.0], [3450.0, 285.0], [4350.0, 180.0], [5250.0, 285.0], [6150.0, 180.0], [7050.0, 285.0], [7950.0, 180.0], [8850.0, 440.0], [9750.0, 285.0], [10650.0, 180.0], [11550.0, 285.0], [12450.0, 180.0], [13350.0, 285.0], [14250.0, 180.0], [15100.0, 285.0]]:
		var pickup: Ankh = ANKH_SCENE.instantiate() as Ankh
		pickup.position = Vector2(float(pickup_data[0]), float(pickup_data[1]))
		pickup.name = "Ankh_%02d" % (world.get_children().filter(func(child: Node) -> bool: return child is Ankh).size() + 1)
		pickup.level_collector = Callable(self, "_on_ankh_collected")
		world.add_child(pickup)


func _on_ankh_collected(body: Node2D, pickup: Ankh) -> void:
	if body != player or pickup.collected:
		return
	ankhs_collected += 1
	if player.health >= player.max_health:
		hud.show_status("ANKH %d — STORED FOR SCORE" % ankhs_collected)
	else:
		hud.show_status("ANKH %d — +1 HP" % ankhs_collected)
	hud.set_ankhs(ankhs_collected)


func _build_exit_gate() -> void:
	var gate: Node2D = Node2D.new()
	gate.position = Vector2(LEVEL_LENGTH - 90.0, 340.0)
	gate.z_index = 4
	world.add_child(gate)
	_add_prop(ARCH_TEXTURE, Vector2(LEVEL_LENGTH - 90.0, 350.0), Vector2(0.58, 0.58), 1)
	var arch: Polygon2D = Polygon2D.new()
	arch.polygon = PackedVector2Array([Vector2(-75.0, 180.0), Vector2(-75.0, -100.0), Vector2(-48.0, -150.0), Vector2(48.0, -150.0), Vector2(75.0, -100.0), Vector2(75.0, 180.0), Vector2(42.0, 180.0), Vector2(42.0, -80.0), Vector2(24.0, -115.0), Vector2(-24.0, -115.0), Vector2(-42.0, -80.0), Vector2(-42.0, 180.0)])
	arch.color = Color(0.88, 0.66, 0.28)
	arch.z_index = 2
	gate.add_child(arch)
	var label: Label = Label.new()
	label.text = "THE SPHINX • STAGE 1 / 4"
	label.position = Vector2(-150.0, -195.0)
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.38))
	gate.add_child(label)


func _finish_level() -> void:
	if level_finished:
		return
	level_finished = true
	player.velocity = Vector2.ZERO
	hud.show_finish()


func _build_hud() -> void:
	var hud_layer: CanvasLayer = CanvasLayer.new()
	hud_layer.name = "LevelHUD"
	hud_layer.layer = 2
	hud_layer.follow_viewport_enabled = false
	add_child(hud_layer)
	hud = ToKnowHud.new()
	hud.level = self
	hud_layer.add_child(hud)
	hud.set_health(player.health)
	hud.set_ankhs(ankhs_collected)
	hud.set_damage_taken(0)


func _build_header() -> void:
	var title: Label = Label.new()
	title.text = "THE KNOWING MYSTERY  •  STAGE 1 / 4 — TO KNOW"
	title.position = Vector2(24.0, 18.0)
	title.z_index = 10
	title.add_theme_font_size_override("font_size", 29)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.53))
	var header_plate: ColorRect = ColorRect.new()
	header_plate.position = Vector2(12.0, 10.0)
	header_plate.size = Vector2(1040.0, 74.0)
	header_plate.color = Color(0.025, 0.02, 0.04, 0.78)
	header_plate.z_index = 8
	header_layer = CanvasLayer.new()
	header_layer.name = "LevelHeader"
	header_layer.layer = 3
	header_layer.follow_viewport_enabled = false
	add_child(header_layer)
	header_layer.add_child(header_plate)
	header_layer.add_child(title)
	var subtitle: Label = Label.new()
	subtitle.text = "WASD / ARROWS MOVE  •  SPACE JUMP  •  UP / DOWN CLIMB  •  SHIFT MELEE  •  ENTER SHOOT"
	subtitle.position = Vector2(24.0, 58.0)
	subtitle.z_index = 10
	subtitle.add_theme_font_size_override("font_size", 17)
	subtitle.add_theme_color_override("font_color", Color(0.97, 0.82, 0.56))
	header_layer.add_child(subtitle)


func _route_surface_y(x: float) -> float:
	var best_surface: float = LOWER_ROUTE_Y
	for platform_node: Node in get_tree().get_nodes_in_group("level_platforms"):
		var platform: StaticBody2D = platform_node as StaticBody2D
		if platform == null or platform.get_child_count() == 0:
			continue
		var collision: CollisionShape2D = platform.get_child(0) as CollisionShape2D
		if collision == null or not (collision.shape is RectangleShape2D):
			continue
		var shape: RectangleShape2D = collision.shape as RectangleShape2D
		if x < platform.global_position.x - shape.size.x * 0.5 or x > platform.global_position.x + shape.size.x * 0.5:
			continue
		var surface_y: float = platform.global_position.y - shape.size.y * 0.5
		if surface_y < ROOM_TOP_Y + 150.0 or surface_y > LOWER_ROUTE_Y + 40.0:
			continue
		if surface_y < best_surface:
			best_surface = surface_y
	return best_surface


func _ground_y_for_x(x: float) -> float:
	return _route_surface_y(x)


func _upper_lane_y(x: float) -> float:
	var bay_index: int = int(x / BAY_WIDTH)
	return UPPER_ROUTE_Y + (20.0 if bay_index % 2 == 0 else 0.0)


func _add_atlas_sprite(parent: Node, region: Rect2, at: Vector2, scale_value: Vector2, z: int) -> Sprite2D:
	var atlas_texture: AtlasTexture = AtlasTexture.new()
	atlas_texture.atlas = TILE_ATLAS
	atlas_texture.region = region
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = atlas_texture
	sprite.position = at
	sprite.scale = scale_value
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.z_index = z
	parent.add_child(sprite)
	return sprite
