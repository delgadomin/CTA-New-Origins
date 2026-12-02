# Última actualización: revisión K1.4-V3-R2 del fundido del tejado

La revisión visual del usuario encontró dos fallos: el tejado de la planta baja no se desvanece y al salir/reentrar por la ventana superior cambia al revés. R2 conserva el seguimiento hasta que el centro del jugador cruza el límite de la habitación y evita que una zona de otra planta cambie el tejado compartido.

- K1.4: **24 aprobadas, 0 fallidas**; mutación de salida anticipada: **23 aprobadas, 1 fallida** en la prueba de ventana.
- Verificador completo: **24/26 runners pasan**; fallan P14 y K1.3e al escribir en `user://` bajo la restricción del entorno. El smoke de menú de 300 fotogramas pasa.
- No se hizo una captura nueva que pruebe el fundido. La revisión visual sigue pendiente tras esta corrección.
- V1/V2 aprobadas; **no iniciar K1.5 antes de aceptar V3**.
- Detalle y evidencias: `reports/K1.4-V3-R2/REPORT.md` y `reports/K1.4-V3-R2/evidence/`.
- La PR #3 se fusionó con R1 solamente (`79bd10a`). R2 está en la rama local `codex/k14-v3-r2` (`c1ba032`), preparada sobre el `main` fusionado; hay que publicarla y abrir una PR nueva antes de validar V3.

## QUÉ DEBES COMPROBAR TÚ

En Godot, inicia con el botón **▶** de la esquina superior derecha. En el menú del juego, elige **Nueva partida**. Busca la casa pequeña de tejado rojo; la puerta verde está en el lado sur. Acércate con **WASD**, usa **E** para abrirla y atraviesa el umbral. En planta superior, abre la ventana sur con **E** para salir y volver a entrar. Espera un segundo en cada posición.

1. **Sí/No:** dentro de la planta baja, ¿el tejado rojo se desvanece casi por completo y vuelve al salir?
2. **Sí/No:** en planta baja, ¿el interior de arriba queda oculto con el tejado exterior visible; al subir, ¿se ve el interior superior?
3. **Sí/No:** al salir por la ventana superior, ¿el tejado reaparece en el exterior y vuelve a desvanecerse al entrar?
4. **Sí/No:** ¿el cutaway conserva el orden visual y pulsar **7** dos veces alterna legacy/aristas sin pantalla negra ni perder la cámara?

Responde `OK V3` si las cuatro son sí. Si alguna falla, indica su número y lo observado; se atenderá antes de K1.5. La revisión más reciente fue **No / Sí con observación / Sí / Sí**; comprueba el arreglo R2 con la copia que incluya la PR actualizada.
