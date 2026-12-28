class_name AnubisVase
extends Area2D

## The jackal-headed vase from the tomb sheet.
##
## Two bolts, or a single melee swing, shatter it - and what spills out of it is a
## triple jump for six seconds. It is the only reward in the run that asks him to
## stop and attack something rather than simply run into it.

const TILESET: Texture2D = preload("res://sprites/platforms/tileset_tomb.png")

## The left vase of the sheet's pair, the jackal-headed one. Its neighbour is
## pharaoh-headed and stays purely decorative.
const REGION := Rect2(136, 112, 30, 51)

const MAX_HEALTH := 2
const MELEE_DAMAGE := 2
const PROJECTILE_DAMAGE := 1
const POINTS := 120

const SHARD_COUNT := 8
const SHARD_TIME := 0.5
const CLAY := Color(0.73, 0.63, 0.49)
const GOLD := Color(0.949, 0.776, 0.290)
const DISPLAY_SCALE := 2.0
const BOB_HEIGHT := 3.0
const BOB_SPEED := 2.4

var health := MAX_HEALTH
var broken := false
var time := 0.0
var base_y := 0.0
var face: Sprite2D
var aura: Polygon2D


func _ready() -> void:
	add_to_group("breakables")
	collision_layer = 4
	collision_mask = 3
	base_y = position.y
	_build_art()


func _process(delta: float) -> void:
	if broken:
		return
	time += delta
	position.y = base_y + sin(time * BOB_SPEED) * BOB_HEIGHT
	if aura != null:
		aura.modulate.a = 0.44 + 0.16 * sin(time * BOB_SPEED * 1.4)
		face.scale = Vector2.ONE * DISPLAY_SCALE * (1.0 + 0.035 * sin(time * BOB_SPEED))


# --- damage ------------------------------------------------------------------

## Called by Manetho's bolts.
func take_hit(amount: int = PROJECTILE_DAMAGE) -> void:
	_take(amount)


## Called by Manetho's melee swing.
func take_melee_hit() -> void:
	_take(MELEE_DAMAGE)


func take_hit_from_melee() -> void:
	_take(MELEE_DAMAGE)


## Called by the player's hitbox overlap fallback. Makes melee robust to Area2D
## monitoring order and avoids requiring a signal on the vase itself.
func receive_melee_hit() -> void:
	_take(MELEE_DAMAGE)


func _take(amount: int) -> void:
	if broken:
		return
	health -= amount
	if health > 0:
		_flash_red()
		_shudder()
		return
	_shatter()


func _shatter() -> void:
	broken = true
	monitoring = false
	var player: Node = get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("start_triple_jump"):
		player.start_triple_jump()
	get_tree().call_group("hud", "add_points", POINTS)
	get_tree().call_group("hud", "announce_buff", "ANUBIS VASE", "TRIPLE JUMP")
	_burst_shards()
	face.visible = false
	aura.visible = false
	var tween := create_tween()
	tween.tween_interval(SHARD_TIME + 0.15)
	tween.tween_callback(queue_free)


## A little clay and gold flying outward, so breaking it reads as breaking.
func _burst_shards() -> void:
	for i in SHARD_COUNT:
		var shard := Polygon2D.new()
		shard.polygon = PackedVector2Array([Vector2(0, -4), Vector2(5, 3), Vector2(-4, 4)])
		shard.color = GOLD if i % 3 == 0 else CLAY
		shard.position = Vector2(randf_range(-7.0, 7.0), randf_range(-22.0, 6.0))
		add_child(shard)
		var flight := Vector2(randf_range(-95.0, 95.0), randf_range(-160.0, -30.0))
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(shard, "position", shard.position + flight, SHARD_TIME)
		tween.tween_property(shard, "rotation", randf_range(-5.0, 5.0), SHARD_TIME)
		tween.tween_property(shard, "modulate:a", 0.0, SHARD_TIME)


func _flash_red() -> void:
	face.modulate = Color(1.0, 0.22, 0.18)
	var flash: Tween = create_tween()
	flash.tween_property(face, "modulate", Color.WHITE, 0.20)


func _shudder() -> void:
	face.modulate = Color(1.0, 0.62, 0.55)
	var home := face.position
	var tween := create_tween()
	tween.tween_property(face, "position:x", home.x + 3.0, 0.05)
	tween.tween_property(face, "position:x", home.x - 3.0, 0.05)
	tween.tween_property(face, "position:x", home.x, 0.06)
	tween.parallel().tween_property(face, "modulate", Color.WHITE, 0.16)


# --- art ---------------------------------------------------------------------

func _build_art() -> void:
	# Soft gold halo and a second, larger warm glow separate the rare artifact
	# from ordinary tomb decoration even against the sandstone platform.
	aura = Polygon2D.new()
	var points := PackedVector2Array()
	for i in 28:
		var angle := TAU * float(i) / 28.0
		points.append(Vector2(cos(angle), sin(angle)) * 44.0)
	aura.polygon = points
	aura.color = Color(1.0, 0.68, 0.12, 0.50)
	aura.position.y = -REGION.size.y * 0.55
	aura.z_index = -1
	add_child(aura)

	var tex := AtlasTexture.new()
	tex.atlas = TILESET
	tex.region = REGION

	face = Sprite2D.new()
	face.texture = tex
	face.scale = Vector2.ONE * DISPLAY_SCALE
	# the node sits at his feet; enlarged art stands directly on the slab
	face.position.y = -REGION.size.y * DISPLAY_SCALE * 0.5
	add_child(face)

	var glint := Polygon2D.new()
	glint.polygon = PackedVector2Array([Vector2(0, -9), Vector2(3, -3), Vector2(9, 0), Vector2(3, 3), Vector2(0, 9), Vector2(-3, 3), Vector2(-9, 0), Vector2(-3, -3)])
	glint.color = Color(1.0, 0.94, 0.62, 0.95)
	glint.position = Vector2(13.0, -REGION.size.y * DISPLAY_SCALE - 4.0)
	glint.z_index = 1
	add_child(glint)
	var twinkle := create_tween().set_loops()
	twinkle.tween_property(glint, "scale", Vector2.ONE * 0.25, 0.42)
	twinkle.tween_property(glint, "scale", Vector2.ONE, 0.42)
