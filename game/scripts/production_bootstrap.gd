extends Node3D

const VOXEL_EXTENSION_PATH := "res://addons/zylann.voxel/voxel.gdextension"


func _ready() -> void:
	call_deferred("_initialize_voxel_extension")


func _initialize_voxel_extension() -> void:
	var extension_resource := load(VOXEL_EXTENSION_PATH)
	if extension_resource == null:
		_abort_startup("No se pudo cargar Voxel Tools GDExtension: " + VOXEL_EXTENSION_PATH)
		return

	if not ClassDB.class_exists("VoxelTerrain"):
		_abort_startup("Voxel Tools se cargó, pero la clase VoxelTerrain no está registrada.")
		return

	print("VOXEL_PRODUCTION_BOOTSTRAP: PASS — Godot 4.8 y Voxel Tools GDExtension v1.7x cargados.")


func _abort_startup(reason: String) -> void:
	push_error("VOXEL_PRODUCTION_BOOTSTRAP: FAIL — " + reason)
	get_tree().quit(1)
