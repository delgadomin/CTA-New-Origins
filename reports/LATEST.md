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
- El push previo no se pudo autenticar (Git Credential Manager no inicia y la API GitHub devuelve 403). No se alteraron credenciales; este commit será local hasta que haya acceso de escritura.

## QUÉ DEBES COMPROBAR TÚ

Abre el proyecto en Godot y pulsa **F5 → Nueva partida**. Espera a que aparezca el mundo. Pulsa **F3** para mostrar las coordenadas del jugador y **7** para activar `aristas` (el HUD debe indicarlo); **7** otra vez devuelve `legacy`. Para las cuatro comprobaciones, camina y detente cuando el HUD muestre sucesivamente las celdas **(3,-6), (3,-4), (7,-3) y (0,-3)**, alrededor de la casa de prueba. En cada posición mira la silueta del jugador respecto de la pared; observa además puerta y ventana. No hace falta cerrar el juego entre cambios de modo.

1. Sí/No: ¿el modo `aristas` muestra paredes finas continuas, sin huecos o piezas flotantes?
2. Sí/No: ¿la puerta y la ventana están en su arista y se integran con el muro?
3. Sí/No: en las cuatro celdas indicadas (N/S/E/O), ¿la pared ordena al jugador delante/detrás de forma visualmente correcta?
4. Sí/No: ¿al pulsar `7` para ir y volver entre `aristas` y `legacy` el juego sigue visible y la cámara responde?

Responde **`OK V1`** si todo es sí, o envía solo los números de las respuestas «No» y qué observaste. Esos fallos pasarán al principio de la cola.

---

# Último informe

## K1.3a-ter — Auditoría de EdgeGrid y T0 (2026-12-01)

**Veredicto: aceptado para avanzar a K1.3b.** Ejecutado con Godot 4.7.2 estable, assets LFS restaurados a sus objetos declarados y almacenamiento de usuario redirigido dentro de `src/.godot` para evitar escribir en AppData. La captura real se generó en `work/capture_k13a.png` fuera del repositorio y se inspeccionó: muestra el mundo y el HUD, no una pantalla negra. Se ven juntas tenues en el suelo; el problema sigue abierto.

### Resultados observados

- Casa: huella real 6×5 = 30 tiles; contorno N=10, W=10. El W=20 anterior era duplicación. El oráculo independiente coincide con el conjunto de aristas derivado de los tiles legacy.
- Bar: huella 6×6 = 36; N=12, W=11 por la puerta este. La puerta está en celda (-7,-2), cara este, y EdgeGrid la registra como DOOR_W en (-6,-2).
- Tejado rojo de prueba: huella 8×7 = 56; N=16, W=14.
- InteriorGenerator: semillas 104729, 13007 y 65537; cada una produce 32 tiles legacy de pared, un tabique de una arista por tile y un hueco distinto. El oráculo coincide en las tres.
- La puerta de casa y ventana están en (3,-1) y (5,-1), cara sur; EdgeGrid las ubica en N de (3,0) y (5,0). Casa cerrada estanca; activar DOOR_OPEN con `set_edge` abre el paso simétricamente.
- `is_blocked` es simétrico en casa y bar. Ventana bloquea movimiento, no visión; la cortina bloquea visión sin alterar la colisión de movimiento.
- Mutaciones de aristas en cada oráculo, etiqueta de puerta, estanqueidad y paso direccional son detectadas. K1.3a-ter: **50 aprobadas, 0 fallidas**.
- T0: **17 aprobadas, 0 fallidas**, incluyendo KEY_1, reinicio único por KEY_0, persistencia del macro shader, cámara activa y suelo con tiles antes/después.
- `tools/verify.ps1`: **22 runners y smoke de menú de 300 fotogramas, todos pasan**. Los test runners descargan el log de cada suite; salida agregada en `reports/T0/verify.txt`.

### Tiempo y ejecución visual

- En T0, `TestWorld` quedó listo en 0.87 s con caché. Tras KEY_0, que borra `user://cache`, quedó listo en 8.82 s (generación del tileset: 7.77 s). Medición con `StartupProfiler`; evidencia en `reports/T0/keys_test.txt`. El arranque frío supera 5 s si se mide como “jugable”; es una deuda de rendimiento que debe reducirse antes de considerar K1.3b visualmente aceptado.
- Godot GUI real renderizó 120 fotogramas y guardó la captura descrita. La imagen muestra suelo no negro y edificio, jugador, HUD e interactuables. Las líneas/juntas tenues entre tiles se aprecian; sigue abierta su causa.
- En este entorno el filtro Git LFS no puede iniciar su proceso auxiliar. Los cinco PNG se recuperaron desde los objetos LFS y coinciden con sus OID/tamaños declarados, pero aparecen como modificados localmente y **no se incluyeron en el commit**. No añadirlos al stage.

### Cambios

- El adaptador solo emite bordes de contorno exterior y asigna una sola arista por tile de tabique; recibe máscaras de huella para que las aperturas no falseen el flood fill.
- Las aperturas permiten declarar la cara de pared; la puerta del bar queda explícita al este. `InteriorGenerator` acepta semillas para repetibilidad.
- `EdgeGrid` incluye estado DOOR_OPEN y `set_edge`; KEY_0 marca el evento como atendido antes de recargar la escena, evitando acceso al viewport nulo.
- Se incorporaron oráculo, mutaciones, T0 reforzado y runner K1.3a-ter a `tools/verify.ps1`.

### Siguiente

K1.3b: fábrica de texturas de muros finos y sort test; unificar altura de planta a 192 px; conservar el modo legacy con interruptor. Puerta V1 tras captura y 3–5 preguntas sí/no.

### Sincronización

Los cambios están pendientes de commit local. Un push anterior falló porque Git Credential Manager no inicia en este entorno y la integración GitHub devolvió 403; no se modificaron credenciales. Reintentar tras el commit. Si persiste, hará falta acceso de escritura del usuario para publicar.
