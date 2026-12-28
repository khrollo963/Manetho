class_name Ankh
extends Area2D

## A floating ankh — heals Manetho and pays a bounty.
##
## The tomb tileset has no clean ankh glyph (the old scene pointed at a fragment
## of a wrapped-mummy tile), so the art is built in code: a gold ring on a cross.
## Swap `_build_art()` for a Sprite2D whenever real art exists.

const HEAL := 1
const POINTS := 100
const BOB_HEIGHT := 9.0
const BOB_SPEED := 2.4
const PULSE_SPEED := 2.0
const DESPAWN_BEHIND := 1000.0

const GOLD := Color(0.97, 0.80, 0.28)

var base_y := 0.0
var time := 0.0
var collected := false
var level_collector: Callable = Callable()
var art: Node2D


func _ready() -> void:
	add_to_group("pickups")
	body_entered.connect(_on_body_entered)
	base_y = position.y
	_build_art()


func _physics_process(delta: float) -> void:
	if collected:
		return
	time += delta
	position.y = base_y + sin(time * BOB_SPEED) * BOB_HEIGHT
	art.scale.x = 0.86 + 0.14 * absf(sin(time * PULSE_SPEED))
	_purge_if_behind()


func _purge_if_behind() -> void:
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	if player and global_position.x < player.global_position.x - DESPAWN_BEHIND:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if collected or not body.has_method("heal"):
		return
	if level_collector.is_valid():
		level_collector.call(body, self)
	collected = true
	body.heal(HEAL)
	get_tree().call_group("hud", "add_points", POINTS)
	get_tree().call_group("hud", "add_ankh")
	queue_free()


# --- art ---------------------------------------------------------------------

func _build_art() -> void:
	art = Node2D.new()
	add_child(art)

	var stem := Polygon2D.new()
	stem.polygon = _box(-3.5, -2.0, 7.0, 27.0)
	stem.color = GOLD
	art.add_child(stem)

	var crossbar := Polygon2D.new()
	crossbar.polygon = _box(-12.5, -2.0, 25.0, 6.5)
	crossbar.color = GOLD
	art.add_child(crossbar)

	var loop := Line2D.new()
	loop.width = 5.0
	loop.default_color = GOLD
	loop.closed = true
	loop.joint_mode = Line2D.LINE_JOINT_ROUND
	loop.begin_cap_mode = Line2D.LINE_CAP_ROUND
	loop.end_cap_mode = Line2D.LINE_CAP_ROUND
	var points := PackedVector2Array()
	for i in 20:
		var angle := TAU * float(i) / 20.0
		points.append(Vector2(cos(angle) * 9.5, -13.0 + sin(angle) * 9.5))
	loop.points = points
	art.add_child(loop)


func _box(x: float, y: float, w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(x, y),
		Vector2(x + w, y),
		Vector2(x + w, y + h),
		Vector2(x, y + h),
	])
