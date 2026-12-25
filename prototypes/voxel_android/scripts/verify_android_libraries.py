#!/usr/bin/env python3
"""Comprueba los binarios Android ARM64 de Voxel Tools y su alineación ELF de 16 KB."""

from __future__ import annotations

import argparse
import configparser
import struct
import sys
from pathlib import Path

ANDROID_ABI = "android.release.arm64"
ANDROID_DEBUG_ABI = "android.debug.arm64"
ELF_MACHINES = {
    "arm64": 183,  # EM_AARCH64
    "x86_64": 62,  # EM_X86_64
}
PT_LOAD = 1
PAGE_SIZE = 16 * 1024


def fail(message: str) -> None:
    raise SystemExit(f"ERROR: {message}")


def read_elf_load_segments(path: Path, expected_machine: int) -> list[tuple[int, int, int]]:
    data = path.read_bytes()
    if len(data) < 64 or data[:4] != b"\x7fELF":
        fail(f"{path.name} no es un archivo ELF válido.")
    if data[4] != 2:
        fail(f"{path.name} no es ELF64.")
    if data[5] != 1:
        fail(f"{path.name} no usa little-endian.")
    header = struct.unpack_from("<16sHHIQQQIHHHHHH", data, 0)
    machine = header[2]
    if machine != expected_machine:
        fail(
            f"{path.name} tiene e_machine={machine}; "
            f"se esperaba {expected_machine}."
        )
    program_header_offset = header[5]
    program_header_size = header[9]
    program_header_count = header[10]
    if program_header_size < 56:
        fail(f"{path.name} tiene cabeceras ELF de programa inesperadas.")
    segments: list[tuple[int, int, int]] = []
    for index in range(program_header_count):
        offset = program_header_offset + index * program_header_size
        if offset + 56 > len(data):
            fail(f"{path.name} contiene una cabecera ELF truncada.")
        fields = struct.unpack_from("<IIQQQQQQ", data, offset)
        segment_type, _, file_offset, virtual_address, _, _, _, alignment = fields
        if segment_type == PT_LOAD:
            segments.append((file_offset, virtual_address, alignment))
    if not segments:
        fail(f"{path.name} no contiene segmentos PT_LOAD.")
    return segments


def verify_library(path: Path, label: str, expected_machine: int) -> None:
    segments = read_elf_load_segments(path, expected_machine)
    errors: list[str] = []
    for index, (file_offset, virtual_address, alignment) in enumerate(segments):
        if alignment < PAGE_SIZE or alignment % PAGE_SIZE != 0:
            errors.append(
                f"PT_LOAD #{index}: p_align=0x{alignment:x}; se requiere al menos "
                f"0x{PAGE_SIZE:x} y múltiplo de ese tamaño."
            )
        if (virtual_address - file_offset) % PAGE_SIZE != 0:
            errors.append(
                f"PT_LOAD #{index}: p_vaddr y p_offset no son congruentes a 16 KB."
            )
    if errors:
        fail(f"{label} no cumple la alineación ELF de 16 KB:\n  " + "\n  ".join(errors))
    print(f"PASS: {label}: {len(segments)} segmentos PT_LOAD compatibles con 16 KB.")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", type=Path, required=True)
    args = parser.parse_args()

    plugin_root = args.project / "addons" / "zylann.voxel"
    config_path = plugin_root / "voxel.gdextension"
    if not config_path.is_file():
        fail(f"No se encontró la configuración de GDExtension: {config_path}")

    config = configparser.ConfigParser(interpolation=None)
    config.read(config_path, encoding="utf-8")
    if "configuration" not in config or "libraries" not in config:
        fail("voxel.gdextension no contiene las secciones requeridas.")

    minimum = config["configuration"].get("compatibility_minimum", "")
    if not minimum:
        fail("No se declara compatibility_minimum en voxel.gdextension.")
    print(f"Versión mínima declarada por Voxel Tools: Godot {minimum}")

    libraries = config["libraries"]
    abi_entries = (
        ("android.release.arm64", ELF_MACHINES["arm64"]),
        ("android.debug.arm64", ELF_MACHINES["arm64"]),
        ("android.release.x86_64", ELF_MACHINES["x86_64"]),
        ("android.debug.x86_64", ELF_MACHINES["x86_64"]),
    )
    for key, expected_machine in abi_entries:
        if key not in libraries:
            fail(f"No existe la entrada {key} en voxel.gdextension.")
        relative_path = libraries[key].strip().strip('"')
        library_path = (plugin_root / relative_path).resolve()
        if not library_path.is_file():
            fail(f"No se encontró el binario indicado por {key}: {library_path}")
        verify_library(library_path, key, expected_machine)

    print("VOXEL_ANDROID_LIBRARY_CHECK: PASS")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, struct.error) as error:
        fail(str(error))
