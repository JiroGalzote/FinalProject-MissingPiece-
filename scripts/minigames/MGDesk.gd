extends VBoxContainer
signal completed
signal dialogue_updated(text: String)
signal count_updated(text: String)

func _ready() -> void:
	_build_ui()
	dialogue_updated.emit("* Scattered papers. Examine carefully.")

func _build_ui() -> void:
	var opts := ["EXAMINE NOTES","CHECK DRAWER","LOOK UNDER KEYBOARD"]
	var msgs := ["* Old receipts and doodles.","* Pens, sticky notes.","* A key taped underneath!"]
	for i in range(3):
		var b := Button.new()
		b.text = opts[i]
		b.pressed.connect(_on_action.bind(i, b, msgs[i]))
		add_child(b)

func _on_action(idx: int, btn: Button, msg: String) -> void:
	btn.disabled = true
	dialogue_updated.emit(msg)
	if idx == 2:
		await get_tree().create_timer(0.5).timeout
		completed.emit()
