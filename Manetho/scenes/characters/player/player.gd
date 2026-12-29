class_name Player
extends CharacterBody2D

## Manetho, the hero of the endless run.
##
## The node's origin sits at his FEET and everything is centred on x = 0, so
## `global_position` is a trustworthy ground-contact point.
##
## Actions: jump (Space), slide (Down / S), attack (Shift), shoot (Enter).
##
## In auto-run mode the level drives the pace: it calls `set_run_speed()` every
## frame, and the player always runs right. With `auto_run` off he behaves like
## an ordinary free-roaming platformer.

signal died

# --- physics ---
const GRAVITY := 1500.0
const MAX_FALL_SPEED := 1000.0
const GROUND_FRICTION := 900.0

# --- jumping ---
const JUMP_VELOCITY := -580.0
const AIR_JUMP_VELOCITY := -505.0
const MAX_JUMPS := 2
const COYOTE_TIME := 0.10
const JUMP_BUFFER_TIME := 0.12
const JUMP_CUT := 0.45

## Derived from JUMP_VELOCITY and GRAVITY. The endless run reads these to size
## every gap and ledge so that it is always clearable at the current speed.
const AIR_TIME := 0.7733       # 2 * |JUMP_VELOCITY| / GRAVITY
const JUMP_RISE := 112.1       # JUMP_VELOCITY^2 / (2 * GRAVITY)

# --- body shape ---
const BODY_WIDTH := 56.0
const STAND_HEIGHT := 124.0
const SLIDE_HEIGHT := 58.0
const SPRITE_HALF_HEIGHT := 65.5
## How far the drawing's feet sit above the bottom edge of its own frame, measured
## off the atlas per animation. The sheets are inconsistent about this: his
## running pose nearly touches the frame's bottom edge but his shooting pose
## leaves 18px of empty space under him and his hurt pose 49. Anchoring purely by
## frame size therefore left him hovering in the air whenever he fired, so this
## correction puts his feet back on the ground line for every pose.
const FEET_INSET := {
	&"idle": 21.0,
	&"run": 1.0,
	&"attack": 3.0,
	&"shoot": 18.0,
	&"damage": 49.0,
}

# --- sliding ---
const SLIDE_MIN_TIME := 0.18
const SLIDE_MAX_TIME := 0.75
const SLIDE_COOLDOWN := 0.18
const SLIDE_SPEED_BONUS := 130.0
const SLIDE_SQUASH := 0.55
const SLIDE_STRETCH := 1.25

# --- combat ---
const ATTACK_TIME := 0.42
const SHOOT_COOLDOWN := 0.32
const HURT_TIME := 0.35
const INVULN_TIME := 1.1
const STORY_HIT_FLASH_TIME := 0.16
const STORY_HIT_FLASH_COLOR := Color(1.0, 0.28, 0.24)
const MAX_HEALTH := 3
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/characters/player/projectile.tscn")

# --- looks ---
const HEAL_GLOW := Color(0.45, 1.0, 0.55)
const INVINCIBLE_TINT := Color(0.5, 0.72, 1.0)
const AURA_COLOR := Color(0.35, 0.6, 1.0, 0.35)
const AURA_RADIUS := 30.0
const AURA_PULSE_SPEED := 6.0

# --- time distortion (the blue sapphire) ---
## Everything on screen runs at this fraction of real time while it lasts.
const SLOW_TIME_SCALE := 0.45
const SLOW_TINT := Color(0.66, 1.0, 0.78)

# --- the green rendition ---
## Pixels to shift each gold frame by to land on the matching frame of the GREEN
## render of the same sprite sheet, which is what shows while time is distorted.
## Measured by matching the two silhouettes frame by frame rather than guessed, so
## the character does not jump sideways when the swap happens.
const GREEN_SHIFT := {
	&"idle": [344, 344, 341],
	&"run": [347, 348, 347, 347],
	&"attack": [346, 345, 339],
	&"shoot": [346, 346, 345, 339],
	&"damage": [354, 348, 342],
}

## Seconds of invincibility granted after a resurrection, so he is not dropped
## straight back into whatever killed him.
const RESURRECT_GRACE := 2.5

# --- temporary blessings ---
## The scarab: while it lasts, anything he touches dies and every hit he lands is
## a killing blow.
const BEETLE_TIME := 8.0
const BEETLE_TINT := Color(1.0, 0.86, 0.34)
## The Anubis vase: a third jump for a few seconds.
const TRIPLE_JUMP_TIME := 6.0
const TRIPLE_JUMP_COUNT := 3
## The complete name of AMUN grants a short-lived spell that bends player shots
## toward the nearest enemy ahead.
const HOMING_SHOTS_TIME := 10.0
const HOMING_SHOTS_TINT := Color(0.55, 0.90, 1.0)

@export var auto_run := true
@export var run_speed := 260.0
@export var story_max_health: int = 0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $AttackHitbox
@onready var muzzle: Marker2D = $Muzzle
@onready var collider: CollisionShape2D = $CollisionShape2D

var health := MAX_HEALTH
var dead := false
var attacking := false
var attack_timer := 0.0
var shoot_cooldown := 0.0
var hurt_timer := 0.0
var damage_flash_timer: float = 0.0
var invulnerable := 0.0
var invincible := 0.0
var was_invincible := false
var jumps_used := 0
var coyote := 0.0
var jump_buffer := 0.0
var sliding := false
var slide_timer := 0.0
var slide_lock := 0.0
var hit_targets: Array = []
var melee_hit_timer: float = 0.0
var aura: Polygon2D
var aura_time := 0.0

var max_health := MAX_HEALTH
var resurrections := 0
var slow_timer := 0.0
var max_jumps := MAX_JUMPS
var triple_jump_timer := 0.0
var beetle_timer := 0.0
var homing_shots_timer := 0.0
var green_frames: SpriteFrames
var gold_frames: SpriteFrames
## A rolling checkpoint kept well behind on a validated solid surface.
var safe_spot := Vector2.ZERO
var safe_spot_valid: bool = false
var was_airborne: bool = false
var last_airborne_start_x: float = 0.0


func _ready() -> void:
	add_to_group("player")
	hitbox.add_to_group("player_attacks")
	hitbox.monitoring = false
	_set_stand_shape()
	if story_max_health > 0:
		max_health = story_max_health
		health = story_max_health
	_build_aura()
	_build_green_frames()
	# a previous run may have ended mid-distortion, and time_scale is global
	Engine.time_scale = 1.0
	safe_spot = global_position
	safe_spot_valid = is_on_floor()


func _physics_process(delta: float) -> void:
	if dead:
		_dead_step(delta)
		return

	_tick_timers(delta)
	_tick_slow(delta)
	_apply_gravity(delta)
	_handle_jump(delta)
	_handle_slide(delta)
	_apply_horizontal(delta)
	_handle_attacks(delta)

	var airborne_before_move: bool = not is_on_floor()
	var takeoff_x: float = global_position.x
	move_and_slide()

	if not is_on_floor():
		if not airborne_before_move:
			last_airborne_start_x = takeoff_x
		was_airborne = true
	elif was_airborne:
		var travel_distance: float = global_position.x - last_airborne_start_x
		var precision: float = clampf(1.0 - absf(travel_distance - 150.0) / 150.0, 0.0, 1.0)
		if travel_distance >= 180.0 and precision >= 0.75:
			var hud: Node = get_tree().get_first_node_in_group("hud")
			if hud != null and hud.has_method("add_landing_reward"):
				hud.add_landing_reward(precision)
		was_airborne = false
		_update_safe_spot()
	else:
		_update_safe_spot()

	_update_aura_and_tint(delta)

	if not attacking and hurt_timer <= 0.0:
		_update_animation()


# --- level API ---------------------------------------------------------------

## The level calls this every frame so the run can accelerate over distance.
func set_run_speed(value: float) -> void:
	run_speed = value


func is_dead() -> bool:
	return dead


## Death by pit, out-of-bounds, or anything that is not a health loss.
func kill() -> void:
	if dead:
		return
	_die()


## How high above takeoff he is `t` seconds into a full jump. The endless run uses
## this to size ledges, so a jump always still has height left when it lands.
static func jump_height(t: float) -> float:
	return -JUMP_VELOCITY * t - 0.5 * GRAVITY * t * t


# --- per-frame steps ---------------------------------------------------------

## Keep the checkpoint behind the runner with a generous clear runway, never at
## the exact lip he may have just fallen from.
func _update_safe_spot() -> void:
	var candidate: Vector2 = global_position
	candidate.x -= 320.0
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(candidate + Vector2(0.0, -8.0), candidate + Vector2(0.0, 140.0), 1)
	query.exclude = [get_rid()]
	var hit: Dictionary = space.intersect_ray(query)
	if not hit.is_empty():
		var floor_point: Vector2 = hit["position"] as Vector2
		safe_spot = Vector2(candidate.x, floor_point.y)
		safe_spot_valid = true


func _dead_step(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 1600.0 * delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)
	move_and_slide()


func _tick_timers(delta: float) -> void:
	shoot_cooldown = maxf(shoot_cooldown - delta, 0.0)
	invulnerable = maxf(invulnerable - delta, 0.0)
	hurt_timer = maxf(hurt_timer - delta, 0.0)
	damage_flash_timer = maxf(damage_flash_timer - delta, 0.0)

	if triple_jump_timer > 0.0:
		triple_jump_timer = maxf(triple_jump_timer - delta, 0.0)
		if triple_jump_timer <= 0.0:
			max_jumps = MAX_JUMPS
			jumps_used = mini(jumps_used, max_jumps)
	if beetle_timer > 0.0:
		beetle_timer = maxf(beetle_timer - delta, 0.0)
		if beetle_timer <= 0.0:
			sprite.modulate = SLOW_TINT if slow_timer > 0.0 else (HOMING_SHOTS_TINT if homing_shots_timer > 0.0 else Color.WHITE)
	if homing_shots_timer > 0.0:
		homing_shots_timer = maxf(homing_shots_timer - delta, 0.0)
		if homing_shots_timer <= 0.0 and beetle_timer <= 0.0:
			sprite.modulate = SLOW_TINT if slow_timer > 0.0 else Color.WHITE


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)
		if Input.is_action_just_released("jump") and velocity.y < 0.0:
			velocity.y *= JUMP_CUT


func _jump_from_level() -> void:
	if is_on_floor() or coyote > 0.0:
		velocity.y = JUMP_VELOCITY
		jumps_used = 1
		coyote = 0.0
	elif jumps_used < max_jumps:
		velocity.y = AIR_JUMP_VELOCITY
		jumps_used += 1


func _handle_jump(delta: float) -> void:
	if is_on_floor():
		coyote = COYOTE_TIME
		jumps_used = 0
	else:
		if coyote > 0.0:
			coyote -= delta
			if coyote <= 0.0 and jumps_used == 0:
				jumps_used = 1  # stepping off a ledge burns the grounded jump
		else:
			coyote = 0.0

	if Input.is_action_just_pressed("jump"):
		jump_buffer = JUMP_BUFFER_TIME
	else:
		jump_buffer = maxf(jump_buffer - delta, 0.0)

	if jump_buffer <= 0.0:
		return
	if coyote > 0.0 and jumps_used == 0:
		velocity.y = JUMP_VELOCITY
		jumps_used = 1
		jump_buffer = 0.0
		coyote = 0.0
		_end_slide()
	elif jumps_used < max_jumps:
		velocity.y = AIR_JUMP_VELOCITY
		jumps_used += 1
		jump_buffer = 0.0
		_end_slide()


func _handle_slide(delta: float) -> void:
	slide_lock = maxf(slide_lock - delta, 0.0)

	if sliding:
		slide_timer += delta
		var held := Input.is_action_pressed("slide")
		if slide_timer >= SLIDE_MIN_TIME and (not held or slide_timer >= SLIDE_MAX_TIME):
			_end_slide()
		return

	if Input.is_action_pressed("slide") and is_on_floor() and slide_lock <= 0.0:
		_start_slide()


func _apply_horizontal(delta: float) -> void:
	if auto_run:
		velocity.x = current_speed()
		sprite.flip_h = false
		return

	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		velocity.x = direction * run_speed
		sprite.flip_h = direction < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, GROUND_FRICTION * delta)


func _handle_attacks(delta: float) -> void:
	if attacking:
		attack_timer -= delta
		if hitbox.monitoring:
			melee_hit_timer -= delta
			if melee_hit_timer <= 0.0:
				_check_attack_hits()
				melee_hit_timer = 0.12
		if attack_timer <= 0.0:
			_end_attack()

	# Shooting runs on its own cooldown and never locks the run up, so he can keep
	# firing while sprinting and still play its pose.
	if Input.is_action_just_pressed("shoot") and shoot_cooldown <= 0.0:
		_start_attack(false)
		_fire_projectile()
		return

	if not attacking and Input.is_action_just_pressed("attack"):
		_start_attack(true)


# --- slide -------------------------------------------------------------------

func current_speed() -> float:
	return run_speed + (SLIDE_SPEED_BONUS if sliding else 0.0)


func _start_slide() -> void:
	if not is_instance_valid(collider):
		return
	sliding = true
	slide_timer = 0.0
	collider.shape.size = Vector2(BODY_WIDTH, SLIDE_HEIGHT)
	collider.position.y = -SLIDE_HEIGHT * 0.5
	_apply_sprite_anchor()


func _end_slide() -> void:
	if not sliding:
		return
	if not is_instance_valid(collider):
		sliding = false
		return
	sliding = false
	slide_lock = SLIDE_COOLDOWN
	_set_stand_shape()
	_apply_sprite_anchor()


func _set_stand_shape() -> void:
	if not is_instance_valid(collider):
		return
	collider.shape.size = Vector2(BODY_WIDTH, STAND_HEIGHT)
	collider.position.y = -STAND_HEIGHT * 0.5


# --- combat ------------------------------------------------------------------

func _start_attack(melee: bool) -> void:
	if dead or not is_instance_valid(hitbox):
		return
	attacking = true
	attack_timer = ATTACK_TIME
	hit_targets.clear()
	hitbox.set_deferred("monitoring", melee)
	if melee:
		melee_hit_timer = 0.0
	_play("attack" if melee else "shoot")


func _end_attack() -> void:
	attacking = false
	if is_instance_valid(hitbox):
		hitbox.set_deferred("monitoring", false)


func _fire_projectile() -> void:
	var shot: Node2D = PROJECTILE_SCENE.instantiate()
	shot.direction = 1.0 if not sprite.flip_h else -1.0
	shot.homing = homing_shots_timer > 0.0
	var host: Node = get_tree().current_scene
	get_tree().call_group("hud", "record_shot_fired")
	if host == null:
		host = get_parent()
	host.add_child(shot)
	shot.global_position = muzzle.global_position
	shoot_cooldown = SHOOT_COOLDOWN


## Melee checks are repeated during the active swing so newly overlapping breakables
## can be hit even if the attack began just before contact.
func _check_attack_hits() -> void:
	if not is_instance_valid(hitbox) or not hitbox.monitoring:
		return
	var targets: Array[Area2D] = hitbox.get_overlapping_areas()
	var query_shape: Shape2D = ($AttackHitbox/CollisionShape2D as CollisionShape2D).shape
	if query_shape != null:
		var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
		query.shape = query_shape
		query.transform = hitbox.global_transform
		query.collision_mask = 12
		query.exclude = [get_rid()]
		for result in get_world_2d().direct_space_state.intersect_shape(query, 32):
			var target_area: Area2D = result.get("collider") as Area2D
			if target_area != null and not targets.has(target_area):
				targets.append(target_area)
	# Area2D overlap lists may lag one physics tick while auto-running; use the
	# explicit breakables group and simple world-space bounds as a safety net.
	for candidate in get_tree().get_nodes_in_group("breakables"):
		var breakable: Node2D = candidate as Node2D
		if breakable == null or targets.has(breakable):
			continue
		var shape_node: CollisionShape2D = breakable.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if shape_node == null or not (shape_node.shape is RectangleShape2D):
			continue
		var target_rect: Rect2 = Rect2(shape_node.global_position - (shape_node.shape as RectangleShape2D).size * 0.5, (shape_node.shape as RectangleShape2D).size)
		var attack_rect: Rect2 = Rect2(hitbox.global_position - Vector2(38.0, 43.0), Vector2(76.0, 86.0))
		if attack_rect.intersects(target_rect):
			targets.append(breakable as Area2D)
	for area in targets:
		if hit_targets.has(area):
			continue
		if area.has_method("take_melee_hit"):
			hit_targets.append(area)
			area.take_melee_hit()
		elif area.has_method("take_hit"):
			hit_targets.append(area)
			area.take_hit()
		elif area.has_method("receive_melee_hit"):
			hit_targets.append(area)
			area.receive_melee_hit()
		elif area.is_in_group("breakables"):
			hit_targets.append(area)
			if area.has_method("take_melee_hit"):
				area.take_melee_hit()


# --- damage and healing ------------------------------------------------------

## Called by enemies, bolts and hazards. Default 1.
func take_damage(amount: int = 1) -> void:
	if dead or amount <= 0 or invulnerable > 0.0 or invincible > 0.0:
		return
	health = maxi(health - amount, 0)
	invulnerable = INVULN_TIME
	hurt_timer = HURT_TIME
	damage_flash_timer = STORY_HIT_FLASH_TIME
	get_tree().call_group("hud", "set_health", health)
	if health <= 0:
		_die()
		return
	if is_instance_valid(sprite):
		_play("damage")
		_create_damage_feedback()


func _create_damage_feedback() -> void:
	if not is_instance_valid(sprite):
		return
	sprite.visible = true
	sprite.modulate = STORY_HIT_FLASH_COLOR


## Called by the yellow triangle.
func start_invincible(duration: float) -> void:
	if dead:
		return
	invincible = duration
	aura_time = 0.0


## Called by the ankh pickup. Returns how much was actually restored.
func heal(amount: int) -> int:
	if dead:
		return 0
	var before := health
	health = mini(health + amount, max_health)
	get_tree().call_group("hud", "set_health", health)
	_glow_green()
	return health - before


func take_damage_story(amount: int = 1) -> void:
	take_damage(amount)


func _die() -> void:
	# The ruby buys him out of death itself, once per pickup. Returning here
	# instead of setting `dead` is what keeps the run alive.
	if resurrections > 0:
		_resurrect()
		return
	_end_slow()
	dead = true
	set_physics_process(false)
	collision_layer = 0
	collision_mask = 0
	if is_instance_valid(hitbox):
		hitbox.set_deferred("monitoring", false)
	attacking = false
	_end_slide()
	get_tree().call_group("hud", "show_game_over")
	died.emit()


func _glow_green() -> void:
	sprite.modulate = HEAL_GLOW
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.5)


# --- powerups ------------------------------------------------------------------

## The blue sapphire. Time itself is dragged down: Engine.time_scale slows every
## body, every bolt and the level's own scroll and distance counter at once. He is
## redrawn in the green rendition of his own sheet for as long as it lasts, so the
## distortion is something you can see, not just feel.
func start_slow_time(duration: float) -> void:
	if dead:
		return
	slow_timer = maxf(slow_timer, duration)
	Engine.time_scale = SLOW_TIME_SCALE
	sprite.sprite_frames = green_frames
	sprite.modulate = SLOW_TINT
	_apply_sprite_anchor()


## Counts down in REAL seconds. `delta` arrives already multiplied by
## Engine.time_scale, so dividing that back out stops the distortion from
## indefinitely extending its own duration.
func _tick_slow(delta: float) -> void:
	if slow_timer <= 0.0:
		return
	slow_timer -= delta / maxf(Engine.time_scale, 0.01)
	if slow_timer <= 0.0:
		_end_slow()


func _end_slow() -> void:
	slow_timer = 0.0
	Engine.time_scale = 1.0
	if green_frames != null and sprite.sprite_frames == green_frames:
		sprite.sprite_frames = gold_frames
		sprite.modulate = BEETLE_TINT if beetle_timer > 0.0 else Color.WHITE
		sprite.play(sprite.animation)
		_apply_sprite_anchor()


## The red ruby. Widens his health bar by a whole heart, and fills it.
func grant_extra_heart() -> void:
	max_health += 1
	health = mini(health + 1, max_health)
	get_tree().call_group("hud", "set_health", health)


## The Anubis vase. Breaking it opens a third jump for a few seconds.
func start_triple_jump(duration: float = TRIPLE_JUMP_TIME) -> void:
	if dead:
		return
	triple_jump_timer = maxf(triple_jump_timer, duration)
	max_jumps = TRIPLE_JUMP_COUNT


## The full AMUN set: outgoing shots bend toward the nearest enemy ahead.
func start_homing_shots(duration: float = HOMING_SHOTS_TIME) -> void:
	if dead:
		return
	homing_shots_timer = maxf(homing_shots_timer, duration)
	_update_aura_and_tint(0.0)


func homing_shots_active() -> bool:
	return homing_shots_timer > 0.0


## The scarab. For as long as it lasts, everything he touches dies and every hit
## he lands is a killing blow.
func start_beetle(duration: float = BEETLE_TIME) -> void:
	if dead:
		return
	beetle_timer = maxf(beetle_timer, duration)
	sprite.modulate = BEETLE_TINT


## Enemies ask this before resolving a hit or a touch, so the scarab can turn
## every one of them into a kill.
func beetle_active() -> bool:
	return beetle_timer > 0.0


## Everything temporary that is running right now, already formatted for the HUD.
func active_buffs() -> PackedStringArray:
	var out := PackedStringArray()
	if beetle_timer > 0.0:
		out.append("SCARAB  INSTANT KILL  %.0fs" % ceilf(beetle_timer))
	if triple_jump_timer > 0.0:
		out.append("TRIPLE JUMP  %.0fs" % ceilf(triple_jump_timer))
	if homing_shots_timer > 0.0:
		out.append("HOMING SHOTS  %.0fs" % ceilf(homing_shots_timer))
	if slow_timer > 0.0:
		out.append("TIME SLOW  %.0fs" % ceilf(slow_timer))
	if invincible > 0.0:
		out.append("INVINCIBLE  %.0fs" % ceilf(invincible))
	return out


## The red ruby. One free comeback from death.
func grant_resurrection() -> void:
	resurrections += 1
	get_tree().call_group("hud", "set_resurrections", resurrections)


## Puts him back on the last solid ground he stood on, at full health and briefly
## untouchable. Works for a pit fall as well as a killing blow, because the safe
## spot is recorded from his feet rather than from whatever hurt him.
func _resurrect() -> void:
	resurrections -= 1
	health = max_health
	hurt_timer = 0.0
	invulnerable = 0.0
	invincible = RESURRECT_GRACE
	aura_time = 0.0
	if safe_spot_valid:
		global_position = safe_spot + Vector2(0.0, -2.0)
	velocity = Vector2.ZERO
	was_airborne = false
	last_airborne_start_x = global_position.x
	_end_slide()
	sprite.modulate = Color.WHITE
	get_tree().call_group("hud", "set_health", health)
	get_tree().call_group("hud", "set_resurrections", resurrections)
	get_tree().call_group("hud", "show_popup", 0)
	# he has just jumped a long way backwards, and the camera is smoothed
	var cam := get_viewport().get_camera_2d()
	if cam != null:
		cam.reset_smoothing()


## Rebuilds the sheet in the green rendition, frame by frame. The gold and green
## characters are the same drawing in two palettes laid out identically on the
## one atlas, so each green frame is its gold frame's region shifted sideways.
func _build_green_frames() -> void:
	gold_frames = sprite.sprite_frames
	green_frames = SpriteFrames.new()
	green_frames.remove_animation(&"default")
	for animation: StringName in gold_frames.get_animation_names():
		var shifts: Array = GREEN_SHIFT.get(animation, [])
		green_frames.add_animation(animation)
		green_frames.set_animation_speed(animation, gold_frames.get_animation_speed(animation))
		green_frames.set_animation_loop(animation, gold_frames.get_animation_loop(animation))
		for i in gold_frames.get_frame_count(animation):
			var frame := gold_frames.get_frame_texture(animation, i) as AtlasTexture
			if frame == null:
				continue
			var shift: float = float(shifts[i]) if i < shifts.size() else 345.0
			var moved := AtlasTexture.new()
			moved.atlas = frame.atlas
			moved.region = Rect2(frame.region.position - Vector2(shift, 0.0), frame.region.size)
			green_frames.add_frame(animation, moved)


# --- presentation ------------------------------------------------------------

func _build_aura() -> void:
	aura = Polygon2D.new()
	var points := PackedVector2Array()
	for i in 24:
		var angle := TAU * float(i) / 24.0
		points.append(Vector2(cos(angle), sin(angle)) * AURA_RADIUS)
	aura.polygon = points
	aura.color = AURA_COLOR
	aura.position = Vector2(0, -STAND_HEIGHT * 0.5)
	aura.z_index = -1
	aura.visible = false
	add_child(aura)


## Blue tint and a pulsing aura while invincible, blinking while merely invulnerable.
func _update_aura_and_tint(delta: float) -> void:
	if beetle_timer > 0.0:
		# the scarab's gold outranks anything else he has going
		sprite.modulate = BEETLE_TINT
		sprite.visible = true
		aura.visible = false
		if invincible > 0.0:
			invincible -= delta
		was_invincible = invincible > 0.0
		return
	if invincible > 0.0:
		invincible -= delta
		aura_time += delta
		sprite.modulate = INVINCIBLE_TINT
		sprite.visible = true
		aura.visible = true
		aura.scale = Vector2.ONE * (1.0 + sin(aura_time * AURA_PULSE_SPEED) * 0.08)
		was_invincible = true
	elif was_invincible:
		sprite.modulate = HOMING_SHOTS_TINT if homing_shots_timer > 0.0 else Color.WHITE
		sprite.visible = true
		aura.visible = false
		was_invincible = false
	elif invulnerable > 0.0:
		sprite.visible = int(invulnerable * 12.0) % 2 == 0
	else:
		sprite.visible = true
		sprite.modulate = HOMING_SHOTS_TINT if homing_shots_timer > 0.0 else (SLOW_TINT if slow_timer > 0.0 else Color.WHITE)
	if damage_flash_timer > 0.0:
		sprite.modulate = STORY_HIT_FLASH_COLOR


func _update_animation() -> void:
	if hurt_timer > 0.0:
		_play("damage")
	elif not is_on_floor():
		_play("idle")
	else:
		_play("run")


## play() only when the animation actually changes, so it never restarts mid-loop.
func _play(animation: StringName) -> void:
	if sprite.animation != animation or not sprite.is_playing():
		sprite.play(animation)
	_apply_sprite_anchor()


## Keeps his feet on the ground line (y = 0) for whichever pose is showing, and
## squashes him flat while sliding. The frame's own height is read from the
## texture rather than a hand-written table, so it cannot go stale, and the
## per-pose FEET_INSET correction is what actually lands his boots on the floor.
func _apply_sprite_anchor() -> void:
	var baseline := _frame_half_height() * -1.0 + float(FEET_INSET.get(sprite.animation, 0.0))
	if sliding:
		sprite.scale = Vector2(SLIDE_STRETCH, SLIDE_SQUASH)
		sprite.position.y = baseline * SLIDE_SQUASH
	else:
		sprite.scale = Vector2.ONE
		sprite.position.y = baseline


func _frame_half_height() -> float:
	var frames := sprite.sprite_frames
	if frames == null or frames.get_frame_count(sprite.animation) <= 0:
		return SPRITE_HALF_HEIGHT
	var texture := frames.get_frame_texture(sprite.animation, 0)
	if texture == null:
		return SPRITE_HALF_HEIGHT
	return texture.get_height() * 0.5
