#!/usr/bin/env python3
"""
tools/pipeline/fetch_osm_caceres.py
Descarga datos publicos de OpenStreetMap (ODbL) para la zona de prueba
(Plaza Mayor y Ciudad Monumental de Caceres) o procesa un extracto local PBF.

Reglas legales aplicadas:
- Ignora etiquetas 'name', 'brand' y 'operator' en comercios/negocios.
- Ignora 'addr:housenumber' en edificios residenciales.
- Conserva unicamente toponimos publicos (nombres de calles, plazas y monumentos).
- Guarda la salida en data/raw/osm/ (excluido de Git).
"""

import argparse
import json
from pathlib import Path
import osmnx as ox

# Centro de referencia: Plaza Mayor de Caceres
PLAZA_MAYOR_LAT = 39.4745
PLAZA_MAYOR_LON = -6.3722
DEFAULT_RADIUS_M = 350

BUSINESS_TAGS = {"shop", "amenity", "tourism", "office", "craft", "leisure"}


def sanitize_tags(row_dict: dict) -> dict:
    """Filtra metadatos para cumplir con privacidad y marcas ficticias."""
    cleaned = {}
    is_business = any(row_dict.get(k) is not None for k in BUSINESS_TAGS)

    for key, val in row_dict.items():
        if val is None or (isinstance(val, float) and val != val):  # NaN check
            continue
        if key in ("geometry", "nodes"):
            continue
        # Nunca almacenar marcas ni operadores reales
        if key in ("brand", "operator", "brand:wikidata", "operator:wikidata"):
            continue
        # Nunca almacenar portales ni datos personales en viviendas
        if key.startswith("addr:") or key.startswith("contact:"):
            continue
        # Ignorar nombres propios de comercios (se generaran marcas ficticias)
        if key == "name" and is_business:
            continue
        cleaned[key] = str(val)
    return cleaned


def main() -> None:
    parser = argparse.ArgumentParser(description="Descarga OSM para Caceres (zona de prueba).")
    parser.add_argument("--lat", type=float, default=PLAZA_MAYOR_LAT)
    parser.add_argument("--lon", type=float, default=PLAZA_MAYOR_LON)
    parser.add_argument("--radius", type=int, default=DEFAULT_RADIUS_M)
    args = parser.parse_args()

    repo_root = Path(__file__).resolve().parent.parent.parent
    out_dir = repo_root / "data" / "raw" / "osm"
    out_dir.mkdir(parents=True, exist_ok=True)

    ox.settings.use_cache = True
    ox.settings.log_console = True

    print(f"[OSM] Descargando red viaria alrededor de ({args.lat}, {args.lon}), radio {args.radius}m...")
    graph = ox.graph_from_point((args.lat, args.lon), dist=args.radius, network_type="all")
    nodes, edges = ox.graph_to_gdfs(graph)
    edges.to_file(out_dir / "streets.geojson", driver="GeoJSON")

    print("[OSM] Descargando edificios, parques, agua y amenities...")
    tags = {
        "building": True,
        "highway": ["footway", "pedestrian", "crossing", "traffic_signals"],
        "leisure": ["park", "garden"],
        "natural": ["water"],
        "amenity": True,
        "shop": True,
    }
    features = ox.features_from_point((args.lat, args.lon), tags=tags, dist=args.radius)

    records = []
    for idx, row in features.iterrows():
        geom = row.geometry
        if geom is None or geom.is_empty:
            continue
        props = sanitize_tags(row.to_dict())
        records.append({
            "type": "Feature",
            "geometry": geom.__geo_interface__,
            "properties": props,
        })

    out_features = out_dir / "features.geojson"
    with open(out_features, "w", encoding="utf-8") as f:
        json.dump({"type": "FeatureCollection", "features": records}, f, ensure_ascii=False)

    print(f"[OSM] Guardados {len(records)} elementos en {out_dir}")
    print("[OSM] Recuerda: estos datos estan bajo ODbL (c) OpenStreetMap contributors.")


if __name__ == "__main__":
    main()
