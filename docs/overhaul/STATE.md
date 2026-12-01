# Estado del overhaul visual

## Tarea actual

K1.3c: colisión fina, navegación AStar2D, línea de visión por EdgeGrid e interacciones E/C. La implementación está conectada a `main.tscn` y la verificación automática pasa. El usuario aprobó V1 (`OK V1`); la puerta V2 queda pendiente de su comprobación jugable. Rama local `main`; último punto común sincronizado conocido con `origin/main` y `upstream/main`: `99cdc12`. No añadir al stage los cinco PNG que Git LFS marca como modificados ni el registro antiguo `reports/K1.3b_test_first.txt`.

## Hecho y evidencia

- T0/K1.3a-ter: adaptador legacy, metadatos de aberturas, puerta este del bar, `DOOR_OPEN`, reinicio KEY_0 y test de teclado. Casa 6×5, N=10/W=10; bar 6×6, N=12/W=11; tejado de prueba 8×7, N=16/W=14. Oráculos y mutaciones en `reports/T0/`.
- K1.3b: fábricas/renderer de muros, modo legacy/aristas (7), planta 192 px, prueba de ordenación. Puerta V1 aprobada por el usuario. Evidencia histórica: `reports/K1.3b/REPORT.md`.
- K1.3c: EdgeGrid sincroniza puertas, ventanas y cortinas por cara; `EdgeCollisionLayer` reemplaza la colisión de TileMap solo en modo aristas; `EdgePathfinder` genera enlaces cardinales de AStar2D y reconstruye el bloque afectado; `FieldOfView` y `VisionComponent` consumen `blocks_sight`; E/C propagan el estado a la cuadrícula y renderer.
- Suite K1.3c: **48 aprobadas, 0 fallidas**; `tools/verify.ps1`: **24 runners y smoke de menú de 300 fotogramas, todos aprobados**. Evidencia en `reports/K1.3c/evidence/`.
- Ejecución renderizada real con Godot 4.7.2 y Vulkan: mundo jugable listo en **1,21 s** en este entorno (GPU NVIDIA RTX 5070; no representa la máquina del usuario). Captura inspeccionada: modo aristas, HUD, casa y mundo visibles; no negra. PNG guardado fuera del repo en `work/capture_k13c_edge_mode.png` para no versionar binarios generados. La captura final no registra errores de motor o audio.

## Decisiones

- Preservar el interruptor 7 y la colisión legacy; V2 no autoriza borrar legacy.
- Las conexiones AStar son solo cardinales; cada cambio de estado en una arista recalcula enlaces que tocan el bloque 16×16 correspondiente. API `AStar2D.disconnect_points` comprobada en documentación oficial de Godot 4.x.
- Puertas, ventanas y cortinas guardan estados N/W separados para que dos aperturas que compartan celda no se pisen.
- La línea de visión usa tanto el bloqueo físico existente como el recorrido por `EdgeGrid.blocks_sight`; las ventanas dejan ver y las cortinas opacas bloquean.
- Los cuerpos de colisión nuevos usan aristas como segmentos estrechos por cara; los nodos de puerta/ventana mantienen sus bloqueadores dinámicos.

## Problemas conocidos

- Aún se aprecian juntas tenues entre materiales del suelo; no se diagnosticaron en esta tarea.
- Arte y paredes continúan como placeholder procedural, no arte final.
- No se midieron 60 FPS sostenidos ni el rendimiento en la GPU/RAM del usuario.
- Cinco PNG se marcan localmente como modificados por el filtro Git LFS que falla al iniciar; no stagearlos.
- El archivo viejo `reports/K1.3b_test_first.txt` permanece sin seguimiento; no forma parte de K1.3c.
- La captura visual automática muestra el mundo en ejecución y modo aristas; la validación interactiva manual V2 sigue pendiente.

## Puertas y siguiente tarea

- **V1 aprobada por el usuario (`OK V1`).**
- **V2 pendiente:** comprobar el choque con paredes, abrir/cerrar puerta, bloqueo de paso de ventana, paso de visión por ventana y efecto de cortina, y el cambio 7 entre legacy/aristas.
- Tras `OK V2`, continuar K1.3e. Borrar cubos legacy solo después de aprobación explícita para K1.3d.
- Después: K1.4 V3, K1.5 V4, K1.6 V5, K1.7, K1.8 V6, K1.9 e informe global. No empezar backlog GTA sin aprobación posterior al informe global.
