class_name ReelCell
extends Control
## One cell of the 3x3 slot grid. Shows a unit icon and plays the spin animation.

signal stopped

const TICK := 0.05
const BG_COLOR := Color(0.12, 0.12, 0.16)
const BORDER_COLOR := Color(0.32, 0.32, 0.42)
const HIGHLIGHT_COLOR := Color(1.0, 0.85, 0.2)

var data: UnitData:
	set(value):
		data = value
		queue_redraw()

## 0..1, drawn as a gold border when this cell is part of a winning line.
var highlight := 0.0:
	set(value):
		highlight = value
		queue_redraw()

var _spinning := false


func _ready() -> void:
	resized.connect(func(): pivot_offset = size / 2.0)
	pivot_offset = size / 2.0


## Cycles random icons for `duration` seconds, then lands on `final` and emits `stopped`.
func spin(final: UnitData, duration: float) -> void:
	_spinning = true
	highlight = 0.0
	var elapsed := 0.0
	while elapsed < duration:
		data = GameState.roll_unit()
		await get_tree().create_timer(TICK).timeout
		elapsed += TICK
	_spinning = false
	data = final
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.08, 1.08), 0.06)
	tween.tween_property(self, "scale", Vector2.ONE, 0.1)
	stopped.emit()


## Blinks the gold border, then leaves it on.
func flash() -> void:
	var tween := create_tween().set_loops(3)
	tween.tween_property(self, "highlight", 1.0, 0.12)
	tween.tween_property(self, "highlight", 0.25, 0.12)
	await tween.finished
	highlight = 1.0


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, BG_COLOR)
	if highlight > 0.0:
		draw_rect(rect.grow(-2.0), Color(HIGHLIGHT_COLOR, highlight), false, 4.0)
	else:
		draw_rect(rect.grow(-1.0), BORDER_COLOR, false, 2.0)

	if data == null:
		return

	var center := Vector2(size.x / 2.0, size.y * 0.44)
	var radius := minf(size.x, size.y) * 0.3
	var body_color := data.color.darkened(0.35) if _spinning else data.color
	draw_circle(center, radius, body_color)
	draw_arc(center, radius, 0.0, TAU, 32, body_color.lightened(0.4), 2.0)

	var font := ThemeDB.fallback_font
	_draw_centered_text(font, data.letter, center, int(radius * 1.1), Color.WHITE)
	var name_size := maxi(int(size.y * 0.13), 10)
	_draw_centered_text(font, data.display_name, Vector2(size.x / 2.0, size.y * 0.87), name_size, Color(0.85, 0.85, 0.9))


func _draw_centered_text(font: Font, text: String, center: Vector2, font_size: int, color: Color) -> void:
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var baseline := center.y + (font.get_ascent(font_size) - font.get_descent(font_size)) / 2.0
	draw_string(font, Vector2(center.x - w / 2.0, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
