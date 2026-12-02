# K1.4-V3-R5 — Tejado a altura, z de muros y recorte por edificio

Fecha: 2026-12-02
Base: `ad510ee` (main del fork, tras PR #5)
Estado: **pendiente de validación visual del usuario**. No iniciar K1.5 antes de `OK V3`.

## Qué fallaba realmente

1. **Altura del tejado.** `roof_layer` se dibujaba en el plano del suelo de su planta (`y=0`). En la casa de dos plantas tapaba la habitación de la planta 1 y, al ocultarse esa planta, quedaba a 192 px sobre muros legacy de 128 px: parecía flotar.
2. **Orden de dibujo.** Las piezas de muro (`Polygon2D`) repetían el `z_index` de su capa (`floor_index*10`). Al ser relativo al padre, el z efectivo era `20*floor_index`; el tejado usaba 10 y los muros lo tapaban, dejando visible solo la fila trasera.
3. **Visibilidad global.** `FloorLevel.set_active_floor` ocultaba el contenido de las plantas superiores y los tejados de *todas* las casas según el índice de planta. Desde fuera la casa parecía de una planta; al subir desaparecían los tejados vecinos.
4. **Modo por defecto.** El mundo arrancaba en `legacy` (cubos de 128 px), incompatible con la altura de planta de 192 px. El modo `aristas` (128×256) sí está a escala.

## Cambios

- `floor_level.gd`
  - `roof_layer.position.y = -FLOOR_HEIGHT_PX` (el tejado corona los muros).
  - `roof_layer.z_index = floor_index*10 + 5`: por encima de los muros de su planta y por debajo de los de la siguiente.
  - `set_active_floor` ya no oculta plantas ni toca `visible`/`modulate` del tejado; solo aplica tinte, colisión y cutaway.
  - Nuevo `set_floor_hidden(hidden)`: oculta suelo y `y_sort_root` de una planta concreta.
- `wall_edge_renderer.gd`
  - Las piezas ya no duplican el z de la capa (`piece.z_index = 0`); el dueño del z es `WallsN/W`.
- `interior_zone.gd`
  - `is_occupied()` comprueba que el centro del jugador está en una celda de la huella del edificio, no solo que la zona lo esté siguiendo.
  - `footprint` por zona: varias zonas comparten el `RoomGrid` de una planta y no deben creerse ocupadas por el edificio vecino.
  - El fundido usa la misma comprobación de huella + interior.
- `floor_manager.gd`
  - `_refresh_interior_visibility()` busca la zona ocupada de la planta activa y oculta las plantas superiores **solo si el edificio ocupado continúa en ellas** (recorriendo su huella).
  - Se llama tras cambiar de planta y cada frame con firma para no repetir trabajo.
- `test_world.gd`
  - Arranca en `aristas`; la tecla 7 sigue alternando a legacy como comparación.
- `tests/phaseK1_4_test.gd`
  - Sustituye la aserción antigua (“la planta superior se oculta fuera”) por: fuera se ve todo; dentro de la casa en planta 0 se oculta la planta 1; dentro del bar la casa conserva planta y tejado; el tejado del bar se funde solo al entrar en el bar.
  - Nuevas aserciones de altura (`-192` relativo; `-384` global en planta 1) y de orden z (tejado entre los muros de su planta y los de la siguiente; piezas sin z duplicado).
- `tests/phaseK1_3b_test.gd`: arranque en aristas y tecla 7 de ida y vuelta.
- `tests/phaseK1_3a_ter_tests.gd`: el caso de colisión legacy de ventana activa legacy explícitamente y lo restaura.
- `tests/visual/_capture_v3.{gd,tscn}`: captura reproducible con cámara determinista (zoom objetivo, sin suavizado ni look-ahead).

## Resultados de esta ejecución

| Comprobación | Resultado |
|---|---|
| `phaseK1_4_test_runner` | **46 aprobadas, 0 fallidas** |
| `phaseK1_3b_test_runner` | **25 aprobadas, 0 fallidas** |
| `phaseK1_3a_ter_test_runner` | **53 aprobadas, 0 fallidas** |
| `tools/verify.ps1` | **26 runners + smoke de menú de 300 fotogramas — VERIFY: ALL PASS** |

Se detectó y corrigió un error de parseo propio (`walls_n` duplicado en `phaseK1_4_test.gd`) antes de la ejecución final; la tabla corresponde a la ejecución limpia posterior.

## Evidencia visual (capturas reales, fuera de Git)

Guardadas en `C:\Users\cerbe\AppData\Local\Temp\opencode\`:

- `r5_outside.png` — exterior, celda (3,6), zoom 0.5, modo aristas: el bar se ve de una planta con su tejado; la casa se ve de dos plantas y el tejado apoya en la coronación, sin flotar. `f0_roof_a=1.00`, `f1_roof_a=1.00`, `f1_ground=true`.
- `r5_inside_ground.png` — dentro de la casa en planta 0: tejado de la casa a alpha 0, planta 1 oculta (`f1_ground=false`), habitación y escalera visibles.
- `r5_upstairs.png` — planta 1: contenido visible (`f1_ground=true`), tejado de la casa a alpha 0, tejado del bar intacto (`f0_roof_a=1.00`).
- `r5_inside_bar.png` — dentro del bar: tejado del bar a alpha 0, interior visible, casa vecina con sus dos plantas y tejado completo (`f1_ground=true`, `f1_roof_a=1.00`).
- `r5_legacy.png` — tecla 7: cubos legacy cortos y tejado a 192 px (modo de comparación). No usar este modo para validar V3.

Las capturas se inspeccionaron una a una en esta ejecución. No se versionan para no mezclar binarios generados ni punteros LFS.

## Limitaciones / no verificado

- El interior aparece oscuro fuera del círculo de la linterna porque `LightGrid`/iluminación de interiores es K1.5; no es una regresión de V3.
- No se ha medido el rendimiento en la máquina ni la GPU del usuario; las capturas son de este entorno.
- El modo legacy mantiene los cubos de 128 px: se conserva solo como comparación (tecla 7), no como modo de validación.
- La validación final es visual y la debe hacer el usuario; los tests headless no sustituyen esa puerta.
