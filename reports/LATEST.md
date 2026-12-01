# Última actualización: K1.3c — puerta V2

V1 quedó aprobada por el usuario (`OK V1`). K1.3c conecta EdgeGrid con colisión fina, rutas cardinales AStar2D, línea de visión, puertas y ventanas E, cortinas C y el renderer dinámico de puertas. El modo `legacy` sigue disponible.

- Suite K1.3c: **48 aprobadas, 0 fallidas**.
- Verificador: **24 runners y smoke de menú de 300 fotogramas aprobados** (`VERIFY: ALL PASS`).
- Captura renderizada no negra con el HUD en modo aristas, guardada fuera del repo: `work/capture_k13c_edge_mode.png`.
- Informe y criterios: `reports/K1.3c/REPORT.md` y `reports/K1.3c/PLAN.md`.

## QUÉ DEBES COMPROBAR TÚ

Abre el proyecto en Godot y pulsa **F5 → Nueva partida**. Espera al mundo y pulsa **F3**; el HUD debe mostrar `Walls: legacy`, `Movement: LegacyCollision`, `Path: AStar2D` y `LOS: EdgeGrid + occluders`. Pulsa **7** para `aristas`; el HUD debe mostrar `Movement: EdgeCollision`. La casa está entre las celdas x=1..6, y=-5..-1; su puerta está en el borde sur junto a (3,-1), y la ventana junto a (5,-1). El HUD F3 muestra la celda actual. Usa WASD para acercarte y E/C cuando aparezcan sus indicaciones.

1. **Sí/No:** en modo `aristas`, ¿la pared exterior detiene al jugador cuando camina contra ella, sin poder atravesarla ni quedarse bloqueado lejos de la pared?
2. **Sí/No:** ¿E abre la puerta de la casa, cambia su pieza visual y permite cruzar entre el interior (3,-1) y el exterior (3,0); al cerrarla vuelve a bloquear el paso?
3. **Sí/No:** ¿la ventana cerrada bloquea el paso, pero deja pasar la visión; al pulsar C, la cortina detiene la visión sin cambiar el bloqueo de paso?
4. **Sí/No:** ¿pulsar 7 para volver a `legacy` y pulsar 7 otra vez para `aristas` mantiene el juego visible y la cámara responde?

Responde **`OK V2`** si todo es sí. Si alguna respuesta es no, indica su número y qué viste; ese fallo irá al principio de la cola. Mantén el modo legacy en el proyecto: eliminarlo requiere aprobación explícita aparte en K1.3d.
