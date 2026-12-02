# K1.4-V3-R2 — salida por ventanas y zonas de planta

## Observaciones recibidas

El usuario informó: (1) el tejado no se desvanece al entrar en planta baja; al salir por la ventana de arriba se quita y al volver a entrar aparece; (2) el tejado permanece en planta baja y desaparece al subir; (3) el interior superior se ve; (4) cutaway y cambio de modo responden.

## Cambio

`InteriorZone` ya no finaliza una salida solo porque el collider abandone el `Area2D`. Conserva el seguimiento mientras el centro del personaje permanezca en una celda interior y restaura el tejado al cruzar a exterior. Cuando el jugador cambia de planta, las zonas de otra planta liberan el seguimiento sin escribir sobre el alfa del tejado compartido.

La prueba K1.4 ahora simula salida por la ventana superior antes de que el centro cruce el límite, cruce al exterior, reentrada y propiedad del tejado por la planta activa.

## Verificación

- Godot 4.7.2, suite K1.4: **24 aprobadas, 0 fallidas**; código de proceso 0.
- Mutación que restaura alpha en cuanto `body_exited`: **23 aprobadas, 1 fallida**; falla «Salir por una ventana no restaura el tejado mientras el centro siga dentro».
- `tools/verify.ps1`: pasan **24 de 26 runners**, falla P14 y K1.3e; smoke del menú de 300 fotogramas pasa. P14 no puede crear `user://saves/test_slot.save`; K1.3e no puede crear su chunk temporal en `user://`. Godot también informa que no puede abrir `user://logs/godot.log`. Es una restricción de escritura del entorno, no un fallo de K1.4.
- La solicitud de escritura en la carpeta `user://` no habilitó acceso en esta sesión. No se modificaron los permisos ni ajustes del usuario.
- No se hizo una nueva captura que confirme el alfa en el juego. V3 sigue pendiente de revisión visual.

## Próximo paso

Actualizar la PR abierta con R2. Cuando el usuario disponga de la rama actualizada, volver a probar las cuatro preguntas de `reports/LATEST.md`. No comenzar K1.5 hasta `OK V3`.
