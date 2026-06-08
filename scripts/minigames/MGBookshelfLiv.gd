extends VBoxContainer
signal completed
signal dialogue_updated(text: String)
signal count_updated(text: String)

const BOOKS := ["RED BOOK","BLUE NOVEL","ATLAS","GREEN TOME","THICK JOURNAL","YELLOW BOOK","ART BOOK"]
const TRIG : int = 3

func _ready() -> void:
	_build_ui()
	dialogue_updated.emit("* Push the books. One triggers something.")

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
	if idx == TRIG:
		dialogue_updated.emit("* Click -- a secret shelf slides open!")
		await get_tree().create_timer(0.5).timeout
		completed.emit()
	else:
		dialogue_updated.emit("* Nothing happens.")
