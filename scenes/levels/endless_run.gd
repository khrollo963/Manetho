extends Node2D

## Endless run. Manetho sprints to the right forever while procedural terrain
## streams in ahead of him and is cleared behind.
##
## The fairness rules the generator obeys:
##   * every gap is sized from his actual jump arc AT THE CURRENT SPEED, so it is
##     always clearable, and double jump is a safety net rather than a requirement
##   * the floor only ever changes height across a gap, where he is already airborne
##   * without a gap the floor can only step DOWN, so he never runs into a wall
##   * obstacles are non-solid (see RunnerHazard), so clipping one costs health
##     instead of pinning him while the camera carries on without him.


const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/enemy.tscn")
const WIZARD_SCENE: PackedScene = preload("res://scenes/enemies/wizard.tscn")
const ANKH_SCENE: PackedScene = preload("res://scenes/pickups/ankh.tscn")
const GEM_SCENE: PackedScene = preload("res://scenes/pickups/gem.tscn")
const LETTER_SCENE: PackedScene = preload("res://scenes/pickups/letter.tscn")
const BEETLE_SCENE: PackedScene = preload("res://scenes/pickups/beetle.tscn")
const VASE_SCENE: PackedScene = preload("res://scenes/levels/vase.tscn")

# Types are read straight from the script files rather than through their global
# class names, so this level always agrees with the scripts it drives.
const MummyScript := preload("res://scenes/enemies/enemy.gd")
const WizardScript := preload("res://scenes/enemies/wizard.gd")
const AnkhScript := preload("res://scenes/pickups/ankh.gd")
const GemScript := preload("res://scenes/pickups/gem.gd")
const LetterScript := preload("res://scenes/pickups/letter.gd")
const BeetleScript := preload("res://scenes/pickups/beetle.gd")
const VaseScript := preload("res://scenes/levels/vase.gd")
const HudScript := preload("res://scenes/levels/hud.gd")

# --- world geometry ---
const GROUND_Y := 520.0
const MIN_GROUND_Y := 320.0
const MAX_GROUND_Y := 640.0
const PLATFORM_DEPTH := 360.0
const PLATFORM_LIP := 10.0
const FALL_DEATH_Y := 960.0

# --- pacing ---
const START_SPEED := 250.0
const MAX_SPEED := 540.0
const RAMP_DISTANCE := 16000.0

# --- streaming ---
const LOOKAHEAD := 2400.0
const KEEP_BEHIND := 1200.0
const CULL_MARGIN := 700.0
## Columns and obelisks stand behind the track, not on it.
const SCENERY_DEPTH := -3

# --- chunk layout ---
const RUN_MIN := 360.0
const RUN_MAX := 560.0

## How the runner arrives on a platform. This decides how much of the near end is
## unusable, because he either runs onto it, falls onto it, or flies onto it.
enum Entry {
	SEAMLESS,
	STEP_DOWN,
	PIT,
}

## Nothing that must be jumped or slid under goes in the stretch he touches down
## in. A hazard there is an unavoidable hit rather than a fair one, and how long
## that stretch is depends on how he arrives.
const LANDING_MARGIN_SEAMLESS := 140.0
const LANDING_MARGIN_DROP := 330.0

## Breathing room before the lip, so a feature is never the last thing in front of
## a pit.
const EXIT_MARGIN := 130.0

## A slide bar needs far more room than a block. He can never clear one by jumping
## - his 112px apex does not reach the bar's underside - so a bar inside his arc is
## a guaranteed hit. Bars therefore only go where he is grounded and running, with
## room either side of them, because sliding and then immediately having to jump a
## pit is not a fair ask either.
const BAR_ENTRY_MARGIN := 175.0
const BAR_EXIT_MARGIN := 175.0
const BAR_MIN_PLATFORM := 380.0
const BAR_SLACK := 12.0

const MUMMY_MARGIN := 30.0
const ANKH_MIN_HEIGHT := 150.0
const ANKH_MAX_HEIGHT := 215.0
const ANKH_GAP_HEIGHT := 130.0

# --- jewellery ---------------------------------------------------------------
## Both float high enough that the runner has to jump for them, and clear of a
## slide bar's 160px ceiling so chasing one can never push him into a bar.
const GEM_MIN_HEIGHT := 190.0
const GEM_MAX_HEIGHT := 240.0
const BLUE_GEM_CHANCE := 0.07
const RED_GEM_CHANCE := 0.02
const VIOLET_GEM_CHANCE := 0.12

## Mummies and wizards leave a cartouche behind now and then. AMUN needs all four
## letters, and a run is short, so duplicates are deliberately allowed through.
const LETTER_MIN_HEIGHT := 190.0
const LETTER_MAX_HEIGHT := 240.0
const LETTER_IN_GAP_CHANCE := 0.22

## The scarab is the rarest thing in the run after the ruby. Instant kills are
## worth far more than points, so it has to be a genuine find.
const BEETLE_CHANCE := 0.03
const BEETLE_MIN_HEIGHT := 190.0
const BEETLE_MAX_HEIGHT := 240.0

## A common but non-guaranteed reward on clear, seamless platforms.
const VASE_CHANCE := 1.0

## Wizards fly, so they are never something he can run into - they are the reward
## he has to earn, and by far the most reliable source of a powerup. Their lower
## flight band gives a clear shot window without requiring a perfect swoop.
## Later wizards use a mid-level flight band. The first encounter intentionally
## flies lower so its silhouette stays comfortably in-frame and easier to aim at.
const WIZARD_MIN_HEIGHT := 118.0
const WIZARD_MAX_HEIGHT := 140.0
const FIRST_WIZARD_MIN_HEIGHT := 82.0
const FIRST_WIZARD_MAX_HEIGHT := 96.0
const WIZARD_CHANCE_MIN := 1.0
const WIZARD_CHANCE_MAX := 1.0
const WIZARD_MIN_DISTANCE := 700.0
const WIZARD_SPACING_MIN := 850.0
const MUMMY_SPAWN_INTERVAL := 1250.0
const MUMMY_MIN_SEPARATION := 300.0
const BAR_MUMMY_CLEARANCE := 190.0

const GAP_MIN_FACTOR := 0.28
const GAP_MAX_FACTOR := 0.55
## Occasional floating ledges are chosen as deliberate routes, not sprinkled on
## almost every chunk. Their height is within a normal jump's reachable arc.
const AIR_RUNE_PLATFORM_CHANCE := 0.08
const AIR_PLATFORM_MIN_HEIGHT := 64.0
const AIR_PLATFORM_MAX_HEIGHT := 92.0
const PLATFORM_CHUNK_COOLDOWN := 3
const PLATFORM_RUNWAY_MARGIN := 72.0
const SOLID_MAZE_CHANCE := 0.12
const SOLID_MAZE_REST_CHUNKS := 5
const MAZE_LEDGE_MIN_WIDTH := 72.0
const MAZE_LEDGE_MAX_WIDTH := 96.0
const PLATFORM_ROUTE_CHANCE := 0.20
const PLATFORM_ROUTE_MIN_GAP_FACTOR := 3.20
const PLATFORM_ROUTE_MAX_GAP_FACTOR := 3.60
const STEPPING_STONE_HEIGHT_MIN := 28.0
const STEPPING_STONE_HEIGHT_MAX := 38.0
const STEPPING_STONE_BLOCK_WIDTH := 64.0
const STEPPING_STONE_BLOCK_MIN := 2
const STEPPING_STONE_BLOCK_MAX := 4
const GAP_APPROACH := 60.0
const CLIMB_MARGIN := 0.6
const GAP_DROP_MAX := 90.0

# --- background ---
const BACKGROUND_WIDTH := 768.0

# --- palette -----------------------------------------------------------------
## Straight out of the tomb the sprites came from: sandstone under a lapis night
## sky, gold leaf on every edge, and the red of painted warnings.
const SKY_TOP := Color(0.043, 0.063, 0.259)
const SKY_MID := Color(0.235, 0.145, 0.333)
const SKY_LOW := Color(0.878, 0.573, 0.239)

const SAND_LIGHT := Color(0.851, 0.706, 0.494)
const SAND := Color(0.702, 0.557, 0.365)
const SAND_DARK := Color(0.376, 0.267, 0.157)
const SAND_SHADOW := Color(0.196, 0.133, 0.086)
const STONE := Color(0.376, 0.267, 0.157)
const STONE_LIP := Color(0.945, 0.812, 0.451)
const GOLD := Color(0.949, 0.776, 0.290)
const LAPIS := Color(0.098, 0.137, 0.376)
const PAINTED_RED := Color(0.639, 0.208, 0.145)
const HAZARD_COLOUR := Color(0.784, 0.243, 0.161)

# --- the tomb sheet ----------------------------------------------------------
const TILESET: Texture2D = preload("res://sprites/platforms/tileset_tomb.png")

## The sandstone wall repeats exactly every 64px; this is measured off the sheet,
## not eyeballed, so the tiling is seamless.
const SANDSTONE_TILE := Rect2i(0, 0, 64, 64)
const DARK_TILE := Rect2i(96, 62, 32, 32)

## Props lifted straight out of the same sheet. The endless run is dressed with
## them so the track reads as a real tomb corridor rather than abstract blocks.
const PROP_COLUMN := Rect2(312, 68, 50, 156)
const PROP_BROKEN_COLUMN := Rect2(292, 162, 26, 62)
const PROP_OBELISK := Rect2(230, 146, 27, 78)
const PROP_LADDER := Rect2(192, 135, 37, 91)
const PROP_URN := Rect2(167, 112, 17, 48)
const PROP_BRAZIER := Rect2(136, 171, 16, 21)
const PROP_REEDS := Rect2(192, 222, 28, 34)
const PROP_EYE := Rect2(221, 222, 34, 32)
const PROP_HORUS_TILE := Rect2(224, 224, 32, 32)
const PROP_PURPLE_RHOMBUS := Rect2(160, 224, 32, 32)
const PROP_SCARAB := Rect2(125, 65, 34, 33)
const PROP_BANNER := Rect2(256, 63, 34, 66)
const PROP_RELIEF := Rect2(290, 31, 66, 31)
const PROP_RELIEF_LOW := Rect2(258, 128, 32, 61)
const PROP_SAND_ROCK := Rect2(258, 224, 60, 32)
const PROP_ARC := Rect2(100, 192, 42, 33)

var rng := RandomNumberGenerator.new()
var player: Player
var hud: HudScript
var terrain: Node2D
var actors: Node2D
## Columns, obelisks and banners that stand behind the track.
var scenery: Node2D
## Tile regions already lifted out of the sheet, so each is only cut once.
var _tiles: Dictionary = {}

var next_x := 0.0
var floor_y := GROUND_Y
var start_x := 0.0
var distance := 0.0
var generated_distance: float = 0.0
var finished := false
## How the platform still to be built will be arrived on, so its near end can be
## kept clear. The runway is flat, so the first one is a seamless entry.
var next_entry := Entry.SEAMLESS
var chunks_until_air_platform: int = 0
var course_pending: bool = false
var solid_maze_cooldown: int = 0
var last_mummy_spawn_x: float = -INF
var next_mummy_spawn_x: float = INF
var first_mummy_spawned: bool = false
var last_wizard_spawn_x: float = -INF
var air_platform_on_chunk: bool = false
var active_platform_x: float = -1.0
var active_platform_width: float = 0.0


func _ready() -> void:
	rng.randomize()
	player = $Player
	hud = $HUD
	terrain = $Terrain
	actors = $Actors

	var back := hud.get_node_or_null("BackButton")
	if back is Button:
		(back as Button).pressed.connect(_on_back_pressed)

	player.died.connect(_on_player_died)

	start_x = player.global_position.x
	distance = 0.0
	floor_y = GROUND_Y

	scenery = Node2D.new()
	scenery.z_index = SCENERY_DEPTH
	add_child(scenery)

	# A guaranteed flat runway first, so he can never start perched on the lip of a
	# pit or inside a hazard. Generation picks up from the far end of it.
	_add_platform(start_x - 400.0, 1200.0, GROUND_Y)
	next_x = start_x + 800.0
	last_mummy_spawn_x = start_x - 1000.0
	next_mummy_spawn_x = start_x + 850.0
	last_wizard_spawn_x = start_x - 1000.0
	first_mummy_spawned = false

	_build_background()
	_generate()

	# Mobile controls — Endless Mode: Duck + Jump + Melee + Attack
	var mc: MobileControls = MobileControls.new()
	mc.show_dpad = false
	mc.show_jump = true
	mc.show_shoot = true
	mc.show_melee = true
	mc.show_duck = true
	add_child(mc)


func _process(_delta: float) -> void:
	if finished:
		return

	distance = maxf(distance, player.global_position.x - start_x)
	player.set_run_speed(current_speed())
	hud.set_distance(distance)

	_generate()
	_cull()

	if player.global_position.y > FALL_DEATH_Y:
		player.kill()


# --- pacing ------------------------------------------------------------------

## 0 at the start, 1 once the ramp is done. Everything else keys off this.
func difficulty() -> float:
	return clampf(distance / RAMP_DISTANCE, 0.0, 1.0)


func current_speed() -> float:
	return lerpf(START_SPEED, MAX_SPEED, difficulty())


func _on_player_died() -> void:
	finished = true


func _on_back_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")


# --- streaming ---------------------------------------------------------------

func _generate() -> void:
	while next_x < player.global_position.x + LOOKAHEAD:
		_emit_chunk()


func _emit_chunk() -> void:
	var d := difficulty()
	var run_length := rng.randf_range(RUN_MIN, RUN_MAX)
	var top := floor_y
	air_platform_on_chunk = false
	var start := next_x
	generated_distance = start - start_x
	var entry := next_entry

	var slab := _add_platform(start, run_length, top)
	_decorate(slab, start, run_length, top, d, entry)

	next_x = start + run_length

	# Work out how the NEXT platform will be arrived on, before it gets built.
	if rng.randf() < lerpf(0.18, 0.46, d):
		_open_gap(top)
		next_entry = Entry.PIT
	elif rng.randf() < 0.34:
		# No gap, so the floor may only step DOWN. Stepping up here would put a
		# wall in the runner's path, and he cannot stop to deal with it.
		floor_y = clampf(floor_y + rng.randf_range(0.0, GAP_DROP_MAX), MIN_GROUND_Y, MAX_GROUND_Y)
		next_entry = Entry.STEP_DOWN
	else:
		next_entry = Entry.SEAMLESS


## Cuts a pit in front of the runner and lets the floor change height on the far
## side. The width is a fraction of how far one jump actually carries at the
## current speed, and the ledge height is worked out from the same arc, measured
## at the moment he arrives at the far lip. Checking only the apex is not enough:
## a wide gap eats the climb before he gets there, and he would smack into the
## side of the ledge and fall in.
func _open_gap(top: float) -> void:
	var speed: float = current_speed()
	var reach: float = speed * Player.AIR_TIME
	var gap_start: float = next_x
	var wants_course: bool = rng.randf() < PLATFORM_ROUTE_CHANCE
	var platform_route: bool = course_pending or wants_course
	if not course_pending and platform_route:
		course_pending = true
	var gap_factor: float = rng.randf_range(GAP_MIN_FACTOR, GAP_MAX_FACTOR)
	if platform_route:
		# Keep multi-ledge courses finite: require a true pit, but leave room for a jump to the far bank.
		gap_factor = rng.randf_range(PLATFORM_ROUTE_MIN_GAP_FACTOR, PLATFORM_ROUTE_MAX_GAP_FACTOR)
	var gap: float = gap_factor * reach
	next_x += gap

	var t_edge: float = (GAP_APPROACH + gap) / speed
	var climb: float = Player.jump_height(t_edge) * CLIMB_MARGIN
	var rise_max: float = maxf(climb, 0.0)
	var rise: float = rng.randf_range(-rise_max, GAP_DROP_MAX)
	floor_y = clampf(floor_y + rise, MIN_GROUND_Y, MAX_GROUND_Y)

	if platform_route:
		_add_platform_route(gap_start, gap, top, floor_y, reach)
		course_pending = false
		chunks_until_air_platform = rng.randi_range(PLATFORM_CHUNK_COOLDOWN, PLATFORM_CHUNK_COOLDOWN + 2)

	# A third of pits can also offer a collectible along the jump route.
	if rng.randf() < 0.33:
		_add_ankh(next_x - gap * 0.5, top - ANKH_GAP_HEIGHT)


func _cull() -> void:
	var cutoff := player.global_position.x - KEEP_BEHIND - CULL_MARGIN
	for node in terrain.get_children():
		var body := node as Node2D
		if body != null and body.global_position.x < cutoff:
			body.queue_free()
	for node in scenery.get_children():
		var prop := node as Node2D
		if prop != null and prop.global_position.x < cutoff:
			prop.queue_free()


# --- chunk decoration --------------------------------------------------------

## Places at most one ground feature per platform, always clear of the stretch he
## touches down in, plus an independent roll for wizards - they fly overhead, so
## one can share a platform with a ground feature without cramping the route, and
## more of them means more powerups.
func _decorate(slab: StaticBody2D, start: float, width: float, top: float, d: float, entry: int) -> void:
	var end := start + width
	_dress_the_platform(slab, start, width, top)
	if solid_maze_cooldown > 0:
		solid_maze_cooldown -= 1
	elif not air_platform_on_chunk and rng.randf() < SOLID_MAZE_CHANCE:
		_add_solid_maze(start + 90.0, width - 180.0, top)
		solid_maze_cooldown = SOLID_MAZE_REST_CHUNKS

	# Guarantee the opening wizard, then use steady independent spacing thereafter.
	# Wizard encounters are not tied to the mummy schedule.
	var eligible_wizard_platform: bool = not air_platform_on_chunk and entry != Entry.PIT and width >= BAR_MIN_PLATFORM
	var first_wizard_due: bool = last_wizard_spawn_x < start_x and generated_distance >= WIZARD_MIN_DISTANCE
	var wizard_spacing_ready: bool = end - last_wizard_spawn_x >= WIZARD_SPACING_MIN
	var wizard_roll_succeeds: bool = first_wizard_due or rng.randf() < lerpf(WIZARD_CHANCE_MIN, WIZARD_CHANCE_MAX, d)
	if eligible_wizard_platform and generated_distance >= WIZARD_MIN_DISTANCE and wizard_spacing_ready and wizard_roll_succeeds:
		var wizard_x: float = rng.randf_range(end - 120.0, end - 60.0)
		var initial_wizard: bool = last_wizard_spawn_x < start_x
		var height_low: float = FIRST_WIZARD_MIN_HEIGHT if initial_wizard else WIZARD_MIN_HEIGHT
		var height_high: float = FIRST_WIZARD_MAX_HEIGHT if initial_wizard else WIZARD_MAX_HEIGHT
		_add_wizard(wizard_x, top, height_low, height_high)
		last_wizard_spawn_x = wizard_x

	_try_drop_gem(start, end, top)
	_try_drop_letter(start, end, top)
	_try_drop_beetle(start, end, top)

	if entry == Entry.PIT:
		# He is airborne for the whole of this platform and only touches down
		# somewhere inside it, so anything on the ground here is undodgeable. This
		# platform pays out instead of threatening.
		if rng.randf() < 0.30:
			_add_ankh(rng.randf_range(start + 80.0, end - 80.0), top - rng.randf_range(ANKH_MIN_HEIGHT, ANKH_MAX_HEIGHT))
		return

	# After a step down he is falling and lands inside this stretch, so the
	# unusable near end is far longer than when he simply runs on.
	var low := start + (LANDING_MARGIN_DROP if entry == Entry.STEP_DOWN else LANDING_MARGIN_SEAMLESS)
	var high := end - EXIT_MARGIN
	if air_platform_on_chunk:
		# Clear the platform projection and a small approach/run-off buffer.
		low = maxf(low, active_platform_x + active_platform_width * 0.5 + 42.0)
		high = minf(high, active_platform_x - active_platform_width * 0.5 - 42.0)
	if high <= low:
		return

	# A bar only goes where he is grounded and running, with room either side.
	var bar_fits := entry == Entry.SEAMLESS and width >= BAR_MIN_PLATFORM

	var roll := rng.randf()
	var bar_x: float = -INF
	var bar_clear_low: float = -INF
	var bar_clear_high: float = INF
	var has_vase_slot := entry == Entry.SEAMLESS and width >= BAR_MIN_PLATFORM
	# Roll vase separately so its increased chance does not suppress enemy rolls.
	if has_vase_slot and roll < VASE_CHANCE:
		var vase_x: float = rng.randf_range(low, high)
		_try_place_vase(vase_x, top)
		bar_clear_low = vase_x - 65.0
		bar_clear_high = vase_x + 65.0
	roll = rng.randf()
	var obstacle := lerpf(0.14, 0.27, d)
	var bar := obstacle + (lerpf(0.12, 0.22, d) if bar_fits else 0.0)
	var mummy := bar + lerpf(0.34, 0.48, d)
	var ankh := mummy + 0.14

	var mummy_due: bool = end >= next_mummy_spawn_x and entry != Entry.PIT and not air_platform_on_chunk
	if mummy_due:
		var mummy_x: float = clampf(next_mummy_spawn_x, low, high)
		var clear_mummy_spot: float = _find_clear_mummy_x(mummy_x, low, high, bar_clear_low, bar_clear_high)
		if clear_mummy_spot < low:
			# The scheduled point conflicts with the slide bar: use a clear point
			# outside its envelope, or defer until a later eligible platform.
			clear_mummy_spot = _find_clear_mummy_x(high, low, high, bar_clear_low, bar_clear_high)
		if clear_mummy_spot >= low and (not first_mummy_spawned or clear_mummy_spot - last_mummy_spawn_x >= MUMMY_MIN_SEPARATION):
			_add_mummy(clear_mummy_spot, top, low, high)
			last_mummy_spawn_x = clear_mummy_spot
			next_mummy_spawn_x = clear_mummy_spot + MUMMY_SPAWN_INTERVAL
			first_mummy_spawned = true
			return
	elif roll < obstacle:
		_add_obstacle(rng.randf_range(low, high), top)
	elif roll < bar:
		bar_x = rng.randf_range(start + BAR_ENTRY_MARGIN, end - BAR_EXIT_MARGIN)
		bar_clear_low = bar_x - 95.0 - BAR_MUMMY_CLEARANCE
		bar_clear_high = bar_x + 95.0 + BAR_MUMMY_CLEARANCE
		_add_low_bar(bar_x, top)
	elif roll < mummy:
		var mummy_x: float = rng.randf_range(low, high)
		var clear_mummy_spot: float = _find_clear_mummy_x(mummy_x, low, high, bar_clear_low, bar_clear_high)
		if clear_mummy_spot >= low and (not first_mummy_spawned or last_mummy_spawn_x <= start or clear_mummy_spot - last_mummy_spawn_x >= MUMMY_MIN_SEPARATION):
			_add_mummy(clear_mummy_spot, top, low, high)
			last_mummy_spawn_x = clear_mummy_spot
			next_mummy_spawn_x = clear_mummy_spot + MUMMY_SPAWN_INTERVAL
			first_mummy_spawned = true
	elif roll < ankh:
		_add_ankh(rng.randf_range(low, high), top - rng.randf_range(ANKH_MIN_HEIGHT, ANKH_MAX_HEIGHT))


# --- dressing the tomb -------------------------------------------------------

func _atlas(region: Rect2) -> AtlasTexture:
	var tex := AtlasTexture.new()
	tex.atlas = TILESET
	tex.region = region
	return tex


## A props' rect from the sheet, stood up so its base sits exactly on `base_at`.
func _prop_behind(region: Rect2, base_at: Vector2, flip: bool = false) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = _atlas(region)
	sprite.position = base_at
	sprite.offset = Vector2(0.0, -region.size.y * 0.5)
	sprite.flip_h = flip
	scenery.add_child(sprite)


## Icon tiles used as larger architectural accents, not tiny wall noise.
func _prop_icon(region: Rect2, base_at: Vector2, scale_factor: float = 1.7) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = _atlas(region)
	sprite.position = base_at
	sprite.offset = Vector2(0.0, -region.size.y * 0.5)
	sprite.scale = Vector2.ONE * scale_factor
	scenery.add_child(sprite)


## Same, but parented to the slab so it draws on top of the stone and is culled
## along with it.
func _prop_on(slab: StaticBody2D, region: Rect2, base_at: Vector2, flip: bool = false) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = _atlas(region)
	sprite.position = base_at - slab.position
	sprite.offset = Vector2(0.0, -region.size.y * 0.5)
	sprite.flip_h = flip
	slab.add_child(sprite)


## Tiled fill. TextureRect is the only node that repeats a texture for you, so it
## does the work here even though the rest of the level is drawn with Node2Ds.
func _add_tiled(parent: Node, region: Rect2i, rect: Rect2, depth: int) -> void:
	var node := TextureRect.new()
	node.texture = _tile_texture(region)
	node.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	node.stretch_mode = TextureRect.STRETCH_TILE
	node.position = rect.position
	node.size = rect.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.z_index = depth
	parent.add_child(node)


## Cuts one seamless tile out of the sheet and keeps it. Giving the tile its own
## texture is what makes the repeat clean - tiling straight off the atlas would
## repeat the entire sheet.
func _tile_texture(region: Rect2i) -> ImageTexture:
	if _tiles.has(region):
		return _tiles[region]
	var source := TILESET.get_image()
	var img := Image.create_empty(region.size.x, region.size.y, false, Image.FORMAT_RGBA8)
	img.blit_rect(source, region, Vector2i.ZERO)
	var tex := ImageTexture.create_from_image(img)
	_tiles[region] = tex
	return tex


func _add_band(parent: Node, width: float, y: float, height: float, colour: Color) -> void:
	var band := Polygon2D.new()
	band.polygon = _box(width, height)
	band.position.y = y
	band.color = colour
	parent.add_child(band)


## Hangs the tomb's fixtures off a platform: architecture standing behind it, and
## a few things left lying on the surface. All of it is decoration - none of it is
## solid and none of it can be run into.
func _dress_the_platform(slab: StaticBody2D, start: float, width: float, top: float) -> void:
	air_platform_on_chunk = false
	active_platform_x = -1.0
	active_platform_width = 0.0
	var margin := 46.0
	var span := maxf(width - margin * 2.0, 1.0)
	var platform_x: float = -1.0
	var platform_width: float = 0.0
	var platform_y: float = 0.0
	if rng.randf() < AIR_RUNE_PLATFORM_CHANCE:
		var block_count: int = rng.randi_range(STEPPING_STONE_BLOCK_MIN, STEPPING_STONE_BLOCK_MAX)
		platform_width = float(block_count) * STEPPING_STONE_BLOCK_WIDTH
		var ledge_min_x: float = start + PLATFORM_RUNWAY_MARGIN + platform_width * 0.5
		var ledge_max_x: float = start + width - PLATFORM_RUNWAY_MARGIN - platform_width * 0.5
		if ledge_max_x > ledge_min_x:
			platform_x = rng.randf_range(ledge_min_x, ledge_max_x)
			platform_y = top - rng.randf_range(AIR_PLATFORM_MIN_HEIGHT, AIR_PLATFORM_MAX_HEIGHT)
		else:
			platform_width = 0.0
		if platform_width > 0.0:
			var use_horus: bool = rng.randf() < 0.5
			_add_stepping_stone(platform_x, platform_y, platform_width, 34.0, use_horus)
			active_platform_x = platform_x
			active_platform_width = platform_width
			air_platform_on_chunk = true

	var platform_left: float = active_platform_x - active_platform_width * 0.5
	var platform_right: float = active_platform_x + active_platform_width * 0.5
	var surface_clear: bool = not air_platform_on_chunk
	if not surface_clear:
		var feature_x: float = rng.randf_range(start + margin, start + width - margin)
		surface_clear = feature_x < platform_left - 90.0 or feature_x > platform_right + 90.0
	if surface_clear and rng.randf() < 0.62:
		var at := Vector2(start + margin + rng.randf() * span, top + 6.0)
		match rng.randi_range(0, 4):
			0:
				_prop_behind(PROP_COLUMN, at)
			1:
				_prop_behind(PROP_OBELISK, at)
			2:
				_prop_behind(PROP_BROKEN_COLUMN, at)
			3:
				_prop_behind(PROP_LADDER, at)
			_:
				_prop_behind(PROP_RELIEF_LOW, at)

	# A banner and a scarab are pure colour, so they are cheap to sprinkle.
	if surface_clear and rng.randf() < 0.35:
		_prop_behind(PROP_BANNER, Vector2(start + margin + rng.randf() * span, top - 150.0))
	if surface_clear and rng.randf() < 0.30:
		_prop_behind(PROP_EYE, Vector2(start + margin + rng.randf() * span, top - 110.0))
	if surface_clear and rng.randf() < 0.22:
		_prop_behind(PROP_RELIEF, Vector2(start + margin + rng.randf() * span, top - 196.0))

	if surface_clear and rng.randf() < 0.55:
		var x := start + margin + rng.randf() * span
		match rng.randi_range(0, 3):
			0:
				_prop_on(slab, PROP_REEDS, Vector2(x, top))
			1:
				_prop_on(slab, PROP_URN, Vector2(x, top))
			2:
				_prop_on(slab, PROP_SAND_ROCK, Vector2(x, top))
			_:
				_prop_on(slab, PROP_BRAZIER, Vector2(x, top))


# --- jewellery ---------------------------------------------------------------

## Gems hang in the air, clear of the ground, so they never double up with a
## ground hazard. The ruby is deliberately almost never.
func _try_drop_gem(start: float, end: float, top: float) -> void:
	var roll := rng.randf()
	var kind := ""
	if roll < RED_GEM_CHANCE:
		kind = "red"
	elif roll < RED_GEM_CHANCE + BLUE_GEM_CHANCE:
		kind = "blue"
	elif roll < RED_GEM_CHANCE + BLUE_GEM_CHANCE + VIOLET_GEM_CHANCE:
		kind = "violet"
	if kind == "":
		return
	_add_gem(kind, rng.randf_range(start + 80.0, end - 80.0), top - rng.randf_range(GEM_MIN_HEIGHT, GEM_MAX_HEIGHT))


## Cartouches. Half of them hide inside a jump arc so that collecting the name is
## something you have to work the terrain for.
func _try_drop_letter(start: float, end: float, top: float) -> void:
	if rng.randf() >= LETTER_IN_GAP_CHANCE:
		return
	_add_letter(rng.randf_range(start + 80.0, end - 80.0), top - rng.randf_range(LETTER_MIN_HEIGHT, LETTER_MAX_HEIGHT))


func _add_gem(kind: String, x: float, y: float) -> void:
	var gem: GemScript = GEM_SCENE.instantiate()
	gem.kind = kind
	gem.position = Vector2(x, y)
	actors.add_child(gem)


func _add_letter(x: float, y: float) -> void:
	var letter: LetterScript = LETTER_SCENE.instantiate()
	letter.letter = LetterScript.LETTERS[rng.randi() % LetterScript.LETTERS.size()]
	letter.position = Vector2(x, y)
	actors.add_child(letter)


## The scarab, the rarest find in the run.
func _try_drop_beetle(start: float, end: float, top: float) -> void:
	if rng.randf() >= BEETLE_CHANCE:
		return
	var beetle: BeetleScript = BEETLE_SCENE.instantiate()
	beetle.position = Vector2(
		rng.randf_range(start + 80.0, end - 80.0),
		top - rng.randf_range(BEETLE_MIN_HEIGHT, BEETLE_MAX_HEIGHT))
	actors.add_child(beetle)


## An Anubis vase, standing on the slab. It lives in the terrain node so it is
## culled along with the platform it belongs to.
func _try_place_vase(x: float, top: float) -> void:
	var vase: VaseScript = VASE_SCENE.instantiate()
	vase.position = Vector2(x, top)
	terrain.add_child(vase)


# --- geometry ----------------------------------------------------------------

## A pit route is an irregular, offset stepping path with optional branches.
## Landing centers are jump-reachable; each is visually distinct, not a symmetric row.
func _add_platform_route(gap_start: float, gap: float, near_floor: float, far_floor: float, reach: float) -> void:
	var step_count: int = clampi(ceili(gap / (reach * 0.78)), 3, 5)
	var previous_x: float = gap_start
	var previous_y: float = near_floor
	var previous_width: float = 0.0
	for i in step_count:
		var remaining: int = step_count - i
		var min_x: float = previous_x + previous_width * 0.5 + reach * 0.28
		var max_x: float = gap_start + gap - reach * 0.40 * float(remaining)
		if max_x < min_x:
			max_x = min_x
		var center_x: float = lerpf(min_x, max_x, 0.42 if i % 2 == 0 else 0.64)
		var width: float = rng.randf_range(MAZE_LEDGE_MIN_WIDTH, MAZE_LEDGE_MAX_WIDTH)
		var target_floor: float = lerpf(near_floor, far_floor, float(i + 1) / float(step_count + 1))
		var rise: float = rng.randf_range(-18.0, 26.0) if i % 2 == 0 else rng.randf_range(18.0, 48.0)
		var top_y: float = clampf(target_floor + rise, previous_y - 58.0, previous_y + 48.0)
		_add_stepping_stone(center_x, top_y, width, rng.randf_range(STEPPING_STONE_HEIGHT_MIN, STEPPING_STONE_HEIGHT_MAX), i % 2 == 0)
		# One optional spur per route, positioned ahead of the backbone rather than overlapping it.
		if i == 1 and step_count >= 4 and rng.randf() < 0.35:
			var branch_x: float = center_x + reach * 0.32
			var branch_y: float = top_y + rng.randf_range(-34.0, 30.0)
			_add_stepping_stone(branch_x, branch_y, 72.0, 30.0, false)
		previous_x = center_x
		previous_y = top_y
		previous_width = width
	chunks_until_air_platform = rng.randi_range(PLATFORM_CHUNK_COOLDOWN, PLATFORM_CHUNK_COOLDOWN + 2)


## Add a small maze of reachable rune ledges over an ordinary solid floor slab.
## The floor remains continuous and collidable underneath every platform.
func _add_solid_maze(start: float, usable_width: float, floor_top: float) -> void:
	var reach: float = current_speed() * Player.AIR_TIME
	var count: int = clampi(ceili(usable_width / (reach * 1.15)), 2, 3)
	var step: float = usable_width / float(count + 1)
	for i in count:
		var center_x: float = start + step * float(i + 1) + (step * 0.18 if i % 2 == 0 else -step * 0.18)
		var height: float = 70.0 if i % 2 == 0 else 112.0
		var top_y: float = floor_top - height
		var width: float = 72.0
		_add_stepping_stone(center_x, top_y, width, 30.0, i % 2 == 0)
		# Keep solid-floor mazes as a clean backbone; side spurs are pit-course-only.


## Conservative horizontal distance allowed per jump; ample margin for timing and
## the fixed runner's collision width.
func _safe_jump_span(reach: float, rise: float) -> float:
	return maxf(120.0, reach * 0.68 - maxf(rise, 0.0) * 0.55)


func _add_stepping_stone(center_x: float, top_y: float, width: float, height: float, use_horus: bool) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.add_to_group("platform_route")
	body.collision_layer = 1
	body.collision_mask = 1
	body.position = Vector2(center_x, top_y + height * 0.5)
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(width, height)
	shape.shape = rect
	shape.one_way_collision = true
	shape.one_way_collision_margin = 10.0
	body.add_child(shape)
	_add_tiled(body, SANDSTONE_TILE, Rect2(-width * 0.5, -height * 0.5, width, height), -2)
	# Tile-scale rune blocks cover the full slab and alternate Horus / rhombus;
	# collision uses the full 2-4 block width above, not the art sprite alone.
	var block_count: int = roundi(width / STEPPING_STONE_BLOCK_WIDTH)
	for i in block_count:
		var rune: Sprite2D = Sprite2D.new()
		rune.texture = _atlas(PROP_HORUS_TILE if use_horus else PROP_PURPLE_RHOMBUS)
		rune.position = Vector2(-width * 0.5 + (float(i) + 0.5) * STEPPING_STONE_BLOCK_WIDTH, -height * 0.5 - 16.0)
		rune.scale = Vector2.ONE * 1.5
		rune.z_index = 1
		body.add_child(rune)
	var lip: Polygon2D = Polygon2D.new()
	lip.polygon = _box(width + 8.0, 8.0)
	lip.position.y = -height * 0.5
	lip.color = STONE_LIP
	body.add_child(lip)
	terrain.add_child(body)


func _add_platform(left_x: float, width: float, top_y: float) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = Vector2(left_x + width * 0.5, top_y + PLATFORM_DEPTH * 0.5)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width, PLATFORM_DEPTH)
	shape.shape = rect
	body.add_child(shape)

	# The tomb's own sandstone wall, tiled to fill the slab.
	_add_tiled(body, SANDSTONE_TILE, Rect2(-width * 0.5, -PLATFORM_DEPTH * 0.5, width, PLATFORM_DEPTH), -2)

	# Painted bands: real tomb walls run lapis and red stripes under a gold rim,
	# and it is what stops a long sandstone rectangle reading as raw wallpaper.
	_add_band(body, width, -PLATFORM_DEPTH * 0.5 + PLATFORM_LIP + 6.0, 6.0, PAINTED_RED)
	_add_band(body, width, -PLATFORM_DEPTH * 0.5 + PLATFORM_LIP + 12.0, 4.0, LAPIS)

	var lip := Polygon2D.new()
	lip.polygon = _box(width, PLATFORM_LIP)
	lip.position.y = -PLATFORM_DEPTH * 0.5 + PLATFORM_LIP * 0.5
	lip.color = STONE_LIP
	body.add_child(lip)

	terrain.add_child(body)
	return body


## Narrow ground stones: short enough to hop cleanly and thin enough that the
## approach/recovery window is forgiving even at higher run speeds.
func _add_obstacle(x: float, ground_top: float) -> void:
	var size := Vector2(rng.randf_range(24.0, 34.0), rng.randf_range(42.0, 62.0))
	_spawn_hazard(Vector2(x, ground_top - size.y * 0.5), size)


## An overhang. The gap underneath is only just taller than a slide, so the only
## way past it is to slide.
func _add_low_bar(x: float, ground_top: float) -> void:
	var clearance := Player.SLIDE_HEIGHT + BAR_SLACK
	var height := 90.0
	var size := Vector2(rng.randf_range(80.0, 130.0), height)
	_spawn_hazard(Vector2(x, ground_top - clearance - height * 0.5), size)


func _spawn_hazard(at: Vector2, size: Vector2) -> void:
	var hazard := RunnerHazard.new()
	hazard.hazard_size = size
	hazard.hazard_colour = HAZARD_COLOUR
	hazard.position = at
	terrain.add_child(hazard)


# --- actors ------------------------------------------------------------------

func _find_clear_mummy_x(candidate_x: float, low: float, high: float, blocked_low: float, blocked_high: float) -> float:
	if not is_inf(blocked_low) and not is_inf(blocked_high) and candidate_x >= blocked_low and candidate_x <= blocked_high:
		var left_candidate: float = blocked_low - MUMMY_MARGIN
		var right_candidate: float = blocked_high + MUMMY_MARGIN
		var left_valid: bool = left_candidate >= low
		var right_valid: bool = right_candidate <= high
		if left_valid and right_valid:
			return left_candidate if absf(candidate_x - left_candidate) <= absf(candidate_x - right_candidate) else right_candidate
		if left_valid:
			return left_candidate
		if right_valid:
			return right_candidate
		return -INF
	return candidate_x


func _add_mummy(x: float, ground_top: float, left: float, right: float) -> void:
	var mummy: MummyScript = ENEMY_SCENE.instantiate()
	mummy.position = Vector2(x, ground_top)
	mummy.patrol_left = left + MUMMY_MARGIN
	mummy.patrol_right = right - MUMMY_MARGIN
	actors.add_child(mummy)


func _add_wizard(x: float, ground_top: float, height_min: float = WIZARD_MIN_HEIGHT, height_max: float = WIZARD_MAX_HEIGHT) -> void:
	var wizard: WizardScript = WIZARD_SCENE.instantiate()
	var is_first_wizard: bool = is_inf(last_wizard_spawn_x) or last_wizard_spawn_x < start_x
	var safe_height_min: float = FIRST_WIZARD_MIN_HEIGHT if is_first_wizard else maxf(height_min, WIZARD_MIN_HEIGHT)
	var safe_height_max: float = FIRST_WIZARD_MAX_HEIGHT if is_first_wizard else minf(maxf(height_max, safe_height_min + 12.0), WIZARD_MAX_HEIGHT)
	wizard.position = Vector2(x, ground_top - rng.randf_range(safe_height_min, safe_height_max))
	wizard.ground_y = ground_top
	actors.add_child(wizard)


func _add_ankh(x: float, y: float) -> void:
	var ankh: AnkhScript = ANKH_SCENE.instantiate()
	ankh.position = Vector2(x, y)
	actors.add_child(ankh)


# --- background --------------------------------------------------------------

func _build_background() -> void:
	_add_sun()
	# Three receding silhouettes: the far pyramids, a nearer ridge of them, and
	# finally the dunes that meet the track. All three are painted in the tomb's
	# own sandstone-under-lapis range rather than generic night blues.
	_add_pyramids(Vector2(0.05, 0.02), Color(0.145, 0.121, 0.278), 572.0, 306.0, 3.0, -15)
	_add_pyramids(Vector2(0.16, 0.04), Color(0.243, 0.161, 0.247), 614.0, 232.0, 4.0, -13)
	_add_parallax_layer(Vector2(0.34, 0.06), Color(0.298, 0.196, 0.180), 646.0, 54.0, 2.0, -11)
	_add_parallax_layer(Vector2(0.52, 0.08), Color(0.180, 0.118, 0.098), 690.0, 40.0, 3.0, -10)


## The sun disc, hanging above the horizon. It goes in the Background CanvasLayer
## rather than a parallax layer: a parallax layer repeats every repeat_size screen
## pixels, which drew a whole row of suns, and it also needed to sit above the
## ground line rather than at it.
func _add_sun() -> void:
	var host: Node = get_node_or_null("Background")
	if host == null:
		host = self

	var halo := Polygon2D.new()
	halo.polygon = _disc(124.0, 40)
	halo.color = Color(0.99, 0.72, 0.31, 0.14)
	halo.position = Vector2(262.0, 286.0)
	host.add_child(halo)

	var disc := Polygon2D.new()
	disc.polygon = _disc(70.0, 40)
	disc.color = Color(0.996, 0.878, 0.510, 0.95)
	disc.position = Vector2(262.0, 286.0)
	host.add_child(disc)


## A horizon band of pyramids. Joined at the base, so the band tiles seamlessly
## across the parallax repeat.
func _add_pyramids(scroll: Vector2, colour: Color, baseline: float, height: float, count: float, depth: int) -> void:
	var layer := Parallax2D.new()
	layer.scroll_scale = scroll
	layer.repeat_size = Vector2(BACKGROUND_WIDTH, 0.0)
	layer.z_index = depth

	var shape := Polygon2D.new()
	shape.polygon = _pyramid_band(baseline, height, count)
	shape.color = colour
	shape.position.x = -BACKGROUND_WIDTH * 0.5
	layer.add_child(shape)

	add_child(layer)


func _pyramid_band(baseline: float, height: float, count: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var span := BACKGROUND_WIDTH / count
	for i in int(count):
		var left := span * float(i)
		points.append(Vector2(left, baseline))
		points.append(Vector2(left + span * 0.5, baseline - height))
		points.append(Vector2(left + span, baseline))
	points.append(Vector2(BACKGROUND_WIDTH, baseline + 1500.0))
	points.append(Vector2(0.0, baseline + 1500.0))
	return points


func _disc(radius: float, sides: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in sides:
		var angle := TAU * float(i) / float(sides)
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points


func _add_parallax_layer(scroll: Vector2, colour: Color, baseline: float, amplitude: float, waves: float, depth: int) -> void:
	var layer := Parallax2D.new()
	layer.scroll_scale = scroll
	layer.repeat_size = Vector2(BACKGROUND_WIDTH, 0.0)
	layer.z_index = depth

	var dune := Polygon2D.new()
	dune.polygon = _dune_shape(baseline, amplitude, waves)
	dune.color = colour
	dune.position.x = -BACKGROUND_WIDTH * 0.5
	layer.add_child(dune)

	add_child(layer)


## A full waves of ripple across one repeat width, so the tiles butt up seamlessly.
func _dune_shape(baseline: float, amplitude: float, waves: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var steps := 48
	for i in steps + 1:
		var t := float(i) / float(steps)
		points.append(Vector2(BACKGROUND_WIDTH * t, baseline - sin(t * TAU * waves) * amplitude))
	points.append(Vector2(BACKGROUND_WIDTH, baseline + 1400.0))
	points.append(Vector2(0.0, baseline + 1400.0))
	return points


# --- helpers -----------------------------------------------------------------

func _box(w: float, h: float) -> PackedVector2Array:
	var half := Vector2(w, h) * 0.5
	return PackedVector2Array([
		Vector2(-half.x, -half.y),
		Vector2(half.x, -half.y),
		Vector2(half.x, half.y),
		Vector2(-half.x, half.y),
	])
