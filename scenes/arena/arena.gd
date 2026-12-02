extends Control
## Battle arena. Spawns earned units at fixed spawn points on the player's half.
## Melee units prefer the "Front*" markers, ranged units the "Back*" markers.

const UNIT_SCENE := preload("res://scenes/units/unit.tscn")
const FIELD_SIZE := Vector2(720, 560)
## Room around the field (in field units) for the team labels and breathing space.
const FIELD_MARGIN := Vector2(40, 100)

@onready var field: Node2D = $Field
@onready var spawn_points: Node2D = $Field/SpawnPoints
@onready var units_root: Node2D = $Field/Units

## Marker2D -> Unit currently standing on it.
var _occupied := {}


func _ready() -> void:
	resized.connect(_center_field)
	_center_field()
	GameState.unit_earned.connect(_spawn_unit)
	GameState.state_reset.connect(_clear_units)


## Centers the battlefield and scales it to fill the arena while keeping its shape.
func _center_field() -> void:
	field.position = size / 2.0
	var fit := size / (FIELD_SIZE + FIELD_MARGIN)
	field.scale = Vector2.ONE * maxf(minf(fit.x, fit.y), 0.1)
	queue_redraw()


func _spawn_unit(data: UnitData) -> void:
	var marker := _pick_spawn_point(data)
	if marker == null:
		push_warning("No free spawn point for %s" % data.display_name)
		return
	var unit: Unit = UNIT_SCENE.instantiate()
	units_root.add_child(unit)
	unit.position = marker.position
	unit.setup(data)
	_occupied[marker] = unit


func _pick_spawn_point(data: UnitData) -> Marker2D:
	var preferred := "Front" if data.attack_range <= 1 else "Back"
	var fallback: Marker2D = null
	for marker: Marker2D in spawn_points.get_children():
		if _occupied.has(marker):
			continue
		if marker.name.begins_with(preferred):
			return marker
		if fallback == null:
			fallback = marker
	return fallback


func _clear_units() -> void:
	for unit in units_root.get_children():
		unit.queue_free()
	_occupied.clear()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.09, 0.11, 0.09))
