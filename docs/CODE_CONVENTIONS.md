# Convenciones de Código y Arquitectura (Godot 4.x)

Este documento define las reglas técnicas obligatorias para todos los colaboradores (humanos e IA) en `src/`.

## 1. GDScript Tipado Estricto

Todo script debe usar tipado estático explícito:

- **Variables:** `var speed: float = 180.0`
- **Parámetros y retornos:** `func take_damage(amount: float) -> void:`
- **Arrays tipados:** `var items: Array[ItemData] = []`
- **Señales con firma tipada:** `signal health_changed(current: float, maximum: float)`
- Evitar `Variant` implícito salvo que sea estrictamente necesario (por ejemplo, valores deserializados de JSON).

## 2. Nomenclatura

| Elemento | Convención | Ejemplo |
|---|---|---|
| Archivos y carpetas | `snake_case` | `player_controller.gd`, `main.tscn` |
| Clases (`class_name`) | `PascalCase` | `class_name IsometricCharacter` |
| Nodos en escena | `PascalCase` | `Sprite2D`, `CollisionShape2D`, `CameraRig` |
| Variables y funciones | `snake_case` | `current_floor`, `get_iso_position()` |
| Miembros privados | `_snake_case` | `_velocity`, `_update_animation()` |
| Constantes y Enums | `SCREAMING_SNAKE_CASE` | `TILE_WIDTH`, `Season.SPRING` |
| Señales | `snake_case` en pasado | `floor_changed`, `item_picked_up` |

## 3. Estructura de `src/`

```
src/
  project.godot
  scenes/
    main/          # Escena raíz de arranque
    world/         # Mapa, chunks, niveles Z (Fase 2-3, 5)
    entities/      # Jugador, NPCs, vehículos (Fase 2, 10-12)
    ui/            # HUD, inventarios, menús, créditos (Fase 7, 14)
  scripts/
    autoload/      # Singletons globales (EventBus, GameTime, GameState, SceneManager)
    core/          # Utilidades matemáticas isométricas, helpers
    systems/       # Subsistemas desacoplados (salud, inventario, crafteo, IA)
  resources/       # Definiciones Resource (.gd + .tres) para items, recetas, rasgos
  shaders/         # Shaders 2D (transparencia de muros, ciclo día/noche, cono de visión)
```

## 4. Capas de Física 2D

Definidas en `project.godot`:

1. `World_Walls`: Paredes, edificios y obstáculos estáticos.
2. `Player`: Entidad del jugador.
3. `NPCs`: Civiles y fuerzas de seguridad ficticias.
4. `Vehicles`: Vehículos conducibles y tráfico IA.
5. `Interactables`: Puertas, ventanas, contenedores y objetos recogibles.
6. `Vision_Occluders`: Bloqueadores de línea de visión.
7. `Projectiles`: Proyectiles de combate a distancia.

## 5. Comunicación y Arquitectura Modular

- **Entre sistemas independientes:** usar `EventBus`.
- **De hijo a padre / componente:** usar señales locales o `%UniqueNames`.
- **Datos separados de lógica:** items, recetas, habilidades y rasgos se definen como `Resource` (`.tres`) o JSON, nunca *hardcodeados* dentro de la lógica de juego.
- **Preparado para multijugador futuro:** evitar lógica de negocio dentro de scripts puramente visuales/UI; encapsular estado en modelos serializables (`serialize()` / `deserialize()`).
- **Godot 4.x moderno:** usar `TileMapLayer` en lugar del nodo obsoleto `TileMap`.
