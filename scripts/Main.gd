extends Node2D

var hud              : CanvasLayer     = null
var dialogue_box     : PanelContainer  = null
var dialogue_label   : RichTextLabel   = null
var dialogue_cursor  : Label           = null
var minigame_overlay : CanvasLayer     = null
var player           : CharacterBody2D = null
var unlock_panel     : CanvasLayer     = null
var found_panel      : CanvasLayer     = null
var start_screen     : CanvasLayer     = null
var end_screen       : CanvasLayer     = null

func _ready() -> void:
	hud              = get_node_or_null("HUD")
	dialogue_box     = get_node_or_null("HUD/DialogueBox")
	dialogue_label   = get_node_or_null("HUD/DialogueBox/Label")
	dialogue_cursor  = get_node_or_null("HUD/DialogueBox/Cursor")
	minigame_overlay = get_node_or_null("MinigameOverlay")
	player           = get_node_or_null("World/Player")
	unlock_panel     = get_node_or_null("UnlockPanel")
	found_panel      = get_node_or_null("FoundPanel")
	start_screen     = get_node_or_null("StartScreen")
	end_screen       = get_node_or_null("EndScreen")

	DialogueManager.setup(dialogue_box, dialogue_label, dialogue_cursor)
	GameManager.reset()
	GameManager.piece_found.connect(_on_piece_found)
	GameManager.level_unlocked.connect(_on_level_unlocked)
	GameManager.game_over.connect(_on_game_over)
	GameManager.game_complete.connect(_on_game_complete)

	var found_player := get_tree().get_first_node_in_group("player")
	if found_player and found_player.has_method("on_timer_warning"):
		GameManager.timer_warning.connect(found_player.on_timer_warning)

	if minigame_overlay:
		minigame_overlay.minigame_complete.connect(_on_minigame_complete)

	await get_tree().process_frame
	_connect_interactables()

	var start_btn := get_node_or_null("StartScreen/VBox/StartBtn")
	if start_btn:
		if not start_btn.pressed.is_connected(_on_start_pressed):
			start_btn.pressed.connect(_on_start_pressed)

	var found_btn := get_node_or_null("FoundPanel/ContinueBtn")
	if found_btn and not found_btn.pressed.is_connected(_on_found_continue):
		found_btn.pressed.connect(_on_found_continue)

	var unlock_btn := get_node_or_null("UnlockPanel/ContinueBtn")
	if unlock_btn and not unlock_btn.pressed.is_connected(_on_unlock_continue):
		unlock_btn.pressed.connect(_on_unlock_continue)

	var again_btn := get_node_or_null("EndScreen/VBox/PlayAgainBtn")
	if again_btn and not again_btn.pressed.is_connected(_on_play_again_pressed):
		again_btn.pressed.connect(_on_play_again_pressed)

	if start_screen:
		start_screen.show()
	if end_screen:
		end_screen.hide()


func _set_layer_alpha(layer: CanvasLayer, alpha: float) -> void:
	for child in layer.get_children():
		if child is CanvasItem:
			child.modulate.a = alpha

func _tween_layer_alpha(layer: CanvasLayer, to_alpha: float, duration: float) -> Tween:
	var tween := create_tween()
	tween.set_parallel(true)
	for child in layer.get_children():
		if child is CanvasItem:
			tween.tween_property(child, "modulate:a", to_alpha, duration)
	return tween


func _connect_interactables() -> void:
	if minigame_overlay == null:
		return
	for obj in get_tree().get_nodes_in_group("interactable"):
		if obj.has_signal("minigame_requested"):
			if not obj.minigame_requested.is_connected(minigame_overlay.open):
				obj.minigame_requested.connect(minigame_overlay.open)


func _on_start_pressed() -> void:
	if start_screen:
		var tween := _tween_layer_alpha(start_screen, 0.0, 0.5)
		tween.tween_callback(func(): start_screen.hide(); _set_layer_alpha(start_screen, 1.0))
	GameManager.start_timer()
	DialogueManager.say("* You wake up. A torn photograph lies on the floor. Something feels wrong... Find all the pieces.")

func _on_piece_found(idx: int) -> void:
	if found_panel:
		_set_layer_alpha(found_panel, 0.0)
		found_panel.show()
		_tween_layer_alpha(found_panel, 1.0, 0.3)
		var lbl := found_panel.get_node_or_null("Label")
		if lbl:
			lbl.text = "✨ PUZZLE PIECE #%d FOUND ✨\n\n%d / %d collected" % [idx + 1, GameManager.pieces_found, GameManager.TOTAL_PIECES]

func _on_found_continue() -> void:
	if found_panel:
		var tween := _tween_layer_alpha(found_panel, 0.0, 0.2)
		tween.tween_callback(func(): found_panel.hide(); _set_layer_alpha(found_panel, 1.0))

func _on_level_unlocked(_level: int) -> void:
	var msgs := {
		2: "🚿 BATHROOM UNLOCKED\nSearch the bedroom fully!\nThe bathroom door creaks open.",
		3: "🛋 LIVING ROOM UNLOCKED\nBathroom search complete!\nA third room awaits.",
		4: "📚 STUDY UNLOCKED\nLiving room searched!\nThe final room holds answers."
	}
	if unlock_panel:
		var lbl := unlock_panel.get_node_or_null("Label")
		if lbl:
			lbl.text = msgs.get(_level, "🔓 AREA UNLOCKED")
		_set_layer_alpha(unlock_panel, 0.0)
		unlock_panel.show()
		_tween_layer_alpha(unlock_panel, 1.0, 0.35)

func _on_unlock_continue() -> void:
	if unlock_panel:
		var tween := _tween_layer_alpha(unlock_panel, 0.0, 0.2)
		tween.tween_callback(func(): unlock_panel.hide(); _set_layer_alpha(unlock_panel, 1.0))

func _on_minigame_complete(object_id: String) -> void:
	for obj in get_tree().get_nodes_in_group("interactable"):
		if obj.object_id == object_id:
			obj.on_minigame_complete()
			break

func _on_game_over() -> void:
	if end_screen:
		var t := end_screen.get_node_or_null("VBox/Title")
		var s := end_screen.get_node_or_null("VBox/Sub")
		if t: t.text = "⌛ TIME'S UP."
		if s: s.text = "...The memory fades.\nThe photograph stays broken.\n\nYou found %d / %d pieces." % [GameManager.pieces_found, GameManager.TOTAL_PIECES]
		_set_layer_alpha(end_screen, 0.0)
		end_screen.show()
		_tween_layer_alpha(end_screen, 1.0, 0.6)

func _on_game_complete() -> void:
	GameManager.pause_timer()
	if end_screen:
		var t  := end_screen.get_node_or_null("VBox/Title")
		var s  := end_screen.get_node_or_null("VBox/Sub")
		var st := end_screen.get_node_or_null("VBox/Stats")
		if t:  t.text  = "🌟 MEMORY RESTORED."
		if s:  s.text  = "The photograph shows a family.\nA day you almost forgot.\nIt was always here — waiting."
		if st: st.text = "⏱ Time: %s\n🧩 Pieces: %d/%d\n📝 Notes: %d\n✅ Completion: 100%%" % [
			GameManager.get_time_string(),
			GameManager.pieces_found,
			GameManager.TOTAL_PIECES,
			GameManager.notes.size()
		]
		_set_layer_alpha(end_screen, 0.0)
		end_screen.show()
		_tween_layer_alpha(end_screen, 1.0, 0.8)

func _on_play_again_pressed() -> void:
	if end_screen:
		end_screen.hide()
	GameManager.reset()
	_connect_interactables()
	for obj in get_tree().get_nodes_in_group("interactable"):
		obj.is_done = false
		obj.modulate = Color(1, 1, 1, 1)
	if start_screen:
		_set_layer_alpha(start_screen, 0.0)
		start_screen.show()
		_tween_layer_alpha(start_screen, 1.0, 0.4)
