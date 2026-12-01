# K1.3e — Plan y criterio de aceptación

## Alcance

Generar aristas directamente desde interiores y chunks de mapa, manteniendo el adaptador de muros antiguos como fuente de compatibilidad. Un chunk debe incorporar muros al EdgeGrid, renderer, colisión y AStar2D; al descargarlo debe retirar solo sus datos y conservar cualquier arista superpuesta de otra fuente.

## Criterios medibles

1. InteriorGenerator escribe tabiques y puertas en EdgeGrid; el oráculo de huellas legacy en tres semillas coincide y refrescar el adaptador no cambia el conjunto.
2. El pipeline serializa caras N/W canónicas y el ChunkStreamer las consume sin salirse del área de prueba protegida.
3. La suite de integración confirma render, colisión, bloqueo simétrico, desconexión de AStar2D, descarga y conservación de una arista superpuesta.
4. `tools/verify.ps1` termina con `VERIFY: ALL PASS`, incluido smoke test del menú de 300 fotogramas.
5. Se conserva el modo legacy; no se eliminan cubos ni adaptador.

## Límite de verificación del entorno

El ejecutable Python de Windows está bloqueado por el entorno actual. Los tests del pipeline están escritos, pero su ejecución queda **no verificada** aquí; no se agregan como requisito del verificador Godot.
