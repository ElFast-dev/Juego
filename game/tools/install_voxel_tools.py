#!/usr/bin/env python3
"""Instala Voxel Tools GDExtension v1.7x con verificación SHA-256."""

from __future__ import annotations

import argparse
import hashlib
import shutil
import sys
import tempfile
import zipfile
from pathlib import Path, PurePosixPath
from urllib.request import Request, urlopen

PROJECT_ROOT = Path(__file__).resolve().parents[1]
DOWNLOAD_URL = (
    "https://github.com/Zylann/godot_voxel/releases/download/"
    "v1.7x/GodotVoxelExtension.zip"
)
EXPECTED_SHA256 = "600737572a5e25541ba6f503e842a3717ba19afafa5474510a6ceff995a1d2d8"
PLUGIN_RELATIVE_PATH = Path("addons") / "zylann.voxel"
EXPECTED_EXTENSION = PLUGIN_RELATIVE_PATH / "voxel.gdextension"


def download_archive(destination: Path) -> None:
    request = Request(
        DOWNLOAD_URL,
        headers={"User-Agent": "Juego-voxel-dependency-installer"},
    )
    digest = hashlib.sha256()
    with urlopen(request, timeout=90) as response, destination.open("wb") as output:
        while True:
            chunk = response.read(1024 * 1024)
            if not chunk:
                break
            digest.update(chunk)
            output.write(chunk)

    actual = digest.hexdigest()
    if actual != EXPECTED_SHA256:
        destination.unlink(missing_ok=True)
        raise RuntimeError(
            "SHA-256 incorrecto para Voxel Tools. "
            f"Esperado: {EXPECTED_SHA256}; recibido: {actual}."
        )


def safe_extract(archive_path: Path, destination: Path) -> None:
    root = destination.resolve()
    with zipfile.ZipFile(archive_path) as archive:
        corrupt_member = archive.testzip()
        if corrupt_member is not None:
            raise RuntimeError(f"El ZIP contiene un miembro corrupto: {corrupt_member}")

        for entry in archive.infolist():
            member = PurePosixPath(entry.filename)
            if member.is_absolute() or ".." in member.parts or "\\" in entry.filename:
                raise RuntimeError(f"Ruta no permitida dentro del ZIP: {entry.filename}")

            target = (destination / Path(*member.parts)).resolve()
            if target != root and root not in target.parents:
                raise RuntimeError(f"Ruta fuera del directorio de extracción: {entry.filename}")

        archive.extractall(destination)


def install(force: bool) -> None:
    plugin_dir = PROJECT_ROOT / PLUGIN_RELATIVE_PATH
    if plugin_dir.exists() and not force:
        raise RuntimeError(
            f"Ya existe {plugin_dir}. Usa --force para sustituir la dependencia."
        )

    PROJECT_ROOT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix=".voxel-tools-", dir=PROJECT_ROOT) as temp:
        temp_root = Path(temp)
        archive_path = temp_root / "GodotVoxelExtension.zip"
        extracted_path = temp_root / "extracted"
        extracted_path.mkdir()

        print("Descargando Voxel Tools GDExtension v1.7x...")
        download_archive(archive_path)
        print("SHA-256 verificado.")
        safe_extract(archive_path, extracted_path)

        staged_plugin = extracted_path / PLUGIN_RELATIVE_PATH
        staged_extension = extracted_path / EXPECTED_EXTENSION
        if not staged_extension.is_file():
            raise RuntimeError(
                "El paquete no contiene addons/zylann.voxel/voxel.gdextension."
            )

        plugin_dir.parent.mkdir(parents=True, exist_ok=True)
        if plugin_dir.exists():
            shutil.rmtree(plugin_dir)
        shutil.copytree(staged_plugin, plugin_dir)

    print(f"Voxel Tools instalado en: {plugin_dir}")
    print(f"Extensión verificada: {plugin_dir / 'voxel.gdextension'}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--force",
        action="store_true",
        help="Sustituye una copia existente de Voxel Tools.",
    )
    args = parser.parse_args()

    try:
        install(args.force)
    except (OSError, RuntimeError, zipfile.BadZipFile) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
