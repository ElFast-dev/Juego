extends Node3D

const VOXEL_EXTENSION_PATH := "res://addons/zylann.voxel/voxel.gdextension"
const PLAYER_SCENE := preload("res://scenes/player.tscn")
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
	var extension := load(VOXEL_EXTENSION_PATH)
	if extension == null:
		_fail("No se pudo cargar Voxel Tools GDExtension.")
		return

	for required_class in REQUIRED_CLASSES:
		if not ClassDB.class_exists(required_class):
			_fail("Voxel Tools no registró la clase: " + required_class)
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
	add_child(terrain)
	_create_environment()

	var player := PLAYER_SCENE.instantiate() as CharacterBody3D
	if player == null:
		_fail("No se pudo instanciar el jugador.")
		return

	var surface := int(builder.call("get_surface_height", 1, 1))
	player.position = Vector3(1.5, float(surface + 1) + 0.04, 1.5)
	# La gravedad no se activa hasta confirmar una colisión real del terreno.
	player.velocity = Vector3.ZERO
	player.set_physics_process(false)
	add_child(player)

	# try_set_block_data solo acepta bloques dentro del área de un VoxelViewer activo.
	for attempt in range(3):
		await get_tree().process_frame

	if not _populate_world(terrain, builder):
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
	var assigned_blocks := 0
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
				var accepted := bool(
					terrain.call("try_set_block_data", block_position, buffer)
				)
				if not accepted:
					_fail(
						"VoxelTerrain rechazó el bloque %s. Comprueba que esté dentro del VoxelViewer."
						% str(block_position)
					)
					return false
				assigned_blocks += 1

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


func _validate_terrain(terrain: Node3D, builder: Object, player: CharacterBody3D) -> void:
	var area := AABB(Vector3(0, -16, 0), Vector3(16, 32, 16))
	var meshed := false
	for attempt in range(120):
		if bool(terrain.call("is_area_meshed", area)):
			meshed = true
			break
		await get_tree().create_timer(0.25).timeout

	if not meshed:
		_fail("El área inicial no terminó de procesarse en 30 segundos.")
		return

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

	# is_area_meshed() confirma el procesado de malla, pero la aparición requiere
	# comprobar por separado que la colisión ya está registrada en el mundo físico.
	var spawn_collision: Dictionary = {}
	var spawn_origin_x := player.global_position.x
	var spawn_origin_z := player.global_position.z
	var ray_start := Vector3(spawn_origin_x, float(surface + 8), spawn_origin_z)
	var ray_end := Vector3(spawn_origin_x, float(surface - 8), spawn_origin_z)
	var ray_query := PhysicsRayQueryParameters3D.create(ray_start, ray_end)
	ray_query.collision_mask = int(terrain.get("collision_layer"))
	ray_query.exclude = [player.get_rid()]

	for attempt in range(120):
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
	player.set_physics_process(true)

	print("VOXEL_PLAYER_SPAWN_COLLISION: PASS")
	print("Jugador colocado sobre la colisión real del terreno en Y=", ground_height)

	print("VOXEL_EXPLORATION_PROTOTYPE: PASS")
	print("Terreno procedural finito, tres materiales y primera persona inicializados.")
	if DisplayServer.get_name() == "headless":
		get_tree().quit(0)


func _fail(reason: String) -> void:
	push_error("VOXEL_EXPLORATION_PROTOTYPE: FAIL — " + reason)
	get_tree().quit(1)
