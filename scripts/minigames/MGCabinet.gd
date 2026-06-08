extends VBoxContainer
signal completed
signal dialogue_updated(text: String)
signal count_updated(text: String)

var key_drawer : int = randi() % 3
var key_found  : bool = false

func _ready() -> void:
	_build_ui()
	dialogue_updated.emit("* Open each drawer. One feels different.")

func _build_ui() -> void:
	var labels := ["TOP DRAWER","MIDDLE DRAWER","BOTTOM DRAWER"]
	for i in range(3):
		var btn := Button.new()
		btn.text = labels[i]
		btn.pressed.connect(_on_drawer.bind(i, btn))
		add_child(btn)

func _on_drawer(idx: int, btn: Button) -> void:
	btn.disabled = true
	if idx == key_drawer and not key_found:
		key_found = true
		GameManager.pick_up_key()
		dialogue_updated.emit("* A small key! It must open something.")
		completed.emit()
	else:
		dialogue_updated.emit("* Just old receipts and junk.")
