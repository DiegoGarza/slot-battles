extends PanelContainer
## 3x3 slot machine. Any row, column or diagonal with 3 of the same unit
## earns that unit (until the team is full).

const REEL_CELL := preload("res://scenes/slot/reel_cell.tscn")

## Paylines as indices into the flat 9-cell grid (row-major).
const LINES: Array = [
	[0, 1, 2], [3, 4, 5], [6, 7, 8], # rows
	[0, 3, 6], [1, 4, 7], [2, 5, 8], # columns
	[0, 4, 8], [2, 4, 6], # diagonals
]
const BASE_SPIN_TIME := 0.6
const COLUMN_STAGGER := 0.3

@onready var grid: GridContainer = %Grid
@onready var spin_button: Button = %SpinButton
@onready var reset_button: Button = %ResetButton
@onready var info_label: Label = %InfoLabel
@onready var status_label: Label = %StatusLabel

var cells: Array[ReelCell] = []
var _results: Array[UnitData] = []
var _pending_cells := 0
var _spinning := false


func _ready() -> void:
	for i in 9:
		var cell: ReelCell = REEL_CELL.instantiate()
		grid.add_child(cell)
		cell.data = GameState.roll_unit()
		cell.stopped.connect(_on_cell_stopped)
		cells.append(cell)

	spin_button.pressed.connect(_on_spin_pressed)
	reset_button.pressed.connect(GameState.reset)
	GameState.spins_changed.connect(func(_n): _refresh())
	GameState.unit_earned.connect(func(_d): _refresh())
	GameState.drafting_finished.connect(_on_drafting_finished)
	GameState.state_reset.connect(_on_state_reset)
	_refresh()


func _on_spin_pressed() -> void:
	if _spinning or not GameState.use_spin():
		return
	_spinning = true
	status_label.text = "Spinning..."

	# Decide the outcome up front; the reels just play it out.
	_results.clear()
	for i in 9:
		_results.append(GameState.roll_unit())

	_pending_cells = cells.size()
	for i in cells.size():
		var column := i % 3
		cells[i].spin(_results[i], BASE_SPIN_TIME + column * COLUMN_STAGGER)
	_refresh()


func _on_cell_stopped() -> void:
	_pending_cells -= 1
	if _pending_cells == 0:
		_resolve_spin()


func _resolve_spin() -> void:
	var earned := 0
	for line in LINES:
		var unit: UnitData = _results[line[0]]
		if unit != _results[line[1]] or unit != _results[line[2]]:
			continue
		if not GameState.add_unit(unit):
			break # team is full
		earned += 1
		for idx in line:
			cells[idx].flash()

	_spinning = false
	if earned == 0:
		status_label.text = "No match"
	else:
		status_label.text = "%d match%s!" % [earned, "" if earned == 1 else "es"]
	_refresh()
	GameState.check_draft_end()


func _on_drafting_finished(reason: String) -> void:
	status_label.text = reason
	_refresh()


func _on_state_reset() -> void:
	for cell in cells:
		cell.highlight = 0.0
	status_label.text = ""
	_refresh()


func _refresh() -> void:
	info_label.text = "Spins: %d    Team: %d / %d" % [
		GameState.spins_left, GameState.team.size(), GameState.MAX_TEAM]
	spin_button.disabled = _spinning or not GameState.can_spin()
	reset_button.disabled = _spinning
