

extends Node

signal dialogue_finished

var dialogue_box   : PanelContainer = null
var dialogue_label : RichTextLabel = null
var cursor_blink   : Label = null

var _type_timer  : float = 0.0
var _type_speed  : float = 0.03
var _full_text   : String = ""
var _visible_idx : int   = 0
var _is_typing   : bool  = false

func setup(box: PanelContainer, label: RichTextLabel, cursor: Label) -> void:
	dialogue_box   = box
	dialogue_label = label
	cursor_blink   = cursor

func say(text: String) -> void:
	_full_text   = text
	_visible_idx = 0
	_is_typing   = true
	if dialogue_label:
		dialogue_label.text = ""
	if dialogue_box:
		dialogue_box.show()

func say_instant(text: String) -> void:
	_is_typing = false
	if dialogue_label:
		dialogue_label.text = text
	if dialogue_box:
		dialogue_box.show()

func clear() -> void:
	_is_typing = false
	if dialogue_label:
		dialogue_label.text = ""

func _process(delta: float) -> void:
	if not _is_typing:
		return
	_type_timer -= delta
	if _type_timer <= 0.0:
		_type_timer = _type_speed
		_visible_idx += 1
		if dialogue_label:
			dialogue_label.text = _full_text.substr(0, _visible_idx)
		if _visible_idx >= _full_text.length():
			_is_typing = false
			dialogue_finished.emit()
