# Plan K1.4-V3-R2 — seguimiento de salida y propiedad del tejado

## Objetivo

Corregir los fallos comunicados en la revalidación visual: el tejado no se desvanece en planta baja y cambia de forma inversa al salir y volver a entrar por la ventana superior.

## Criterios de aceptación

- La suite K1.4 cubre entrada/salida por ambas plantas, incluido que el collider abandone la zona antes de que el centro del jugador cruce a exterior.
- La zona de la planta inactiva no revierte la decisión sobre un tejado compartido.
- Una mutación que restaura el tejado inmediatamente en `body_exited` falla en la prueba de salida por ventana.
- La suite K1.4 pasa y el smoke de menú pasa; los fallos globales ajenos al código se documentan con su causa.
- V3 queda pendiente de prueba visual del usuario.
