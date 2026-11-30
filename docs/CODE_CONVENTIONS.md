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

## 6. Inventario y Objetos (Fase 7)

El sistema separa **datos**, **modelo** y **presentación**:

- **Datos:** `src/data/items.json` (contenido editable sin tocar código). Cada objeto se valida con `ItemDatabase.validate()`.
- **Definición inmutable:** `ItemData` (`Resource`) solo se construye desde JSON y nunca se modifica en partida.
- **Modelo mutable:** `ItemStack` (una pila) e `Inventory` (colección de pilas). Ambos son `RefCounted`, sin nodos, para poder probarlos y serializarlos sin escena.
- **Componente de actor:** `InventoryComponent` (nodo) crea el inventario personal y su kit inicial.
- **Contenedores anidados:** una pila de tipo contenedor posee su propio `Inventory`. El peso se calcula recursivamente con un límite de profundidad (`MAX_NESTING_DEPTH`).
- **Loot:** `LootTable` genera contenido determinista a partir de `(perfil, semilla)`. La semilla se deriva de la posición y el tipo de mueble.
- **Presentación:** `InventoryUI` e `ItemSlot` solo leen el modelo y emiten intenciones (`EventBus.item_drop_requested`, `container_open_requested`). Nunca mueven nodos del mundo.
- **Serialización:** todo modelo implementa `serialize()` / `deserialize()` con tipos JSON-safe (`Dictionary`, `Array`, `String`, `int`, `float`, `bool`).

Reglas concretas:

- Un objeto nuevo **debe** registrarse en `items.json` con `id` único y un `icon_shape` válido.
- Los iconos se generan por código en `ItemIconFactory`; no se añaden PNGs por objeto.
- Los ids de objetos usan `snake_case` en inglés técnico (`water_bottle`, `canned_tuna`) para estabilidad; los nombres visibles van en español.
- Nunca se usan marcas reales en nombres, descripciones ni iconos.

## 7. Pruebas Automatizadas

- Suite headless: `src/tests/inventory_tests.gd`, ejecutada por `src/tests/test_runner.tscn`.
- Comando:

```bash
godot --headless --path src res://tests/test_runner.tscn
```

- El runner devuelve código de salida `0` si todo pasa y `1` si falla, para integrarse en CI.
- Cualquier cambio en inventario, loot, caducidad o serialización debe ampliar esta suite.
