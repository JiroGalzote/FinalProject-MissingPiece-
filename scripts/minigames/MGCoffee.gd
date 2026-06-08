extends VBoxContainer
signal completed
signal dialogue_updated(text: String)
signal count_updated(text: String)

const MSGS := ["[ A... ]","[ A fa... ]","[ A family... ]","[ A family g... ]","[ A family gathering. ]"]
var sc : int = 0

func _ready() -> void:
	_build_ui()
	dialogue_updated.emit("* Collect the paper scraps.")

func _build_ui() -> void:
	var disp := Label.new()
	disp.text = "[ incomplete ]"
	disp.name = "D"
	disp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(disp)
	var g := HFlowContainer.new()
	add_child(g)
	var scrap_labels := ["A","B","C","D","E"]
	for i in range(5):
		var b := Button.new()
		b.text = "SCRAP %s" % scrap_labels[i]
		b.pressed.connect(_on_scrap.bind(b, disp))
		g.add_child(b)

func _on_scrap(btn: Button, disp: Label) -> void:
	if btn.disabled:
		return
	btn.disabled = true
	sc += 1
	count_updated.emit("%d/5 scraps" % sc)
	disp.text = MSGS[sc - 1]
	dialogue_updated.emit("* " + MSGS[sc - 1])
	if sc >= 5:
		await get_tree().create_timer(0.5).timeout
		completed.emit()
