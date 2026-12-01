# Última actualización: K1.3c — corregida colisión en modo aristas

El usuario informó que podía atravesar algunas paredes en modo aristas, incluso con puertas y ventanas cerradas. La causa era que el collider fino omitía las aberturas y confiaba en bloqueadores legacy desplazados del borde isométrico. Ahora las puertas/ventanas tienen colliders alineados a la arista que se actualizan con EdgeGrid; los bloqueadores legacy solo se desactivan mientras está activo el modo aristas. El interruptor y la colisión legacy se conservan. V1 sigue aprobada; V2 debe repetirse con esta corrección.

- Suite K1.3c: **66 aprobadas, 0 fallidas**; `CharacterBody2D.test_move` verifica pared, puerta y ventana cerradas/abiertas.
- Verificador: **24 runners y smoke de menú de 300 fotogramas aprobados** (`VERIFY: ALL PASS`). Evidencias: `reports/K1.3c/evidence/collision_test.txt` y `verify_collision_fix.txt`.
- Captura renderizada no negra con el HUD en modo aristas, guardada fuera del repo: `work/capture_k13c_edge_mode.png`.
- Informe y criterios: `reports/K1.3c/REPORT.md` y `reports/K1.3c/PLAN.md`.

## QUÉ DEBES COMPROBAR TÚ

En el editor Godot, haz clic en el triángulo **▶** de la esquina superior derecha para ejecutar el proyecto y luego clic en **Nueva partida**. No hace falta abrir el HUD de depuración. Dentro de la partida pulsa **7** para activar aristas. La casa de prueba es el edificio pequeño; su puerta está en el lado sur, aproximadamente en el centro, y la ventana un poco a su derecha. Muévete con **WASD** y usa **E** junto a puerta/ventana y **C** junto a la cortina. Para comparar, pulsa **7** otra vez y vuelve a pulsarla.

1. **Sí/No:** al caminar directamente contra distintos tramos de la pared exterior en modo `aristas`, ¿el jugador siempre queda detenido y no atraviesa ningún hueco?
2. **Sí/No:** ¿la puerta cerrada bloquea el paso, E la abre y permite cruzarla, y al cerrarla vuelve a bloquear?
3. **Sí/No:** ¿la ventana cerrada bloquea el paso, E la abre y deja cruzar; C cambia la cortina sin alterar el bloqueo de paso?
4. **Sí/No:** ¿el juego sigue visible y la cámara responde al alternar **7** entre legacy y aristas?

Responde **`OK V2`** si todo es sí. Si alguna respuesta es no, indica su número y qué viste; ese fallo irá al principio de la cola. Mantén el modo legacy en el proyecto: eliminarlo requiere aprobación explícita aparte en K1.3d.

