# K1.4 — Plan y criterio de aceptación

## Alcance

Conectar RoomGrid al EdgeGrid por planta, usar esa clasificación para el fundido del tejado al entrar y conectar el shader de cutaway a las piezas de pared de arista. Mantener el aislamiento de plantas y los muros legacy.

## Criterios medibles

1. RoomGrid obtiene habitaciones desde barreras N/W; una puerta abierta no cambia la huella estructural, pero retirar una arista abre la habitación al exterior.
2. TestWorld reconstruye la cuadrícula tras cambios del streaming y el HUD informa RoomGrid activo.
3. Las piezas WallsN/W reciben el mismo ShaderMaterial de cutaway que WallsLayer.
4. La prueba integrada comprueba posición interior/exterior, fundido de techo y visibilidad de plantas 0/1.
5. `tools/verify.ps1` termina con `VERIFY: ALL PASS`; conservar legacy y el interruptor 7.

La puerta visual V3 queda para el usuario después de estos criterios headless.
