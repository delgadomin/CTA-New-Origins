# Estado del overhaul visual (CTA: New Origins)

## Tarea actual
T0 (completada) → K1.3a-ter (completada) → siguiente: K1.3b (PUERTA V1) tras confirmación del usuario.

## Tareas hechas
- IsoConfig (Fase A), suelo texturizado (B), EdgeGrid + adaptador (C), RoomGrid (D), Blender/Pillow (E), CharacterViewport (F), LightGrid/FOV/DayNight (G), PostFX (H), UI (I), TimedAction (J).
- K1.1: IsoMath delega a IsoConfig.
- K1.2c/d/e/f/g/h/i/j: suelo texturizado, continuo, calidad, macro shader, debug toggles.
- K1.3-pre: StartupProfiler, caché en disco (TextureCache), etiqueta de carga.
- K1.3a: LegacyWallAdapter + DebugEdgeOverlay (F3+6).
- K1.3a-bis: aristas S/E, puertas/ventanas, estanqueidad, HUD multi-línea.
- K1.3a-ter: door blocking, tests, HUD wrap, edge counts.

## Decisiones tomadas
- Cache key incluye VisualDebug flags (sobredib, colorvar, details). Falta: GENERATOR_VERSION, semilla, materiales, block size, juntas.
- Loading label usa un solo await process_frame; falta generación por fotograma.
- No hay tecla "borrar caché".

## Problemas conocidos
- FloorLevel.FLOOR_HEIGHT_PX=64 vs IsoConfig.LEVEL_HEIGHT_PX=192 (pendiente K1.3b).
- Primera ejecución sin caché tarda ~6.6s (bloquea ventana).

## Números medidos
- Arranque sin caché: tileset 5981ms, total 6091ms.
- Arranque con caché: tileset 46ms, total 145ms.

## Puertas de validación pendientes
- K1.3a: usuario confirmó contorno cerrado en 4 lados, HUD cabe. Pendiente confirmación final.
- K1.3-pre: tiempos aceptados.

## Cola restante
K1.3-pre-fix → K1.3a-ter (strict) → K1.3b (PUERTA V1) → K1.3c (PUERTA V2) → K1.3e → K1.4 (PUERTA V3) → K1.5 (PUERTA V4) → K1.6 (PUERTA V5) → K1.7 → K1.8 (PUERTA V6) → K1.9 → informe global.