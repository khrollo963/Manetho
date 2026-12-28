class_name AmunLetter
extends Area2D

## A cartouche letter of the name AMUN, dropped by mummies and wizards.
##
## The mummies of Manetho's tomb guard his own name. Every so often a fallen one
## leaves a piece of it behind, and the HUD lights that letter up in its AMUN
## strip. Completing all four is the biggest payoff in the run: the name of the
## god is made whole, and Manetho is restored and wreathed in power.

const LETTERS := ["A", "M", "U", "N"]

## Loaded lazily rather than preloaded: these were authored as loose PNGs, and a
## preload would tie the script's own parse to their import having finished.
const ART_PATHS := {
	"A": "res://assets/generated/amun_letter_a.png",
	"M": "res://assets/generated/amun_letter_m.png",
	"U": "res://assets/generated/amun_letter_u.png",
	"N": "res://assets/generated/amun_letter_n.png",
}

const ART_SCALE := 0.62
const BOB_HEIGHT := 11.0
const BOB_SPEED := 2.5
const WOBBLE_SPEED := 1.7
const WOBBLE_ANGLE := 0.10
const GLOW_PAD := 1.8
const DESPAWN_BEHIND := 1100.0

var letter := "A"
var base_y := 0.0
var time := 0.0
var collected := false
var face: Sprite2D
var glow: Sprite2D


func _ready() -> void:
	add_to_group("pickups")
	add_to_group("letters")
	body_entered.connect(_on_body_entered)
	base_y = position.y
	_build_art()


func _physics_process(delta: float) -> void:
	if collected:
		return
	time += delta
	position.y = base_y + sin(time * BOB_SPEED) * BOB_HEIGHT
	face.rotation = sin(time * WOBBLE_SPEED) * WOBBLE_ANGLE
	glow.rotation = face.rotation
	glow.modulate.a = 0.22 + 0.14 * sin(time * BOB_SPEED * 1.3)
	_purge_if_behind()


func _purge_if_behind() -> void:
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	if player and global_position.x < player.global_position.x - DESPAWN_BEHIND:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if collected or not body.has_method("take_damage"):
		return
	collected = true
	get_tree().call_group("hud", "collect_letter", letter)
	queue_free()


# --- art ---------------------------------------------------------------------

func _build_art() -> void:
	var tex: Texture2D = load(ART_PATHS.get(letter, ART_PATHS["A"])) as Texture2D
	if tex == null:
		return

	glow = Sprite2D.new()
	glow.texture = tex
	glow.modulate = Color(1.0, 0.88, 0.45, 0.28)
	glow.z_index = -1
	add_child(glow)

	face = Sprite2D.new()
	face.texture = tex
	add_child(face)

	for node in [face, glow]:
		node.scale = Vector2.ONE * ART_SCALE * (GLOW_PAD if node == glow else 1.0)
