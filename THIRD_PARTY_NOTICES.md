# Third-Party Notices

This file lists third-party software components and data sources used by
CTA: New Origins, along with their licenses.

## Godot Engine

Godot Engine is used as the game engine for this project.

- Website: https://godotengine.org/
- License: MIT License
- Copyright: (c) 2014-present Godot Engine contributors
- Full license text: see LICENSES/godot-LICENSE.txt

Godot Engine itself includes numerous third-party components (zlib, mbedTLS,
FreeType, etc.) whose licenses are documented within Godot's own source
distribution and are available at runtime via the Engine API
(`Engine.get_license_info()`). These will be displayed in the in-game credits
screen.

For the full list of Godot's third-party licenses, see:
https://github.com/godotengine/godot/blob/master/COPYRIGHT.txt

## Python Libraries (Map Pipeline)

The following Python libraries are used by the data processing pipeline in
`tools/`. They are NOT redistributed with the game; they are development-time
dependencies installed via pip.

| Library    | License    | URL                                        |
|------------|------------|--------------------------------------------|
| osmnx      | MIT        | https://github.com/gboeing/osmnx           |
| geopandas  | BSD-3      | https://github.com/geopandas/geopandas     |
| shapely    | BSD-3      | https://github.com/shapely/shapely         |
| requests   | Apache-2.0 | https://github.com/psf/requests            |

(This table will be updated as new dependencies are added.)

## Assets

All third-party assets are tracked individually in ASSETS_MANIFEST.csv with
their license, author, and source URL. No assets with NonCommercial (NC),
NoDerivatives (ND), or unknown licenses are permitted in this project.
