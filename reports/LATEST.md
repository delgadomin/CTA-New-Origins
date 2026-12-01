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
