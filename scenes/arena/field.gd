extends Node2D
## The battlefield, drawn in its own local space centered on (0, 0).
## The arena scales this node to fit; units and spawn markers are children,
## so they scale and move with it.

const SIZE := Vector2(720, 560)
const TILE := 80.0


func _draw() -> void:
	var rect := Rect2(-SIZE / 2.0, SIZE)
	draw_rect(rect, Color(0.22, 0.36, 0.22))

	var grid_color := Color(1, 1, 1, 0.06)
	var x := rect.position.x + TILE
	while x < rect.end.x:
		draw_line(Vector2(x, rect.position.y), Vector2(x, rect.end.y), grid_color, 1.0)
		x += TILE
	var y := rect.position.y + TILE
	while y < rect.end.y:
		draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y), grid_color, 1.0)
		y += TILE

	draw_line(Vector2(0, rect.position.y), Vector2(0, rect.end.y), Color(1, 1, 1, 0.35), 3.0)
	draw_rect(rect, Color(0.05, 0.08, 0.05), false, 4.0)

	var font := ThemeDB.fallback_font
	var label_y := rect.position.y - 12
	draw_string(font, Vector2(rect.position.x, label_y), "YOUR TEAM", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.8, 0.9, 0.8))
	draw_string(font, Vector2(0, label_y), "ENEMY", HORIZONTAL_ALIGNMENT_RIGHT, SIZE.x / 2.0, 18, Color(0.9, 0.7, 0.7))
