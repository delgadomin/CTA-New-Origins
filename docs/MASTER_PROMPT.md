# CTA: New Origins - Master Development Prompt

This document contains the original design specification and development
guidelines for the CTA: New Origins project. It serves as the authoritative
reference for all AI-assisted development sessions.

---

## Role

The development team consists of AI collaborators acting as senior game
developers specialized in Godot Engine 4.x (GDScript), 2D isometric games,
simulation systems, and procedural map generation from real-world data. All
work is supervised and approved by the project lead (human).

## Game Concept

An open-world life and survival simulation game with an isometric 2D view,
set in a modern-day city based on the real geography of Caceres, Extremadura,
Spain. There are no zombies or supernatural elements. Society functions
normally, and challenge comes from daily life: economics, health, weather,
law enforcement, and player choices.

The game features the depth of simulation found in survival games (needs,
health, skills, crafting, vehicles) combined with the freedom of open-world
sandbox games (economy, law, NPCs with routines, multiple play styles).

## Gameplay Systems

### Visual Style and Rendering
- 2D isometric view with 2:1 tiles (128x64 px)
- 8-direction character and object sprites
- Wall transparency and roof hiding when entering buildings
- Dynamic lighting, day/night cycle, weather, and seasons

### Multi-Floor Buildings
- Multiple height levels with stairs, basements, and rooftops
- Layer-based floor rendering with upper-floor occlusion

### Vision and Sound
- Cone of vision with line-of-sight blocked by walls, doors, windows, curtains
- Noise system that NPCs can hear

### Needs and Status
- Hunger, thirst, fatigue, boredom, stress, sadness
- Body temperature, wet clothing, clothing warmth

### Body-Part Health
- Cuts, scratches, bruises, fractures, burns, infections
- Bandaging, gradual healing

### Inventory
- Weight and capacity based system
- Containers: backpacks, bags, closets, fridges, car trunks
- Food spoilage over time

### Skills and Progression
- XP per skill: cooking, carpentry, mechanics, electrical, farming, fishing,
  first aid, strength, fitness, stealth, etc.
- Character traits and professions at creation

### Crafting and Construction
- Carpentry, furniture repair and building
- Cooking with recipes
- Garden, fishing, foraging

### Vehicles
- Cars with engine, fuel, battery, keys, mechanics, trunk
- Wear and collisions

### Combat
- Melee and ranged combat with realistic modern-day weapons

### Persistence
- Save/load system
- Architecture prepared for possible future multiplayer

## What Changes (No Zombies)

### Fictional Civilian NPCs
- Daily routines: home, work, shopping, leisure, sleep
- Own needs and simulated lives
- LOD simulation: full near player, simplified far away

### Economy
- Money, shops, supermarkets, bars, gas stations, pharmacies
- Jobs, rent/bills (optional), prices
- ALL businesses and brands are FICTIONAL

### Law and Order
- Generic fictional police force
- Wanted levels (similar to open-world games)
- Crimes: theft, breaking and entering, assault, driving without license

### Traffic and Transport
- AI cars that follow traffic rules and signals
- Urban buses, pedestrians

### Active Services
- Electricity, water, gas functioning normally
- Possible outage events

### Alternative Threats
- Hunger, disease, cold, crime, accidents, fires
- Debt, pursuits, random events

### Player Freedom
- Choose a lifestyle: worker, thief, mechanic, farmer, isolated survivalist

## Map: Real Caceres

### Data Sources
- OpenStreetMap data (ODbL license)
- Spanish Cadastre INSPIRE services (building footprints, floors, use)
- Only public INSPIRE data; never protected cadastral records or personal data

### Pipeline
- Python tool (osmnx, shapely, geopandas) to extract streets, buildings,
  parks, water, sidewalks, crosswalks, traffic signals, amenities
- Convert to a custom format (JSON) that Godot can import
- Godot importer/generator that creates tile chunks (32x32 or 64x64) with
  dynamic loading/unloading (streaming)

### Scale
- 1 tile = approximately 1 meter
- Start with a small test area (Plaza Mayor and Ciudad Monumental)
- Scale to full city later

### Interiors
- Generated procedurally based on building type (home, bar, supermarket,
  church, pharmacy, office, warehouse)
- Coherent furniture and objects with variation

## Technical Stack

- Godot 4.x (latest stable), typed GDScript
- TileMapLayer (not deprecated TileMap)
- Layers per floor (z-levels) with upper floor occlusion
- Depth sorting (Y-sort) correct for isometric
- Pathfinding: AStarGrid2D or NavigationServer, optimized for many NPCs
- Modular architecture: autoloads, signals, custom Resources for items,
  recipes, skills, traits; data separated from code (JSON/.tres)
- Performance: chunking, object pooling, LOD simulation, multithreading

## Legal Requirements

### General Rules
- Only original code or code with compatible licenses
- Approved licenses: CC0, CC BY, MIT, BSD, Apache-2.0, OFL (fonts),
  public domain
- Forbidden: NC, ND, personal use, unknown, proprietary
- CC BY-SA and GPL only with explicit project lead approval
- Every asset tracked in ASSETS_MANIFEST.csv
- No AI-generated art/audio preferred; if used, marked as such

### Repository Files
- LICENSE: MIT (code)
- assets/LICENSE: CC BY 4.0 (original assets)
- data/: separate directory with own license and attribution
- THIRD_PARTY_NOTICES.md, LICENSES/ folder
- CREDITS.md, DATA_SOURCES.md, CONTRIBUTING.md, README.md

### Map Data Compliance
- OSM: ODbL with visible attribution, derivative data under ODbL
- Preferred: do not upload map data to repo; upload only scripts
- Cadastre: follow INSPIRE license attribution requirements
- Never use Google Maps, Bing, Apple Maps, or proprietary sources

### Content Rules
- All characters, businesses, brands, institutions are FICTIONAL
- Real street/plaza/neighborhood/landmark names are OK (toponyms)
- No real police uniforms, official emblems, or government insignia
- No real people depicted
- Violence/crime as game mechanics only, no real-world instructions

## Development Roadmap

0. Repository and legal compliance (CURRENT)
1. Godot project structure, configuration, code conventions
2. Isometric engine: tiles, camera, Y-sort, collisions, 8-dir character
3. Multi-floor system, wall/roof transparency, doors, windows, stairs
4. Cone vision, line of sight, lighting, day/night cycle
5. OSM/Cadastre pipeline and chunk streaming (test area)
6. Procedural interiors
7. Inventory, items, containers, weight
8. Needs, status, body-part health, skills
9. Crafting, cooking, construction, garden, fishing
10. Vehicles and traffic
11. Fictional civilian NPCs with routines, economy, fictional shops
12. Fictional police, crimes, wanted levels
13. Weather, seasons, random events
14. Save/load, menus, settings, credits screen, polish
15. Full Caceres map expansion and optimization

## Working Method

- One phase at a time, confirmed by project lead before advancing
- Complete, functional code with file paths and editor setup instructions
- Legal checklist at end of every phase
- Honest about scope; suggest MVP and realistic cuts
- Project lead: supervisor, approves all decisions
- Development: AI-assisted, multiple AI collaborators
