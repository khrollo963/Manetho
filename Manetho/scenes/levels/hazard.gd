class_name RunnerHazard
extends Area2D

## A damaging obstacle in the endless run.
##
## Deliberately non-solid: clipping one costs health and nothing else, so the run
## keeps its flow. A solid block would pin the player against a wall while the
## camera carried on without him.
##
## It is faced with the tomb's own dark stone so it reads as a block of the
## corridor rather than an abstract red rectangle, and framed in painted
## terracotta so it still reads as danger at a glance.

const DAMAGE := 1
const TILESET: Texture2D = preload("res://sprites/platforms/tileset_tomb.png")
const STONE_TILE := Rect2i(96, 62, 32, 32)
const EDGE_COLOUR := Color(0.06, 0.05, 0.12)

## One seamless dark-stone tile per process, shared by every hazard.
static var _tile: ImageTexture

## Set these before adding the node to the tree.
var hazard_size := Vector2(48.0, 72.0)
var hazard_colour := Color(0.784, 0.243, 0.161)


func _ready() -> void:
	add_to_group("hazards")

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = hazard_size
	shape.shape = rect
	add_child(shape)

	# an outer dark edge, then the painted warning rim
	_edge(7.0, EDGE_COLOUR)
	_edge(3.0, hazard_colour)

	var face := TextureRect.new()
	face.texture = _stone_tile()
	face.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	face.stretch_mode = TextureRect.STRETCH_TILE
	face.position = -hazard_size * 0.5
	face.size = hazard_size
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(face)

	body_entered.connect(_on_body_entered)


func _edge(grow: float, colour: Color) -> void:
	var poly := Polygon2D.new()
	poly.polygon = _box(hazard_size + Vector2(grow, grow))
	poly.color = colour
	add_child(poly)


## Cuts one tile of dark tomb stone out of the sheet and keeps it. Giving the tile
## its own texture is what makes the repeat clean.
func _stone_tile() -> ImageTexture:
	if _tile != null:
		return _tile
	var source := TILESET.get_image()
	var img := Image.create_empty(STONE_TILE.size.x, STONE_TILE.size.y, false, Image.FORMAT_RGBA8)
	img.blit_rect(source, STONE_TILE, Vector2i.ZERO)
	_tile = ImageTexture.create_from_image(img)
	return _tile


func _box(size: Vector2) -> PackedVector2Array:
	var half := size * 0.5
	return PackedVector2Array([
		Vector2(-half.x, -half.y),
		Vector2(half.x, -half.y),
		Vector2(half.x, half.y),
		Vector2(-half.x, half.y),
	])


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(DAMAGE)
