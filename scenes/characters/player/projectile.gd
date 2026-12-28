extends Area2D

## Fast enough to actually outrun the runner and catch what is ahead of him: at
## the old 320 it barely outpaced his own 250-540 run speed.
const SPEED := 900.0
const LIFETIME := 1.6
const DAMAGE := 1
const HOMING_TURN_RATE := 5.0
const HOMING_RANGE := 1400.0

var direction := 1.0
var age := 0.0
var homing := false
var homing_direction := Vector2.RIGHT
var target: Node2D

func _ready() -> void:
	add_to_group("player_attacks")
	homing_direction = Vector2(direction, 0.0)
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	age += delta
	if homing:
		_update_target()
		if is_instance_valid(target):
			var desired := (_target_point(target) - global_position).normalized()
			var max_turn := HOMING_TURN_RATE * delta
			var angle_diff := wrapf(desired.angle() - homing_direction.angle(), -PI, PI)
			homing_direction = homing_direction.rotated(clampf(angle_diff, -max_turn, max_turn)).normalized()
		else:
			homing_direction = Vector2(direction, 0.0)
		global_position += homing_direction * SPEED * delta
	else:
		global_position.x += direction * SPEED * delta

	if age >= LIFETIME:
		queue_free()


func _update_target() -> void:
	if is_instance_valid(target):
		var distance := global_position.distance_to(_target_point(target))
		if distance <= HOMING_RANGE and target.has_method("take_hit"):
			return
	target = null
	var nearest := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var candidate := enemy as Node2D
		if candidate == null or not candidate.has_method("take_hit"):
			continue
		var offset := _target_point(candidate) - global_position
		if offset.length() > HOMING_RANGE:
			continue
		# Prefer enemies broadly in the shot direction, but allow an enemy directly
		# above/below or slightly behind if that is the only valid homing target.
		var directional_penalty: float = 0.0 if offset.x * direction > 0.0 else HOMING_RANGE * 0.6
		var score: float = offset.length() + directional_penalty
		if score < nearest:
			nearest = score
			target = candidate


func _target_point(enemy: Node2D) -> Vector2:
	var shape_node: CollisionShape2D = enemy.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node != null:
		return shape_node.global_position
	return enemy.global_position


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemies") and area.has_method("take_hit_from_projectile"):
		area.take_hit_from_projectile(DAMAGE)
		get_tree().call_group("hud", "record_shot_hit")
		queue_free()
		return
	if area.is_in_group("bolts") or area.is_in_group("enemy_projectiles"):
		if area.has_method("take_hit"):
			area.call("take_hit", DAMAGE)
		else:
			area.queue_free()
		get_tree().call_group("hud", "record_projectile_deflected")
		queue_free()
		return
	if area.has_method("take_hit") and (area.is_in_group("enemies") or area.is_in_group("breakables")):
		area.take_hit(DAMAGE)
		get_tree().call_group("hud", "record_shot_hit")
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("breakables") or not body.has_method("take_hit"):
		return
	body.take_hit(DAMAGE)
	get_tree().call_group("hud", "record_shot_hit")
	queue_free()
