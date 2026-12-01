# K1.4 — RoomGrid, tejados y cutaway

## Resultado

RoomGrid calcula habitaciones recorriendo conexiones libres de EdgeGrid por planta. Considera puertas y ventanas como límites estructurales aunque cambie su estado de uso, así que abrir una puerta no cambia la identidad de la habitación. La zona de interior solo desvanece el tejado si la posición pertenece a una habitación interior. El tejado de la casa responde desde planta baja y desde la planta superior; el tejado del bar responde en su propia planta. Al entrar en planta baja, la planta superior queda oculta. El cutaway del shader se aplica a cada sprite WallsN/W, además de a WallsLayer legacy.

## Evidencia de esta ejecución

- Suite K1.4: **15 aprobadas, 0 fallidas**. Incluye mutación al retirar una puerta perimetral, estabilidad del RoomGrid al abrir puerta, solapamiento real del jugador con zonas, fundido/restauración de tejado, visibilidad independiente de interiores/tejado y material del cutaway por sprite. `evidence/k14_test.txt`.
- `tools/verify.ps1`: **26 runners headless y smoke del menú de 300 fotogramas, `VERIFY: ALL PASS`**. `evidence/verify.txt`.
- Escaneo del editor headless completado sin errores; registro `evidence/editor_scan.txt`.
- StartupProfiler: RoomGrid planta 0 **17,53 ms**, planta 1 **0,46 ms** en la construcción inicial de la escena. En un movimiento que cargó chunks, se reconstruyó planta 0 en **32,04 ms** y **30,67 ms**; es un coste puntual por actualización del mapa, no un coste por fotograma. Medido headless; no es una medición de FPS ni de la PC del usuario.
- Captura renderizada con Vulkan, inspeccionada: HUD indica `RoomGrid: ON`, tejado y casa visibles, imagen no negra. PNG ignorado por Git en `src/.godot/k14_visual.png`; log `evidence/render_capture.txt`. WASAPI no abrió dispositivo de audio y Godot usó el controlador dummy; no impidió el render.
- La clasificación se reconstruye cuando cambian aristas estructurales, no al abrir puertas o cortinas.

## Límites

- El usuario debe revisar visualmente la transparencia del tejado, ocultación de planta y cutaway; por eso V3 queda pendiente.
- El test visual automatizado no reemplaza la revisión del usuario en su instalación.
- El cálculo usa el rectángulo cargado de cada TileMapLayer; el coste con una ciudad extensa aún no se midió.
