# CTA: New Origins

An open-world life simulation game set in a fictional version of a real Spanish city. Isometric 2D, built with Godot Engine 4.x.

> **This is an independent project. It is not affiliated with, endorsed by, or related to any other game, studio, or publisher.** All characters, businesses, brands, and organizations in the game are entirely fictional. Any resemblance to real persons, businesses, or entities is coincidental.

## About

CTA: New Origins is an isometric 2D open-world life simulation game inspired by the survival and simulation genre. The player lives in a modern-day city where society functions normally: there is no apocalypse or supernatural threat. Instead, challenge comes from daily life, economics, health, weather, law enforcement, and the choices you make.

The game map is based on the real geography of Caceres (Extremadura, Spain), using publicly available OpenStreetMap data. All street names and landmarks use their real-world toponyms, but every business, NPC, brand, and institution in the game is fictional.

### Key Features (Planned)

- Isometric 2D view (128x64 tiles, 8-direction sprites)
- Multi-floor buildings with procedurally generated interiors
- Day/night cycle, dynamic lighting, weather, and seasons
- Needs simulation: hunger, thirst, fatigue, temperature, mood
- Body-part health system with injuries and healing
- Weight-based inventory with containers
- Skill progression and character traits
- Crafting, cooking, farming, fishing, construction
- Drivable vehicles with fuel, mechanics, and traffic AI
- Fictional civilian NPCs with daily routines and simulated lives
- Fictional economy with shops, jobs, and money
- Fictional law enforcement with a wanted-level system
- Save/load with architecture ready for future multiplayer

### Inspirations

This project draws mechanical and stylistic inspiration from the isometric survival simulation genre and open-world sandbox games. All code, art, and content are original or use properly licensed open-source assets.

## Project Structure

```
CTA-New-Origins/
  assets/            # Art, audio, fonts (CC BY 4.0 for originals)
  data/              # Map data pipeline (see DATA_SOURCES.md)
  docs/              # Design documents and the master prompt
  src/               # Godot project (GDScript)
  tools/             # Python pipeline scripts and utilities
  LICENSES/          # Full text of third-party licenses
  LICENSE            # MIT license for source code
  assets/LICENSE     # CC BY 4.0 for original assets
  ASSETS_MANIFEST.csv
  CREDITS.md
  DATA_SOURCES.md
  THIRD_PARTY_NOTICES.md
  CONTRIBUTING.md
```

## Estado Actual

Fase 7 implementada (pendiente de validación): inventario por peso y huecos, contenedores anidados, loot determinista, caducidad y UI de arrastrar y soltar.

- **Controles:** `WASD` mover, `E` interactuar/abrir, `I` inventario, `G` soltar objeto seleccionado, `C` cortinas, `F` linterna, `T` velocidad del tiempo, `F3` depuración.
- **Contenedores:** neveras, armarios, mostradores y estanterías generan contenido determinista. Los edificios procedurales asignan perfiles de loot (farmacia, bar, almacén, oficina).
- **Pruebas:** `test_runner.tscn` (55), `phase8` (60), `phase9` (26), `phase10` (21), `phase11` (9), `phase12` (11), `phase13` (13), `phase14` (9) y `phase15_test_runner.tscn` (5 comprobaciones).
- **Fase 11:** NPCs civiles con rutinas, economía (dinero), tiendas ficticias con compra/venta.
- **Fase 10:** vehículos conducibles (combustible, batería, motor, salud, maletero), entrada/salida del jugador, semáforos y vehículo IA.
- **Fase 9:** recetas (crafteo/construccion/cocina), huerto (siembra/cosecha), pesca, recoleccion y estaciones de calor. Menu de crafteo con `K`.
- **Fase 8:** necesidades (hambre, sed, fatiga, temperatura, estres, moral), salud por partes del cuerpo (cortes, contusiones, fracturas, quemaduras, sangrado, infeccion), vendajes y primeros auxilios, ropa/equipo con abrigo e impermeabilidad, habilidades con XP y niveles. El HUD muestra las necesidades en tiempo real.

## Legal and Data Notices

- **Code license:** MIT (see [LICENSE](LICENSE)).
- **Original assets license:** CC BY 4.0 (see [assets/LICENSE](assets/LICENSE)).
- **Map data:** derived from OpenStreetMap (ODbL) and Spanish Cadastre INSPIRE services. Raw and generated data files are NOT included in this repository. The Python pipeline downloads and processes them locally. See [DATA_SOURCES.md](DATA_SOURCES.md) for full attribution and license details.
- **Godot Engine:** MIT license. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
- All third-party assets and their licenses are tracked in [ASSETS_MANIFEST.csv](ASSETS_MANIFEST.csv).

## Map Data Attribution

This project uses geographic data from:

- **OpenStreetMap**: Map data (c) OpenStreetMap contributors. Licensed under the Open Data Commons Open Database License (ODbL). https://www.openstreetmap.org/copyright
- **Spanish Cadastre (Catastro)**: Building footprints from INSPIRE services provided by the Direccion General del Catastro. See DATA_SOURCES.md for the full attribution formula.

## Building and Running

> Prerequisites will be documented as development progresses. The project uses Godot 4.x and Python 3.9+ for the map data pipeline.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## Credits

See [CREDITS.md](CREDITS.md).
