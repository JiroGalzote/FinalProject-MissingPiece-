
extends CanvasLayer

@onready var timer_label : Label = $TimerLabel
@onready var piece_label : Label = $PieceLabel
@onready var room_label  : Label = $RoomLabel

var warn_anim : AnimationPlayer = null
var _warn_blink_timer : float = 0.0
var _warn_blinking : bool = false

func _ready() -> void:
	warn_anim = get_node_or_null("WarnAnimPlayer")
	GameManager.piece_found.connect(_on_piece_found)
	GameManager.timer_warning.connect(_on_timer_warning)
	GameManager.level_unlocked.connect(_on_level_unlocked)
	update_piece_counter()
	_style_hud()

func _style_hud() -> void:
	if timer_label:
		timer_label.add_theme_color_override("font_color", Color(0.95, 0.9, 0.7, 1.0))
	if piece_label:
		piece_label.add_theme_color_override("font_color", Color(0.7, 0.9, 0.85, 1.0))
	if room_label:
		room_label.add_theme_color_override("font_color", Color(0.85, 0.75, 0.95, 1.0))

func _process(delta: float) -> void:
	if timer_label:
		var t_str := GameManager.get_time_string()
		timer_label.text = "⏱ " + t_str
		# Flash red when < 2 min
		if GameManager.time_remaining < 120.0 and GameManager.timer_running:
			_warn_blink_timer += delta
			var alpha := 0.5 + 0.5 * sin(_warn_blink_timer * 6.0)
			timer_label.add_theme_color_override("font_color", Color(1.0, alpha * 0.3, alpha * 0.3, 1.0))
		elif GameManager.time_remaining < 300.0 and GameManager.timer_running:
			timer_label.add_theme_color_override("font_color", Color(1.0, 0.7, 0.2, 1.0))
		else:
			timer_label.add_theme_color_override("font_color", Color(0.95, 0.9, 0.7, 1.0))

func _on_piece_found(_idx: int) -> void:
	update_piece_counter()
	if piece_label:
		var tween = create_tween()
		tween.tween_property(piece_label, "scale", Vector2(1.3, 1.3), 0.1)
		tween.tween_property(piece_label, "scale", Vector2(1.0, 1.0), 0.2)

func update_piece_counter() -> void:
	if piece_label:
		piece_label.text = "🧩 %d / %d" % [GameManager.pieces_found, GameManager.TOTAL_PIECES]

func set_room_label(room_name: String) -> void:
	if room_label:
		var tween = create_tween()
		tween.tween_property(room_label, "modulate:a", 0.0, 0.15)
		tween.tween_callback(func(): room_label.text = "📍 " + room_name)
		tween.tween_property(room_label, "modulate:a", 1.0, 0.15)

func _on_timer_warning() -> void:
	_warn_blinking = true
	if warn_anim and warn_anim.has_animation("warn_blink"):
		warn_anim.play("warn_blink")

func _on_level_unlocked(_level: int) -> void:
	pass
