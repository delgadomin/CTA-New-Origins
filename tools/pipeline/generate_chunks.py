#!/usr/bin/env python3
"""
tools/pipeline/generate_chunks.py
Convierte los datos descargados de OSM (y opcionalmente Catastro INSPIRE)
en chunks de 32x32 tiles (1 tile ~= 1 metro) en formato JSON para Godot 4.

Mantiene las colecciones separadas por licencia:
- data/generated/osm_chunks/        (ODbL)
- data/generated/cadastre_buildings/ (Transformacion INSPIRE Catastro)

Incluye modo --demo para generar un entorno de prueba local sin conexion.
"""

import argparse
import json
import math
from pathlib import Path

CHUNK_SIZE = 32
ORIGIN_LAT = 39.4745
ORIGIN_LON = -6.3722

# Factores aproximados metros/grado en la latitud de Caceres (39.47 N)
METERS_PER_DEG_LAT = 111026.0
METERS_PER_DEG_LON = 111320.0 * math.cos(math.radians(ORIGIN_LAT))


def lonlat_to_tile(lon: float, lat: float) -> tuple[int, int]:
    mx = (lon - ORIGIN_LON) * METERS_PER_DEG_LON
    my = -(lat - ORIGIN_LAT) * METERS_PER_DEG_LAT  # Norte hacia -Y en 2D
    return int(round(mx)), int(round(my))


def write_chunk(out_dir: Path, cx: int, cy: int, tiles: dict, buildings: list) -> None:
    payload = {
        "chunk": [cx, cy],
        "size": CHUNK_SIZE,
        "tiles": tiles,       # "lx,ly": "asphalt" | "sidewalk" | "grass" | "wall"
        "buildings": buildings,
    }
    path = out_dir / f"chunk_{cx}_{cy}.json"
    with open(path, "w", encoding="utf-8") as f:
        json.dump(payload, f, separators=(",", ":"), ensure_ascii=False)


def generate_demo_chunks(out_dir: Path) -> None:
    """Genera 3x3 chunks de muestra inspirados en la estructura de la Plaza Mayor."""
    out_dir.mkdir(parents=True, exist_ok=True)
    for cx in range(-1, 2):
        for cy in range(-1, 2):
            tiles = {}
            for lx in range(CHUNK_SIZE):
                for ly in range(CHUNK_SIZE):
                    wx = cx * CHUNK_SIZE + lx
                    wy = cy * CHUNK_SIZE + ly
                    tile_type = "sidewalk"
                    # Calles principales cruzando la plaza
                    if (-4 <= wx <= -1) or (14 <= wy <= 17):
                        tile_type = "asphalt"
                    elif 10 <= wx <= 18 and -10 <= wy <= -2:
                        tile_type = "grass"
                    # Huella de edificio de ejemplo
                    elif (4 <= wx <= 10 and 4 <= wy <= 9) and (wx in (4, 10) or wy in (4, 9)):
                        if not (wx == 7 and wy == 9):  # hueco de puerta
                            tile_type = "wall"
                    tiles[f"{lx},{ly}"] = tile_type
            write_chunk(out_dir, cx, cy, tiles, [])
    manifest = {"chunk_size": CHUNK_SIZE, "source": "demo_caceres", "chunks_radius": 1}
    with open(out_dir / "manifest.json", "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2)
    print(f"[Pipeline] Generados 9 chunks demo en {out_dir}")


def process_osm_geojson(raw_dir: Path, out_dir: Path) -> None:
    """Procesa streets.geojson y features.geojson de OSM en chunks 32x32."""
    features_path = raw_dir / "features.geojson"
    streets_path = raw_dir / "streets.geojson"
    if not features_path.is_file():
        raise FileNotFoundError(f"No existe {features_path}. Ejecuta fetch_osm_caceres.py primero.")

    out_dir.mkdir(parents=True, exist_ok=True)
    chunk_tiles: dict[tuple[int, int], dict[str, str]] = {}

    def set_world_tile(wx: int, wy: int, kind: str) -> None:
        cx = math.floor(wx / CHUNK_SIZE)
        cy = math.floor(wy / CHUNK_SIZE)
        lx = wx - cx * CHUNK_SIZE
        ly = wy - cy * CHUNK_SIZE
        chunk_tiles.setdefault((cx, cy), {})[f"{lx},{ly}"] = kind

    # 1. Rasterizar calles basicas desde streets.geojson si existe
    if streets_path.is_file():
        with open(streets_path, "r", encoding="utf-8") as f:
            streets = json.load(f)
        for feat in streets.get("features", []):
            geom = feat.get("geometry", {})
            coords = geom.get("coordinates", [])
            if geom.get("type") == "LineString" and len(coords) >= 2:
                for i in range(len(coords) - 1):
                    x0, y0 = lonlat_to_tile(coords[i][0], coords[i][1])
                    x1, y1 = lonlat_to_tile(coords[i + 1][0], coords[i + 1][1])
                    steps = max(abs(x1 - x0), abs(y1 - y0), 1)
                    for s in range(steps + 1):
                        t = s / steps
                        tx = int(round(x0 + (x1 - x0) * t))
                        ty = int(round(y0 + (y1 - y0) * t))
                        for dx in (-1, 0, 1):
                            for dy in (-1, 0, 1):
                                set_world_tile(tx + dx, ty + dy, "asphalt")

    # 2. Rasterizar parques y contornos de edificios desde features.geojson
    with open(features_path, "r", encoding="utf-8") as f:
        feats = json.load(f)
    for feat in feats.get("features", []):
        props = feat.get("properties", {})
        geom = feat.get("geometry", {})
        if geom.get("type") != "Polygon":
            continue
        ring = geom.get("coordinates", [[]])[0]
        if not ring:
            continue
        is_building = "building" in props
        is_park = props.get("leisure") in ("park", "garden")
        if not is_building and not is_park:
            continue

        pts = [lonlat_to_tile(c[0], c[1]) for c in ring]
        if is_building:
            for i in range(len(pts) - 1):
                x0, y0 = pts[i]
                x1, y1 = pts[i + 1]
                steps = max(abs(x1 - x0), abs(y1 - y0), 1)
                for s in range(steps + 1):
                    t = s / steps
                    set_world_tile(int(round(x0 + (x1 - x0) * t)), int(round(y0 + (y1 - y0) * t)), "wall")

    for (cx, cy), tiles in chunk_tiles.items():
        write_chunk(out_dir, cx, cy, tiles, [])

    with open(out_dir / "manifest.json", "w", encoding="utf-8") as f:
        json.dump({"chunk_size": CHUNK_SIZE, "source": "osm_caceres", "chunks": len(chunk_tiles)}, f, indent=2)
    print(f"[Pipeline] Generados {len(chunk_tiles)} chunks OSM en {out_dir}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Generador de chunks 32x32 para Godot.")
    parser.add_argument("--demo", action="store_true", help="Genera chunks de prueba sin descargar datos.")
    args = parser.parse_args()

    repo_root = Path(__file__).resolve().parent.parent.parent
    raw_osm = repo_root / "data" / "raw" / "osm"
    out_osm = repo_root / "data" / "generated" / "osm_chunks"

    if args.demo:
        generate_demo_chunks(out_osm)
    else:
        process_osm_geojson(raw_osm, out_osm)


if __name__ == "__main__":
    main()
