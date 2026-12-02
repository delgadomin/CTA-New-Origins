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


def _point_inside_polygon(x: float, y: float, points: list[tuple[int, int]]) -> bool:
    inside = False
    previous_x, previous_y = points[-1]
    for current_x, current_y in points:
        if (current_y > y) != (previous_y > y):
            crossing_x = (previous_x - current_x) * (y - current_y) / (previous_y - current_y) + current_x
            if x < crossing_x:
                inside = not inside
        previous_x, previous_y = current_x, current_y
    return inside


def rasterize_footprint(points: list[tuple[int, int]]) -> set[tuple[int, int]]:
    if len(points) < 3:
        return set()
    min_x = min(point[0] for point in points)
    max_x = max(point[0] for point in points)
    min_y = min(point[1] for point in points)
    max_y = max(point[1] for point in points)
    return {
        (x, y)
        for x in range(min_x, max_x)
        for y in range(min_y, max_y)
        if _point_inside_polygon(x + 0.5, y + 0.5, points)
    }


def boundary_cells(footprint: set[tuple[int, int]]) -> set[tuple[int, int]]:
    return {
        (x, y)
        for x, y in footprint
        if any(neighbor not in footprint for neighbor in ((x, y - 1), (x - 1, y), (x, y + 1), (x + 1, y)))
    }


def perimeter_edges(footprint: set[tuple[int, int]]) -> set[tuple[int, int, str]]:
    edges: set[tuple[int, int, str]] = set()
    for x, y in footprint:
        if (x, y - 1) not in footprint:
            edges.add((x, y, "N"))
        if (x - 1, y) not in footprint:
            edges.add((x, y, "W"))
        if (x, y + 1) not in footprint:
            edges.add((x, y + 1, "N"))
        if (x + 1, y) not in footprint:
            edges.add((x + 1, y, "W"))
    return edges


def add_chunk_edge(chunks: dict, wx: int, wy: int, side: str) -> None:
    cx = math.floor(wx / CHUNK_SIZE)
    cy = math.floor(wy / CHUNK_SIZE)
    lx = wx - cx * CHUNK_SIZE
    ly = wy - cy * CHUNK_SIZE
    local_edges = chunks.setdefault((cx, cy), {})
    sides = local_edges.setdefault(f"{lx},{ly}", [])
    if side not in sides:
        sides.append(side)


def write_chunk(out_dir: Path, cx: int, cy: int, tiles: dict, buildings: list, wall_edges: dict | None = None) -> None:
    payload = {
        "chunk": [cx, cy],
        "size": CHUNK_SIZE,
        "tiles": tiles,       # "lx,ly": "asphalt" | "sidewalk" | "grass" | "wall"
        "buildings": buildings,
        "wall_edges": wall_edges or {},  # "lx,ly": ["N", "W"]
    }
    path = out_dir / f"chunk_{cx}_{cy}.json"
    with open(path, "w", encoding="utf-8") as f:
        json.dump(payload, f, separators=(",", ":"), ensure_ascii=False)


def generate_demo_chunks(out_dir: Path) -> None:
    """Genera 3x3 chunks de muestra inspirados en la estructura de la Plaza Mayor."""
    out_dir.mkdir(parents=True, exist_ok=True)
    footprint = {(wx, wy) for wx in range(4, 11) for wy in range(4, 10)}
    edges = perimeter_edges(footprint)
    # Keep the sample doorway open at the south face of cell (7, 9).
    edges.discard((7, 10, "N"))
    edge_chunks: dict[tuple[int, int], dict[str, list[str]]] = {}
    for wx, wy, side in edges:
        add_chunk_edge(edge_chunks, wx, wy, side)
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
            write_chunk(out_dir, cx, cy, tiles, [], edge_chunks.get((cx, cy), {}))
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
    chunk_wall_edges: dict[tuple[int, int], dict[str, list[str]]] = {}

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

    # 2. Rasterizar parques y huellas de edificio desde features.geojson.
    # Buildings with a usable footprint emit canonical N/W faces directly.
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
            footprint = rasterize_footprint(pts)
            if footprint:
                for wx, wy in boundary_cells(footprint):
                    set_world_tile(wx, wy, "wall")
                for wx, wy, side in perimeter_edges(footprint):
                    add_chunk_edge(chunk_wall_edges, wx, wy, side)
            else:
                # Tiny/degenerate polygons remain legacy-compatible until their
                # footprints can be rasterized to at least one tile.
                for i in range(len(pts) - 1):
                    x0, y0 = pts[i]
                    x1, y1 = pts[i + 1]
                    steps = max(abs(x1 - x0), abs(y1 - y0), 1)
                    for s in range(steps + 1):
                        t = s / steps
                        set_world_tile(int(round(x0 + (x1 - x0) * t)), int(round(y0 + (y1 - y0) * t)), "wall")

    chunk_coords = set(chunk_tiles) | set(chunk_wall_edges)
    for cx, cy in sorted(chunk_coords):
        write_chunk(out_dir, cx, cy, chunk_tiles.get((cx, cy), {}), [], chunk_wall_edges.get((cx, cy), {}))

    with open(out_dir / "manifest.json", "w", encoding="utf-8") as f:
        json.dump({"chunk_size": CHUNK_SIZE, "source": "osm_caceres", "chunks": len(chunk_coords)}, f, indent=2)
    print(f"[Pipeline] Generados {len(chunk_coords)} chunks OSM en {out_dir}")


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
