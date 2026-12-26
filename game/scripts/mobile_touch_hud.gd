extends Control
## HUD táctil vectorial, sin imágenes ni dependencias externas.

const JUMP_BUTTON_X := 0.84
const JUMP_BUTTON_Y := 0.80
const JOYSTICK_X := 0.19
const JOYSTICK_Y := 0.80
var _active := false
var _offset := Vector2.ZERO


func set_joystick_state(active: bool, normalized_offset: Vector2) -> void:
	_active = active
	_offset = normalized_offset
	queue_redraw()


func _joystick_center() -> Vector2:
	return Vector2(size.x * JOYSTICK_X, size.y * JOYSTICK_Y)


func _joystick_radius() -> float:
	return clampf(minf(size.x, size.y) * 0.16, 58.0, 84.0)


func is_joystick_position(position: Vector2) -> bool:
	if size.x <= 0.0 or size.y <= 0.0:
		return false
	# Reservar solo el área circular real del joystick y un margen ergonómico.
	# El resto de la pantalla permanece disponible para tocar bloques incluso
	# mientras otro dedo mantiene el joystick.
	return position.distance_to(_joystick_center()) <= _joystick_radius() * 1.55


func _jump_button_center() -> Vector2:
	return Vector2(size.x * JUMP_BUTTON_X, size.y * JUMP_BUTTON_Y)


func _jump_button_radius() -> float:
	return clampf(minf(size.x, size.y) * 0.075, 58.0, 84.0)


func is_jump_button_position(position: Vector2) -> bool:
	if size.x <= 0.0 or size.y <= 0.0:
		return false
	return position.distance_to(_jump_button_center()) <= _jump_button_radius() * 1.4


func _draw() -> void:
	var center := _joystick_center()
	var radius := _joystick_radius()
	var knob := center + _offset * radius
	draw_circle(center, radius, Color(0.04, 0.07, 0.09, 0.24))
	draw_arc(center, radius, 0.0, TAU, 48, Color(0.92, 0.96, 1.0, 0.48), 3.0, true)
	draw_circle(center, 4.0, Color(1.0, 1.0, 1.0, 0.38))
	draw_circle(knob, 28.0, Color(0.12, 0.18, 0.22, 0.58 if _active else 0.34))
	draw_arc(knob, 28.0, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.68), 2.0, true)

	var jump_center := _jump_button_center()
	var jump_radius := _jump_button_radius()
	draw_circle(jump_center, jump_radius, Color(0.04, 0.07, 0.09, 0.34))
	draw_arc(jump_center, jump_radius, 0.0, TAU, 48, Color(0.92, 0.96, 1.0, 0.68), 3.0, true)
	var arrow_color := Color(1.0, 1.0, 1.0, 0.92)
	draw_line(
		jump_center + Vector2(0.0, 19.0),
		jump_center + Vector2(0.0, -18.0),
		arrow_color, 5.0, true
	)
	draw_line(
		jump_center + Vector2(0.0, -18.0),
		jump_center + Vector2(-14.0, -4.0),
		arrow_color, 5.0, true
	)
	draw_line(
		jump_center + Vector2(0.0, -18.0),
		jump_center + Vector2(14.0, -4.0),
		arrow_color, 5.0, true
	)
