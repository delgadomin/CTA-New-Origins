# K1.4-V3 — seguimiento del jugador al entrar

## Resultado

`InteriorZone` ahora conserva al jugador que entra en el área y vuelve a comprobar su celda durante la física. Esto cubre el caso en que el primer `body_entered` sucede cuando el centro aún está en una celda exterior junto a la puerta. El fundido solo crea un tween cuando cambia el objetivo; al salir, restablece el alfa a 1. Solo se sigue al jugador de la planta correspondiente.

La prueba K1.4 reproduce la secuencia del umbral: invoca la entrada estando en la celda exterior, mueve al jugador al interior sin una segunda entrada y espera el tiempo de fundido. También comprueba la restauración al salir.

## Evidencia de esta ejecución

- Mutación de regresión: reemplazar el seguimiento de `_physics_process` por `pass` hizo fallar la aserción «Entrar desde la celda exterior y cruzar el umbral desvanece el tejado»; **17 aprobadas, 1 fallida**. `evidence/mutation_test.txt`.
- Suite K1.4 con el cambio: **18 aprobadas, 0 fallidas**. `evidence/k14_final.stdout.txt` y `evidence/k14_final.stderr.txt`.
- `tools/verify.ps1`: **26 runners y smoke de menú de 300 fotogramas, `VERIFY: ALL PASS`**. `evidence/verify_final.txt`.
- Captura Vulkan de `main.tscn`: inspeccionada; la imagen muestra el mundo y el HUD, no está negra. El jugador aparece fuera de la casa, por lo que la captura no valida el cambio de alfa. Registro sanitizado: `evidence/render_capture.txt`; la imagen temporal se retiró.
- StartupProfiler de la carga directa de `main.tscn`: `test_world_ready_done` en **1,04 s** en este entorno. No mide menú→partida ni FPS sostenidos. El motor identificado fue Godot 4.7.2 con Vulkan y RTX 5070.

## Causa observada en el código

Antes, `_on_body_entered` devolvía sin registrar el cuerpo si su celda todavía era exterior. Al cruzar el umbral, el cuerpo podía seguir dentro del mismo `Area2D`, por lo que no se emitía otro `body_entered` cuando el centro pasaba a una celda interior. La prueba previa teletransportaba directamente a una celda interior y no cubría esa secuencia.

## Límites y estado visual

- V3 sigue pendiente de revalidación visual del usuario; la prueba automatizada no reemplaza entrar por la puerta en el juego.
- La prueba del resto de visuales conserva el estado anterior: cutaway/orden y cambio de modo 7 aprobados en la revisión del usuario. Hay que volver a comprobar el fundido tras este cambio.
- El análisis de rendimiento sigue limitado a mediciones headless y la carga directa; no se midieron 60 FPS sostenidos ni el equipo del usuario.
- Los tests Python del pipeline OSM siguen sin ejecutarse en este entorno.
- El escaneo del editor terminó con salida 0, pero Godot registró un aviso de guardado de su configuración personal en AppData. No impidió importar recursos ni ejecutar las pruebas. `evidence/editor_scan.txt`.
- Git LFS no pudo iniciar su filtro durante `git status`. Los cinco PNG comprobaron hash SHA-256 y tamaño iguales a sus punteros versionados; no son cambios de esta tarea y no se añadieron. `evidence/lfs_hash_check.txt`.

## Siguiente paso

En la copia que incluya esta PR, iniciar el juego, entrar por la puerta sur de la casa de tejado rojo desde la planta baja, esperar el fundido y salir para comprobar la restauración. Los pasos y preguntas sí/no están en `reports/LATEST.md`. No empezar K1.5 hasta que V3 quede aceptada.
