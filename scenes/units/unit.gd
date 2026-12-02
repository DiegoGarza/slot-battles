class_name Unit
extends Node2D
## A unit on the battlefield. Drawn as a placeholder shape until art exists.
## The Area2D child is there so drag-to-move can be added later.

const RADIUS := 28.0

var data: UnitData
var hp := 0


func _ready() -> void:
	add_to_group("units")


func setup(unit_data: UnitData) -> void:
	data = unit_data
	hp = data.max_hp
	queue_redraw()
	scale = Vector2.ZERO
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.35) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	if data == null:
		return
	# Shadow, body, rim
	draw_circle(Vector2(0, 5), RADIUS, Color(0, 0, 0, 0.3))
	draw_circle(Vector2.ZERO, RADIUS, data.color)
	draw_arc(Vector2.ZERO, RADIUS, 0.0, TAU, 32, data.color.lightened(0.45), 3.0)

	var font := ThemeDB.fallback_font
	_draw_centered_text(font, data.letter, Vector2.ZERO, 26, Color.WHITE)
	_draw_centered_text(font, data.display_name, Vector2(0, RADIUS + 16), 14, Color.WHITE)

	# HP bar
	var bar := Rect2(-RADIUS, -RADIUS - 14, RADIUS * 2.0, 6)
	draw_rect(bar, Color(0.1, 0.1, 0.1, 0.8))
	var fill := bar
	fill.size.x *= float(hp) / float(data.max_hp)
	draw_rect(fill, Color(0.3, 0.9, 0.35))


func _draw_centered_text(font: Font, text: String, center: Vector2, font_size: int, color: Color) -> void:
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var baseline := center.y + (font.get_ascent(font_size) - font.get_descent(font_size)) / 2.0
	draw_string(font, Vector2(center.x - w / 2.0, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
