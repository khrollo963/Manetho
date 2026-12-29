extends Area2D

const SPEED := 200.0
const LIFETIME := 4.0
const DAMAGE := 2

var age := 0.0

func _ready():
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	age += delta
	position.x -= SPEED * delta
	if age >= LIFETIME:
		queue_free()

func _on_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage(DAMAGE)
		queue_free()
