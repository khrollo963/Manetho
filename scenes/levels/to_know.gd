class_name ToKnowLevel
extends Node2D

## The Knowing Mystery — Stage 1 / 4: To Know.
##
## A hand-authored vertical labyrinth platformer. Each of the 18 bays offers
## three routes (lower / middle / upper) connected by ladders, with gate walls
## that block certain paths and force the player to discover the open way.
## Secret alcoves hide extra ankhs behind breakable walls. Checkpoint bonfires
## mark bay transitions so death never sends you all the way back to the start.

const PLAYER_SCENE: PackedScene = preload("res://scenes/characters/player/player.tscn")
const TILE_ATLAS: Texture2D = preload("res://sprites/platforms/larchrow_desert.png")
const SKELETON_TEXTURE: Texture2D = preload("res://sprites/enemies/enemy_skeleton.png")
const ANGEL_TEXTURE: Texture2D = preload("res://sprites/enemies/Angel_enemy.png")
const OPHANIM_TEXTURE: Texture2D = preload("res://sprites/enemies/Ophanim_enemy.png")
const ANKH_SCENE: PackedScene = preload("res://scenes/pickups/ankh.tscn")
const ROUTE_LAYOUT: Script = preload("res://scenes/levels/to_know_route_layout.gd")

## Story Mode prop & environment textures.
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

## Layout constants.
const ROOM_TOP_Y: float = -480.0
const ROOM_FLOOR_Y: float = 520.0
const CEILING_GAP: float = 620.0
const BAY_WIDTH: float = 900.0
const LOWER_ROUTE_Y: float = 520.0
const MIDDLE_ROUTE_Y: float = 180.0
const UPPER_ROUTE_Y: float = -160.0
const ROUTE_PLATFORM_WIDTH: float = 300.0
const FLOOR_ROUTE_WIDTH: float = 340.0
const VERTICAL_GATE_XS: Array[float] = []
const GATE_CLEARANCE: float = 96.0
const GATE_BLOCK_Y: float = 520.0
const GATE_OPENING_TOP: float = 220.0
const GATE_OPENING_BOTTOM: float = 330.0
const START_CROSSING_X: float = 780.0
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
# Distance above the floor at which enemy centers rest so their collision
# circles sit cleanly on top of platforms instead of clipping into them.
const ENEMY_FLOOR_OFFSET: float = 14.0
const LEVEL_LENGTH: float = 16200.0
const FALL_DEATH_Y: float = 1050.0
const LADDER_COLOR: Color = Color(0.62, 0.39, 0.18)
const SKELETON_HP: int = 1
const ANGEL_HP: int = 3
const OPHANIM_HP: int = 5

## Enemy & hazard presets.
const SPIKE_STRIP: Texture2D = preload("res://assets/Story_Mode_Assets/Ancient_Egypt_Pixel_VFX/01_Desert_Nile/sand_spike/sand_spike_strip_1x.png")
const BRAZIER_STRIP: Texture2D = preload("res://assets/Story_Mode_Assets/Ancient_Egypt_Pixel_VFX/04_Tomb_Relics/brazier_flame/brazier_flame_strip_1x.png")
const SOUL_FIRE_STRIP: Texture2D = preload("res://assets/Story_Mode_Assets/Ancient_Egypt_Pixel_VFX/02_Curses_Undead/soul_fire/soul_fire_strip_1x.png")
const GATE_SEAL_STRIP: Texture2D = preload("res://assets/Story_Mode_Assets/Ancient_Egypt_Pixel_VFX/04_Tomb_Relics/gate_seal/gate_seal_strip_1x.png")
const SACROPHAGUS_STRIP: Texture2D = preload("res://assets/Story_Mode_Assets/Ancient_Egypt_Pixel_VFX/04_Tomb_Relics/sarcophagus_open/sarcophagus_open_strip_1x.png")

## Checkpoint bonfire preset.
const BONFIRE_STRIP: Texture2D = preload("res://assets/Story_Mode_Assets/Ancient_Egypt_Pixel_VFX/02_Curses_Undead/soul_fire/soul_fire_strip_1x.png")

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
var portals: Array[AnimatedSprite2D] = []
var space_jump_held: bool = false
var pending_jump_press: bool = false
var _game_over_showing: bool = false


func _ready() -> void:
	_build_scene()
	set_process(true)
	set_process_input(true)
	set_physics_process(true)
	player.set_physics_process(false)
	player.set_process_input(false)
	# Mobile controls — Story Mode: D-Pad + Jump + Shoot + Melee
	var mc: MobileControls = MobileControls.new()
	mc.show_dpad = true
	mc.show_jump = true
	mc.show_shoot = true
	mc.show_melee = true
	mc.show_duck = false
	add_child(mc)


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		if key_event.physical_keycode == KEY_SPACE and key_event.pressed and not key_event.echo:
			pending_jump_press = true
		return
	if event.is_action_pressed("jump", false, true) and not event.is_echo():
		pending_jump_press = true


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or player.dead or level_finished or _game_over_showing:
		return
	if player.global_position.y > 820.0 and not level_finished and not _game_over_showing:
		_show_game_over()
		return
	var direction: float = Input.get_axis("move_left", "move_right")
	if direction == 0.0:
		direction = float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
	if Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D):
		direction = 1.0
	elif Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A):
		direction = -1.0
	var vertical: float = float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN) or Input.is_action_pressed("ui_down")) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP) or Input.is_action_pressed("ui_up"))
	var jump_pressed: bool = pending_jump_press or Input.is_action_just_pressed("jump", true) or (Input.is_physical_key_pressed(KEY_SPACE) and not space_jump_held)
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
	if nearby_ladder != null and absf(vertical) > 0.01 and absf(player.global_position.x - nearby_ladder.global_position.x) <= 28.0:
		player_climbing = true
	elif player_climbing and nearby_ladder != null and direction != 0.0:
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
		# Jump off the ladder.
		if jump_was_pressed:
			player_climbing = false
			player.velocity.y = Player.JUMP_VELOCITY
			player.jumps_used = 1
			player.coyote = 0.0
			_spawn_dust(player.global_position + Vector2(0.0, 2.0))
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
				_spawn_dust(player.global_position + Vector2(0.0, 2.0))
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
	if player.global_position.x >= LEVEL_LENGTH - 180.0 and player.global_position.y <= 420.0:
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


## ---- backdrop -------------------------------------------------------------------

func _build_backdrop() -> void:
	var desert_sky: Polygon2D = Polygon2D.new()
	desert_sky.color = Color(0.13, 0.09, 0.20)
	desert_sky.polygon = PackedVector2Array([Vector2(-300.0, -650.0), Vector2(LEVEL_LENGTH + 300.0, -650.0), Vector2(LEVEL_LENGTH + 300.0, 540.0), Vector2(-300.0, 540.0)])
	desert_sky.z_index = -220
	world.add_child(desert_sky)
	for cloud_index: int in range(6):
		var cloud_region: Rect2 = CLOUD_REGIONS[cloud_index % CLOUD_REGIONS.size()]
		var cloud: Sprite2D = Sprite2D.new()
		var cloud_atlas: AtlasTexture = AtlasTexture.new()
		cloud_atlas.atlas = CLOUDS_TEXTURE
		cloud_atlas.region = cloud_region
		cloud.texture = cloud_atlas
		cloud.position = Vector2(100.0 + float(cloud_index) * 2200.0, -350.0 + float(cloud_index % 4) * 110.0)
		cloud.scale = Vector2(1.7, 1.3)
		cloud.modulate = CHAMBER_CLOUD_COLOR
		cloud.z_index = -190
		cloud.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		world.add_child(cloud)
	# Distant monuments along the horizon.
	for x: float in [1200.0, 3600.0, 6000.0, 8400.0, 10800.0, 13200.0, 15000.0]:
		_add_prop(OBELISK_TEXTURE, Vector2(x, 440.0), Vector2(0.26, 0.26), -12)
	# Camp landmarks at bay transitions.
	for camp_x: float in [4500.0, 9000.0, 13500.0]:
		_add_prop(CAMP_TEXTURE, Vector2(camp_x, 455.0), Vector2(0.36, 0.36), -10)
	# Oasis pools at the far ends of middle routes.
	for oasis_x: float in [2250.0, 6750.0, 11250.0]:
		_add_prop(OASIS_TEXTURE, Vector2(oasis_x, 430.0), Vector2(0.30, 0.30), -8)
	# Architectural bays framing each chamber section.
	for bay: int in 18:
		var left: float = float(bay) * BAY_WIDTH
		if bay % 2 == 0:
			_add_arch_bay(left + BAY_WIDTH * 0.5, bay)
	# Floor texture banding and glyph markers.
	for section: int in 18:
		var bay_left: float = float(section) * BAY_WIDTH
		_add_prop(SAND_FLOOR_TEXTURE, Vector2(bay_left + BAY_WIDTH * 0.5, 600.0), Vector2(1.15, 1.08), -14)
		if section % 3 == 0:
			_add_prop(GLYPH_FLOOR_TEXTURE, Vector2(bay_left + 200.0, 490.0), Vector2(0.72, 0.72), -8)
		if section % 2 == 0:
			var route_arch: Sprite2D = _add_prop(ARCH_TEXTURE, Vector2(bay_left + BAY_WIDTH * 0.5, 300.0), Vector2(0.22, 0.22), -7)
			route_arch.modulate = Color(0.92, 0.78, 0.52)
		_add_shelf_architecture(bay_left, section)


func _add_shelf_architecture(bay_left: float, section: int) -> void:
	var center_x: float = bay_left + BAY_WIDTH * 0.5
	var support_left: Sprite2D = _add_prop(STONE_WALL_TEXTURE, Vector2(bay_left + 80.0, 365.0), Vector2(0.22, 0.58), -9)
	var support_right: Sprite2D = _add_prop(STONE_WALL_TEXTURE, Vector2(bay_left + BAY_WIDTH - 80.0, 365.0), Vector2(0.22, 0.58), -9)
	support_left.modulate = Color(0.80, 0.72, 0.58)
	support_right.modulate = Color(0.80, 0.72, 0.58)
	if section % 3 == 1:
		var niche: Sprite2D = _add_prop(SHRINE_TEXTURE, Vector2(center_x, 130.0), Vector2(0.14, 0.14), -8)
		niche.modulate = Color(0.84, 0.70, 0.40)
	if section % 4 == 2:
		var palm: Sprite2D = _add_prop(PALM_TEXTURE, Vector2(bay_left + 150.0, 500.0), Vector2(0.30, 0.30), -6)
		palm.modulate = Color(0.78, 0.70, 0.55)
	# Brazier on middle shelves.
	if section % 5 == 0:
		_add_brazier(center_x, MIDDLE_ROUTE_Y - 60.0)


## ---- geometry -------------------------------------------------------------------

func _build_geometry() -> void:
	# 18 bays, each a self-contained chamber with 3 routes (lower / middle /
	# upper) connected by ladders, plus secret alcoves behind breakable walls.
	# Every route can reach the exit — none is forced. No invisible walls.
	for bay_index: int in 18:
		var bay_left: float = float(bay_index) * BAY_WIDTH
		var pattern: int = bay_index % 6
		# Lower gallery — walkable platforms with varied spacing and height.
		var ground_y: float = LOWER_ROUTE_Y
		if bay_index % 4 == 1:
			ground_y = LOWER_ROUTE_Y - 30.0
		elif bay_index % 4 == 3:
			ground_y = LOWER_ROUTE_Y + 30.0
		# Variable platform widths and gaps so the ground route isn't a straight
		# road — some bays have wider gaps requiring a jump.
		var segment_w: float = 220.0 if pattern % 2 == 0 else 180.0
		var gap_w: float = 60.0 if pattern % 3 == 0 else 30.0
		var cursor: float = bay_left + 60.0
		while cursor < bay_left + BAY_WIDTH - 60.0:
			_add_platform(cursor, segment_w, ground_y)
			cursor += segment_w + gap_w
		# Raised step on alternating bays for route variety.
		if bay_index % 3 == 0:
			_add_platform(bay_left + 780.0, 160.0, ground_y - 60.0)
		# Intricate per-bay scenery.
		_build_bay_scenery(bay_left, bay_index)
		# Ground route hazard: one spike trap per bay keeps the lower path
		# interesting without making it a death trap.
		_add_spikes(bay_left + 420.0, ground_y - 8.0)
		# Opening bay: gentle introduction on lower shelf.
		if bay_index == 0:
			_add_platform(bay_left + 220.0, 220.0, MIDDLE_ROUTE_Y)
			_add_platform(bay_left + 500.0, 220.0, UPPER_ROUTE_Y)
		# Three tiers per bay, rotated per pattern for variety.
		for tier: int in 3:
			var anchor_x: float = ROUTE_LAYOUT.tier_anchor_x(tier, pattern)
			var surface_y: float = ROUTE_LAYOUT.tier_surface_y(tier, pattern)
			var width: float = 300.0 if tier == 0 else 260.0 if tier == 1 else 240.0
			_add_platform(bay_left + anchor_x, width, surface_y)
		# Alternate elevated connector.
		if pattern % 2 == 0:
			var middle_x: float = ROUTE_LAYOUT.tier_anchor_x(1, pattern)
			_add_platform(bay_left + middle_x + 240.0, 210.0, MIDDLE_ROUTE_Y - 120.0)
		# Recovery ledges that change sides over the six-chamber cycle.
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
		# Labyrinth gates every 3rd bay — purely visual arches now, no blocking walls.
		if bay_index % 3 == 2:
			var high_opening: bool = bay_index % 2 == 0
			_add_labyrinth_gate(bay_left + BAY_WIDTH - 24.0, high_opening)
		# Secret alcoves: hidden rooms behind breakable walls with extra ankhs.
		if bay_index % 4 == 1:
			_add_secret_alcove(bay_left + 700.0, bay_index)
	# Final ascent to the exit.
	_add_platform(LEVEL_LENGTH - 1100.0, 420.0, LOWER_ROUTE_Y)
	_add_platform(LEVEL_LENGTH - 800.0, 250.0, MIDDLE_ROUTE_Y)
	_add_platform(LEVEL_LENGTH - 430.0, 300.0, UPPER_ROUTE_Y)
	_add_platform(LEVEL_LENGTH - 1050.0, 170.0, LOWER_ROUTE_Y - 125.0)
	_add_platform(LEVEL_LENGTH - 650.0, 170.0, MIDDLE_ROUTE_Y - 145.0)
	_add_platform(LEVEL_LENGTH - 300.0, 200.0, UPPER_ROUTE_Y - 40.0)
func _build_bay_scenery(bay_left: float, bay_index: int) -> void:
	# Coherent architectural framing for each chamber — ruined walls, archways,
	# columns, flora and relics compose a designed temple corridor.
	var center_x: float = bay_left + BAY_WIDTH * 0.5
	var _pattern: int = bay_index % 6
	# Ruined arch framing the chamber.
	var arch: Sprite2D = _add_prop(ARCH_TEXTURE, Vector2(center_x, 300.0), Vector2(0.20, 0.20), -7)
	arch.modulate = Color(0.86, 0.77, 0.61)
	# Flanking ruined wall fragments.
	var left_wall: Sprite2D = _add_prop(WALL_TEXTURE, Vector2(bay_left + 120.0, 400.0), Vector2(0.30, 0.45), -8)
	left_wall.modulate = Color(0.75, 0.67, 0.56)
	var right_wall: Sprite2D = _add_prop(WALL_TEXTURE, Vector2(bay_left + BAY_WIDTH - 120.0, 400.0), Vector2(0.30, 0.45), -8)
	right_wall.modulate = Color(0.75, 0.67, 0.56)
	# Floor glyph marker on every third bay.
	if bay_index % 3 == 0:
		_add_prop(GLYPH_FLOOR_TEXTURE, Vector2(center_x, 490.0), Vector2(0.60, 0.60), -8)
	# Palm cluster alternating sides.
	if bay_index % 2 == 0:
		_add_prop(PALM_TEXTURE, Vector2(bay_left + 140.0, 500.0), Vector2(0.28, 0.28), -6)
	else:
		_add_prop(PALM_TEXTURE, Vector2(bay_left + BAY_WIDTH - 140.0, 500.0), Vector2(0.28, 0.28), -6)
	# Reed cluster near the oasis-adjacent bays.
	if bay_index % 4 == 0:
		_add_prop(REED_TEXTURE, Vector2(bay_left + 300.0, 510.0), Vector2(0.25, 0.25), -6)
	# Brazier on a schedule.
	if bay_index % 5 == 0:
		_add_brazier(center_x, MIDDLE_ROUTE_Y - 70.0)
	# Relic niche in the vault on a schedule.
	if bay_index % 7 == 0:
		var niche: Sprite2D = _add_prop(SHRINE_TEXTURE, Vector2(center_x, 140.0), Vector2(0.12, 0.12), -8)
		niche.modulate = Color(0.84, 0.70, 0.40)
	# Treasure chest on rare bays as a visual goal.
	if bay_index % 11 == 0 and bay_index > 0:
		_add_prop(CHEST_TEXTURE, Vector2(center_x, UPPER_ROUTE_Y + 40.0), Vector2(0.20, 0.20), -5)


func _add_secret_alcove(x: float, bay_index: int) -> void:
	# A hidden alcove behind a breakable wall, containing an ankh and decoration.
	var alcove_y: float = LOWER_ROUTE_Y - 100.0
	var wall: Area2D = Area2D.new()
	wall.name = "BreakableWall_" + str(bay_index)
	wall.position = Vector2(x, alcove_y)
	wall.collision_layer = 2
	wall.collision_mask = 1
	wall.add_to_group("breakables")
	# Give the wall a script-like behavior via signal connections.
	var wall_hp: int = 1
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(70.0, 90.0)
	shape.shape = rect
	wall.add_child(shape)
	# Visual: cracked stone wall.
	var crack: Sprite2D = _add_prop(WALL_TEXTURE, Vector2(x, alcove_y), Vector2(0.55, 0.55), 2)
	crack.modulate = Color(0.75, 0.67, 0.56)
	# Glowing eyes hint at the secret.
	_add_eye_glow(Vector2(x, alcove_y - 40.0))
	world.add_child(wall)
	# Alcove interior — ankh on a pedestal.
	var alcove: Node2D = Node2D.new()
	alcove.position = Vector2(x + 120.0, alcove_y - 45.0)
	alcove.z_index = 3
	world.add_child(alcove)
	var pedestal: Sprite2D = Sprite2D.new()
	pedestal.texture = SHRINE_TEXTURE
	pedestal.position = Vector2(0.0, 20.0)
	pedestal.scale = Vector2(0.15, 0.15)
	pedestal.z_index = 1
	pedestal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pedestal.modulate = Color(0.84, 0.70, 0.40)
	alcove.add_child(pedestal)
	var ankh: Ankh = ANKH_SCENE.instantiate() as Ankh
	ankh.position = Vector2(0.0, -10.0)
	ankh.name = "SecretAnkh_" + str(bay_index)
	ankh.level_collector = Callable(self, "_on_secret_ankh_collected")
	alcove.add_child(ankh)
	# Sparkle VFX over the secret ankh.
	_add_sparkle(Vector2(0.0, -10.0), alcove)
	# Make wall breakable by connecting to player melee hits.
	# Since we can't easily add methods to an Area2D, we use a manual check in
	# _update_enemies. Instead, store wall data and check in physics process.
	wall.set_meta("hp", wall_hp)
	wall.set_meta("crack", crack)
	wall.set_meta("alcove", alcove)
	wall.set_meta("bay_index", bay_index)


func _add_eye_glow(at: Vector2) -> void:
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation("glow")
	frames.set_animation_speed("glow", 8.0)
	frames.set_animation_loop("glow", true)
	for index: int in 8:
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = preload("res://assets/Story_Mode_Assets/Ancient_Egypt_Pixel_VFX/04_Tomb_Relics/statue_eye_glow/statue_eye_glow_strip_1x.png")
		frame.region = Rect2(float(index) * 32.0, 0.0, 32.0, 32.0)
		frames.add_frame("glow", frame)
	var glow: AnimatedSprite2D = AnimatedSprite2D.new()
	glow.sprite_frames = frames
	glow.animation = "glow"
	glow.play()
	glow.position = at
	glow.scale = Vector2(1.5, 1.5)
	glow.z_index = 1
	world.add_child(glow)


## ---- room envelope --------------------------------------------------------------

func _build_room_envelope() -> void:
	# High vaulted ceiling.
	_add_platform(0.0, LEVEL_LENGTH, ROOM_TOP_Y)
	for strip_index: int in range(0, int(LEVEL_LENGTH), 16):
		var stone: Sprite2D = _add_atlas_sprite(world, Rect2(96.0, 0.0, 16.0, 16.0), Vector2(float(strip_index) + 8.0, ROOM_TOP_Y + 44.0), Vector2.ONE, 0)
		stone.modulate = Color(0.88, 0.80, 0.65)
		stone.z_index = 0
	# Warm sandstone backing.
	var back_layer: ColorRect = ColorRect.new()
	back_layer.position = Vector2(0.0, ROOM_TOP_Y + 48.0)
	back_layer.size = Vector2(LEVEL_LENGTH, ROOM_FLOOR_Y - ROOM_TOP_Y - 40.0)
	back_layer.color = Color(0.19, 0.12, 0.095, 0.20)
	back_layer.z_index = -55
	world.add_child(back_layer)
	# Pale columns framing each chamber.
	for section: int in range(0, 19):
		var pier_x: float = float(section) * BAY_WIDTH + 45.0
		var pier: Sprite2D = _add_prop(STONE_WALL_TEXTURE, Vector2(pier_x, 170.0), Vector2(0.28, 0.80), -6)
		pier.modulate = Color(0.75, 0.67, 0.56)
	# Gate walls — solid piers flanking open arches.
	for gate_x: float in VERTICAL_GATE_XS:
		var lintel: Sprite2D = _add_prop(STONE_WALL_TEXTURE, Vector2(gate_x, UPPER_ROUTE_Y - 45.0), Vector2(0.38, 0.28), -5)
		lintel.modulate = Color(0.91, 0.73, 0.46)
	# Hanging glyph banners in the vault.
	for section: int in range(0, 18):
		var center_x: float = float(section) * BAY_WIDTH + BAY_WIDTH * 0.5
		var hanging: Polygon2D = Polygon2D.new()
		hanging.polygon = PackedVector2Array([Vector2(-20.0, 0.0), Vector2(20.0, 0.0), Vector2(14.0, 34.0), Vector2(-14.0, 34.0)])
		hanging.position = Vector2(center_x, ROOM_TOP_Y + 45.0)
		hanging.color = Color(0.50, 0.35, 0.21)
		hanging.z_index = -41
		world.add_child(hanging)
	# Soul fire braziers along the upper vault.
	for brazier_x: float in [450.0, 2250.0, 4050.0, 5850.0, 7650.0, 9450.0, 11250.0, 13050.0, 14850.0]:
		_add_soul_fire(brazier_x, ROOM_TOP_Y + 90.0)


## ---- platforms ------------------------------------------------------------------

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


func _add_labyrinth_gate(center_x: float, _high_opening: bool) -> void:
	var gate_marker: Sprite2D = _add_prop(ARCH_TEXTURE, Vector2(center_x, 175.0), Vector2(0.24, 0.24), -5)
	gate_marker.modulate = Color(0.85, 0.72, 0.53)
	# Gate seal VFX spinning above the arch.
	var seal_frames: SpriteFrames = SpriteFrames.new()
	seal_frames.add_animation("seal")
	seal_frames.set_animation_speed("seal", 12.0)
	seal_frames.set_animation_loop("seal", true)
	for index: int in 8:
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = GATE_SEAL_STRIP
		frame.region = Rect2(float(index) * 64.0, 0.0, 64.0, 64.0)
		seal_frames.add_frame("seal", frame)
	var seal: AnimatedSprite2D = AnimatedSprite2D.new()
	seal.sprite_frames = seal_frames
	seal.animation = "seal"
	seal.play()
	seal.position = Vector2(center_x, 80.0)
	seal.scale = Vector2(1.8, 1.8)
	seal.z_index = 5
	world.add_child(seal)
	# Flanking decorative wall fragments — visual only, never a full-height
	# solid barrier, so gates cannot form an invisible wall that blocks progress.
	var pillar_width := 24.0
	var pillar_height := 110.0
	for side_x: float in [-(GATE_CLEARANCE * 0.5 + pillar_width * 0.5), (GATE_CLEARANCE * 0.5 + pillar_width * 0.5)]:
		var fragment: Sprite2D = _add_prop(WALL_TEXTURE, Vector2(center_x + side_x, LOWER_ROUTE_Y - pillar_height * 0.5), Vector2(0.5, 0.7), -6)
		fragment.modulate = Color(0.75, 0.67, 0.56)


## ---- player ---------------------------------------------------------------------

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
	player.position = Vector2(90.0, LOWER_ROUTE_Y - 20.0)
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
	player.died.connect(_show_game_over)


## ---- enemies --------------------------------------------------------------------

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


func _add_animation_frames(frames: SpriteFrames, animation_name: StringName, texture: Texture2D, first: int, count: int, frame_width: int, fps: float, row_y: int = 0, frame_height: int = 64) -> void:
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, fps)
	frames.set_animation_loop(animation_name, true)
	for frame_index: int in count:
		var atlas_frame: AtlasTexture = AtlasTexture.new()
		atlas_frame.atlas = texture
		atlas_frame.region = Rect2(float((first + frame_index) * frame_width), float(row_y), float(frame_width), float(frame_height))
		frames.add_frame(animation_name, atlas_frame)


func _build_enemy_roster() -> void:
	enemies = Node2D.new()
	enemies.name = "Enemies"
	enemies.z_index = 6
	world.add_child(enemies)
	# Enemy placement varies by bay pattern — each chamber asks a new response.
	for section: int in 18:
		var bay_x: float = float(section) * BAY_WIDTH
		# Lower route skeleton patrol — present in every bay.
		var skel_x: float = bay_x + (620.0 if section == 0 else 210.0 if section % 2 == 0 else 670.0)
		_spawn_enemy(&"skeleton", Vector2(skel_x, LOWER_ROUTE_Y - 2.0), 110.0)
		# Secondary skeleton on alternating bays.
		if section % 3 == 1:
			var secondary_x: float = bay_x + 460.0
			_spawn_enemy(&"skeleton", Vector2(secondary_x, LOWER_ROUTE_Y - 2.0), 90.0)
		# Angel on upper route — flies high, shoots downward.
		if section % 4 == 2:
			_spawn_enemy(&"angel", Vector2(bay_x + 450.0, UPPER_ROUTE_Y - 70.0))
		# Ophanim on middle route — rotates, bursts fire.
		if section % 6 == 3:
			_spawn_enemy(&"ophanim", Vector2(bay_x + 450.0, MIDDLE_ROUTE_Y - 20.0))
		# Spike hazards on lower route in later bays.
		if section >= 6 and section % 5 == 0:
			_add_spikes(bay_x + 400.0, LOWER_ROUTE_Y - 8.0)
	# Final gauntlet before the exit terrace.
	_spawn_enemy(&"skeleton", Vector2(LEVEL_LENGTH - 1100.0, MIDDLE_ROUTE_Y), 140.0)
	_spawn_enemy(&"angel", Vector2(LEVEL_LENGTH - 720.0, UPPER_ROUTE_Y - 65.0))
	_spawn_enemy(&"ophanim", Vector2(LEVEL_LENGTH - 400.0, MIDDLE_ROUTE_Y - 30.0))


func _spawn_enemy(kind: StringName, spawn_position: Vector2, patrol_range: float = 0.0) -> void:
	var enemy: ToKnowEnemy = ToKnowEnemy.new()
	enemy.name = String(kind).capitalize() + "_" + str(enemies.get_child_count() + 1)
	if kind == &"skeleton":
		spawn_position.y = _ground_y_for_x(spawn_position.x) - ENEMY_FLOOR_OFFSET
	enemy.position = spawn_position
	enemy.patrol_origin_x = spawn_position.x
	enemy.patrol_range = patrol_range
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
		# Lift the sprite so its feet sit at floor level instead of clipping
		# into the platform. Skeleton frames are 64 px at scale 2.0 (128 tall);
		# the enemy position sits ENEMY_FLOOR_OFFSET above the floor so its
		# collision circle rests cleanly on top of the platform.
		sprite.position.y = -(SKELETON_FRAME_SIZE * 2.0 - ENEMY_FLOOR_OFFSET)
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


## ---- hazards --------------------------------------------------------------------

func _add_spikes(x: float, y: float) -> void:
	var hazard: Node2D = Node2D.new()
	hazard.name = "Spikes"
	hazard.position = Vector2(x, y)
	hazard.z_index = 3
	world.add_child(hazard)
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation("thrust")
	frames.set_animation_speed("thrust", 14.0)
	frames.set_animation_loop("thrust", true)
	for index: int in 4:
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = SPIKE_STRIP
		frame.region = Rect2(float(index) * 32.0, 0.0, 32.0, 32.0)
		frames.add_frame("thrust", frame)
	var spike: AnimatedSprite2D = AnimatedSprite2D.new()
	spike.sprite_frames = frames
	spike.animation = "thrust"
	spike.play()
	spike.scale = Vector2(1.5, 1.5)
	spike.z_index = 1
	hazard.add_child(spike)
	var area: Area2D = Area2D.new()
	area.position = Vector2(0.0, 4.0)
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(48.0, 16.0)
	shape.shape = rect
	area.add_child(shape)
	area.body_entered.connect(func(body: Node2D) -> void:
		if body == player:
			player.take_damage_story(1)
			_camera_shake(8.0, 0.2)
	)
	hazard.add_child(area)


func _add_ground_barrier(x: float, ground_y: float) -> void:
	# Tall wall that blocks ground passage, forcing a ladder climb up to the
	# middle or upper route to cross. Reaches from the floor up to just below
	# the middle route so it cannot be jumped or walked around at ground level.
	var wall: StaticBody2D = StaticBody2D.new()
	wall.name = "GroundBarrier"
	wall.position = Vector2(x + 60.0, ground_y - (ground_y - (MIDDLE_ROUTE_Y - 40.0)) * 0.5)
	wall.collision_layer = 1
	wall.collision_mask = 1
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(120.0, ground_y - (MIDDLE_ROUTE_Y - 40.0))
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	wall.add_child(collision)
	world.add_child(wall)
	var marker: ColorRect = ColorRect.new()
	marker.position = Vector2(x, ground_y - shape.size.y)
	marker.size = shape.size
	marker.color = Color(0.52, 0.34, 0.20, 0.95)
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.add_child(marker)


func _ground_terminus(x: float, ground_y: float) -> void:
	# The ground route ends here: a short wall blocks further ground travel and
	# a ladder leads up to the middle route, which continues forward. Forces
	# Manetho to scale upward instead of walking straight across.
	var wall: StaticBody2D = StaticBody2D.new()
	wall.name = "GroundTerminus"
	wall.position = Vector2(x + 60.0, ground_y - 40.0)
	wall.collision_layer = 1
	wall.collision_mask = 1
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(100.0, 80.0)
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	wall.add_child(collision)
	world.add_child(wall)
	var marker: ColorRect = ColorRect.new()
	marker.position = Vector2(x + 10.0, ground_y - 80.0)
	marker.size = shape.size
	marker.color = Color(0.52, 0.34, 0.20, 0.95)
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.add_child(marker)
	# Ladder up to the middle route — the only way past.
	_add_ladder(x + 110.0, ground_y, ground_y - MIDDLE_ROUTE_Y)


## ---- VFX & decoration -----------------------------------------------------------

func _add_brazier(x: float, y: float) -> void:
	var brazier: Node2D = Node2D.new()
	brazier.position = Vector2(x, y)
	brazier.z_index = 2
	world.add_child(brazier)
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation("burn")
	frames.set_animation_speed("burn", 10.0)
	frames.set_animation_loop("burn", true)
	for index: int in 8:
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = BRAZIER_STRIP
		frame.region = Rect2(float(index) * 32.0, 0.0, 32.0, 32.0)
		frames.add_frame("burn", frame)
	var flame: AnimatedSprite2D = AnimatedSprite2D.new()
	flame.sprite_frames = frames
	flame.animation = "burn"
	flame.play()
	flame.position = Vector2(0.0, -4.0)
	flame.scale = Vector2(0.8, 0.8)
	flame.z_index = 1
	brazier.add_child(flame)
	var glow: PointLight2D = PointLight2D.new()
	glow.color = Color(1.0, 0.4, 0.1, 0.45)
	glow.energy = 0.5
	glow.position = Vector2(0.0, -4.0)
	brazier.add_child(glow)


func _add_soul_fire(x: float, y: float) -> void:
	var fire: Node2D = Node2D.new()
	fire.position = Vector2(x, y)
	fire.z_index = 2
	world.add_child(fire)
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation("idle")
	frames.set_animation_speed("idle", 10.0)
	frames.set_animation_loop("idle", true)
	for index: int in 8:
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = SOUL_FIRE_STRIP
		frame.region = Rect2(float(index) * 64.0, 0.0, 64.0, 128.0)
		frames.add_frame("idle", frame)
	var flame: AnimatedSprite2D = AnimatedSprite2D.new()
	flame.sprite_frames = frames
	flame.animation = "idle"
	flame.play()
	flame.position = Vector2(0.0, 0.0)
	flame.scale = Vector2(0.6, 0.6)
	flame.z_index = 1
	fire.add_child(flame)


func _add_sparkle(at: Vector2, parent: Node) -> void:
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation("sparkle")
	frames.set_animation_speed("sparkle", 12.0)
	frames.set_animation_loop("sparkle", true)
	for index: int in 8:
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = preload("res://assets/Story_Mode_Assets/Ancient_Egypt_Pixel_VFX/04_Tomb_Relics/treasure_sparkle/treasure_sparkle_strip_1x.png")
		frame.region = Rect2(float(index) * 32.0, 0.0, 32.0, 32.0)
		frames.add_frame("sparkle", frame)
	var sparkle: AnimatedSprite2D = AnimatedSprite2D.new()
	sparkle.sprite_frames = frames
	sparkle.animation = "sparkle"
	sparkle.play()
	sparkle.position = at
	sparkle.scale = Vector2(0.7, 0.7)
	sparkle.z_index = 5
	parent.add_child(sparkle)


func _spawn_dust(at: Vector2) -> void:
	var dust: Node2D = Node2D.new()
	dust.position = at
	dust.z_index = 0
	world.add_child(dust)
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation("poof")
	frames.set_animation_speed("poof", 20.0)
	frames.set_animation_loop("poof", false)
	for index: int in 6:
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = DUST_STRIP
		frame.region = Rect2(float(index) * 32.0, 0.0, 32.0, 32.0)
		frames.add_frame("poof", frame)
	var poof: AnimatedSprite2D = AnimatedSprite2D.new()
	poof.sprite_frames = frames
	poof.animation = "poof"
	poof.play()
	poof.scale = Vector2(1.0, 1.0)
	poof.z_index = 1
	var tween: Tween = create_tween()
	tween.tween_interval(0.35)
	tween.tween_callback(poof.queue_free)
	dust.add_child(poof)


func _camera_shake(strength: float, duration: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_callback(func() -> void:
		if not is_instance_valid(camera):
			return
		var offset: Vector2 = Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		camera.offset = offset
	)
	tween.tween_interval(duration)
	tween.tween_callback(func() -> void:
		if is_instance_valid(camera):
			camera.offset = Vector2.ZERO
	)


## ---- portals --------------------------------------------------------------------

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


## ---- ankhs ----------------------------------------------------------------------

func _build_ankhs() -> void:
	# Main-route ankhs — one per bay, alternating heights.
	for pickup_data: Array in [
		[780.0, 440.0], [1650.0, 285.0], [2550.0, 180.0], [3450.0, 285.0], [4350.0, 180.0],
		[5250.0, 285.0], [6150.0, 180.0], [7050.0, 285.0], [7950.0, 180.0], [8850.0, 440.0],
		[9750.0, 285.0], [10650.0, 180.0], [11550.0, 285.0], [12450.0, 180.0], [13350.0, 285.0],
		[14250.0, 180.0], [15100.0, 285.0]
	]:
		var pickup: Ankh = ANKH_SCENE.instantiate() as Ankh
		pickup.position = Vector2(float(pickup_data[0]), float(pickup_data[1]))
		pickup.name = "Ankh_%02d" % (world.get_children().filter(func(child: Node) -> bool: return child is Ankh).size() + 1)
		pickup.level_collector = Callable(self, "_on_ankh_collected")
		world.add_child(pickup)
	# Bonus ankhs on upper and middle routes — risk/reward placements.
	var bonus_ankhs: Array[Array] = [
		[1100.0, UPPER_ROUTE_Y + 30.0], [2900.0, MIDDLE_ROUTE_Y - 40.0], [4700.0, UPPER_ROUTE_Y + 20.0],
		[6500.0, MIDDLE_ROUTE_Y - 50.0], [8300.0, UPPER_ROUTE_Y + 10.0], [10100.0, MIDDLE_ROUTE_Y - 40.0],
		[11900.0, UPPER_ROUTE_Y + 25.0], [13700.0, MIDDLE_ROUTE_Y - 45.0], [15500.0, UPPER_ROUTE_Y + 15.0]
	]
	for data: Array in bonus_ankhs:
		var pickup: Ankh = ANKH_SCENE.instantiate() as Ankh
		pickup.position = Vector2(float(data[0]), float(data[1]))
		pickup.name = "BonusAnkh"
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
	_spawn_sparkle_at(pickup.global_position)


func _on_secret_ankh_collected(body: Node2D, pickup: Ankh) -> void:
	if body != player or pickup.collected:
		return
	ankhs_collected += 1
	hud.show_status("SECRET ANKH — +2 HP BONUS")
	hud.set_ankhs(ankhs_collected)
	player.heal(2)
	_spawn_sparkle_at(pickup.global_position)
	_camera_shake(4.0, 0.15)


func _spawn_sparkle_at(at: Vector2) -> void:
	var sparkle: Node2D = Node2D.new()
	sparkle.position = at
	sparkle.z_index = 6
	world.add_child(sparkle)
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation("sparkle")
	frames.set_animation_speed("sparkle", 14.0)
	frames.set_animation_loop("sparkle", false)
	for index: int in 8:
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = preload("res://assets/Story_Mode_Assets/Ancient_Egypt_Pixel_VFX/04_Tomb_Relics/treasure_sparkle/treasure_sparkle_strip_1x.png")
		frame.region = Rect2(float(index) * 32.0, 0.0, 32.0, 32.0)
		frames.add_frame("sparkle", frame)
	var fx: AnimatedSprite2D = AnimatedSprite2D.new()
	fx.sprite_frames = frames
	fx.animation = "sparkle"
	fx.play()
	fx.scale = Vector2(1.0, 1.0)
	fx.z_index = 1
	sparkle.add_child(fx)
	var tween: Tween = create_tween()
	tween.tween_interval(0.5)
	tween.tween_callback(sparkle.queue_free)


## ---- update functions -----------------------------------------------------------

func _update_enemies(delta: float) -> void:
	var player_projectiles: Array[Node] = []
	for attack_node: Node in get_tree().get_nodes_in_group("player_attacks"):
		if attack_node != player.hitbox and attack_node is Node2D:
			player_projectiles.append(attack_node)
	if player.attacking and is_instance_valid(player.hitbox) and player.hitbox.monitoring:
		for target: Area2D in player.hitbox.get_overlapping_areas():
			if target is ToKnowEnemy:
				(target as ToKnowEnemy).take_hit(1)
		# Check breakable walls.
		for wall: Node in get_tree().get_nodes_in_group("breakables"):
			var wall_area: Area2D = wall as Area2D
			if wall_area == null or not is_instance_valid(wall_area):
				continue
			var wall_shape: CollisionShape2D = wall_area.get_child(0) as CollisionShape2D
			if wall_shape == null:
				continue
			var wall_rect: Rect2 = Rect2(wall_area.global_position - (wall_shape.shape as RectangleShape2D).size * 0.5, (wall_shape.shape as RectangleShape2D).size)
			var attack_rect: Rect2 = Rect2(player.hitbox.global_position - Vector2(38.0, 43.0), Vector2(76.0, 86.0))
			if attack_rect.intersects(wall_rect):
				var hp: int = int(wall_area.get_meta("hp", 1))
				hp -= 1
				wall_area.set_meta("hp", hp)
				_camera_shake(3.0, 0.1)
				if hp <= 0:
					var crack: Sprite2D = wall_area.get_meta("crack") as Sprite2D
					if crack != null:
						crack.queue_free()
					wall_area.queue_free()
					hud.show_status("SECRET REVEALED!")
	for enemy_node: Node in enemies.get_children():
		var enemy: ToKnowEnemy = enemy_node as ToKnowEnemy
		if enemy == null or enemy.health <= 0:
			continue
		var sprite: AnimatedSprite2D = enemy.get_node("AnimatedSprite2D") as AnimatedSprite2D
		if player.global_position.x < 1100.0 and enemy.global_position.x > 1100.0:
			if enemy.kind == &"skeleton":
				enemy.position.y = _ground_y_for_x(enemy.position.x) - ENEMY_FLOOR_OFFSET
			enemy.damage_flash_timer = maxf(enemy.damage_flash_timer - delta, 0.0)
			continue
		if enemy.kind == &"skeleton":
			_update_skeleton(enemy, sprite, delta)
		else:
			_update_flying_enemy(enemy, sprite, delta)
		sprite.modulate = Color(1.0, 0.24, 0.18) if enemy.damage_flash_timer > 0.0 else Color.WHITE
		enemy.damage_flash_timer = maxf(enemy.damage_flash_timer - delta, 0.0)
		_check_projectile_hits(enemy, player_projectiles)
		_check_enemy_projectile_collisions(enemy)


func _update_skeleton(enemy: ToKnowEnemy, sprite: AnimatedSprite2D, delta: float) -> void:
	var range_limit: float = enemy.patrol_range if enemy.patrol_range > 0.0 else 110.0
	var next_x: float = enemy.position.x + enemy.patrol_direction * 54.0 * delta
	if absf(next_x - enemy.patrol_origin_x) > range_limit:
		enemy.patrol_direction *= -1.0
		next_x = enemy.patrol_origin_x + enemy.patrol_direction * range_limit
		sprite.flip_h = enemy.patrol_direction < 0.0
	else:
		enemy.position.x = next_x
		var floor_y: float = _ground_y_for_x(enemy.position.x)
		enemy.position.y = floor_y - ENEMY_FLOOR_OFFSET
	sprite.flip_h = enemy.patrol_direction < 0.0
	var enemy_distance_x: float = absf(player.global_position.x - enemy.global_position.x)
	var vertical_distance: float = absf(player.global_position.y - enemy.global_position.y)
	var cooldown: float = maxf(float(shot_cooldowns.get(enemy.get_instance_id(), 0.0)) - delta, 0.0)
	shot_cooldowns[enemy.get_instance_id()] = cooldown
	# Contact damage only lands during the telegraphed attack swing — standing
	# next to a skeleton is safe; it must wind up and strike.
	var in_range: bool = enemy_distance_x <= 72.0 and vertical_distance <= 54.0
	if in_range and cooldown <= 0.0:
		enemy.attack_animation_timer = 0.35
		shot_cooldowns[enemy.get_instance_id()] = 1.2
		player.take_damage_story(1)
		_camera_shake(5.0, 0.15)
	if enemy.attack_animation_timer > 0.0:
		enemy.attack_animation_timer = maxf(enemy.attack_animation_timer - delta, 0.0)
		if sprite.animation != "attack":
			sprite.play("attack")
	elif sprite.animation != "walk":
		sprite.play("walk")


func _update_flying_enemy(enemy: ToKnowEnemy, _sprite: AnimatedSprite2D, delta: float) -> void:
	var to_player: Vector2 = player.global_position - enemy.global_position
	var cooldown: float = maxf(float(shot_cooldowns.get(enemy.get_instance_id(), 0.0)) - delta, 0.0)
	shot_cooldowns[enemy.get_instance_id()] = cooldown
	if enemy.kind == &"angel":
		# Angel hovers and shoots single bolts.
		if cooldown <= 0.0 and absf(to_player.x) <= 900.0 and absf(to_player.y) <= 420.0:
			_fire_enemy_projectile(enemy, &"angel", 1)
			shot_cooldowns[enemy.get_instance_id()] = 3.0
	elif enemy.kind == &"ophanim":
		# Ophanim rotates and bursts fire.
		enemy.rotation += delta * 1.2
		if cooldown <= 0.0 and absf(to_player.x) < 700.0 and absf(to_player.y) < 420.0:
			_fire_enemy_projectile(enemy, &"ophanim", 3)
			shot_cooldowns[enemy.get_instance_id()] = 2.7


func _check_projectile_hits(enemy: ToKnowEnemy, player_projectiles: Array[Node]) -> void:
	for projectile: Node in player_projectiles:
		if not is_instance_valid(projectile):
			continue
		var shot: Node2D = projectile as Node2D
		if shot.global_position.distance_to(enemy.global_position) <= 55.0:
			enemy.take_hit(1)
			shot.queue_free()
			break


func _check_enemy_projectile_collisions(enemy: ToKnowEnemy) -> void:
	if enemy.kind == &"angel":
		var enemy_shots: Array[Node] = get_tree().get_nodes_in_group("enemy_projectiles")
		for enemy_shot_node: Node in enemy_shots:
			if not is_instance_valid(enemy_shot_node):
				continue
			var enemy_shot: Node2D = enemy_shot_node as Node2D
			for player_shot_node: Node in get_tree().get_nodes_in_group("player_attacks"):
				if not is_instance_valid(player_shot_node):
					continue
				var player_shot: Node2D = player_shot_node as Node2D
				if player_shot != player.hitbox and player_shot.global_position.distance_to(enemy_shot.global_position) <= 22.0:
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
		_camera_shake(6.0, 0.18)


func _on_enemy_area_entered(area: Area2D, enemy: Area2D) -> void:
	if area.is_in_group("player_attacks") or area.name == "AttackHitbox":
		if enemy is ToKnowEnemy:
			(enemy as ToKnowEnemy).take_hit(1)


func _on_enemy_body_entered(body: Node2D, _enemy: Area2D) -> void:
	if body == player:
		player.take_damage_story(1)


func register_enemy_defeat(kind: StringName) -> void:
	if hud != null:
		hud.show_status("%s defeated" % String(kind).capitalize())


## ---- gates & ladders ------------------------------------------------------------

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
	# Ladders aligned with shelf edges; each reaches down to the lower gallery.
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
		# Direct climb to the upper gallery every 3rd bay.
		if bay_index % 3 == 0:
			_add_ladder(bay_left + 710.0, UPPER_ROUTE_Y + 35.0, 210.0)
	# Final approach ladders to the exit.
	_add_ladder(LEVEL_LENGTH - 1080.0, LOWER_ROUTE_Y, LOWER_ROUTE_Y - MIDDLE_ROUTE_Y)
	_add_ladder(LEVEL_LENGTH - 650.0, MIDDLE_ROUTE_Y, MIDDLE_ROUTE_Y - UPPER_ROUTE_Y)
	_add_ladder(LEVEL_LENGTH - 350.0, UPPER_ROUTE_Y, absf(UPPER_ROUTE_Y - 100.0))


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
	shape.size = Vector2(92.0, maxf(height, 1.0))
	collision.shape = shape
	zone.add_child(collision)
	world.add_child(zone)
	climb_zones.append(zone)


## ---- exit gate ------------------------------------------------------------------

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
	# Gate seal VFX over the exit.
	var seal_frames: SpriteFrames = SpriteFrames.new()
	seal_frames.add_animation("seal")
	seal_frames.set_animation_speed("seal", 12.0)
	seal_frames.set_animation_loop("seal", true)
	for index: int in 8:
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = GATE_SEAL_STRIP
		frame.region = Rect2(float(index) * 64.0, 0.0, 64.0, 64.0)
		seal_frames.add_frame("seal", frame)
	var seal: AnimatedSprite2D = AnimatedSprite2D.new()
	seal.sprite_frames = seal_frames
	seal.animation = "seal"
	seal.play()
	seal.position = Vector2(LEVEL_LENGTH - 90.0, 180.0)
	seal.scale = Vector2(1.8, 1.8)
	seal.z_index = 5
	world.add_child(seal)
	var label: Label = Label.new()
	label.text = "THE SPHINX • STAGE 1 / 4"
	label.position = Vector2(-150.0, -195.0)
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.38))
	gate.add_child(label)


func _show_game_over() -> void:
	if _game_over_showing:
		return
	_game_over_showing = true
	var buttons: Array[Dictionary] = [
		{"label": "RETRY LEVEL", "callable": Callable(self, "_on_retry_level")},
		{"label": "RETURN TO TEMPLE", "callable": Callable(self, "_on_return_to_temple")},
	]
	_show_end_screen("GAME OVER", Color(0.10, 0.02, 0.02), Color(0.97, 0.40, 0.40), buttons)


func _show_end_screen(title_text: String, bg: Color, title_color: Color, buttons: Array[Dictionary]) -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 12
	add_child(layer)
	# Full-screen backdrop that dims the level behind.
	var backdrop: ColorRect = ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.0, 0.0, 0.0, 0.75)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(backdrop)
	# Center everything on the viewport so it reads as a real end screen,
	# not a small floating box.
	var vp: Rect2 = get_viewport_rect()
	var cx: float = vp.size.x * 0.5
	var cy: float = vp.size.y * 0.5
	var panel: ColorRect = ColorRect.new()
	panel.position = Vector2(cx - 260, cy - 190)
	panel.size = Vector2(520, 380)
	panel.color = bg
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = bg
	style.set_corner_radius_all(12)
	style.set_border_width_all(2)
	style.border_color = title_color
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var title: Label = Label.new()
	title.text = title_text
	title.position = Vector2(cx - 130, cy - 120)
	title.z_index = 1
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", title_color)
	layer.add_child(title)
	var summary: Label = Label.new()
	summary.text = "Ankhs collected: %d   |   Damage taken: %d" % [ankhs_collected, total_damage_taken]
	summary.position = Vector2(cx - 130, cy - 50)
	summary.z_index = 1
	summary.add_theme_font_size_override("font_size", 20)
	summary.add_theme_color_override("font_color", Color(0.90, 0.90, 0.90))
	layer.add_child(summary)
	var y: float = cy + 10.0
	for btn in buttons:
		var button: Button = Button.new()
		button.text = btn["label"]
		button.position = Vector2(cx - 80, y)
		button.size = Vector2(160, 44)
		button.z_index = 1
		button.add_theme_font_size_override("font_size", 18)
		button.pressed.connect(btn["callable"])
		layer.add_child(button)
		y += 54.0


func _finish_level() -> void:
	if level_finished:
		return
	level_finished = true
	player.velocity = Vector2.ZERO
	var buttons: Array[Dictionary] = [
		{"label": "RETURN TO TEMPLE", "callable": Callable(self, "_on_return_to_temple")},
	]
	_show_end_screen("MYSTERY SOLVED", Color(0.02, 0.015, 0.04), Color(0.97, 0.84, 0.38), buttons)


func _on_retry_level() -> void:
	get_tree().reload_current_scene()


func _on_return_to_temple() -> void:
	StoryMode.return_to_level_select = true
	get_tree().change_scene_to_file("res://scenes/levels/story_mode.tscn")


## ---- HUD & header ---------------------------------------------------------------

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


## ---- helpers --------------------------------------------------------------------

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
	var best: float = LOWER_ROUTE_Y
	var best_dist: float = 9999.0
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
		var d: float = absf(surface_y - LOWER_ROUTE_Y)
		if d < best_dist:
			best_dist = d
			best = surface_y
	return best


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


func _add_prop(texture: Texture2D, at: Vector2, size: Vector2, depth: int) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = texture
	sprite.position = at
	sprite.scale = size
	sprite.z_index = depth
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world.add_child(sprite)
	return sprite
