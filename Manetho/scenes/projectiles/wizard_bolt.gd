extends Area2D

## Loose homing rather than laser-guided. A bolt that can turn inside a 50px
## radius cannot be dodged at all, which was survivable only while wizards flew
## straight past - now that they hold their range it would mean a guaranteed hit
## every couple of seconds.
const SPEED := 220.0
const TURN_RATE := 0.75
const AIM_OFFSET := Vector2(0, -60)
const LIFETIME := 2.8
const DAMAGE := 1
const MAX_DISTANCE := 1100.0

var direction_vec := Vector2.LEFT
var age: float = 0.0
var player: Node2D
var done: bool = false
var spawn_position: Vector2 = Vector2.ZERO

func _ready() -> void:
	add_to_group("bolts")
	spawn_position = global_position
	player = get_tree().get_first_node_in_group("player") as Node2D
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	_aim_at_player()


## Recalculate after the firing wizard assigns the projectile's world position.
func aim_from_current_position() -> void:
	player = get_tree().get_first_node_in_group("player") as Node2D
	spawn_position = global_position
	_aim_at_player()


func _aim_at_player() -> void:
	if is_instance_valid(player):
		var target: Vector2 = player.global_position + AIM_OFFSET
		direction_vec = (target - global_position).normalized()

func _physics_process(delta):
	if done:
		return
	age += delta

	# home toward Manetho's chest
	if is_instance_valid(player):
		var target: Vector2 = player.global_position + AIM_OFFSET
		var desired: float = (target - global_position).angle()
		var current: float = direction_vec.angle()
		var diff: float = wrapf(desired - current, -PI, PI)
		var step: float = clampf(diff, -TURN_RATE * delta, TURN_RATE * delta)
		direction_vec = Vector2.from_angle(current + step)

	global_position += direction_vec * SPEED * delta

	# Check contacts per frame as well as signals so slower bolts stay reliable.
	for body in get_overlapping_bodies():
		if body.has_method("take_damage"):
			body.take_damage(DAMAGE)
			_pop()
			return
	for area in get_overlapping_areas():
		if area.is_in_group("player_attacks") and area.monitoring:
			_pop(true)
			return
		if area.is_in_group("player_attacks") and area.has_method("get_parent"):
			var attack_owner: Node = area.get_parent()
			if attack_owner != null and attack_owner.has_method("take_hit"):
				_pop(true)
				return

	if age >= LIFETIME or global_position.distance_to(spawn_position) >= MAX_DISTANCE:
		_pop()


func take_melee_hit() -> void:
	_pop(true)


func take_hit(_amount: int = 1) -> void:
	_pop(true)


func _on_area_entered(area: Area2D) -> void:
	if done:
		return
	if area.is_in_group("player_attacks"):
		_pop(true)
	elif area.has_method("take_hit_from_melee"):
		_pop(true)


func _on_body_entered(body: Node2D) -> void:
	if done:
		return
	if body.is_in_group("player_attacks"):
		_pop(true)


func _pop(deflected: bool = false) -> void:
	if done:
		return
	done = true
	if deflected:
		get_tree().call_group("hud", "record_projectile_deflected")
	queue_free()
