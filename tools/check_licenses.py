#!/usr/bin/env python3
"""
tools/check_licenses.py
Verifica que todos los archivos en assets/ esten debidamente registrados en
ASSETS_MANIFEST.csv con una licencia permitida y compatible.
"""

import csv
import sys
from pathlib import Path

# Licencias permitidas para este proyecto
APPROVED_LICENSES = {
    "CC0",
    "CC0-1.0",
    "CC-BY-4.0",
    "CC BY 4.0",
    "MIT",
    "BSD-2-Clause",
    "BSD-3-Clause",
    "Apache-2.0",
    "OFL-1.1",
}

# Licencias explicitamente denegadas
FORBIDDEN_KEYWORDS = [
    "-NC",
    "NONCOMMERCIAL",
    "-ND",
    "NODERIVATIVES",
    "PERSONAL USE",
    "UNKNOWN",
    "PROPRIETARY",
]

def main() -> int:
    repo_root = Path(__file__).resolve().parent.parent
    assets_dir = repo_root / "assets"
    manifest_path = repo_root / "ASSETS_MANIFEST.csv"

    if not manifest_path.is_file():
        print(f"[ERROR] No se encontro el archivo de manifiesto: {manifest_path}", file=sys.stderr)
        return 1

    # Leer el manifiesto
    registered_assets = {}
    with open(manifest_path, "r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            path_key = row["file_path"].strip().replace("\\", "/")
            registered_assets[path_key] = row

    # Escanear archivos en assets/ y src/assets/
    errors = []
    ignored_patterns = {".gitkeep", ".DS_Store", "Thumbs.db", "LICENSE"}
    scan_dirs = [repo_root / "assets", repo_root / "src" / "assets"]

    for assets_dir in scan_dirs:
        if not assets_dir.exists():
            continue
        for asset_file in assets_dir.rglob("*"):
            if not asset_file.is_file() or asset_file.name in ignored_patterns or asset_file.suffix == ".import":
                continue

            rel_path = asset_file.relative_to(repo_root).as_posix()

            if rel_path not in registered_assets:
                errors.append(f"[NO REGISTRADO] El archivo {rel_path} no figura en ASSETS_MANIFEST.csv")
                continue

            entry = registered_assets[rel_path]
            license_val = entry.get("license", "").strip()
            license_upper = license_val.upper()

            # Comprobar si tiene terminos prohibidos (NC, ND, etc.)
            if any(forbidden in license_upper for forbidden in FORBIDDEN_KEYWORDS):
                errors.append(
                    f"[LICENCIA PROHIBIDA] {rel_path} usa licencia no permitida '{license_val}' (contiene NC, ND o similar)."
                )
            elif license_val not in APPROVED_LICENSES:
                errors.append(
                    f"[LICENCIA NO APROBADA] {rel_path} tiene licencia '{license_val}', que no esta en la lista de aprobadas."
                )

    if errors:
        print(f"Se encontraron {len(errors)} incidencias en la auditoria de assets:")
        for err in errors:
            print(f"  - {err}")
        return 1

    print("[OK] Todos los assets estan registrados con licencias validas.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
