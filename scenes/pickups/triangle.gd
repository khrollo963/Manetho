extends Area2D

## Dropped by a fallen wizard. Yellow grants temporary invincibility; green wipes
## out nearby enemies.
##
## It falls until it finds a real surface (the runner's ground height changes, so
## it probes with a short downward ray rather than a hard-coded Y), then stays put
## for Manetho to run into.

const GRAVITY := 900.0
const MAX_FALL_SPEED := 700.0
const DRIFT_SPEED := 45.0
const INVINCIBLE_TIME := 6.0
const WIPE_RANGE := 1100.0
const DESPAWN_BEHIND := 1000.0
const PROBE_MARGIN := 6.0

const HALF_WIDTH := 15.0
const HALF_HEIGHT := 13.0

const GOLD := Color(1.0, 0.84, 0.24)
const GREEN := Color(0.34, 1.0, 0.44)
const OUTLINE := Color(0.06, 0.05, 0.12)

var kind := "yellow"
var target_ground_y: float = INF
var vel_y := 0.0
var landed := false
var used := false
var art: Node2D


func _ready() -> void:
	add_to_group("pickups")
	body_entered.connect(_on_body_entered)
	_build_art()


func _physics_process(delta: float) -> void:
	if used:
		return

	if landed:
		global_position.x -= DRIFT_SPEED * delta
		_purge_if_behind()
		return

	vel_y = minf(vel_y + GRAVITY * delta, MAX_FALL_SPEED)
	var probe_from := global_position + Vector2(0, HALF_HEIGHT)
	var ground: float = _ray_down(probe_from, vel_y * delta + PROBE_MARGIN)
	if not is_inf(target_ground_y) and global_position.y + vel_y * delta >= target_ground_y - HALF_HEIGHT:
		ground = minf(ground, target_ground_y)

	if ground < INF:
		global_position.y = ground - HALF_HEIGHT
		landed = true
		vel_y = 0.0
	else:
		global_position.y += vel_y * delta

	_purge_if_behind()


func _purge_if_behind() -> void:
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	if player and global_position.x < player.global_position.x - DESPAWN_BEHIND:
		queue_free()


## Y of the first solid surface directly below `from`, or INF if none within reach.
func _ray_down(from: Vector2, distance: float) -> float:
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, distance))
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return INF
	return (hit["position"] as Vector2).y


func _on_body_entered(body: Node2D) -> void:
	if used or not body.has_method("take_damage"):
		return
	used = true
	if kind == "yellow":
		if body.has_method("start_invincible"):
			body.start_invincible(INVINCIBLE_TIME)
	else:
		_wipe_enemies()
	_pop()


## Clears every enemy on the track, near or far. That is what "eliminate all"
## means, and feeling briefly unstoppable is the entire point of the pickup.
func _wipe_enemies() -> void:
	var cleared := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.has_method("wipe_out"):
			enemy.wipe_out()
			cleared += 1
	print("green triangle eliminated ", cleared, " enemies")


func _pop() -> void:
	queue_free()


# --- art ---------------------------------------------------------------------

func _build_art() -> void:
	art = Node2D.new()
	add_child(art)

	var outline := Polygon2D.new()
	outline.polygon = _triangle(HALF_WIDTH + 3.0, HALF_HEIGHT + 3.0)
	outline.color = OUTLINE
	art.add_child(outline)

	var face := Polygon2D.new()
	face.polygon = _triangle(HALF_WIDTH, HALF_HEIGHT)
	face.color = GOLD if kind == "yellow" else GREEN
	art.add_child(face)


func _triangle(half_w: float, half_h: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.0, -half_h),
		Vector2(half_w, half_h),
		Vector2(-half_w, half_h),
	])
