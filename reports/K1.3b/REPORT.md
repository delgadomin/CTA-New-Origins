# K1.3b — Muros de arista y altura de planta

Fecha: 2026-12-01. Rama local: `main`. Godot 4.7.2 estable.

## Plan y criterio de aceptación

Plan: generar piezas procedurales de pared con caché completa; conectarlas a la escena `main.tscn` detrás del interruptor `7`, conservando el modo legacy; unificar la altura de planta en 192 px; añadir un test de ordenación visual en cuatro posiciones.

Aceptación técnica: fábrica para seis tipos de pieza a 128×256, clave SHA-256 con todos los parámetros gráficos; dos capas `WallsN` y `WallsW` con Y-sort; modo aristas visible y retorno a legacy con cámara y suelo activos; escaleras aplican/revierten 192 px; suite y smoke pasan; cuatro capturas GUI renderizadas sin pantalla negra ni errores de script.

## Resultado de esta ejecución

- `WallTextureFactory` genera pared recta, esquina, puerta abierta/cerrada, ventana y medio muro (el tipo de esquina está disponible en la fábrica; la escena de prueba valida que se construye). Usa texturas placeholder originales de 128×256. La clave de caché incluye versión del generador, tipo, lado, tinte, semilla, ancho, alto y altura de pared; registra generación/lectura en `StartupProfiler` y ofrece limpieza de caché en memoria para KEY_0.
- `WallEdgeRenderer` consume `EdgeGrid` directamente y crea piezas `Polygon2D` texturizadas agrupadas bajo `WallsN` y `WallsW`, hijos del `y_sort_root` por planta. Cada pieza conserva metadatos de origen de textura y de ordenación. Se confirmó en la escena principal que el modo aristas crea 68 piezas en el mundo de prueba.
- `7` conmuta entre legacy y aristas. El modo inicial sigue siendo legacy. El HUD y el overlay informan el modo. La vuelta a legacy mantiene mundo, cámara y suelo.
- `FloorLevel.FLOOR_HEIGHT_PX` usa `IsoConfig.LEVEL_HEIGHT_PX` (192). Las escaleras desplazan/restauran una planta completa.
- La escena `res://scenes/tests/visual/sort_test.tscn` ofrece cuatro posiciones del jugador (N/S/E/O) y el mismo interruptor.
- Test K1.3b: **24 aprobadas, 0 fallidas**. Ver `reports/K1.3b/evidence/test.txt`.
- Verificación completa ejecutada con el Godot encontrado en el entorno: **23 runners aprobados y smoke del menú principal de 300 fotogramas aprobado**. Ver `reports/K1.3b/evidence/verify.txt`. La primera invocación falló porque `tools/verify.ps1` tenía rutas de Godot y checkout de otro PC; se repitió pasando explícitamente las rutas de este entorno. No se cambió el script para fijar rutas locales.
- Prueba de teclado T0: **17 aprobadas, 0 fallidas**. Ver `reports/K1.3b/evidence/startup.txt`.
- Captura GUI real, no headless: cuatro PNG para N/S/E/O en `work/capture_sort_v1_0.png` a `_3.png`, fuera del repo. Están las cuatro y rondan 0,9–1,0 MB; se inspeccionaron. Se ve el muro fino procedural y las aberturas; las capturas no están negras ni reportan error de script. La oclusión del jugador cambia con la posición y requiere validación visual del usuario. Aún se aprecian juntas tenues en el suelo.

## Rendimiento medido

En la prueba T0, `TestWorld` quedó listo en 0,94 s con caché. Tras KEY_0 limpiar la caché, quedó listo en 8,93 s; la creación del tileset consumió 7,78 s. Las cinco texturas de pared posteriores tardaron aproximadamente 11 ms cada una. La ruta habitual con caché cumple el presupuesto de <5 s; el arranque frío supera la meta de no congelar y requiere una optimización posterior. Datos generados por `StartupProfiler` en `reports/K1.3b/evidence/startup.txt`.

## Decisiones y límites

- Las caras son polígonos texturizados bajo nodos `Node2D` `WallsN/W`, con Y-sort activado. Se eligió esta representación tras probar agrupaciones que no ordenaban correctamente los sprites; el actual resultado se comprobó en capturas, pero su ordenación necesita confirmación del usuario en la puerta V1.
- El dibujo de pared y las piezas de apertura usan arte procedural placeholder. No es arte final.
- K1.3b no implementa cutaway, colisión fina, pathfinding ni visión; quedan en etapas posteriores.
- Los cinco PNG LFS aparecen modificados por el error local del filtro `git-lfs`; no se añaden al commit.
- El push por consola falló al iniciar Git Credential Manager. Tras crear el fork `delgadomin/CTA-New-Origins`, GitHub Desktop publicó los cuatro commits pendientes. Confirmado con `HEAD` = `origin/main` = `1474268`; `upstream` sigue apuntando al repositorio original. No se modificaron credenciales.

## QUÉ DEBES COMPROBAR TÚ

Abre el proyecto en Godot y pulsa **F5 → Nueva partida**. Espera a que aparezca el mundo. Pulsa **F3** para mostrar las coordenadas del jugador y **7** para activar `aristas` (el HUD debe indicarlo); **7** otra vez devuelve `legacy`. Para las cuatro comprobaciones, camina y detente cuando el HUD muestre sucesivamente las celdas **(3,-6), (3,-4), (7,-3) y (0,-3)**, alrededor de la casa de prueba. En cada posición mira la silueta del jugador respecto de la pared; observa además puerta y ventana. No hace falta cerrar el juego entre cambios de modo.

1. Sí/No: ¿el modo `aristas` muestra paredes finas continuas, sin huecos o piezas flotantes?
2. Sí/No: ¿la puerta y la ventana están en su arista y se integran con el muro?
3. Sí/No: en las cuatro celdas indicadas (N/S/E/O), ¿la pared ordena al jugador delante/detrás de forma visualmente correcta?
4. Sí/No: ¿al pulsar `7` para ir y volver entre `aristas` y `legacy` el juego sigue visible y la cámara responde?

Responde **`OK V1`** si todo es sí, o envía solo los números de las respuestas «No» y qué observaste. Esos fallos pasarán al principio de la cola.
