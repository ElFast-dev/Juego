extends CharacterBody3D
## Movimiento en primera persona y edición directa de vóxeles desde la pantalla.

const LOOK_SENSITIVITY := 0.0032
const MAX_LOOK_PITCH := 1.25
const WALK_SPEED := 4.5
const GRAVITY := 22.0
const JUMP_VELOCITY := 7.0

# Parámetros provisionales de la prueba de edición voxel.
const MAX_BLOCK_INTERACTION_DISTANCE := 8.0
const BLOCK_BREAK_HOLD_SECONDS := 0.7
const PLACE_TAP_MAX_SECONDS := 0.18
const SELECTED_BLOCK_ID := 1 # Césped
const AIR_BLOCK_ID := 0
const MOUSE_INTERACTION_ID := -2
const INVALID_VOXEL_POSITION := Vector3i(2147483647, 2147483647, 2147483647)
const TOUCH_TAP_MAX_MOVEMENT := 18.0
const PLAYER_HEIGHT_METERS := 1.85
const PLAYER_CAPSULE_RADIUS_METERS := 0.34

@onready var _camera: Camera3D = $Camera3D
var _touch_hud: Control
var _voxel_terrain: Node3D
var _voxel_tool: Object

var _move_touch_id := -1
var _look_touch_id := -1
var _jump_touch_id := -1
var _joystick_vector := Vector2.ZERO
var _jump_requested := false
var _controls_enabled := false

# El dedo de edición puede mover el cursor y la cámara durante la minería.
# Un segundo dedo también puede tomar la cámara de forma independiente.
var _interaction_active := false
var _interaction_touch_id := -1
var _interaction_screen_position := Vector2.ZERO
var _interaction_start_position := Vector2.ZERO
var _interaction_press_elapsed := 0.0
var _interaction_target_elapsed := 0.0
var _interaction_target := INVALID_VOXEL_POSITION
var _interaction_moved := false
var _did_break_during_interaction := false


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
		_touch_hud.visible = _controls_enabled
		canvas.add_child(_touch_hud)


func set_voxel_terrain(terrain: Node3D) -> void:
	_voxel_terrain = terrain
	_voxel_tool = terrain.call("get_voxel_tool")
	if _voxel_tool == null:
		push_error("VoxelTerrain no devolvió VoxelTool para editar bloques.")
		return
	_voxel_tool.set("channel", 0)


func get_selected_block_id() -> int:
	return SELECTED_BLOCK_ID


func get_max_block_interaction_distance() -> float:
	return MAX_BLOCK_INTERACTION_DISTANCE


func get_block_break_hold_seconds() -> float:
	return BLOCK_BREAK_HOLD_SECONDS


func get_place_tap_max_seconds() -> float:
	return PLACE_TAP_MAX_SECONDS


func get_player_height_meters() -> float:
	return PLAYER_HEIGHT_METERS


func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled
	if is_instance_valid(_touch_hud):
		_touch_hud.visible = enabled

	if not enabled:
		_move_touch_id = -1
		_look_touch_id = -1
		_jump_touch_id = -1
		_joystick_vector = Vector2.ZERO
		_jump_requested = false
		_cancel_block_interaction()
		_update_hud()
		if not OS.has_feature("mobile") and DisplayServer.get_name() != "headless":
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif not OS.has_feature("mobile") and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if not _controls_enabled:
		return

	if event is InputEventScreenTouch:
		_handle_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		_handle_drag(event as InputEventScreenDrag)
	elif event is InputEventMouseMotion and not OS.has_feature("mobile") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var mouse_motion := event as InputEventMouseMotion
		if _interaction_touch_id == MOUSE_INTERACTION_ID:
			if mouse_motion.relative.length() > TOUCH_TAP_MAX_MOVEMENT:
				_interaction_moved = true
		_apply_look(mouse_motion.relative)
	elif event is InputEventMouseButton and not OS.has_feature("mobile"):
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			if mouse_event.pressed:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
				var viewport_size := get_viewport().get_visible_rect().size
				_begin_block_interaction(viewport_size * 0.5, MOUSE_INTERACTION_ID)
			elif _interaction_touch_id == MOUSE_INTERACTION_ID:
				_finish_block_interaction()
	elif event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo:
			if key_event.keycode == KEY_SPACE:
				_jump_requested = true
			elif key_event.keycode == KEY_ESCAPE and not OS.has_feature("mobile"):
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		# Las zonas reservadas del HUD nunca inician una edición voxel.
		if (
			is_instance_valid(_touch_hud)
			and bool(_touch_hud.call("is_joystick_position", event.position))
		):
			if _move_touch_id == -1:
				_move_touch_id = event.index
				_update_joystick(event.position)
			return

		if is_instance_valid(_touch_hud) and bool(
			_touch_hud.call("is_jump_button_position", event.position)
		):
			if _jump_touch_id == -1:
				_jump_touch_id = event.index
				_jump_requested = true
			return

		if not _interaction_active:
			# Este dedo define el punto exacto de edición. No mueve la cámara.
			_begin_block_interaction(event.position, event.index)
		elif event.index != _interaction_touch_id and _look_touch_id == -1:
			# Un dedo adicional gira la cámara sin desplazar el cursor del bloque.
			_look_touch_id = event.index
	else:
		var was_interaction_touch := event.index == _interaction_touch_id
		var was_look_touch := event.index == _look_touch_id

		if event.index == _move_touch_id:
			_move_touch_id = -1
			_joystick_vector = Vector2.ZERO
			_update_hud()
		if event.index == _jump_touch_id:
			_jump_touch_id = -1

		if was_interaction_touch:
			if event.canceled:
				_cancel_block_interaction()
			else:
				_finish_block_interaction()

		# No se reasigna la cámara al dedo que está rompiendo un bloque.
		if was_look_touch:
			_look_touch_id = -1


func _should_convert_interaction_drag_to_camera(
	travelled_pixels: float, camera_touch_already_active: bool
) -> bool:
	# Un gesto rápido puede seguir girando la cámara. Cuando el contacto
	# supera el umbral de toque breve, el dedo queda dedicado a minar y el
	# rayo sigue su posición para permitir pasar a bloques contiguos.
	var interaction_has_become_a_mining_gesture := (
		_interaction_press_elapsed > PLACE_TAP_MAX_SECONDS
		or _did_break_during_interaction
	)
	return (
		travelled_pixels > TOUCH_TAP_MAX_MOVEMENT
		and not camera_touch_already_active
		and not interaction_has_become_a_mining_gesture
	)


func _handle_drag(event: InputEventScreenDrag) -> void:
	if event.index == _move_touch_id:
		_update_joystick(event.position)
		return

	if event.index == _interaction_touch_id:
		var travelled := event.position.distance_to(_interaction_start_position)
		if travelled > TOUCH_TAP_MAX_MOVEMENT:
			_interaction_moved = true

		if _should_convert_interaction_drag_to_camera(
			travelled, _look_touch_id != -1
		):
			# Un arrastre de un solo dedo es gesto de cámara, no una rotura.
			_cancel_block_interaction()
			_look_touch_id = event.index
			_apply_look(event.screen_relative)
			return

		# Durante la minería, el mismo dedo desplaza el punto de selección y
		# también gira la cámara. El rayo se vuelve a calcular con ambos cambios.
		_interaction_screen_position = event.position
		var interaction_is_mining := (
			_interaction_press_elapsed > PLACE_TAP_MAX_SECONDS
			or _did_break_during_interaction
		)
		# Si hay un segundo dedo de cámara, este conserva la propiedad de la vista
		# para no aplicar dos deltas en el mismo frame.
		if interaction_is_mining and _look_touch_id == -1:
			_apply_look(event.screen_relative)
	elif event.index == _look_touch_id:
		_apply_look(event.screen_relative)


func _begin_block_interaction(screen_position: Vector2, touch_id: int) -> void:
	if not is_instance_valid(_voxel_tool):
		return
	_interaction_active = true
	_interaction_touch_id = touch_id
	_interaction_screen_position = screen_position
	_interaction_start_position = screen_position
	_interaction_press_elapsed = 0.0
	_interaction_target_elapsed = 0.0
	_interaction_target = INVALID_VOXEL_POSITION
	_interaction_moved = false
	_did_break_during_interaction = false


func _finish_block_interaction() -> void:
	if not _interaction_active:
		return

	if (
		not _did_break_during_interaction
		and _is_valid_placement_tap(
			_interaction_press_elapsed,
			_interaction_moved
		)
	):
		var hit: Object = _raycast_voxel_at_screen_position(_interaction_screen_position)
		if hit != null:
			var placement_position: Vector3i = hit.get("previous_position")
			try_place_voxel_at(placement_position)

	# Una pulsación intermedia se cancela; no coloca ni rompe.
	_cancel_block_interaction()


func _is_valid_placement_tap(press_seconds: float, moved: bool) -> bool:
	return press_seconds <= PLACE_TAP_MAX_SECONDS and not moved


func _cancel_block_interaction() -> void:
	_interaction_active = false
	_interaction_touch_id = -1
	_interaction_press_elapsed = 0.0
	_interaction_target_elapsed = 0.0
	_interaction_target = INVALID_VOXEL_POSITION
	_interaction_moved = false
	_did_break_during_interaction = false


func _request_mobile_jump(position: Vector2) -> bool:
	if not is_instance_valid(_touch_hud):
		return false
	if not bool(_touch_hud.call("is_jump_button_position", position)):
		return false
	_jump_requested = true
	return true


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
		-MAX_LOOK_PITCH,
		MAX_LOOK_PITCH
	)


func _raycast_voxel_at_screen_position(screen_position: Vector2) -> Object:
	if not is_instance_valid(_voxel_tool):
		return null
	var ray_origin := _camera.project_ray_origin(screen_position)
	var ray_direction := _camera.project_ray_normal(screen_position)
	# Se amplía el rayo por la separación cuerpo-cámara y luego se valida
	# la distancia euclídea real desde el jugador hasta la superficie alcanzada.
	var camera_offset := global_position.distance_to(ray_origin)
	var hit: Object = _voxel_tool.call(
		"raycast",
		ray_origin,
		ray_direction,
		MAX_BLOCK_INTERACTION_DISTANCE + camera_offset
	)
	if hit == null:
		return null
	var hit_distance := float(hit.get("distance"))
	var hit_world_position := ray_origin + ray_direction * hit_distance
	if global_position.distance_to(hit_world_position) > MAX_BLOCK_INTERACTION_DISTANCE:
		return null
	return hit


func _update_block_interaction(delta: float) -> void:
	if not _interaction_active or not is_instance_valid(_voxel_tool):
		return

	_interaction_press_elapsed += delta
	var hit: Object = _raycast_voxel_at_screen_position(_interaction_screen_position)
	if hit == null:
		_interaction_target = INVALID_VOXEL_POSITION
		_interaction_target_elapsed = 0.0
		return

	var target_position: Vector3i = hit.get("position")
	if not _is_voxel_inside_terrain(target_position) or not _is_voxel_editable(target_position):
		_interaction_target = INVALID_VOXEL_POSITION
		_interaction_target_elapsed = 0.0
		return

	if target_position != _interaction_target:
		# Al cambiar la vista y apuntar a otro bloque, la rotura empieza desde cero.
		_interaction_target = target_position
		_interaction_target_elapsed = 0.0

	_interaction_target_elapsed += delta
	if _interaction_target_elapsed >= BLOCK_BREAK_HOLD_SECONDS:
		if try_break_voxel_at(_interaction_target):
			_did_break_during_interaction = true
		# El siguiente frame vuelve a consultar el rayo; no conserva el primer bloque.
		_interaction_target = INVALID_VOXEL_POSITION
		_interaction_target_elapsed = 0.0


func _is_voxel_inside_terrain(position: Vector3i) -> bool:
	if not is_instance_valid(_voxel_terrain):
		return false
	var bounds: AABB = _voxel_terrain.get("bounds")
	var local_center := _voxel_terrain.to_local(
		Vector3(position) + Vector3(0.5, 0.5, 0.5)
	)
	return bounds.has_point(local_center)


func _is_voxel_editable(position: Vector3i) -> bool:
	if not _is_voxel_inside_terrain(position) or not is_instance_valid(_voxel_tool):
		return false
	return bool(
		_voxel_tool.call(
			"is_area_editable",
			AABB(Vector3(position), Vector3.ONE)
		)
	)


func _get_voxel_world_bounds(position: Vector3i) -> AABB:
	var voxel_world_origin := _voxel_terrain.to_global(Vector3(position))
	return AABB(voxel_world_origin, Vector3.ONE)


func _voxel_overlaps_player_body(position: Vector3i) -> bool:
	if not is_instance_valid(_voxel_terrain):
		return false

	# Distancia mínima entre el eje vertical de la cápsula y la caja del vóxel.
	# Evita falsos positivos de la antigua caja envolvente de 1,04 m de ancho.
	var voxel_bounds := _get_voxel_world_bounds(position)
	var closest_x := clampf(global_position.x, voxel_bounds.position.x, voxel_bounds.end.x)
	var closest_z := clampf(global_position.z, voxel_bounds.position.z, voxel_bounds.end.z)
	var distance_x := global_position.x - closest_x
	var distance_z := global_position.z - closest_z

	var capsule_axis_bottom := global_position.y + PLAYER_CAPSULE_RADIUS_METERS
	var capsule_axis_top := global_position.y + PLAYER_HEIGHT_METERS - PLAYER_CAPSULE_RADIUS_METERS
	var distance_y := 0.0
	if capsule_axis_top < voxel_bounds.position.y:
		distance_y = voxel_bounds.position.y - capsule_axis_top
	elif capsule_axis_bottom > voxel_bounds.end.y:
		distance_y = capsule_axis_bottom - voxel_bounds.end.y

	var distance_squared := (
		distance_x * distance_x
		+ distance_y * distance_y
		+ distance_z * distance_z
	)
	var radius_squared := PLAYER_CAPSULE_RADIUS_METERS * PLAYER_CAPSULE_RADIUS_METERS
	return distance_squared < radius_squared - 0.00001



func try_break_voxel_at(position: Vector3i) -> bool:
	if not _is_voxel_editable(position):
		return false
	# Solo se protege la cápsula real. El bloque del suelo bajo los pies
	# puede romperse; el personaje caerá cuando desaparezca su apoyo.
	if _voxel_overlaps_player_body(position):
		return false
	var current_id := int(_voxel_tool.call("get_voxel", position))
	if current_id == AIR_BLOCK_ID:
		return false

	# Se edita directamente el voxel. No se añade ninguna malla de sustitución:
	# el cubo temporal de color uniforme resultaba visible al jugador.
	_voxel_tool.call("set_voxel", position, AIR_BLOCK_ID)
	return true


func try_place_voxel_at(position: Vector3i) -> bool:
	if not _is_voxel_editable(position):
		return false
	if int(_voxel_tool.call("get_voxel", position)) != AIR_BLOCK_ID:
		return false
	if _voxel_overlaps_player_body(position):
		return false
	_voxel_tool.call("set_voxel", position, SELECTED_BLOCK_ID)
	return true


func _physics_process(delta: float) -> void:
	var keyboard := Vector2(
		float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
		float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	)
	var movement := keyboard + _joystick_vector
	if movement.length() > 1.0:
		movement = movement.normalized()

	var direction := global_transform.basis * Vector3(movement.x, 0.0, movement.y)
	direction.y = 0.0
	if direction.length_squared() > 0.0:
		direction = direction.normalized()

	velocity.x = direction.x * WALK_SPEED
	velocity.z = direction.z * WALK_SPEED

	var wants_jump := _jump_requested
	_jump_requested = false
	if is_on_floor():
		if wants_jump:
			velocity.y = JUMP_VELOCITY
		elif velocity.y < 0.0:
			velocity.y = 0.0
	else:
		velocity.y -= GRAVITY * delta

	move_and_slide()
	_update_block_interaction(delta)
