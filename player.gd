extends CharacterBody2D

# Required Input Map actions: move_left, move_right, jump, attack, shoot
# Required SpriteFrames animations: idle, run, attack, shoot, damage
# Required child nodes: AnimatedSprite2D, AttackHitbox (with a CollisionShape2D), Muzzle (Marker2D)
# AttackHitbox must be a direct child of Player, with Top Level off

const MOVE_SPEED := 90.0
const FRICTION := 600.0
const GRAVITY := 900.0
const JUMP_VELOCITY := -480.0
const MAX_JUMPS := 2
const SCREEN_LEFT := -600.0
const ATTACK_TIME := 0.8
const HURT_TIME := 0.3
const INVULN_TIME := 1.0
const MAX_HEALTH := 3
const SHOOT_COOLDOWN := 0.4
const PROJECTILE_PATH := "res://scenes/characters/player/projectile.tscn"
const HITBOX_CENTER := Vector2(0, -12)
const HEAL_GLOW := Color(0.4, 1.0, 0.5)
const HEAL_GLOW_TIME := 0.5
const INVINCIBLE_TINT := Color(0.45, 0.65, 1.0)
const AURA_COLOR := Color(0.3, 0.55, 1.0, 0.35)
const AURA_RADIUS := 22.0
const AURA_PULSE_SPEED := 6.0

# bolt spawn X offsets, used exactly as written for each facing direction
const RIGHT_MUZZLE_X := -231.0
const LEFT_MUZZLE_X := 231.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $AttackHitbox
@onready var muzzle: Marker2D = $Muzzle

var attacking := false
var attack_timer := 0.0
var hurt := false
var hurt_timer := 0.0
var health := MAX_HEALTH
var invulnerable := 0.0
var invincible := 0.0
var was_invincible := false
var shoot_cooldown := 0.0
var jumps_used := 0
var dead := false
var hit_targets: Array = []
var aura: Polygon2D
var aura_time := 0.0

func _ready():
	hitbox.monitoring = false
	hitbox.position = HITBOX_CENTER
	add_to_group("player")
	hitbox.add_to_group("player_attacks")
	_build_aura()

func _physics_process(delta):
	if dead:
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		jumps_used = 0

	if shoot_cooldown > 0.0:
		shoot_cooldown -= delta

	if invulnerable > 0.0:
		invulnerable -= delta

	_update_visuals(delta)

	if hurt:
		hurt_timer -= delta
		if hurt_timer <= 0.0:
			hurt = false

	var direction := Input.get_axis("move_left", "move_right")

	if Input.is_action_just_pressed("jump") and not attacking and not hurt:
		if jumps_used < MAX_JUMPS:
			velocity.y = JUMP_VELOCITY
			jumps_used += 1

	if attacking:
		velocity.x = 0
		attack_timer -= delta
		_check_attack_hits()
		if attack_timer <= 0.0:
			_end_attack()
	elif hurt:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)
	elif direction != 0:
		velocity.x = direction * MOVE_SPEED
		sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)

	# Shift (attack) = melee, Enter (shoot) = projectile
	if not attacking and Input.is_action_just_pressed("attack"):
		_start_attack(true)
	elif not attacking and Input.is_action_just_pressed("shoot") and shoot_cooldown <= 0.0:
		_start_attack(false)
		_fire_projectile()

	move_and_slide()

	position.x = maxf(position.x, SCREEN_LEFT)

	if not attacking and not hurt:
		_update_animation(direction)

# builds the blue aura in code, centered on Manetho's body
func _build_aura():
	aura = Polygon2D.new()
	var points := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		points.append(Vector2(cos(a), sin(a)) * AURA_RADIUS)
	aura.polygon = points
	aura.color = AURA_COLOR
	aura.position = Vector2(0, -8)
	aura.z_index = 1
	aura.visible = false
	add_child(aura)

# blue tint and pulsing aura while invincible, blinking while invulnerable
func _update_visuals(delta):
	if invincible > 0.0:
		invincible -= delta
		aura_time += delta
		sprite.visible = true
		sprite.modulate = INVINCIBLE_TINT
		aura.visible = true
		aura.scale = Vector2.ONE * (1.0 + sin(aura_time * AURA_PULSE_SPEED) * 0.08)
		was_invincible = true
	elif was_invincible:
		sprite.modulate = Color.WHITE
		sprite.visible = true
		aura.visible = false
		was_invincible = false
	elif invulnerable > 0.0:
		sprite.visible = int(invulnerable * 10) % 2 == 0
	else:
		sprite.visible = true

func _start_attack(melee: bool):
	attacking = true
	attack_timer = ATTACK_TIME
	hit_targets.clear()
	# snap the hitbox back to Manetho's center each swing, so it can't drift
	hitbox.position = HITBOX_CENTER
	hitbox.monitoring = melee
	sprite.play("attack" if melee else "shoot")
	print("hitbox global: ", hitbox.global_position, " player global: ", global_position)

func _end_attack():
	attacking = false
	hitbox.monitoring = false

func _fire_projectile():
	var scene: PackedScene = load(PROJECTILE_PATH)
	if scene == null:
		print("projectile load failed")
		return
	var facing_left: bool = sprite.flip_h
	var dir := -1.0 if facing_left else 1.0
	var x_off := LEFT_MUZZLE_X if facing_left else RIGHT_MUZZLE_X
	var offset := Vector2(x_off, muzzle.position.y)
	var shot = scene.instantiate()
	shot.direction = dir
	get_tree().current_scene.add_child(shot)
	shot.global_position = global_position + offset
	shoot_cooldown = SHOOT_COOLDOWN

# melee only: each target is hit once per swing
# mummies and wizards use the melee-specific hit; everything else uses the normal hit
func _check_attack_hits():
	if not hitbox.monitoring:
		return
	for area in hitbox.get_overlapping_areas():
		if hit_targets.has(area):
			continue
		if area.has_method("take_melee_hit"):
			hit_targets.append(area)
			area.take_melee_hit()
		elif area.has_method("take_hit"):
			hit_targets.append(area)
			area.take_hit()

# called by enemies and wizard bolts; amount defaults to 1
func take_damage(amount: int = 1):
	if dead or invulnerable > 0.0 or invincible > 0.0:
		return
	health -= amount
	print("player health now: ", health)
	invulnerable = INVULN_TIME
	get_tree().call_group("hud", "set_health", health)
	if health <= 0:
		dead = true
		velocity = Vector2.ZERO
		hitbox.monitoring = false
		get_tree().call_group("hud", "show_game_over")
		return
	hurt = true
	hurt_timer = HURT_TIME
	if not attacking:
		sprite.play("damage")

# called by the yellow triangle
func start_invincible(duration: float):
	if dead:
		return
	invincible = duration
	aura_time = 0.0
	print("invincible for: ", duration)

# called by the ankh pickup
func heal(amount: int):
	if dead:
		return
	health = mini(health + amount, MAX_HEALTH)
	print("player healed to: ", health)
	get_tree().call_group("hud", "set_health", health)
	_glow_green()

# flashes the sprite green, then fades back to its normal color
func _glow_green():
	sprite.modulate = HEAL_GLOW
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, HEAL_GLOW_TIME)

func _update_animation(direction: float):
	if not is_on_floor():
		sprite.play("idle")
	elif direction != 0:
		sprite.play("run")
	else:
		sprite.play("idle")
