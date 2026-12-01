# Última actualización: K1.4 — habitaciones, tejado y cutaway

El usuario aprobó K1.3c V2 (4/4 sí). K1.3e está publicada en `main` del fork (`4efc179`). K1.4 conecta RoomGrid a las aristas estructurales de ambas plantas; las zonas usan esa clasificación para el fundido. La capa de tejado queda visible al ocultar el contenido de la planta superior, y las piezas WallsN/W aplican cutaway por sprite.

- Suite K1.4: **15 aprobadas, 0 fallidas**.
- Verificador: **26 runners + smoke del menú de 300 fotogramas, `VERIFY: ALL PASS`**.
- RoomGrid inicial: **17,53 ms** planta 0 y **0,46 ms** planta 1. Al ampliar el mapa tras cambiar chunks: hasta **32,04 ms** en planta 0 en esta ejecución headless. No equivale a rendimiento sostenido ni a medición en el PC del usuario.
- Captura Vulkan inspeccionada: HUD `RoomGrid: ON`, casa y tejado visibles, captura no negra. Imagen ignorada por Git: `src/.godot/k14_visual.png`. WASAPI no inició y el motor recurrió al controlador dummy de audio.
- Informe y registros: `reports/K1.4/REPORT.md` y `reports/K1.4/evidence/`.
- Se conserva el modo legacy; borrar los cubos requiere aprobación independiente K1.3d.

## QUÉ DEBES COMPROBAR TÚ

En Godot, haz clic en el triángulo **▶** de la esquina superior derecha. En el menú del juego, elige **Nueva partida**. No hace falta usar teclas de función ni abrir el HUD. La casa de prueba es la pequeña casa de tejado rojo; su puerta verde está en el lado sur. Usa **WASD** para acercarte y **E** junto a la puerta. Ya dentro, pulsa **7** para alternar al modo de paredes de arista.

1. **Sí/No:** al entrar en la casa desde la planta baja, ¿el tejado rojo se desvanece y vuelve a aparecer al salir?
2. **Sí/No:** mientras estás en planta baja, ¿el interior de la planta superior queda oculto pero el tejado exterior sigue visible?
3. **Sí/No:** en modo aristas, ¿las paredes cercanas al personaje se vuelven transparentes con el cutaway y el resto conserva el orden visual?
4. **Sí/No:** al pulsar **7** para cambiar a legacy y otra vez para volver a aristas, ¿la imagen sigue visible y la cámara responde?

Responde `OK V3` si las cuatro son sí. Si no, indica el número y lo que observaste; pondré esos fallos al principio de la cola.
