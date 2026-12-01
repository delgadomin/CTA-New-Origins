# K1.3c — Colisión, navegación y visión por aristas

## Criterios de aceptación

1. En modo `aristas`, cada muro físico se representa por una colisión fina sobre una arista N/W y la colisión de casilla completa queda desactivada; `legacy` conserva su colisión actual.
2. `EdgePathfinder` genera rutas con conexiones cardinales permitidas por `EdgeGrid.is_blocked`, nunca diagonales; al cambiar una puerta reconstruye los bloques afectados y la ruta atraviesa la puerta solo cuando está abierta.
3. La visión integrada con `VisionComponent` bloquea muros, puertas cerradas y cortinas cerradas; ventanas sin cortina permiten visión. Las colisiones físicas de otros oclusores siguen operativas.
4. Las interacciones E/C actualizan la celda, cara y estado de la apertura en `EdgeGrid`, con conteos y ubicación comprobables en el mundo principal.
5. Suite específica con pruebas positivas, negativas y mutaciones, añadida a `tools/verify.ps1`; verificación completa y smoke del menú pasan. Arranque y captura de la escena principal se comprueban si el Godot instalado está accesible.
6. El modo legacy permanece disponible y no se elimina. El informe termina con instrucciones exactas para que el usuario valide la puerta V2.

## Subpasos

- K1.3c.1: semántica de paso/visión de EdgeGrid, estado de aperturas y suite independiente.
- K1.3c.2: colisión fina con interruptor aristas/legacy.
- K1.3c.3: navegación AStar2D y reconstrucción por bloque.
- K1.3c.4: sincronización E/C y visión en el jugador principal; verificación y captura.
