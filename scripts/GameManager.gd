
extends Node

signal piece_found(piece_index: int)
signal level_unlocked(level: int)
signal timer_warning
signal game_over
signal game_complete

const TOTAL_PIECES     := 16
const TOTAL_TIME       := 1800.0

var pieces_found      : int   = 0
var pieces_collected  : Array = []
var unlocked_level    : int   = 1
var has_key           : bool  = false
var notes             : Array = []
var old_photos        : Array = []
var time_remaining    : float = TOTAL_TIME
var timer_running     : bool  = false
var warned_2min       : bool  = false

var bedroom_piece_hosts  : Array = []
var bathroom_piece_hosts : Array = []
var living_piece_hosts   : Array = []
var study_piece_hosts    : Array = []

const BEDROOM_HOSTS  := ["laundry","cabinet","underbed","bookshelf_bed","wardrobe","desk"]
const BATHROOM_HOSTS := ["mirror_cab","bathtub","towel","sink"]
const LIVING_HOSTS   := ["sofa","tvcab","portrait","bookshelf_liv","coffee"]
const STUDY_HOSTS    := ["study_desk","filing_cabinet","study_bookshelf","study_plant"]

func _ready() -> void:
	pieces_collected.resize(TOTAL_PIECES)
	pieces_collected.fill(false)
	_assign_piece_hosts()

func _assign_piece_hosts() -> void:
	var b : Array = BEDROOM_HOSTS.duplicate()
	b.shuffle()
	var ba : Array = BATHROOM_HOSTS.duplicate()
	ba.shuffle()
	var l : Array = LIVING_HOSTS.duplicate()
	l.shuffle()
	var s : Array = STUDY_HOSTS.duplicate()
	s.shuffle()
	bedroom_piece_hosts  = b.slice(0, 4)
	bathroom_piece_hosts = ba.slice(0, 4)
	living_piece_hosts   = l.slice(0, 5)
	study_piece_hosts    = s.slice(0, 3)

func _process(delta: float) -> void:
	if not timer_running:
		return
	time_remaining -= delta
	if not warned_2min and time_remaining <= 120.0:
		warned_2min = true
		timer_warning.emit()
	if time_remaining <= 0.0:
		time_remaining = 0.0
		timer_running  = false
		game_over.emit()

func start_timer() -> void:
	timer_running = true

func pause_timer() -> void:
	timer_running = false

func resume_timer() -> void:
	timer_running = true

func get_time_string() -> String:
	var t : int = int(max(time_remaining, 0.0))
	var mins : int = t / 60
	var secs : int = t % 60
	return "%02d:%02d" % [mins, secs]

func collect_piece(piece_index: int) -> void:
	if piece_index < 0 or piece_index >= TOTAL_PIECES:
		return
	if pieces_collected[piece_index]:
		return
	pieces_collected[piece_index] = true
	pieces_found += 1
	piece_found.emit(piece_index)
	_check_level_unlock()
	if pieces_found >= TOTAL_PIECES:
		game_complete.emit()

func has_piece(piece_index: int) -> bool:
	return pieces_collected[piece_index]

func _check_level_unlock() -> void:
	if unlocked_level == 1 and pieces_found >= 4:
		unlocked_level = 2
		level_unlocked.emit(2)
	elif unlocked_level == 2 and pieces_found >= 8:
		unlocked_level = 3
		level_unlocked.emit(3)
	elif unlocked_level == 3 and pieces_found >= 13:
		unlocked_level = 4
		level_unlocked.emit(4)

func object_has_piece(object_id: String) -> bool:
	return (object_id in bedroom_piece_hosts or
			object_id in bathroom_piece_hosts or
			object_id in living_piece_hosts or
			object_id in study_piece_hosts)

func object_piece_index(object_id: String) -> int:
	var all_hosts : Array = bedroom_piece_hosts + bathroom_piece_hosts + living_piece_hosts + study_piece_hosts
	return all_hosts.find(object_id)

func pick_up_key() -> void:
	has_key = true

func use_key() -> void:
	has_key = false

func add_note(text: String) -> void:
	if text not in notes:
		notes.append(text)

func add_photo(label: String) -> void:
	old_photos.append(label)

func reset() -> void:
	pieces_found   = 0
	pieces_collected.fill(false)
	unlocked_level = 1
	has_key        = false
	notes.clear()
	old_photos.clear()
	time_remaining = TOTAL_TIME
	timer_running  = false
	warned_2min    = false
	_assign_piece_hosts()

func get_completion_percent() -> int:
	return int((float(pieces_found) / float(TOTAL_PIECES)) * 100.0)
