extends RefCounted
## Construye bloques de datos voxel deterministas en el hilo principal.
## Se usa en un parche finito; no hereda de VoxelGeneratorScript.

const BLOCK_SIZE := 16
const CHANNEL_TYPE := 0
const AIR := 0
const GRASS := 1
const DIRT := 2
const STONE := 3
const BASE_HEIGHT := 7
const HEIGHT_AMPLITUDE := 5
const DIRT_DEPTH := 3

var _noise: FastNoiseLite


func _init(noise: FastNoiseLite) -> void:
	_noise = noise


func get_surface_height(x: int, z: int) -> int:
	return BASE_HEIGHT + roundi(
		_noise.get_noise_2d(float(x), float(z)) * HEIGHT_AMPLITUDE
	)


func populate_block(buffer: Object, block_position: Vector3i) -> void:
	buffer.call("create", BLOCK_SIZE, BLOCK_SIZE, BLOCK_SIZE)
	buffer.call("fill", AIR, CHANNEL_TYPE)

	for local_z in range(BLOCK_SIZE):
		var world_z := block_position.z * BLOCK_SIZE + local_z
		for local_x in range(BLOCK_SIZE):
			var world_x := block_position.x * BLOCK_SIZE + local_x
			var surface := get_surface_height(world_x, world_z)
			for local_y in range(BLOCK_SIZE):
				var world_y := block_position.y * BLOCK_SIZE + local_y
				if world_y > surface:
					continue

				var voxel_type := STONE
				if world_y == surface:
					voxel_type = GRASS
				elif world_y >= surface - DIRT_DEPTH:
					voxel_type = DIRT

				buffer.call(
					"set_voxel",
					voxel_type,
					local_x,
					local_y,
					local_z,
					CHANNEL_TYPE
				)
