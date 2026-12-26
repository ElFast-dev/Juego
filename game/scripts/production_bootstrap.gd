extends Node3D

const VOXEL_EXTENSION_PATH := "res://addons/zylann.voxel/voxel.gdextension"
const PLAYER_SCENE := preload("res://scenes/player.tscn")
const VOXEL_EXTENSION_TIMEOUT_ATTEMPTS := 120
const BLOCK_ASSIGNMENT_TIMEOUT_ATTEMPTS := 240
const BLOCK_ASSIGNMENT_RETRY_INTERVAL := 0.05
const INITIAL_MESH_TIMEOUT_ATTEMPTS := 480
const INITIAL_MESH_POLL_INTERVAL := 0.25
const SPAWN_COLLISION_TIMEOUT_ATTEMPTS := 300
const REQUIRED_CLASSES := [
	"VoxelTerrain",
	"VoxelMesherBlocky",
	"VoxelBlockyLibrary",
	"VoxelBlockyModelEmpty",
	"VoxelBlockyModelCube",
	"VoxelViewer",
	"VoxelBuffer",
]


func _ready() -> void:
	call_deferred("_initialize_prototype")


func _initialize_prototype() -> void:
	print("VOXEL_STARTUP_BEGIN")
	var extension: Resource = null
	for attempt in range(VOXEL_EXTENSION_TIMEOUT_ATTEMPTS):
		extension = load(VOXEL_EXTENSION_PATH)
		if extension != null:
			break
		await get_tree().create_timer(0.05).timeout
	if extension == null:
		_fail("No se pudo cargar Voxel Tools GDExtension tras varios intentos.")
		return

	# En el primer arranque Android la carga nativa y el registro de clases
	# pueden tardar más que en un inicio con cachés ya preparadas.
	var missing_classes: Array[String] = []
	for attempt in range(VOXEL_EXTENSION_TIMEOUT_ATTEMPTS):
		missing_classes.clear()
		for required_class in REQUIRED_CLASSES:
			if not ClassDB.class_exists(required_class):
				missing_classes.append(required_class)
		if missing_classes.is_empty():
			break
		await get_tree().create_timer(0.05).timeout

	if not missing_classes.is_empty():
		_fail("Voxel Tools no registró estas clases: " + str(missing_classes))
		return
	print("VOXEL_EXTENSION_READY: PASS")

	if not _run_mobile_controls_smoke_test():
		return

	var noise := FastNoiseLite.new()
	noise.seed = 24681357
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.018
	noise.fractal_octaves = 3
	noise.fractal_gain = 0.45

	var builder_script := load("res://scripts/terrain_generator.gd") as Script
	if builder_script == null:
		_fail("No se pudo cargar el constructor procedural de chunks.")
		return
	var builder: Object = builder_script.new(noise)
	if builder == null:
		_fail("No se pudo crear el constructor procedural de chunks.")
		return

	var terrain := _create_terrain()
	if terrain == null:
		return
	# El terreno permanece oculto hasta que todas las mallas del mapa inicial
	# hayan sido procesadas; así no se muestran chunks a medio construir.
	terrain.visible = false
	add_child(terrain)
	_create_environment()

	var player := PLAYER_SCENE.instantiate() as CharacterBody3D
	if player == null:
		_fail("No se pudo instanciar el jugador.")
		return

	var surface := int(builder.call("get_surface_height", 1, 1))
	player.position = Vector3(1.5, float(surface + 1) + 0.04, 1.5)
	# No activar gravedad, entrada ni movimiento durante la preparación del mundo.
	player.velocity = Vector3.ZERO
	player.set_physics_process(false)
	add_child(player)
	player.call("set_voxel_terrain", terrain)

	# VoxelViewer y VoxelTerrain se inicializan de forma asíncrona. La carga del
	# mundo se reintenta hasta que cada bloque sea aceptado por el terreno.
	if not await _populate_world(terrain, builder):
		return
	await _validate_terrain(terrain, builder, player)


func _create_terrain() -> Node3D:
	var terrain := ClassDB.instantiate("VoxelTerrain") as Node3D
	var mesher: Object = ClassDB.instantiate("VoxelMesherBlocky")
	var library: Object = ClassDB.instantiate("VoxelBlockyLibrary")
	var air: Object = ClassDB.instantiate("VoxelBlockyModelEmpty")
	if terrain == null or mesher == null or library == null or air == null:
		_fail("No se pudieron instanciar los recursos del terreno.")
		return null

	var grass := _create_cube(Color(0.29, 0.62, 0.24))
	var dirt := _create_cube(Color(0.48, 0.31, 0.17))
	var stone := _create_cube(Color(0.43, 0.47, 0.51))
	if grass == null or dirt == null or stone == null:
		_fail("No se pudieron crear los modelos cúbicos.")
		return null

	var ids := [
		int(library.call("add_model", air)),
		int(library.call("add_model", grass)),
		int(library.call("add_model", dirt)),
		int(library.call("add_model", stone)),
	]
	if ids != [0, 1, 2, 3]:
		_fail("La biblioteca voxel asignó IDs inesperados: " + str(ids))
		return null

	library.call("bake")
	mesher.set("library", library)
	terrain.set("mesher", mesher)
	terrain.set("bounds", AABB(Vector3(-16, -16, -16), Vector3(48, 32, 48)))
	terrain.set("max_view_distance", 40)
	terrain.set("mesh_block_size", 16)
	terrain.set("generate_collisions", true)

	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 1.0
	terrain.set("material_override", material)
	return terrain


func _create_cube(color: Color) -> Object:
	var model: Object = ClassDB.instantiate("VoxelBlockyModelCube")
	if model != null:
		model.set("color", color)
	return model


func _populate_world(terrain: Node3D, builder: Object) -> bool:
	var pending_positions: Array[Vector3i] = []
	var pending_buffers: Array[Object] = []
	# Parche inicial de 48x48x32 voxels: 3x3 bloques horizontales por dos alturas.
	for block_y in range(-1, 1):
		for block_z in range(-1, 2):
			for block_x in range(-1, 2):
				var block_position := Vector3i(block_x, block_y, block_z)
				var buffer: Object = ClassDB.instantiate("VoxelBuffer")
				if buffer == null:
					_fail("No se pudo crear un VoxelBuffer.")
					return false
				builder.call("populate_block", buffer, block_position)
				pending_positions.append(block_position)
				pending_buffers.append(buffer)

	# Un primer rechazo no es definitivo: el visor puede seguir registrando
	# los bloques del área inicial durante el arranque frío del dispositivo.
	var assigned_blocks := 0
	var attempts := 0
	while not pending_positions.is_empty() and attempts < BLOCK_ASSIGNMENT_TIMEOUT_ATTEMPTS:
		var pending_index := pending_positions.size() - 1
		while pending_index >= 0:
			var block_position: Vector3i = pending_positions[pending_index]
			var buffer: Object = pending_buffers[pending_index]
			var accepted := bool(
				terrain.call("try_set_block_data", block_position, buffer)
			)
			if accepted:
				pending_positions.remove_at(pending_index)
				pending_buffers.remove_at(pending_index)
				assigned_blocks += 1
			pending_index -= 1
		if not pending_positions.is_empty():
			attempts += 1
			await get_tree().create_timer(BLOCK_ASSIGNMENT_RETRY_INTERVAL).timeout

	if not pending_positions.is_empty():
		var statistics: Dictionary = terrain.call("get_statistics")
		_fail(
			"VoxelTerrain no aceptó todos los bloques tras los reintentos. Pendientes: "
			+ str(pending_positions) + ". Estadísticas: " + str(statistics)
		)
		return false

	print("VOXEL_TERRAIN_BLOCK_ASSIGNMENT: PASS")
	print("VOXEL_EXPLORATION_BLOCKS_CREATED: ", assigned_blocks)
	return assigned_blocks == 18


func _create_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.51, 0.72, 0.91)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.82, 0.86, 0.91)
	environment.ambient_light_energy = 0.72
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = false
	add_child(sun)


func _run_mobile_controls_smoke_test() -> bool:
	var hud_script := load("res://scripts/mobile_touch_hud.gd") as Script
	if hud_script == null:
		_fail("No se pudo cargar el HUD táctil.")
		return false

	var hud := hud_script.new() as Control
	if hud == null:
		_fail("No se pudo instanciar el HUD táctil.")
		return false
	hud.size = Vector2(1000.0, 1000.0)
	var jump_center := Vector2(840.0, 800.0)
	var jump_hit_test := bool(hud.call("is_jump_button_position", jump_center))
	var joystick_center_test := bool(
		hud.call("is_joystick_position", Vector2(190.0, 800.0))
	)
	var joystick_edge_test := bool(
		hud.call("is_joystick_position", Vector2(270.0, 820.0))
	)
	var adjacent_world_area_test := not bool(
		hud.call("is_joystick_position", Vector2(350.0, 800.0))
	)
	var free_screen_test := (
		not bool(hud.call("is_jump_button_position", Vector2(500.0, 500.0)))
		and not bool(hud.call("is_joystick_position", Vector2(500.0, 500.0)))
	)
	if (
		not jump_hit_test
		or not joystick_center_test
		or not joystick_edge_test
		or not adjacent_world_area_test
		or not free_screen_test
	):
		hud.free()
		_fail("Las regiones táctiles reservadas no superan la prueba.")
		return false

	var test_player := PLAYER_SCENE.instantiate() as CharacterBody3D
	if test_player == null:
		hud.free()
		_fail("No se pudo instanciar el jugador para probar el salto.")
		return false
	# La prueba ejecuta _handle_drag sin añadir el jugador al árbol; inyectamos
	# la cámara que normalmente asigna @onready cuando entra en la escena.
	test_player.set("_camera", test_player.get_node("Camera3D"))
	test_player.set("_controls_enabled", true)
	test_player.set("_touch_hud", hud)

	var short_tap_places := bool(
		test_player.call("_is_valid_placement_tap", 0.12, false)
	)
	var interrupted_break_cancels := not bool(
		test_player.call("_is_valid_placement_tap", 0.35, false)
	)
	var drag_never_places := not bool(
		test_player.call("_is_valid_placement_tap", 0.12, true)
	)

	# Un arrastre rápido sigue siendo cámara, mientras que la pulsación mantenida
	# cambia al modo de minería y permite mover el cursor con el mismo dedo.
	var one_finger_drag_looks := bool(
		test_player.call("_should_convert_interaction_drag_to_camera", 24.0, false)
	)
	var second_finger_keeps_interaction := not bool(
		test_player.call("_should_convert_interaction_drag_to_camera", 24.0, true)
	)
	test_player.set("_interaction_press_elapsed", 0.25)
	var held_drag_keeps_mining := not bool(
		test_player.call("_should_convert_interaction_drag_to_camera", 24.0, false)
	)

	# Después del umbral de toque breve, el mismo dedo desplaza el cursor,
	# gira la cámara y mantiene activa la acción de minería.
	test_player.set("_interaction_press_elapsed", 0.25)
	test_player.set("_interaction_active", true)
	test_player.set("_interaction_touch_id", 4)
	test_player.set("_interaction_start_position", Vector2(500.0, 500.0))
	test_player.set("_interaction_screen_position", Vector2(500.0, 500.0))
	test_player.set("_look_touch_id", -1)
	var interaction_drag := InputEventScreenDrag.new()
	interaction_drag.index = 4
	interaction_drag.position = Vector2(525.0, 500.0)
	interaction_drag.screen_relative = Vector2(25.0, 0.0)
	var yaw_before_combined_drag := test_player.rotation.y
	test_player.call("_handle_drag", interaction_drag)
	var interaction_kept := bool(test_player.get("_interaction_active"))
	var cursor_followed: bool = (
		test_player.get("_interaction_screen_position") == Vector2(525.0, 500.0)
	)
	var mining_drag_rotates_camera := not is_equal_approx(
		yaw_before_combined_drag, test_player.rotation.y
	)
	var mining_drag_stays_single_touch := int(test_player.get("_look_touch_id")) == -1

	# Un segundo dedo puede controlar la cámara mientras la edición sigue activa.
	test_player.set("_look_touch_id", 7)
	var camera_pointer_separate := int(test_player.get("_look_touch_id")) == 7
	var second_interaction_drag := InputEventScreenDrag.new()
	second_interaction_drag.index = 4
	second_interaction_drag.position = Vector2(540.0, 500.0)
	second_interaction_drag.screen_relative = Vector2(15.0, 0.0)
	var yaw_before_secondary_interaction := test_player.rotation.y
	test_player.call("_handle_drag", second_interaction_drag)
	var mining_cursor_moves_with_secondary_camera: bool = (
		test_player.get("_interaction_screen_position") == Vector2(540.0, 500.0)
	)
	var mining_finger_does_not_double_rotate := is_equal_approx(
		yaw_before_secondary_interaction, test_player.rotation.y
	)
	var second_camera_drag := InputEventScreenDrag.new()
	second_camera_drag.index = 7
	second_camera_drag.position = Vector2(552.0, 500.0)
	second_camera_drag.screen_relative = Vector2(12.0, 0.0)
	var yaw_before_second_finger := test_player.rotation.y
	test_player.call("_handle_drag", second_camera_drag)
	var second_finger_rotates_camera := not is_equal_approx(
		yaw_before_second_finger, test_player.rotation.y
	)

	# Al levantar el dedo de cámara, no se reasigna la cámara al dedo que mina.
	var look_release := InputEventScreenTouch.new()
	look_release.index = 7
	look_release.pressed = false
	test_player.call("_handle_touch", look_release)
	var camera_not_reassigned := (
		int(test_player.get("_look_touch_id")) == -1
		and bool(test_player.get("_interaction_active"))
		and int(test_player.get("_interaction_touch_id")) == 4
	)

	# Tener el joystick y el salto activos no invalida un toque de construcción.
	test_player.set("_move_touch_id", 5)
	test_player.set("_jump_touch_id", 6)
	test_player.set("_jump_requested", true)
	var building_while_moving_or_jumping := bool(
		test_player.call("_is_valid_placement_tap", 0.12, false)
	)
	test_player.set("_interaction_active", false)
	if (
		not short_tap_places
		or not interrupted_break_cancels
		or not drag_never_places
		or not one_finger_drag_looks
		or not second_finger_keeps_interaction
		or not held_drag_keeps_mining
		or not interaction_kept
		or not cursor_followed
		or not mining_drag_rotates_camera
		or not mining_drag_stays_single_touch
		or not camera_pointer_separate
		or not mining_cursor_moves_with_secondary_camera
		or not mining_finger_does_not_double_rotate
		or not second_finger_rotates_camera
		or not camera_not_reassigned
		or not building_while_moving_or_jumping
	):
		test_player.free()
		hud.free()
		_fail("La separación de gestos, multitáctil o colocación en movimiento no supera la prueba.")
		return false

	print("VOXEL_INPUT_GESTURE_REGRESSIONS: PASS")
	print("VOXEL_MINING_CAMERA_COMBINED_GESTURE: PASS")

	var space_event := InputEventKey.new()
	space_event.keycode = KEY_SPACE
	space_event.pressed = true
	test_player.call("_input", space_event)
	var keyboard_jump := bool(test_player.get("_jump_requested"))
	test_player.set("_jump_requested", false)

	var touch_jump := bool(test_player.call("_request_mobile_jump", jump_center))
	test_player.free()
	hud.free()

	if not keyboard_jump or not touch_jump:
		_fail("El salto no quedó solicitado desde teclado y pantalla táctil.")
		return false

	print("VOXEL_MOBILE_CONTROLS: PASS")
	return true


func _validate_terrain(terrain: Node3D, builder: Object, player: CharacterBody3D) -> void:
	# Esperar el volumen completo del mapa finito, no solo el chunk del spawn.
	# El viewer usa 40 voxels, suficiente para cubrir los 18 bloques del prototipo.
	var initial_area: AABB = terrain.get("bounds")
	var meshed := false
	for attempt in range(INITIAL_MESH_TIMEOUT_ATTEMPTS):
		if bool(terrain.call("is_area_meshed", initial_area)):
			meshed = true
			break
		await get_tree().create_timer(INITIAL_MESH_POLL_INTERVAL).timeout

	if not meshed:
		var statistics: Dictionary = terrain.call("get_statistics")
		_fail(
			"El volumen inicial no terminó de procesar sus mallas. Estadísticas: "
			+ str(statistics)
		)
		return
	print("VOXEL_INITIAL_TERRAIN_MESHES: PASS")
	print("Volumen inicial procesado por completo: ", initial_area)

	var tool: Object = terrain.call("get_voxel_tool")
	if tool == null:
		_fail("VoxelTerrain no devolvió VoxelTool.")
		return
	tool.set("channel", 0)

	var surface := int(builder.call("get_surface_height", 1, 1))
	var grass_id := int(tool.call("get_voxel", Vector3i(1, surface, 1)))
	var dirt_id := int(tool.call("get_voxel", Vector3i(1, surface - 2, 1)))
	var stone_id := int(tool.call("get_voxel", Vector3i(1, surface - 5, 1)))
	if grass_id != 1 or dirt_id != 2 or stone_id != 3:
		_fail(
			"Capas incorrectas: césped=%d, tierra=%d, piedra=%d."
			% [grass_id, dirt_id, stone_id]
		)
		return

	if not await _run_block_interaction_smoke_test(terrain, player, surface):
		return
	if not await _wait_for_initial_meshes(terrain):
		return
	print("VOXEL_EDITED_TERRAIN_MESHES: PASS")

	# is_area_meshed() confirma el procesado de malla, pero el spawn requiere
	# comprobar por separado que la colisión real esté registrada en el mundo físico.
	var spawn_collision: Dictionary = {}
	var spawn_origin_x := player.global_position.x
	var spawn_origin_z := player.global_position.z
	var ray_start := Vector3(spawn_origin_x, float(surface + 8), spawn_origin_z)
	var ray_end := Vector3(spawn_origin_x, float(surface - 8), spawn_origin_z)
	var ray_query := PhysicsRayQueryParameters3D.create(ray_start, ray_end)
	ray_query.collision_mask = int(terrain.get("collision_layer"))
	ray_query.exclude = [player.get_rid()]

	for attempt in range(SPAWN_COLLISION_TIMEOUT_ATTEMPTS):
		await get_tree().physics_frame
		spawn_collision = get_world_3d().direct_space_state.intersect_ray(ray_query)
		if not spawn_collision.is_empty():
			break
		await get_tree().create_timer(0.1).timeout

	if spawn_collision.is_empty():
		_fail("No se detectó la colisión del terreno bajo el punto de aparición.")
		return

	var ground_height := float(spawn_collision.position.y)
	player.global_position = Vector3(
		spawn_origin_x,
		ground_height + 0.06,
		spawn_origin_z
	)
	player.velocity = Vector3.ZERO
	await get_tree().physics_frame
	terrain.visible = true
	await get_tree().process_frame
	player.call("set_controls_enabled", true)
	player.set_physics_process(true)

	print("VOXEL_PLAYER_SPAWN_COLLISION: PASS")
	print("VOXEL_PLAYER_CONTROLS_ENABLED: PASS")
	print("Jugador colocado sobre la colisión real del terreno en Y=", ground_height)

	print("VOXEL_EXPLORATION_PROTOTYPE: PASS")
	print("Terreno procedural finito, mallas iniciales y primera persona inicializados.")
	if DisplayServer.get_name() == "headless":
		get_tree().quit(0)


func _fail(reason: String) -> void:
	push_error("VOXEL_EXPLORATION_PROTOTYPE: FAIL — " + reason)
	if DisplayServer.get_name() == "headless":
		get_tree().quit(1)
		return

	# En un teléfono, un fallo de preparación debe explicar el problema y no
	# cerrar silenciosamente la aplicación.
	var player := get_node_or_null("Player")
	if player != null:
		player.set_physics_process(false)
		if player.has_method("set_controls_enabled"):
			player.call("set_controls_enabled", false)

	var error_layer := CanvasLayer.new()
	error_layer.name = "StartupErrorLayer"
	error_layer.layer = 100
	add_child(error_layer)
	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.025, 0.035, 0.05, 0.96)
	error_layer.add_child(backdrop)
	var message := Label.new()
	message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	message.offset_left = 32.0
	message.offset_top = 32.0
	message.offset_right = -32.0
	message.offset_bottom = -32.0
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message.add_theme_color_override("font_color", Color.WHITE)
	message.add_theme_font_size_override("font_size", 26)
	message.text = "No se pudo iniciar el mundo.\n\n" + reason + "\n\nLa aplicación permanece abierta para mostrar este error. Envía una captura si vuelve a ocurrir."
	backdrop.add_child(message)


func _wait_for_initial_meshes(terrain: Node3D) -> bool:
	var initial_area: AABB = terrain.get("bounds")
	for attempt in range(INITIAL_MESH_TIMEOUT_ATTEMPTS):
		if bool(terrain.call("is_area_meshed", initial_area)):
			return true
		await get_tree().create_timer(INITIAL_MESH_POLL_INTERVAL).timeout

	var statistics: Dictionary = terrain.call("get_statistics")
	_fail(
		"El volumen inicial no terminó de procesar sus mallas. Estadísticas: "
		+ str(statistics)
	)
	return false


func _run_close_range_break_sequence_test(
	terrain: Node3D, player: CharacterBody3D, surface: int
) -> bool:
	var tool: Object = terrain.call("get_voxel_tool")
	var test_voxel_y := mini(surface + 4, 15)
	var first_position := Vector3i(2, test_voxel_y, 1)
	var second_position := Vector3i(2, test_voxel_y, 2)
	var original_first := int(tool.call("get_voxel", first_position))
	var original_second := int(tool.call("get_voxel", second_position))
	if original_first != 0 or original_second != 0:
		_fail("Las celdas de prueba de rotura cercana no están vacías.")
		return false
	if (
		not bool(player.call("_is_voxel_editable", first_position))
		or not bool(player.call("_is_voxel_editable", second_position))
	):
		_fail("Las celdas de prueba de rotura cercana no están cargadas/editables.")
		return false

	var saved_transform: Transform3D = player.global_transform
	var test_camera: Camera3D = player.get_node("Camera3D") as Camera3D
	var saved_camera_rotation: Vector3 = test_camera.rotation
	var viewport_size := player.get_viewport().get_visible_rect().size
	var screen_center := viewport_size * 0.5

	# La primera cara está a 0,5 m del eje del personaje.
	player.global_position = Vector3(1.5, float(test_voxel_y) - 1.60, 1.5)
	player.rotation.y = -PI * 0.5
	test_camera.rotation = Vector3.ZERO
	tool.call("set_voxel", first_position, 1)
	tool.call("set_voxel", second_position, 1)

	var near_capsule_overlap := bool(
		player.call("_voxel_overlaps_player_body", first_position)
	)
	var initial_hit: Object = player.call("_raycast_voxel_at_screen_position", screen_center)
	var initial_target_ok: bool = (
		initial_hit != null
		and initial_hit.get("position") == first_position
	)
	if near_capsule_overlap or not initial_target_ok:
		tool.call("set_voxel", first_position, original_first)
		tool.call("set_voxel", second_position, original_second)
		player.global_transform = saved_transform
		test_camera.rotation = saved_camera_rotation
		_fail(
			"La prueba de minería cercana no seleccionó el primer bloque. "
			+ "Capsule overlap=" + str(near_capsule_overlap)
			+ ", hit=" + str(initial_hit)
		)
		return false

	player.set("_interaction_active", true)
	player.set("_interaction_touch_id", 4)
	player.set("_interaction_start_position", screen_center)
	player.set("_interaction_screen_position", screen_center)
	player.set("_interaction_press_elapsed", 0.0)
	player.set("_interaction_target_elapsed", 0.0)
	player.set("_interaction_target", Vector3i(2147483647, 2147483647, 2147483647))
	player.set("_interaction_moved", false)
	player.set("_look_touch_id", -1)
	player.set("_did_break_during_interaction", false)

	# Dos pasos de 0,36 s rompen el primer bloque (el umbral es de 0,7 s).
	player.call("_update_block_interaction", 0.36)
	player.call("_update_block_interaction", 0.36)
	var first_block_broken: bool = int(tool.call("get_voxel", first_position)) == 0

	# Sin levantar el dedo, se arrastra el cursor hasta el bloque vecino.
	var adjacent_target_world := Vector3(
		float(second_position.x) + 0.5,
		float(second_position.y) + 0.05,
		float(second_position.z) + 0.8
	)
	var adjacent_screen_position: Vector2 = test_camera.unproject_position(adjacent_target_world)
	var drag_distance := adjacent_screen_position.distance_to(screen_center)
	var mining_drag := InputEventScreenDrag.new()
	mining_drag.index = 4
	mining_drag.position = adjacent_screen_position
	mining_drag.screen_relative = Vector2.ZERO
	player.call("_handle_drag", mining_drag)

	var drag_kept_interaction: bool = bool(player.get("_interaction_active"))
	var cursor_followed: bool = (
		player.get("_interaction_screen_position") == adjacent_screen_position
	)
	var second_hit: Object = player.call(
		"_raycast_voxel_at_screen_position", adjacent_screen_position
	)
	var advanced_to_second: bool = (
		second_hit != null
		and second_hit.get("position") == second_position
	)
	player.call("_update_block_interaction", 0.36)
	player.call("_update_block_interaction", 0.36)
	var second_block_broken: bool = int(tool.call("get_voxel", second_position)) == 0

	player.call("_cancel_block_interaction")
	tool.call("set_voxel", first_position, original_first)
	tool.call("set_voxel", second_position, original_second)
	player.global_transform = saved_transform
	test_camera.rotation = saved_camera_rotation

	if (
		not first_block_broken
		or drag_distance <= 18.0
		or not drag_kept_interaction
		or not cursor_followed
		or not advanced_to_second
		or not second_block_broken
	):
		_fail(
			"La rotura cercana/por arrastre falló. Primer bloque=" + str(first_block_broken)
			+ ", distancia de arrastre=" + str(drag_distance)
			+ ", interacción activa=" + str(drag_kept_interaction)
			+ ", cursor seguido=" + str(cursor_followed)
			+ ", raycast al vecino=" + str(advanced_to_second)
			+ ", segundo bloque=" + str(second_block_broken)
		)
		return false

	print("VOXEL_CLOSE_RANGE_BREAK: PASS")
	print("VOXEL_DRAG_TO_ADJACENT_BREAK: PASS")
	print("VOXEL_CONTINUOUS_BREAK_SEQUENCE: PASS")
	return true
func _run_block_interaction_smoke_test(
	terrain: Node3D, player: CharacterBody3D, surface: int
) -> bool:
	var tool: Object = terrain.call("get_voxel_tool")
	if tool == null:
		_fail("No se pudo obtener VoxelTool para probar edición.")
		return false

	if int(player.call("get_selected_block_id")) != 1:
		_fail("El bloque inicial seleccionado no es césped (ID 1).")
		return false

	var max_distance := float(player.call("get_max_block_interaction_distance"))
	var break_hold := float(player.call("get_block_break_hold_seconds"))
	var place_tap_max := float(player.call("get_place_tap_max_seconds"))
	if not is_equal_approx(max_distance, 8.0) or break_hold <= 0.0 or place_tap_max <= 0.0:
		_fail("El alcance de 8 bloques o los umbrales de interacción no son válidos.")
		return false

	# El rayo identifica el voxel impactado y la celda del lado de entrada.
	var ray_origin := Vector3(1.5, float(surface) + 3.5, 1.5)
	var hit: Object = tool.call("raycast", ray_origin, Vector3.DOWN, max_distance)
	if hit == null:
		_fail("VoxelTool.raycast no encontró el bloque de césped de prueba.")
		return false
	var hit_position: Vector3i = hit.get("position")
	var placement_position: Vector3i = hit.get("previous_position")
	if hit_position != Vector3i(1, surface, 1):
		_fail("El raycast identificó un voxel inesperado: " + str(hit_position))
		return false
	if placement_position != Vector3i(1, surface + 1, 1):
		_fail("La cara tocada no produjo la celda contigua esperada: " + str(placement_position))
		return false

	var short_ray_hit: Object = tool.call("raycast", ray_origin, Vector3.DOWN, 1.0)
	if short_ray_hit != null:
		_fail("El raycast alcanzó un bloque más allá del máximo de 1 unidad.")
		return false

	# Romper una muestra de piedra y restaurarla para no alterar el terreno inicial.
	var break_position := Vector3i(1, surface - 5, 1)
	var original_break_id := int(tool.call("get_voxel", break_position))
	if original_break_id != 3:
		_fail("La muestra seleccionada para rotura no es piedra.")
		return false
	var break_editable := bool(player.call("_is_voxel_editable", break_position))
	var break_body_overlap := bool(player.call("_voxel_overlaps_player_body", break_position))
	print(
		"VOXEL_BREAK_DIAGNOSTIC before: id=", original_break_id,
		" editable=", break_editable,
		" body_overlap=", break_body_overlap,
		" player=", player.global_position,
		" voxel=", break_position
	)
	var broke := bool(player.call("try_break_voxel_at", break_position))
	var break_result_immediate := int(tool.call("get_voxel", break_position))
	var break_result_after := break_result_immediate
	for attempt in range(5):
		if break_result_after == 0:
			break
		await get_tree().process_frame
		break_result_after = int(tool.call("get_voxel", break_position)
		)
	print(
		"VOXEL_BREAK_DIAGNOSTIC after: broke=", broke,
		" immediate_id=", break_result_immediate,
		" post_frame_id=", break_result_after
	)
	tool.call("set_voxel", break_position, original_break_id)
	if not broke or break_result_after != 0:
		_fail("La prueba de rotura no convirtió el bloque en aire; revisa VOXEL_BREAK_DIAGNOSTIC.")
		return false
	print("VOXEL_BREAK_NO_GREEN_OVERLAY: PASS")

	# El vóxel directamente bajo los pies también debe poder romperse.
	# Se restaura enseguida para no alterar el mundo ni simular una caída en esta prueba.
	var support_position := Vector3i(1, surface, 1)
	var support_id := int(tool.call("get_voxel", support_position))
	var original_player_position := player.global_position
	player.global_position = Vector3(1.5, float(surface + 1) + 0.06, 1.5)
	var support_intersects_capsule := bool(
		player.call("_voxel_overlaps_player_body", support_position)
	)
	var support_broke := bool(player.call("try_break_voxel_at", support_position))
	var support_after_id := int(tool.call("get_voxel", support_position))
	if support_broke:
		tool.call("set_voxel", support_position, support_id)
	player.global_position = original_player_position
	print(
		"VOXEL_SUPPORT_BREAK_DIAGNOSTIC id=", support_id,
		" capsule_overlap=", support_intersects_capsule,
		" broke=", support_broke,
		" after_id=", support_after_id
	)
	if (
		support_id != 1
		or support_intersects_capsule
		or not support_broke
		or support_after_id != 0
	):
		_fail("No se pudo romper el bloque que sostiene los pies sin atravesar la cápsula.")
		return false
	print("VOXEL_PLAYER_SUPPORT_BREAK: PASS")

	# La altura aprobada debe coincidir con la cápsula física de la escena.
	var player_collision := player.get_node("CollisionShape3D") as CollisionShape3D
	var player_capsule := player_collision.shape as CapsuleShape3D
	if (
		not is_equal_approx(float(player.call("get_player_height_meters")), 1.85)
		or not is_equal_approx(player_capsule.height, 1.85)
	):
		_fail("La cápsula del jugador no mide los 1,85 m aprobados.")
		return false
	if not is_equal_approx(player_capsule.radius, 0.34):
		_fail("El radio de la cápsula cambió inesperadamente.")
		return false
	print("VOXEL_PLAYER_SCALE_1_85M: PASS")

	if not await _run_close_range_break_sequence_test(terrain, player, surface):
		return false

	# Colocar césped en una celda vacía dentro de un chunk cargado y retirarlo al terminar.
	var place_position := Vector3i(12, 15, 12)
	if int(tool.call("get_voxel", place_position)) != 0:
		_fail("La celda de prueba para colocar no está vacía.")
		return false
	var placed := bool(player.call("try_place_voxel_at", place_position))
	var placed_id := int(tool.call("get_voxel", place_position))
	if placed:
		tool.call("set_voxel", place_position, 0)
	if not placed or placed_id != 1:
		_fail("La prueba de colocación no creó césped (ID 1).")
		return false

	# Durante un salto se puede colocar un bloque bajo los pies; la protección
	# de rotura no debe extenderse al volumen de colocación.
	var underfoot_position := Vector3i(1, surface + 1, 1)
	var underfoot_original_id := int(tool.call("get_voxel", underfoot_position))
	var original_airborne_test_position := player.global_position
	player.global_position = Vector3(1.5, float(surface + 2) + 0.06, 1.5)
	var underfoot_body_overlap := bool(
		player.call("_voxel_overlaps_player_body", underfoot_position)
	)
	var underfoot_placed := bool(player.call("try_place_voxel_at", underfoot_position))
	var underfoot_placed_id := int(tool.call("get_voxel", underfoot_position))
	if underfoot_placed:
		tool.call("set_voxel", underfoot_position, underfoot_original_id)
	player.global_position = original_airborne_test_position
	if underfoot_original_id != 0 or underfoot_body_overlap or not underfoot_placed or underfoot_placed_id != 1:
		_fail("No se pudo construir debajo del jugador durante la prueba de salto.")
		return false
	print("VOXEL_PLACE_UNDER_AIRBORNE_PLAYER: PASS")

	print("VOXEL_BLOCK_INTERACTION: PASS")
	print("Raycast voxel, alcance de 8 bloques, cara adyacente, rotura, césped y protecciones verificados.")
	return true
