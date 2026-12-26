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
const PLAYER_PROTECTION_HALF_EXTENT := 0.52
const PLAYER_SUPPORT_PROTECTION_DEPTH := 0.18
const BREAK_COVER_SCALE := 1.004
const BREAK_COVER_RENDER_FRAMES := 2

@onready var _camera: Camera3D = $Camera3D
var _touch_hud: Control
var _voxel_terrain: Node3D
var _voxel_tool: Object
var _temporary_break_covers: Array[MeshInstance3D] = []

var _move_touch_id := -1
var _look_touch_id := -1
var _jump_touch_id := -1
var _joystick_vector := Vector2.ZERO
var _jump_requested := false
var _controls_enabled := false

# Un dedo fija el punto de interacción; un segundo dedo mueve la cámara.
var _interaction_active := false
var _interaction_touch_id := -1
var _interaction_screen_position := Vector2.ZERO
var _interaction_start_position := Vector2.ZERO
var _interaction_press_elapsed := 0.0
var _interaction_target_elapsed := 0.0
var _interaction_target := INVALID_VOXEL_POSITION
var _interaction_moved := false
var _interaction_used_movement_control := false
var _interaction_used_secondary_touch := false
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


func get_active_break_cover_count() -> int:
	var count := 0
	for cover in _temporary_break_covers:
		if is_instance_valid(cover):
			count += 1
	return count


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
		if (
			is_instance_valid(_touch_hud)
			and bool(_touch_hud.call("is_joystick_position", event.position))
		):
			if _move_touch_id == -1:
				_move_touch_id = event.index
				_update_joystick(event.position)
			if _interaction_active:
				_interaction_used_movement_control = true
			return

		if is_instance_valid(_touch_hud) and bool(
			_touch_hud.call("is_jump_button_position", event.position)
		):
			if _jump_touch_id == -1:
				_jump_touch_id = event.index
				_jump_requested = true
			if _interaction_active:
				_interaction_used_movement_control = true
			return

		if not _interaction_active:
			_begin_block_interaction(event.position, event.index)
		elif event.index != _interaction_touch_id:
			# El segundo dedo se convierte en control de cámara. Al soltarlo,
			# el dedo de interacción recupera automáticamente el control de vista.
			_interaction_used_secondary_touch = true
			if _look_touch_id == -1 or _look_touch_id == _interaction_touch_id:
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

		if was_look_touch:
			_restore_camera_control_after_touch_release(event.index)


func _handle_drag(event: InputEventScreenDrag) -> void:
	if event.index == _move_touch_id:
		_update_joystick(event.position)
		return

	if event.index == _interaction_touch_id:
		_interaction_screen_position = event.position
		if event.position.distance_to(_interaction_start_position) > TOUCH_TAP_MAX_MOVEMENT:
			_interaction_moved = true
		if event.index == _look_touch_id:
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
	_interaction_used_movement_control = (
		_move_touch_id != -1
		or _jump_touch_id != -1
		or _jump_requested
		or _joystick_vector.length() > 0.12
	)
	_interaction_used_secondary_touch = false
	_did_break_during_interaction = false
	# El dedo que toca el bloque puede mover la vista; otro dedo puede asumir
	# temporalmente ese papel sin perder el punto de interacción original.
	_look_touch_id = touch_id


func _finish_block_interaction() -> void:
	if not _interaction_active:
		return

	if (
		not _did_break_during_interaction
		and _is_valid_placement_tap(
			_interaction_press_elapsed,
			_interaction_moved,
			_interaction_used_movement_control or _interaction_used_secondary_touch,
			_is_player_stationary_for_placement()
		)
	):
		var hit: Object = _raycast_voxel_at_screen_position(_interaction_screen_position)
		if hit != null:
			var placement_position: Vector3i = hit.get("previous_position")
			try_place_voxel_at(placement_position)

	# Las pulsaciones entre 0,18 y 0,7 s se cancelan: no rompen ni colocan.
	_cancel_block_interaction()


func _is_valid_placement_tap(
	press_seconds: float,
	moved: bool,
	used_other_control: bool,
	player_stationary: bool
) -> bool:
	return (
		press_seconds <= PLACE_TAP_MAX_SECONDS
		and not moved
		and not used_other_control
		and player_stationary
	)


func _is_player_stationary_for_placement() -> bool:
	if not is_on_floor():
		return false
	if (
		_move_touch_id != -1
		or _jump_touch_id != -1
		or _jump_requested
		or _joystick_vector.length() > 0.12
	):
		return false
	if Vector2(velocity.x, velocity.z).length() > 0.08 or absf(velocity.y) > 0.08:
		return false
	if (
		Input.is_key_pressed(KEY_W)
		or Input.is_key_pressed(KEY_A)
		or Input.is_key_pressed(KEY_S)
		or Input.is_key_pressed(KEY_D)
	):
		return false
	return true


func _cancel_block_interaction() -> void:
	_interaction_active = false
	_interaction_touch_id = -1
	_interaction_press_elapsed = 0.0
	_interaction_target_elapsed = 0.0
	_interaction_target = INVALID_VOXEL_POSITION
	_interaction_moved = false
	_interaction_used_movement_control = false
	_interaction_used_secondary_touch = false
	_did_break_during_interaction = false


func _restore_camera_control_after_touch_release(released_touch_id: int) -> void:
	if _look_touch_id != released_touch_id:
		return
	_look_touch_id = -1
	if (
		_interaction_active
		and _interaction_touch_id >= 0
		and _interaction_touch_id != released_touch_id
	):
		_look_touch_id = _interaction_touch_id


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


func _get_player_protection_bounds() -> AABB:
	var half_extent := PLAYER_PROTECTION_HALF_EXTENT
	return AABB(
		global_position + Vector3(-half_extent, -PLAYER_SUPPORT_PROTECTION_DEPTH, -half_extent),
		Vector3(
			half_extent * 2.0,
			1.8 + PLAYER_SUPPORT_PROTECTION_DEPTH,
			half_extent * 2.0
		)
	)


func _voxel_overlaps_player_protection(position: Vector3i) -> bool:
	if not is_instance_valid(_voxel_terrain):
		return false
	var voxel_world_origin := _voxel_terrain.to_global(Vector3(position))
	var voxel_bounds := AABB(voxel_world_origin, Vector3.ONE)
	return voxel_bounds.intersects(_get_player_protection_bounds())


func _get_voxel_material_color(voxel_id: int) -> Color:
	match voxel_id:
		1:
			return Color(0.29, 0.62, 0.24)
		2:
			return Color(0.48, 0.31, 0.17)
		3:
			return Color(0.43, 0.47, 0.51)
		_:
			return Color(0.5, 0.5, 0.5)


func _create_temporary_break_cover(
	position: Vector3i, voxel_id: int
) -> MeshInstance3D:
	if not is_instance_valid(_voxel_terrain):
		return null
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * BREAK_COVER_SCALE

	var cover := MeshInstance3D.new()
	cover.mesh = mesh
	cover.position = _voxel_terrain.to_local(
		Vector3(position) + Vector3(0.5, 0.5, 0.5)
	)
	var material := StandardMaterial3D.new()
	material.albedo_color = _get_voxel_material_color(voxel_id)
	material.roughness = 1.0
	cover.material_override = material
	cover.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cover.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_voxel_terrain.add_child(cover)
	_temporary_break_covers.append(cover)
	_expire_temporary_break_cover(cover)
	return cover


func _expire_temporary_break_cover(cover: MeshInstance3D) -> void:
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame
		await get_tree().process_frame
	else:
		for frame in range(BREAK_COVER_RENDER_FRAMES):
			await RenderingServer.frame_post_draw
	if is_instance_valid(cover):
		cover.queue_free()
	_temporary_break_covers.erase(cover)


func try_break_voxel_at(position: Vector3i) -> bool:
	if not _is_voxel_editable(position):
		return false
	# No se puede destruir el voxel que intersecta el cuerpo ni el que sostiene los pies.
	if _voxel_overlaps_player_protection(position):
		return false
	var current_id := int(_voxel_tool.call("get_voxel", position))
	if current_id == AIR_BLOCK_ID:
		return false

	# Voxel Tools remalla los bloques vecinos de forma asíncrona. Una copia visual
	# de un frame cubre el hueco mientras llegan las mallas actualizadas.
	_create_temporary_break_cover(position, current_id)
	_voxel_tool.call("set_voxel", position, AIR_BLOCK_ID)
	return true


func try_place_voxel_at(position: Vector3i) -> bool:
	if not _is_voxel_editable(position):
		return false
	if int(_voxel_tool.call("get_voxel", position)) != AIR_BLOCK_ID:
		return false
	if _voxel_overlaps_player_protection(position):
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
