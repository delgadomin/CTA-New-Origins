# Última actualización: corrección K1.4-V3 del fundido del tejado

La zona interior ahora reevalúa la celda del jugador mientras permanezca dentro del área. Así cubre el primer contacto en que el cuerpo toca el activador antes de que su centro cruce a una celda interior.

- K1.4: **18 aprobadas, 0 fallidas**.
- `tools/verify.ps1`: **26 runners + smoke del menú de 300 fotogramas, `VERIFY: ALL PASS`**.
- Mutación: al quitar el seguimiento durante `_physics_process`, falla la prueba que entra desde la celda exterior.
- Captura Vulkan de `main.tscn`: mundo visible, no negra. El jugador quedó fuera de la casa, así que la captura no prueba el fundido.
- V1/V2 aprobadas. **V3 requiere confirmación visual tras el cambio.** No iniciar K1.5 antes de aceptar V3.
- Detalle y evidencias: `reports/K1.4-V3/REPORT.md` y `reports/K1.4-V3/evidence/`.

## QUÉ DEBES COMPROBAR TÚ

En Godot, inicia con el botón **▶** de la esquina superior derecha. En el menú del juego, elige **Nueva partida**. No hacen falta teclas de función. Busca la casa pequeña de tejado rojo; la puerta verde está en el lado sur. Acércate con **WASD**, usa **E** para abrir la puerta y atraviesa el umbral. Espera aproximadamente un segundo en cada posición.

1. **Sí/No:** dentro de la planta baja, ¿el tejado rojo se desvanece casi por completo? Al salir de la casa, ¿recupera su opacidad?
2. **Sí/No:** al permanecer en planta baja, ¿el contenido de la planta superior queda oculto mientras el tejado exterior se conserva visible?
3. **Sí/No:** al subir por las escaleras, ¿se ve el interior de la planta superior sin que el tejado lo tape ni la imagen quede negra?
4. **Sí/No:** en modo aristas, ¿el cutaway mantiene el orden visual y al pulsar **7** dos veces cambia legacy/aristas sin pantalla negra y con la cámara activa?

Responde `OK V3` si las cuatro son sí. Si alguna falla, indica su número y lo observado; se atenderá antes de K1.5.
