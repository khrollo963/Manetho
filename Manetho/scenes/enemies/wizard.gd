class_name Wizard
extends Area2D

## A flying wizard. It holds a readable distance, flies lower so it can be hit
## without waiting for a perfect swoop, and lobs homing bolts. Three bolts (or two
## melee swings) bring it down, and it always drops a powerup as it falls.

const BOLT_PATH := "res://scenes/projectiles/wizard_bolt.tscn"
const TRIANGLE_PATH := "res://scenes/pickups/triangle.tscn"

## Wizards also carry pieces of the name. A powerup is the main prize, but a
## cartouche comes off one now and then as well.
const LETTER_SCENE: PackedScene = preload("res://scenes/pickups/letter.tscn")
const LetterScript := preload("res://scenes/pickups/letter.gd")
const LETTER_DROP_CHANCE := 0.24

const SPEED := 90.0
const WOBBLE := 26.0
const WOBBLE_SPEED := 1.0
const BOB_HEIGHT := 14.0
const BOB_SPEED := 2.0
## A ranged enemy: three bolts bring it down. A melee swing still hurts it badly,
## but that means closing the distance it is actively trying to keep.
const MAX_HEALTH := 3
const MELEE_DAMAGE := 2
const PROJECTILE_DAMAGE := 1
const CONTACT_DAMAGE := 1
const CREDIT := 250
const SHOOT_MIN := 2.8
const SHOOT_MAX := 4.0
## It lobs bolts from inside this range, and stops once he has closed past the gap.
## 720 keeps the muzzle inside what the camera shows him, so nothing ever shoots
## him from off screen.
const FIRING_RANGE := 900.0
## A wizard always leaves its powerup behind - that drop is the whole point of the
## enemy, so it is never a coin flip.
const DROP_CHANCE := 1.0
const DESPAWN_BEHIND := 1000.0
const FALL_LIMIT_Y := 1500.0
const BOLT_OFFSET := Vector2(0, -30)

## Wizard flight stays just above the runner with a small bob and occasional
## shallow swoop, keeping jumping shots challenging but consistently possible.
const SWOOP_MIN := 2.6
const SWOOP_MAX := 4.2
const SWOOP_TIME := 1.1
const SWOOP_DEPTH := 16.0

## The unique holder settles about 700px ahead: with the camera 180px ahead of
## the runner, that puts it in the right third of the view while leaving aiming
## room. It releases well before getting close to the runner.
const RETREAT_OSCILLATION := 24.0
const RETREAT_OSCILLATION_SPEED := 0.82
const RETREAT_SPEED := 18.0
const TARGET_GAP := 420.0
const STATION_SHOOT_MIN := 1.8
const STATION_SHOOT_MAX := 2.8
const WIZARD_BOLT_SCENE: PackedScene = preload("res://scenes/projectiles/wizard_bolt.tscn")
## The group used to guarantee only one wizard has the standoff at a time.
const STATION_GROUP := &"wizard_station"

## Clamp the wizard to a low flight band near the runner's head height.
const HEAD_CLEARANCE := 82.0

var health := MAX_HEALTH
var dead := false
var base_y := 0.0
var time := 0.0
var shoot_timer := 0.0
var shoot_next := 0.0
var swoop_timer := 0.0
var swoop_next := 0.0
var swoop_elapsed := 0.0
var swooping := false
var station_timer := 0.0

## The top of the ground it is flying over, set by the level. INF means it was
## never told, in which case it simply does not clamp its dive.
var ground_y := INF

@onready var notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D


func _ready() -> void:
	add_to_group("enemies")
	base_y = position.y
	shoot_next = randf_range(SHOOT_MIN, SHOOT_MAX)
	swoop_next = randf_range(SWOOP_MIN, SWOOP_MAX)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if dead:
		return

	time += delta
	position.x += _drift(delta) * delta

	# Hover just above the player with visible bobbing and short, shallow dips
	var dip := 0.0
	if swooping:
		swoop_elapsed += delta
		dip = sin(swoop_elapsed / SWOOP_TIME * PI) * SWOOP_DEPTH
		if swoop_elapsed >= SWOOP_TIME:
			swooping = false
			swoop_elapsed = 0.0
			swoop_timer = 0.0
			swoop_next = randf_range(SWOOP_MIN, SWOOP_MAX)
	else:
		swoop_timer += delta
		if swoop_timer >= swoop_next:
			swooping = true
			swoop_elapsed = 0.0

	# the box's bottom edge is the wizard's own origin, so this is the clamp
	var allowed_top_y: float = ground_y - HEAD_CLEARANCE if not is_inf(ground_y) else INF
	var target_y: float = base_y + sin(time * BOB_SPEED) * BOB_HEIGHT + dip
	position.y = minf(target_y, allowed_top_y)
	if not is_inf(ground_y):
		position.y = maxf(position.y, ground_y - 140.0)

	# Fire whenever the player is within range; the wizard may oscillate behind too.
	if _in_firing_range():
		shoot_timer += delta
		if shoot_timer >= shoot_next:
			shoot_timer = 0.0
			shoot_next = randf_range(SHOOT_MIN, SHOOT_MAX)
			_fire()
	else:
		# Preserve a short wait but never let the timer grow into a long burst; once
		# the player is back in range the wizard resumes its normal firing rhythm.
		shoot_timer = minf(shoot_timer, shoot_next * 0.5)

	_purge_if_behind()


## How fast it is travelling left this frame, in px/s.
##
## Out of range it simply flies in under its own power. Once he is inside
## STATION_RANGE it starts matching his pace instead, and backs off harder the
## closer he gets - which is what actually holds the gap open. Matching alone is
## not enough: capped at his own speed the wizard still creeps in, because its
func _drift(_delta: float) -> float:
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	var runner_speed: float = 250.0
	if player != null and player.has_method("current_speed"):
		runner_speed = float(player.current_speed())
	var gap_error: float = global_position.x - player.global_position.x - TARGET_GAP if player != null else 0.0
	var correction: float = clampf(-gap_error * 0.35, -90.0, 90.0)
	var oscillation: float = sin(time * RETREAT_OSCILLATION_SPEED) * RETREAT_OSCILLATION
	return runner_speed + RETREAT_SPEED + correction + oscillation


## Fire within the encounter radius on either side of the player.
func _in_firing_range() -> bool:
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return false
	return global_position.distance_to(player.global_position) < FIRING_RANGE


func _purge_if_behind() -> void:
	if global_position.y > FALL_LIMIT_Y:
		queue_free()
		return
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	if player and global_position.x < player.global_position.x - DESPAWN_BEHIND:
		queue_free()


func _fire() -> void:
	var bolt: Node2D = WIZARD_BOLT_SCENE.instantiate() as Node2D
	var host: Node = get_tree().current_scene
	if host == null:
		host = get_parent()
	host.add_child(bolt)
	bolt.global_position = global_position + BOLT_OFFSET
	if bolt.has_method("aim_from_current_position"):
		bolt.aim_from_current_position()


# --- damage ------------------------------------------------------------------

## Called by Manetho's bolts.
func take_hit(amount: int = PROJECTILE_DAMAGE) -> void:
	_take(amount)


## Called by Manetho's melee swing.
func take_melee_hit() -> void:
	_take(MELEE_DAMAGE)


## Called by the green triangle; credited, but no drop.
func wipe_out() -> void:
	if dead:
		return
	_die(false)


func _take(amount: int) -> void:
	if dead:
		return
	# the scarab makes every hit a killing one
	if _beetle_rage():
		amount = 999
	health -= amount
	if health > 0:
		_flash()
		return
	_die(true)


## True while Manetho is carrying the scarab.
func _beetle_rage() -> bool:
	var player: Node = get_tree().get_first_node_in_group("player")
	return player != null and player.has_method("beetle_active") and player.beetle_active()


func _die(allow_drop: bool) -> void:
	dead = true
	get_tree().call_group("hud", "add_kill", CREDIT)
	if allow_drop and randf() < DROP_CHANCE:
		_drop_triangle()
	if allow_drop:
		_drop_letter()
	queue_free()


## A cartouche of AMUN.
func _drop_letter() -> void:
	if randf() >= LETTER_DROP_CHANCE:
		return
	var node: Node2D = LETTER_SCENE.instantiate()
	node.letter = LetterScript.LETTERS[randi() % LetterScript.LETTERS.size()]
	node.position = position
	get_parent().call_deferred("add_child", node)


func _drop_triangle() -> void:
	var scene: PackedScene = load(TRIANGLE_PATH)
	if scene == null:
		return
	var triangle: Node2D = scene.instantiate()
	triangle.kind = "yellow" if randf() < 0.5 else "green"
	var landing_y: float = _find_drop_ground_y()
	triangle.global_position = Vector2(global_position.x, minf(global_position.y + 20.0, landing_y - 32.0))
	triangle.set("target_ground_y", landing_y)
	get_parent().call_deferred("add_child", triangle)


func _find_drop_ground_y() -> float:
	if not is_inf(ground_y):
		return ground_y
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var start: Vector2 = global_position + Vector2(0.0, 36.0)
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(start, start + Vector2(0.0, 1600.0))
	query.exclude = [get_rid()]
	var hit: Dictionary = space.intersect_ray(query)
	if not hit.is_empty():
		return (hit["position"] as Vector2).y
	return global_position.y + 220.0


func _flash() -> void:
	modulate = Color(1.0, 0.4, 0.4)
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.15)


func _on_body_entered(body: Node2D) -> void:
	if dead:
		return
	# with the scarab up, flying into him is suicide
	if body.has_method("beetle_active") and body.beetle_active():
		_take(999)
		return
	if body.has_method("take_damage"):
		body.take_damage(CONTACT_DAMAGE)
