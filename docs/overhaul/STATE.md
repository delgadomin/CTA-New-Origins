# Estado del overhaul visual

## Tarea actual

K1.3c: corrección de colisión de aperturas en modo aristas tras el reporte del usuario de que podía atravesar paredes con puertas/ventanas cerradas. El usuario aprobó V1 (`OK V1`); V2 debe repetirse con esta corrección. Rama local `main`, sincronizada con el fork en `a51308d` antes de este cambio. No añadir al stage los cinco PNG que Git LFS marca como modificados ni el registro antiguo `reports/K1.3b_test_first.txt`.

## Hecho y evidencia

- T0/K1.3a-ter: adaptador legacy, metadatos de aberturas, puerta este del bar, `DOOR_OPEN`, reinicio KEY_0 y test de teclado. Casa 6×5, N=10/W=10; bar 6×6, N=12/W=11; tejado de prueba 8×7, N=16/W=14. Oráculos y mutaciones en `reports/T0/`.
- K1.3b: fábricas/renderer de muros, modo legacy/aristas (7), planta 192 px, prueba de ordenación. Puerta V1 aprobada por el usuario. Evidencia histórica: `reports/K1.3b/REPORT.md`.
- K1.3c: EdgeGrid sincroniza puertas, ventanas y cortinas por cara; `EdgeCollisionLayer` reemplaza la colisión de TileMap solo en modo aristas; `EdgePathfinder` genera enlaces cardinales de AStar2D y reconstruye el bloque afectado; `FieldOfView` y `VisionComponent` consumen `blocks_sight`; E/C propagan el estado a la cuadrícula y renderer.
- Corrección posterior a K1.3c: `EdgeCollisionLayer` crea y actualiza colliders alineados también para puertas y ventanas; apertura desactiva únicamente el collider de su arista. En modo aristas se apagan los bloqueadores legacy desplazados; modo legacy los restaura.
- Suite K1.3c actualizada: **66 aprobadas, 0 fallidas**, incluyendo `CharacterBody2D.test_move` contra pared, puerta y ventana cerradas/abiertas. `tools/verify.ps1`: **24 runners y smoke de menú de 300 fotogramas, todos aprobados**. Evidencias `reports/K1.3c/evidence/collision_test.txt` y `verify_collision_fix.txt`.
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
- La captura visual automática muestra el mundo en ejecución y modo aristas; el usuario debe repetir V2 en su instalación y confirmar que no quedan puntos de paso indebido.

## Puertas y siguiente tarea

- **V1 aprobada por el usuario (`OK V1`).**
- **V2 pendiente de repetir tras el reporte de colisión:** comprobar pared, puerta y ventana cerradas/abiertas, cortina y cambio 7. Instrucciones actualizadas en `reports/LATEST.md`; se puede iniciar con el botón ▶ del editor sin usar teclas de función.
- Tras `OK V2`, continuar K1.3e. Borrar cubos legacy solo después de aprobación explícita para K1.3d.
- Después: K1.4 V3, K1.5 V4, K1.6 V5, K1.7, K1.8 V6, K1.9 e informe global. No empezar backlog GTA sin aprobación posterior al informe global.

