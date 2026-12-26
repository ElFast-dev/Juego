extends VoxelGeneratorScript
## Generador procedural de relieve. Estos métodos no acceden al SceneTree.

const CHANNEL_TYPE := 0
const AIR := 0
const GRASS := 1
const DIRT := 2
const STONE := 3
const BASE_HEIGHT := 7
const HEIGHT_AMPLITUDE := 5
const DIRT_DEPTH := 3

var _noise: FastNoiseLite


func _init() -> void:
	_noise = FastNoiseLite.new()
	_noise.seed = 24681357
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_noise.frequency = 0.018
	_noise.fractal_octaves = 3
	_noise.fractal_gain = 0.45


func get_surface_height(x: int, z: int) -> int:
	return BASE_HEIGHT + roundi(_noise.get_noise_2d(float(x), float(z)) * HEIGHT_AMPLITUDE)


func _get_used_channels_mask() -> int:
	return 1 << CHANNEL_TYPE


func _generate_block(out_buffer: VoxelBuffer, origin_in_voxels: Vector3i, lod: int) -> void:
	out_buffer.fill(AIR, CHANNEL_TYPE)
	if lod != 0:
		return

	var size := out_buffer.get_size()
	var min_surface := BASE_HEIGHT - HEIGHT_AMPLITUDE
	var max_surface := BASE_HEIGHT + HEIGHT_AMPLITUDE
	if origin_in_voxels.y > max_surface:
		return
	if origin_in_voxels.y + size.y <= min_surface - DIRT_DEPTH:
		out_buffer.fill(STONE, CHANNEL_TYPE)
		return

	for z in range(size.z):
		var world_z := origin_in_voxels.z + z
		for x in range(size.x):
			var world_x := origin_in_voxels.x + x
			var surface := get_surface_height(world_x, world_z)
			var solid_height := clampi(surface - origin_in_voxels.y + 1, 0, size.y)
			for y in range(solid_height):
				var world_y := origin_in_voxels.y + y
				var voxel_type := STONE
				if world_y == surface:
					voxel_type = GRASS
				elif world_y >= surface - DIRT_DEPTH:
					voxel_type = DIRT
				out_buffer.set_voxel(voxel_type, Vector3i(x, y, z), CHANNEL_TYPE)
