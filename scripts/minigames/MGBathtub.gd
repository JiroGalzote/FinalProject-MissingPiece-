extends VBoxContainer
signal completed
signal dialogue_updated(text: String)
signal count_updated(text: String)

var step : int = 0

func _ready() -> void:
	_build_ui()
	dialogue_updated.emit("* The bathtub has some items around it. Search carefully.")

func _build_ui() -> void:
	var opts := ["CHECK SOAP DISH","LOOK BEHIND FAUCET","LIFT BATH MAT","FEEL ALONG DRAIN EDGE"]
	var msgs := [
		"* A bar of soap and a razor.",
		"* Something taped to the wall behind it!",
		"* Slippery. A folded paper is stuck underneath.",
		"* Cold porcelain. Nothing here."
	]
	for i in range(opts.size()):
		var b := Button.new()
		b.text = opts[i]
		b.pressed.connect(_on_act.bind(i, b, msgs[i]))
		add_child(b)

func _on_act(idx: int, btn: Button, msg: String) -> void:
	btn.disabled = true
	step += 1
	count_updated.emit("%d/4 checked" % step)
	dialogue_updated.emit(msg)
	if idx == 1 or idx == 2:
		await get_tree().create_timer(0.6).timeout
		completed.emit()
