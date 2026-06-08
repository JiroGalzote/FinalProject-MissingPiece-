
class_name InteractableObject
extends StaticBody2D

@export var object_id      : String = ""
@export var object_label   : String = "Object"
@export var hint_text      : String = "* Something here..."
@export var requires_key   : bool   = false
@export var locked_message : String = "* It's locked. I need a key."
@export var room_level     : int    = 1

@onready var prompt_label  : Label    = $PromptLabel
@onready var highlight     : CanvasItem = $Highlight

var is_done : bool = false
var _glow_tween : Tween = null

signal minigame_requested(object: InteractableObject)

func _ready() -> void:
	add_to_group("interactable")
	_hide_prompt()
	if highlight:
		highlight.hide()
	
	if prompt_label:
		prompt_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.5, 1.0))

func _is_locked() -> bool:
	if requires_key and not GameManager.has_key:
		return true
	if room_level == 2 and GameManager.unlocked_level < 2:
		return true
	if room_level == 3 and GameManager.unlocked_level < 3:
		return true
	if room_level == 4 and GameManager.unlocked_level < 4:
		return true
	return false

func interact() -> void:
	print("interact() called on: ", object_id)
	if is_done:
		DialogueManager.say("* Already searched here.")
		return
	if _is_locked():
		DialogueManager.say(locked_message)
		return
	minigame_requested.emit(self)
	var overlay := get_tree().get_first_node_in_group("minigame_overlay")
	if overlay and overlay.has_method("open"):
		if not minigame_requested.is_connected(overlay.open):
			print("Signal not connected — calling open() directly")
			overlay.open(self)

func get_hint() -> String:
	return hint_text

func on_minigame_complete() -> void:
	is_done = true
	_hide_prompt()
	if highlight:
		highlight.hide()
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(0.7, 0.7, 0.7, 1.0), 0.4)
	var piece_idx := GameManager.object_piece_index(object_id)
	if piece_idx >= 0:
		GameManager.collect_piece(piece_idx)

func _show_prompt() -> void:
	if prompt_label:
		var lbl := object_label if object_label != "" else object_id
		prompt_label.text = "[ E ]  " + lbl
		prompt_label.show()
	if highlight:
		highlight.show()
		if _glow_tween:
			_glow_tween.kill()
		_glow_tween = create_tween()
		_glow_tween.set_loops()
		_glow_tween.tween_property(highlight, "modulate:a", 0.6, 0.6)
		_glow_tween.tween_property(highlight, "modulate:a", 0.15, 0.6)

func _hide_prompt() -> void:
	if prompt_label:
		prompt_label.hide()
	if highlight:
		highlight.hide()
		if _glow_tween:
			_glow_tween.kill()
			_glow_tween = null
