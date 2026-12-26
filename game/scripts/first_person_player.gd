extends CharacterBody3D
## Movimiento básico, cámara y entrada táctil Android.

const LOOK_SENSITIVITY := 0.0032
const MAX_LOOK_PITCH := 1.25
const WALK_SPEED := 4.5
const GRAVITY := 22.0

@onready var _camera: Camera3D = $Camera3D
var _touch_hud: Control
var _move_touch_id := -1
var _look_touch_id := -1
var _joystick_vector := Vector2.ZERO


func _ready() -> void:
	floor_snap_length = 0.2
	_camera.current = true
	var viewer: Object = ClassDB.instantiate("VoxelViewer")
	if viewer == null:
		push_error("No se pudo crear VoxelViewer para el jugador.")
	else:
		viewer.set("requires_visuals", true)
		viewer.set("requires_collisions", true)
		viewer.set("view_distance", 40)
		_camera.add_child(viewer)

	if OS.has_feature("mobile"):
		var canvas := CanvasLayer.new()
		canvas.layer = 10
		add_child(canvas)
		_touch_hud = Control.new()
		_touch_hud.set_script(load("res://scripts/mobile_touch_hud.gd"))
		_touch_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_touch_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		canvas.add_child(_touch_hud)
	elif DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		_handle_drag(event as InputEventScreenDrag)
	elif event is InputEventMouseMotion and not OS.has_feature("mobile") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look((event as InputEventMouseMotion).relative)
	elif event is InputEventMouseButton and not OS.has_feature("mobile"):
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _handle_touch(event: InputEventScreenTouch) -> void:
	var viewport := get_viewport().get_visible_rect().size
	if event.pressed:
		if event.position.x < viewport.x * 0.46 and event.position.y > viewport.y * 0.45:
			if _move_touch_id == -1:
				_move_touch_id = event.index
				_update_joystick(event.position)
		elif event.position.x >= viewport.x * 0.46 and _look_touch_id == -1:
			_look_touch_id = event.index
	else:
		if event.index == _move_touch_id:
			_move_touch_id = -1
			_joystick_vector = Vector2.ZERO
			_update_hud()
		if event.index == _look_touch_id:
			_look_touch_id = -1


func _handle_drag(event: InputEventScreenDrag) -> void:
	if event.index == _move_touch_id:
		_update_joystick(event.position)
	elif event.index == _look_touch_id:
		_apply_look(event.screen_relative)


func _update_joystick(position: Vector2) -> void:
	var viewport := get_viewport().get_visible_rect().size
	var center := Vector2(viewport.x * 0.19, viewport.y * 0.80)
	var radius := clampf(minf(viewport.x, viewport.y) * 0.16, 58.0, 84.0)
	_joystick_vector = (position - center).limit_length(radius) / radius
	if _joystick_vector.length() < 0.12:
		_joystick_vector = Vector2.ZERO
	_update_hud()


func _update_hud() -> void:
	if is_instance_valid(_touch_hud):
		_touch_hud.call("set_joystick_state", _move_touch_id != -1, _joystick_vector)


func _apply_look(delta: Vector2) -> void:
	rotate_y(-delta.x * LOOK_SENSITIVITY)
	_camera.rotation.x = clampf(
			_camera.rotation.x - delta.y * LOOK_SENSITIVITY,
			-MAX_LOOK_PITCH, MAX_LOOK_PITCH)


func _physics_process(delta: float) -> void:
	var keyboard := Vector2(
			float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
			float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W)))
	var movement := keyboard + _joystick_vector
	if movement.length() > 1.0:
		movement = movement.normalized()

	var direction := global_transform.basis * Vector3(movement.x, 0.0, movement.y)
	direction.y = 0.0
	if direction.length_squared() > 0.0:
		direction = direction.normalized()

	velocity.x = direction.x * WALK_SPEED
	velocity.z = direction.z * WALK_SPEED
	if is_on_floor():
		if velocity.y < 0.0:
			velocity.y = 0.0
	else:
		velocity.y -= GRAVITY * delta
	move_and_slide()
