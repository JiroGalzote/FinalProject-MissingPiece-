extends VBoxContainer
signal completed
signal dialogue_updated(text: String)
signal count_updated(text: String)

const BOOKS := ["HISTORY VOL.I","WORLD ATLAS","RECIPES","BIOLOGY","??? NO TITLE","POETRY","ART HISTORY"]

func _ready() -> void:
	_build_ui()
	dialogue_updated.emit("* One book looks different. Which one?")

func _build_ui() -> void:
	var g := HFlowContainer.new()
	add_child(g)
	for i in range(BOOKS.size()):
		var b := Button.new()
		b.text = BOOKS[i]
		b.pressed.connect(_on_book.bind(i, b))
		g.add_child(b)

func _on_book(idx: int, btn: Button) -> void:
	btn.disabled = true
	if idx == 4:
		GameManager.add_note("Look where memories gather.")
		dialogue_updated.emit("* A note: 'Look where memories gather.'")
		await get_tree().create_timer(0.6).timeout
		completed.emit()
	else:
		dialogue_updated.emit("* Just an ordinary book.")
