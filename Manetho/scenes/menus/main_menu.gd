extends Control

## Main menu. Each button opens a mode, the torches flicker for a bit of life, and
## the best run is read back out of the endless run's save file.

const SAVE_PATH := "user://manetho_scores.cfg"

const FLICKER_FAST := 0.30
const FLICKER_SLOW := 0.42
const FLICKER_DIM := Color(1.0, 0.86, 0.68, 1.0)
const FLICKER_BRIGHT := Color(1.0, 0.98, 0.92, 1.0)

@onready var story_button: Button = $Content/Stack/ModeButtons/StoryButton
@onready var endless_button: Button = $Content/Stack/ModeButtons/EndlessButton
@onready var best_label: Label = $Content/Stack/BestLabel
@onready var torch_one: TextureRect = $Torch1
@onready var torch_two: TextureRect = $Torch2


func _ready() -> void:
	story_button.pressed.connect(_on_story_pressed)
	endless_button.pressed.connect(_on_endless_pressed)
	endless_button.grab_focus()

	_show_best()
	_flicker(torch_one, 0.0)
	_flicker(torch_two, 0.19)


func _show_best() -> void:
	var cfg := ConfigFile.new()
	var best := 0
	if cfg.load(SAVE_PATH) == OK:
		best = cfg.get_value("scores", "best_metres", 0)
	best_label.text = "BEST RUN: %d M" % best if best > 0 else "BEST RUN: --"


## A looping brightness wobble, so the flame does not look pasted on.
func _flicker(torch: TextureRect, delay: float) -> void:
	var tween := create_tween().set_loops()
	if delay > 0.0:
		tween.tween_interval(delay)
	tween.tween_property(torch, "modulate", FLICKER_BRIGHT, FLICKER_FAST)
	tween.tween_property(torch, "modulate", FLICKER_DIM, FLICKER_SLOW)
	tween.tween_property(torch, "modulate", FLICKER_BRIGHT, FLICKER_FAST * 0.7)
	tween.tween_property(torch, "modulate", Color(1, 0.94, 0.8, 1), FLICKER_SLOW * 0.8)


func _on_story_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/story_mode.tscn")


func _on_endless_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/endless_run.tscn")
