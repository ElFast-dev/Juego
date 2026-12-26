extends Control
## HUD táctil vectorial, sin imágenes ni dependencias externas.

var _active := false
var _offset := Vector2.ZERO


func set_joystick_state(active: bool, normalized_offset: Vector2) -> void:
	_active = active
	_offset = normalized_offset
	queue_redraw()


func _draw() -> void:
	var center := Vector2(size.x * 0.19, size.y * 0.80)
	var radius := clampf(minf(size.x, size.y) * 0.16, 58.0, 84.0)
	var knob := center + _offset * radius
	draw_circle(center, radius, Color(0.04, 0.07, 0.09, 0.24))
	draw_arc(center, radius, 0.0, TAU, 48, Color(0.92, 0.96, 1.0, 0.48), 3.0, true)
	draw_circle(center, 4.0, Color(1.0, 1.0, 1.0, 0.38))
	draw_circle(knob, 28.0, Color(0.12, 0.18, 0.22, 0.58 if _active else 0.34))
	draw_arc(knob, 28.0, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.68), 2.0, true)

	var font := ThemeDB.fallback_font
	if font == null:
		return
	draw_string(font, center + Vector2(-54.0, radius + 25.0), "MOVER",
			HORIZONTAL_ALIGNMENT_CENTER, 108.0, 14, Color(1, 1, 1, 0.82))
	draw_string(font, Vector2(size.x * 0.55, size.y * 0.92), "DESLIZA PARA MIRAR",
			HORIZONTAL_ALIGNMENT_CENTER, size.x * 0.42, 13, Color(1, 1, 1, 0.72))
