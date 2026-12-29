class_name Gem
extends Area2D

## A jewel pickup, cut straight out of the tomb tileset.
##
## The three jewels in that sheet are the whole reason this class exists:
##   * the blue sapphire distorts time - everything slows to a crawl while
##     Manetho keeps the green rendition of his own sprite up, so the world
##     visibly reads as "wrong"
##   * the red ruby is the rare one: it widens his health bar by a heart and
##     buys him one resurrection
##   * the violet diamond is the common consolation prize, pure points
##
## Gems float where the level puts them and bob on the spot, so they read as
## treasure rather than debris.

const TILESET: Texture2D = preload("res://sprites/platforms/tileset_tomb.png")

## Exact rects measured off the sheet. The sapphire and the ruby sit side by side
## under the scarab; the diamond is down in the sand at the bottom.
const REGIONS := {
	"blue": Rect2(197, 66, 20, 27),
	"red": Rect2(166, 66, 20, 27),
	"violet": Rect2(167, 225, 20, 20),
}

const ART_SCALE := 1.6
const BOB_HEIGHT := 10.0
const BOB_SPEED := 2.2
const PULSE_SPEED := 2.6
const GLOW_PAD := 1.9
const DESPAWN_BEHIND := 1100.0

const POINTS := {
	"blue": 250,
	"red": 750,
	"violet": 150,
}

const SLOW_TIME := 5.0

var kind := "blue"
var base_y := 0.0
var time := 0.0
var collected := false
var face: Sprite2D
var glow: Sprite2D


func _ready() -> void:
	add_to_group("pickups")
	add_to_group("gems")
	body_entered.connect(_on_body_entered)
	base_y = position.y
	_build_art()


func _physics_process(delta: float) -> void:
	if collected:
		return
	time += delta
	position.y = base_y + sin(time * BOB_SPEED) * BOB_HEIGHT
	var pulse := 1.0 + 0.10 * sin(time * PULSE_SPEED)
	face.scale = Vector2.ONE * ART_SCALE * pulse
	glow.scale = Vector2.ONE * ART_SCALE * GLOW_PAD * pulse
	glow.modulate.a = 0.20 + 0.12 * sin(time * PULSE_SPEED + 1.0)
	_purge_if_behind()


func _purge_if_behind() -> void:
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	if player and global_position.x < player.global_position.x - DESPAWN_BEHIND:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if collected or not body.has_method("take_damage"):
		return
	collected = true
	match kind:
		"blue":
			if body.has_method("start_slow_time"):
				body.start_slow_time(SLOW_TIME)
		"red":
			if body.has_method("grant_extra_heart"):
				body.grant_extra_heart()
			if body.has_method("grant_resurrection"):
				body.grant_resurrection()
		_:
			pass
	get_tree().call_group("hud", "add_points", POINTS.get(kind, 100))
	get_tree().call_group("hud", "show_popup", POINTS.get(kind, 100))
	get_tree().call_group("hud", "add_gem", kind)
	queue_free()


# --- art ---------------------------------------------------------------------

func _build_art() -> void:
	var region: Rect2 = REGIONS.get(kind, REGIONS["violet"])

	var tex := AtlasTexture.new()
	tex.atlas = TILESET
	tex.region = region

	glow = Sprite2D.new()
	glow.texture = tex
	glow.modulate = Color(1.0, 0.95, 0.7, 0.25)
	glow.z_index = -1
	add_child(glow)

	face = Sprite2D.new()
	face.texture = tex
	add_child(face)
