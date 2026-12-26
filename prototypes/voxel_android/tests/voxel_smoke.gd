extends Node3D

const EXTENSION_PATH := "res://addons/zylann.voxel/voxel.gdextension"
const REQUIRED_CLASSES := [
	"VoxelTerrain",
	"VoxelGeneratorFlat",
	"VoxelMesherBlocky",
	"VoxelBlockyLibrary",
	"VoxelBlockyModelEmpty",
	"VoxelBlockyModelCube",
	"VoxelViewer",
	"VoxelBuffer",
]


func _ready() -> void:
	call_deferred("_run_smoke_test")


func _run_smoke_test() -> void:
	var extension_resource := load(EXTENSION_PATH)
	if extension_resource == null:
		_fail("No se pudo cargar la GDExtension: " + EXTENSION_PATH)
		return

	for required_class in REQUIRED_CLASSES:
		if not ClassDB.class_exists(required_class):
			_fail("La clase requerida no está registrada: " + required_class)
			return

	var terrain: Object = ClassDB.instantiate("VoxelTerrain")
	var generator: Object = ClassDB.instantiate("VoxelGeneratorFlat")
	var mesher: Object = ClassDB.instantiate("VoxelMesherBlocky")
	var library: Object = ClassDB.instantiate("VoxelBlockyLibrary")
	var empty_model: Object = ClassDB.instantiate("VoxelBlockyModelEmpty")
	var cube_model: Object = ClassDB.instantiate("VoxelBlockyModelCube")
	var viewer: Object = ClassDB.instantiate("VoxelViewer")

	if (
		terrain == null
		or generator == null
		or mesher == null
		or library == null
		or empty_model == null
		or cube_model == null
		or viewer == null
	):
		_fail("Voxel Tools registró las clases, pero no pudo instanciar todos los objetos.")
		return

	# CHANNEL_TYPE = 0. VoxelMesherBlocky consume este canal.
	generator.set("channel", 0)
	generator.set("height", 0.0)
	generator.set("voxel_type", 1)

	var air_id: int = library.call("add_model", empty_model)
	var solid_id: int = library.call("add_model", cube_model)
	if air_id != 0 or solid_id != 1:
		_fail("La biblioteca de bloques no asignó los índices de aire/sólido esperados.")
		return

	library.call("bake")
	mesher.set("library", library)

	terrain.set("generator", generator)
	terrain.set("mesher", mesher)
	terrain.set("max_view_distance", 32)
	terrain.set("generate_collisions", false)

	viewer.set("requires_visuals", true)
	viewer.set("requires_collisions", false)
	viewer.set("view_distance", 32)

	var camera := Camera3D.new()
	camera.position = Vector3(8.0, 8.0, 8.0)
	camera.look_at(Vector3(8.0, 0.0, 8.0))
	camera.current = true

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55.0, -25.0, 0.0)

	add_child(terrain)
	add_child(camera)
	camera.add_child(viewer)
	add_child(light)

	await get_tree().process_frame

	var voxel_tool: Object = terrain.call("get_voxel_tool")
	if voxel_tool == null:
		_fail("VoxelTerrain no devolvió una herramienta de edición.")
		return
	voxel_tool.set("channel", 0)

	# Esperar a que el área de prueba termine el procesado de malla.
	var test_area := AABB(Vector3(-16.0, -16.0, -16.0), Vector3(32.0, 32.0, 32.0))
	var area_meshed := false
	for attempt in range(100):
		if terrain.call("is_area_meshed", test_area):
			area_meshed = true
			break
		await get_tree().create_timer(0.2).timeout

	if not area_meshed:
		_fail("El área de prueba no terminó el procesado de malla dentro del tiempo límite.")
		return

	var sample_position := Vector3i(1, -1, 1)
	var generated_value: int = voxel_tool.call("get_voxel", sample_position)
	if generated_value != solid_id:
		_fail(
			"El generador no produjo el bloque esperado. "
			+ "Esperado: %d; recibido: %d." % [solid_id, generated_value]
		)
		return

	voxel_tool.call("set_voxel", sample_position, air_id)
	var edited_value: int = voxel_tool.call("get_voxel", sample_position)
	if edited_value != air_id:
		_fail(
			"La modificación de vóxel no persistió. "
			+ "Esperado: %d; recibido: %d." % [air_id, edited_value]
		)
		return

	print("VOXEL_ANDROID_SMOKE_TEST: PASS")
	print("Godot 4.8 cargó Voxel Tools; el terreno se generó y un vóxel pudo modificarse.")

	# En Android dejamos la escena visible para que el director pueda observar el
	# terreno generado en un teléfono físico. En headless cerramos el proceso para CI.
	if OS.get_name() != "Android":
		get_tree().quit(0)


func _fail(message: String) -> void:
	push_error("VOXEL_ANDROID_SMOKE_TEST: FAIL — " + message)
	get_tree().quit(1)
