
extends CanvasLayer

signal minigame_complete(object_id: String)
signal minigame_cancelled

var overlay_root : PanelContainer
var title_label  : Label
var back_btn     : Button
var content_area : VBoxContainer
var mg_dialog    : Label
var count_label  : Label

var _current_object_id : String = ""

const MG_SCENES := {
	"laundry"         : "res://scenes/minigames/MGLaundry.tscn",
	"cabinet"         : "res://scenes/minigames/MGCabinet.tscn",
	"underbed"        : "res://scenes/minigames/MGUnderBed.tscn",
	"bookshelf_bed"   : "res://scenes/minigames/MGBookshelfBed.tscn",
	"wardrobe"        : "res://scenes/minigames/MGWardrobe.tscn",
	"desk"            : "res://scenes/minigames/MGDesk.tscn",
	"mirror_cab"      : "res://scenes/minigames/MGMirrorCab.tscn",
	"bathtub"         : "res://scenes/minigames/MGBathtub.tscn",
	"towel"           : "res://scenes/minigames/MGTowel.tscn",
	"sink"            : "res://scenes/minigames/MGSink.tscn",
	"sofa"            : "res://scenes/minigames/MGSofa.tscn",
	"tvcab"           : "res://scenes/minigames/MGTVCab.tscn",
	"portrait"        : "res://scenes/minigames/MGPortrait.tscn",
	"bookshelf_liv"   : "res://scenes/minigames/MGBookshelfLiv.tscn",
	"coffee"          : "res://scenes/minigames/MGCoffee.tscn",
	"study_desk"      : "res://scenes/minigames/MGStudyDesk.tscn",
	"filing_cabinet"  : "res://scenes/minigames/MGFilingCabinet.tscn",
	"study_bookshelf" : "res://scenes/minigames/MGStudyBookshelf.tscn",
	"study_plant"     : "res://scenes/minigames/MGStudyPlant.tscn",
}

func _ready() -> void:
	
	_build_ui()
	add_to_group("minigame_overlay")
	get_tree().node_added.connect(_on_node_added)
	await get_tree().process_frame
	for obj in get_tree().get_nodes_in_group("interactable"):
		if obj.has_signal("minigame_requested"):
			if not obj.minigame_requested.is_connected(open):
				obj.minigame_requested.connect(open)
	print("MinigameOverlay ready — connected to ", get_tree().get_nodes_in_group("interactable").size(), " interactables")

func _on_node_added(node: Node) -> void:
	if node.is_in_group("interactable") and node.has_signal("minigame_requested"):
		if not node.minigame_requested.is_connected(open):
			node.minigame_requested.connect(open)

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.85)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.hide()
	add_child(bg)

	overlay_root = PanelContainer.new()
	overlay_root.set_anchors_preset(Control.PRESET_CENTER)
	overlay_root.offset_left   = -320
	overlay_root.offset_top    = -240
	overlay_root.offset_right  = 320
	overlay_root.offset_bottom = 240
	overlay_root.hide()
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color     = Color(0.1, 0.08, 0.15, 1.0)
	panel_style.border_color = Color(0.6, 0.5, 0.3, 1.0)
	panel_style.border_width_left   = 2
	panel_style.border_width_right  = 2
	panel_style.border_width_top    = 2
	panel_style.border_width_bottom = 2
	panel_style.corner_radius_top_left     = 6
	panel_style.corner_radius_top_right    = 6
	panel_style.corner_radius_bottom_left  = 6
	panel_style.corner_radius_bottom_right = 6
	overlay_root.add_theme_stylebox_override("panel", panel_style)
	add_child(overlay_root)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	overlay_root.add_child(vbox)

	var header := HBoxContainer.new()
	header.custom_minimum_size = Vector2(0, 40)
	vbox.add_child(header)

	title_label = Label.new()
	title_label.text = "-- OBJECT --"
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.add_theme_font_size_override("font_size", 18)
	title_label.add_theme_color_override("font_color", Color(1, 0.9, 0.6))
	header.add_child(title_label)

	count_label = Label.new()
	count_label.text = ""
	header.add_child(count_label)

	back_btn = Button.new()
	back_btn.text = "X BACK"
	back_btn.pressed.connect(_on_back_pressed)
	header.add_child(back_btn)

	vbox.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size   = Vector2(620, 300)
	scroll.size_flags_vertical   = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)

	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_vertical   = Control.SIZE_EXPAND_FILL
	inner.custom_minimum_size   = Vector2(600, 280)
	inner.add_theme_constant_override("separation", 12)
	scroll.add_child(inner)
	content_area = inner

	vbox.add_child(HSeparator.new())

	mg_dialog = Label.new()
	mg_dialog.text = "..."
	mg_dialog.autowrap_mode = TextServer.AUTOWRAP_WORD
	mg_dialog.custom_minimum_size = Vector2(0, 40)
	mg_dialog.add_theme_font_size_override("font_size", 15)
	mg_dialog.add_theme_color_override("font_color", Color(0.8, 1.0, 0.8))
	vbox.add_child(mg_dialog)

func open(object: InteractableObject) -> void:
	print("OPEN called for: ", object.object_id)
	_current_object_id = object.object_id
	var lbl := object.object_label
	if lbl == "" or lbl == "Object":
		lbl = object.object_id
	title_label.text = "-- " + lbl.to_upper() + " --"
	_clear_content()
	overlay_root.show()
	_load_minigame(object.object_id)
	GameManager.pause_timer()

func close() -> void:
	overlay_root.hide()
	_clear_content()
	GameManager.resume_timer()

func _clear_content() -> void:
	for child in content_area.get_children():
		child.queue_free()
	mg_dialog.text = "..."
	count_label.text = ""
	
	
func _load_minigame(object_id: String) -> void:
	print("Loading minigame: ", object_id)
	if object_id not in MG_SCENES:
		_show_generic_mg()
		return
	var packed : PackedScene = load(MG_SCENES[object_id])
	if packed == null:
		_show_generic_mg()
		return
	var mg_node : Node = packed.instantiate()
	if mg_node.has_signal("completed"):
		mg_node.completed.connect(_on_minigame_done)
	if mg_node.has_signal("dialogue_updated"):
		mg_node.dialogue_updated.connect(_on_mg_dialogue)
	if mg_node.has_signal("count_updated"):
		mg_node.count_updated.connect(_on_mg_count)
	content_area.add_child(mg_node)
	await get_tree().process_frame
	mg_node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mg_node.size_flags_vertical   = Control.SIZE_EXPAND_FILL
	mg_node.custom_minimum_size   = Vector2(580, 260)
	for child in mg_node.get_children():
		if child is Control:
			child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	print("Minigame layout forced OK")

func _show_generic_mg() -> void:
	var lbl := Label.new()
	lbl.text = "Searching the area..."
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content_area.add_child(lbl)
	var btn := Button.new()
	btn.text = "SEARCH"
	btn.pressed.connect(_on_minigame_done)
	content_area.add_child(btn)
	mg_dialog.text = "* You carefully search the area..."

func _on_minigame_done() -> void:
	minigame_complete.emit(_current_object_id)
	close()

func _on_back_pressed() -> void:
	minigame_cancelled.emit()
	close()

func _on_mg_dialogue(text: String) -> void:
	mg_dialog.text = text

func _on_mg_count(text: String) -> void:
	count_label.text = text
