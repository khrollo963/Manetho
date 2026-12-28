class_name ToKnowEnemy
extends Area2D

var health: int = 1
var level: ToKnowLevel
var kind: StringName = &"skeleton"
var feedback: Label
var feedback_tween: Tween
var damage_flash_timer: float = 0.0
var patrol_origin_x: float = 0.0
var patrol_direction: float = 1.0
var patrol_range: float = 0.0
var attack_animation_timer: float = 0.0


func take_hit(amount: int = 1) -> void:
	if health <= 0:
		return
	health -= amount
	damage_flash_timer = 0.18
	if health <= 0:
		if is_instance_valid(level):
			level.register_enemy_defeat(kind)
		queue_free()
	else:
		_show_damage_feedback()


func take_melee_hit() -> void:
	take_hit(1)


func take_hit_from_projectile(amount: int) -> void:
	take_hit(amount)


func _show_damage_feedback() -> void:
	if feedback == null:
		feedback = Label.new()
		feedback.text = "-%d" % 1
		feedback.position = Vector2(-14.0, -52.0)
		feedback.add_theme_color_override("font_color", Color(1.0, 0.45, 0.32))
		feedback.add_theme_font_size_override("font_size", 24)
		add_child(feedback)
	else:
		feedback.visible = true
	if feedback_tween != null and feedback_tween.is_running():
		feedback_tween.kill()
	feedback.position.y = -52.0
	feedback.visible = true
	feedback_tween = create_tween()
	feedback_tween.tween_property(feedback, "position:y", -76.0, 0.32)
	feedback_tween.tween_callback(func() -> void:
		if is_instance_valid(feedback):
			feedback.position.y = -52.0
			feedback.visible = false
	)
