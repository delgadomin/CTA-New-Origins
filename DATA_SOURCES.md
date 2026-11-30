# Data Sources

This document describes all external data sources used by the map generation
pipeline and their licensing terms. Raw and generated data files are excluded
from this Git repository (via .gitignore) to respect license requirements and
keep the repository lightweight.

## 1. OpenStreetMap (OSM)

- **What we use:** Street network, building footprints (outlines), land use,
  parks, water features, amenity points (shops, bars, pharmacies, etc.),
  pedestrian crossings, traffic signals.
- **How we obtain it:** Via the Overpass API (for small queries during
  development) or via regional PBF extracts (Extremadura) from Geofabrik
  (https://download.geofabrik.de/) for larger builds. We follow the Overpass
  API usage policy and avoid excessive automated queries.
- **License:** Open Data Commons Open Database License (ODbL) v1.0
  https://opendatacommons.org/licenses/odbl/1-0/
- **Attribution (required):**
  Map data (c) OpenStreetMap contributors.
  https://www.openstreetmap.org/copyright

### ODbL Compliance Notes

- Any derivative database (processed JSON, generated tile data) produced from
  OSM data must be shared under ODbL if distributed.
- We keep OSM-derived data in its own directory (`data/raw/osm/`,
  `data/generated/osm_chunks/`) to avoid mixing with differently-licensed data.
- We do NOT redistribute raw or processed OSM data in this repository. The
  pipeline scripts download and generate data locally.
- If game builds are ever distributed with embedded map data, the ODbL
  share-alike and attribution requirements will apply to those builds.
- We do NOT use Google Maps, Bing Maps, Apple Maps, or any other proprietary
  mapping service.

## 2. Spanish Cadastre (Catastro) - INSPIRE Services

- **What we use:** Building footprints with number-of-floors data and land-use
  classification from the INSPIRE Building download service.
- **How we obtain it:** Via the ATOM feed download service (suitable for bulk
  download), NOT via WFS for large volumes.
  https://www.catastro.hacienda.gob.es/webinspire/index.html
- **License:** See the official license document at:
  https://www.catastro.hacienda.gob.es/webinspire/documentos/Licencia.pdf

### Attribution (to be confirmed before Phase 5)

The exact attribution formula required by the Cadastre INSPIRE license will be
reviewed and reproduced here before we integrate cadastral data. A summary of
the license conditions will be provided to the project lead for review.

**Preliminary understanding:** The INSPIRE data is provided for reuse under
conditions that require attribution to the Direccion General del Catastro and
compliance with Spanish and EU data regulations. Personal data of property
owners is NOT accessed or used by this project.

### Cadastre Compliance Notes

- We only use publicly available INSPIRE download data (building geometry and
  attributes). We do NOT access protected cadastral records or personal data
  of property owners.
- Cadastral data is kept in its own directory (`data/raw/cadastre/`,
  `data/generated/cadastre_buildings/`), separate from OSM data.
- We do NOT redistribute cadastral data in this repository.

## 3. What We Do NOT Use

The following sources are explicitly excluded from this project:

- Google Maps, Google Street View, or any Google geo-service
- Bing Maps or Microsoft geo-services
- Apple Maps
- Any proprietary satellite or aerial imagery
- Any data obtained by web scraping from restricted services
- Any data with terms that prohibit derivative works or redistribution

## Pipeline Overview

The Python scripts in `tools/` handle the full pipeline:

1. **Download**: Fetch OSM data (Overpass or PBF extract) and Cadastre INSPIRE
   GML files for the Caceres area.
2. **Process**: Parse, filter, and merge geographic features using osmnx,
   geopandas, and shapely. Project to a local coordinate system.
3. **Generate**: Convert processed geodata into game-ready chunk files (JSON)
   that the Godot importer can load at runtime.
4. **Interiors**: Procedurally generate building interior layouts based on
   building type and floor count (no external data needed for this step).

All intermediate and output files are written to `data/` subdirectories which
are excluded from version control.
