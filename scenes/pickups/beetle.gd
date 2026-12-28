class_name Beetle
extends Area2D

## The scarab from the tomb sheet, and the most violent thing he can pick up.
##
## While it is up, everything he touches dies and every hit he lands is a killing
## blow - mummies, wizards, anything at all. It is deliberately short-lived,
## because 8 seconds of being untouchable is already a long time.

const TILESET: Texture2D = preload("res://sprites/platforms/tileset_tomb.png")

## Measured off the sheet by isolating the beetle's teal carapace and gold legs
## from the flat navy wall behind it, which an alpha-only scan cannot separate.
const REGION := Rect2(128, 64, 32, 32)

const ART_SCALE := 1.5
const BOB_HEIGHT := 9.0
const BOB_SPEED := 3.4
const SCUTTLE_SPEED := 6.0
const GLOW_PAD := 1.85
const DESPAWN_BEHIND := 1100.0
const POINTS := 300

var base_y := 0.0
var time := 0.0
var collected := false
var face: Sprite2D
var glow: Sprite2D


func _ready() -> void:
	add_to_group("pickups")
	add_to_group("buffs")
	body_entered.connect(_on_body_entered)
	base_y = position.y
	_build_art()


func _physics_process(delta: float) -> void:
	if collected:
		return
	time += delta
	position.y = base_y + sin(time * BOB_SPEED) * BOB_HEIGHT
	# it scrabbles in the air rather than drifting like the jewels
	face.rotation = sin(time * SCUTTLE_SPEED) * 0.20
	glow.rotation = face.rotation
	glow.modulate.a = 0.20 + 0.12 * sin(time * BOB_SPEED * 1.4)
	_purge_if_behind()


func _purge_if_behind() -> void:
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	if player and global_position.x < player.global_position.x - DESPAWN_BEHIND:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if collected or not body.has_method("take_damage"):
		return
	collected = true
	if body.has_method("start_beetle"):
		body.start_beetle()
	get_tree().call_group("hud", "add_points", POINTS)
	get_tree().call_group("hud", "show_popup", POINTS)
	get_tree().call_group("hud", "announce_buff", "SCARAB", "INSTANT KILL")
	queue_free()


# --- art ---------------------------------------------------------------------

func _build_art() -> void:
	var tex := AtlasTexture.new()
	tex.atlas = TILESET
	tex.region = REGION

	glow = Sprite2D.new()
	glow.texture = tex
	glow.modulate = Color(1.0, 0.86, 0.42, 0.26)
	glow.z_index = -1
	glow.scale = Vector2.ONE * ART_SCALE * GLOW_PAD
	add_child(glow)

	face = Sprite2D.new()
	face.texture = tex
	face.scale = Vector2.ONE * ART_SCALE
	add_child(face)
