# Plan K1.4-V3 — fundido del tejado en el umbral

## Objetivo

Resolver el caso observado en que el tejado de la casa no se desvanece al entrar desde la planta baja.

## Criterios de aceptación

- Si `body_entered` ocurre cuando el centro del jugador aún cae en una celda exterior, el tejado se desvanece al cruzar a una celda interior sin abandonar el área.
- Al salir de la zona, el tejado recupera opacidad completa.
- La prueba de regresión falla al retirar la comprobación continua y pasa con la implementación nueva.
- La suite K1.4 y `tools/verify.ps1` pasan; la captura real no queda negra.
- Se conserva el comportamiento legacy y se deja V3 pendiente de la revisión visual del usuario.
