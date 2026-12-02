extends Node
## Autoload "GameState": owns the draft (spins left, team) and the unit pool.

signal unit_earned(data: UnitData)
signal spins_changed(spins_left: int)
signal drafting_finished(reason: String)
signal state_reset

const MAX_TEAM := 5
const STARTING_SPINS := 10
const UNIT_PATHS: Array[String] = [
	"res://data/units/warrior.tres",
	"res://data/units/archer.tres",
	"res://data/units/mage.tres",
]

var unit_pool: Array[UnitData] = []
var spins_left := STARTING_SPINS
var team: Array[UnitData] = []


## Smallest window the layout is designed for (window pixels).
const MIN_WINDOW_SIZE := Vector2i(960, 540)


func _ready() -> void:
	for path in UNIT_PATHS:
		unit_pool.append(load(path) as UnitData)
	get_window().min_size = MIN_WINDOW_SIZE
	if not InputMap.has_action("toggle_fullscreen"):
		InputMap.add_action("toggle_fullscreen")
		var f11 := InputEventKey.new()
		f11.physical_keycode = KEY_F11
		InputMap.action_add_event("toggle_fullscreen", f11)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_fullscreen"):
		var window := get_window()
		if window.mode == Window.MODE_FULLSCREEN or window.mode == Window.MODE_EXCLUSIVE_FULLSCREEN:
			window.mode = Window.MODE_WINDOWED
		else:
			window.mode = Window.MODE_FULLSCREEN
		get_viewport().set_input_as_handled()


func reset() -> void:
	spins_left = STARTING_SPINS
	team.clear()
	state_reset.emit()
	spins_changed.emit(spins_left)


func is_team_full() -> bool:
	return team.size() >= MAX_TEAM


func can_spin() -> bool:
	return spins_left > 0 and not is_team_full()


## Spends a spin. Returns false if no spin was available.
func use_spin() -> bool:
	if not can_spin():
		return false
	spins_left -= 1
	spins_changed.emit(spins_left)
	return true


## Adds a unit to the team. Returns false if the team is already full.
func add_unit(data: UnitData) -> bool:
	if is_team_full():
		return false
	team.append(data)
	unit_earned.emit(data)
	return true


## Called by the slot machine once a spin has fully resolved.
func check_draft_end() -> void:
	if is_team_full():
		drafting_finished.emit("Team complete!")
	elif spins_left <= 0:
		drafting_finished.emit("Out of spins")


## Weighted random pick from the unit pool.
func roll_unit() -> UnitData:
	var total := 0.0
	for u in unit_pool:
		total += maxf(u.weight, 0.0)
	var r := randf() * total
	for u in unit_pool:
		r -= maxf(u.weight, 0.0)
		if r < 0.0:
			return u
	return unit_pool.back()
