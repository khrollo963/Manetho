class_name ToKnowProjectile
extends Area2D

var velocity: Vector2 = Vector2.ZERO
var age: float = 0.0

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	add_to_group("enemy_projectiles")
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	age += delta
	rotation = velocity.angle()
	global_position += velocity * delta
	if age > 8.0:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_attacks"):
		return
	if area.is_in_group("enemies") or area.is_in_group("enemy_projectiles"):
		queue_free()

