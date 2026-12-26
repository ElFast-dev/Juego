extends Node3D

const VOXEL_EXTENSION_PATH := "res://addons/zylann.voxel/voxel.gdextension"
const PLAYER_SCENE := preload("res://scenes/player.tscn")
const REQUIRED_CLASSES := [
	"VoxelTerrain",
	"VoxelGeneratorScript",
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

	# Se carga dinámicamente después de la extensión porque hereda de
	# VoxelGeneratorScript, una clase registrada por la GDExtension.
	var generator_script := load("res://scripts/terrain_generator.gd") as Script
	if generator_script == null:
		_fail("No se pudo cargar el generador procedural.")
		return
	var generator: Object = generator_script.new()
	if generator == null:
		_fail("No se pudo crear el generador procedural.")
		return

	var terrain := _create_terrain(generator)
	if terrain == null:
		return
	add_child(terrain)
	_create_environment()

	var player := PLAYER_SCENE.instantiate() as CharacterBody3D
	if player == null:
		_fail("No se pudo instanciar el jugador.")
		return
	var surface := int(generator.call("get_surface_height", 0, 0))
	player.position = Vector3(0.5, float(surface + 1) + 0.04, 0.5)
	add_child(player)

	await get_tree().process_frame
	await _validate_terrain(terrain, generator)


func _create_terrain(generator: Object) -> Node3D:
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
	terrain.set("generator", generator)
	terrain.set("mesher", mesher)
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


func _validate_terrain(terrain: Node3D, generator: Object) -> void:
	var area := AABB(Vector3(-16, -16, -16), Vector3(32, 32, 32))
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

	var surface := int(generator.call("get_surface_height", 0, 0))
	var grass_id := int(tool.call("get_voxel", Vector3i(0, surface, 0)))
	var dirt_id := int(tool.call("get_voxel", Vector3i(0, surface - 2, 0)))
	var stone_id := int(tool.call("get_voxel", Vector3i(0, surface - 5, 0)))
	if grass_id != 1 or dirt_id != 2 or stone_id != 3:
		_fail("Capas incorrectas: césped=%d, tierra=%d, piedra=%d." % [grass_id, dirt_id, stone_id])
		return

	print("VOXEL_EXPLORATION_PROTOTYPE: PASS")
	print("Terreno procedural, tres materiales y primera persona inicializados.")
	if DisplayServer.get_name() == "headless":
		get_tree().quit(0)


func _fail(reason: String) -> void:
	push_error("VOXEL_EXPLORATION_PROTOTYPE: FAIL — " + reason)
	get_tree().quit(1)
