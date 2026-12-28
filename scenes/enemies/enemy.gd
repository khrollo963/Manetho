class_name Mummy
extends Area2D
##
## It paces back and forth along the slab the level placed it on, hurting Manetho
## on contact. One melee swing (4 damage) or two bolts (1 each) destroy it.
##
## The level sets `patrol_left` / `patrol_right` to the edges of its slab, so it
## never strolls off into a pit. Left at their defaults it just walks left, the
## way the old endless arena used it.

const SPEED := 150.0
## A ground enemy: two bolts fizzle it, one melee swing flattens it.
const MAX_HEALTH := 2
const MELEE_DAMAGE := 4
const PROJECTILE_DAMAGE := 1
const CONTACT_DAMAGE := 1
const POINTS := 15
const DESPAWN_BEHIND := 1000.0
const FALL_LIMIT_Y := 1500.0

## The mummies guard Manetho's own name: every so often one of them leaves a
## cartouche of AMUN behind for him to run over.
const LETTER_SCENE: PackedScene = preload("res://scenes/pickups/letter.tscn")
const LetterScript := preload("res://scenes/pickups/letter.gd")
const LETTER_DROP_CHANCE := 0.20

var health := MAX_HEALTH
var dead := false
var has_hit_player := false
var direction := -1.0
var patrol_left := -INF
var patrol_right := INF

@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	add_to_group("enemies")
	body_entered.connect(_on_body_entered)
	sprite.play("walk")
	_face(direction)


func _physics_process(delta: float) -> void:
	if dead:
		return

	position.x += direction * SPEED * delta

	if position.x <= patrol_left:
		position.x = patrol_left
		_face(1.0)
	elif position.x >= patrol_right:
		position.x = patrol_right
		_face(-1.0)

	_purge_if_behind()


func _face(dir: float) -> void:
	direction = dir
	sprite.flip_h = dir < 0.0


## Frees the mummy once it is well behind the runner, or if it somehow falls.
func _purge_if_behind() -> void:
	if global_position.y > FALL_LIMIT_Y:
		queue_free()
		return
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	if player and global_position.x < player.global_position.x - DESPAWN_BEHIND:
		queue_free()


# --- damage ------------------------------------------------------------------

## Called by Manetho's bolts.
func take_hit(amount: int = PROJECTILE_DAMAGE) -> void:
	_take(amount)


## Called by Manetho's melee swing.
func take_melee_hit() -> void:
	_take(MELEE_DAMAGE)


## Called by the green triangle; no points, no drop.
func wipe_out() -> void:
	if dead:
		return
	dead = true
	queue_free()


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
	dead = true
	get_tree().call_group("hud", "add_kill", POINTS)
	_drop_letter()
	queue_free()


## True while Manetho is carrying the scarab.
func _beetle_rage() -> bool:
	var player: Node = get_tree().get_first_node_in_group("player")
	return player != null and player.has_method("beetle_active") and player.beetle_active()


## A cartouche, roughly one mummy in five.
func _drop_letter() -> void:
	if randf() >= LETTER_DROP_CHANCE:
		return
	var node: Node2D = LETTER_SCENE.instantiate()
	node.letter = LetterScript.LETTERS[randi() % LetterScript.LETTERS.size()]
	node.position = position
	get_parent().call_deferred("add_child", node)


func _flash() -> void:
	sprite.modulate = Color(1.0, 0.4, 0.4)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.15)


## Damages Manetho once, then lets him run on past. With the scarab up, the mummy
## is the one that dies.
func _on_body_entered(body: Node2D) -> void:
	if dead or has_hit_player:
		return
	if body.has_method("beetle_active") and body.beetle_active():
		has_hit_player = true
		_take(999)
		return
	if body.has_method("take_damage"):
		has_hit_player = true
		body.take_damage(CONTACT_DAMAGE)
