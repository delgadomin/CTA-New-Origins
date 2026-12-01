# Informe T0: auditoría de K1.3a-ter

## Alcance y entorno

Se trabajó sobre `main` del repositorio indicado por el usuario en la ruta local nueva; la ruta de otra máquina no existe y se ignoró según instrucciones. Motor usado: Godot 4.7.2 estable. `tools/verify.ps1` incluye el test K1.3a-ter y el smoke de 300 fotogramas del menú.

## Hallazgos corregidos

- La casa de TestWorld ocupa 6×5 tiles (30), no 6×6/8×7/9×7. El adaptador original duplicaba aristas: conteos actuales N=10, W=10. Oráculo del test compara conjuntos de aristas con las posiciones de las paredes legacy y la huella de tejado.
- El bar ocupa 6×6 tiles; N=12, W=11 por el hueco de puerta al este. El nodo está en (-7,-2), cara este; el dato persistido es DOOR_W en (-6,-2), no DOOR_N.
- El adaptador recibe máscara de huella para aislar las aperturas durante flood fill. El contorno exterior se emite una sola vez; una partición interior añade una arista por tile de muro.
- Se añadió selección explícita de cara a puertas/ventanas, semilla opcional a `InteriorGenerator`, y bit DOOR_OPEN con `set_edge` para revisar apertura/cierre desde la grilla.
- KEY_0 entrega el evento al viewport antes de recargar la escena, evitando el acceso nulo que aparecía en la prueba anterior.

## Evidencia reproducible

- `phaseK1_3a_ter_final.txt`: 50 aprobadas, 0 fallidas. Casa, bar, tejado 8×7 y tres interiores de seeds 104729/13007/65537 pasan el oráculo. Las tres seeds colocan el hueco en coordenadas distintas. Mutaciones de aristas faltantes, puerta, estanqueidad y bloqueo direccional son detectadas. Ventana bloquea movimiento sin cortina; la cortina activa colisión de visión, sin cambiar movimiento.
- `keys_test.txt`: 17 aprobadas, 0 fallidas. Comprueba carga, jugador, cámara, tiles de suelo, KEY_1 y un único reinicio KEY_0, estado macro persistente y escena funcional después del reinicio.
- `verify.txt`: 22 runners más el menú a 300 fotogramas, todos pasan.
- `render_capture_console.txt`: ejecución del renderizador GUI, 120 fotogramas, guardó `work/capture_k13a.png`. Imagen inspeccionada fuera del repo; mundo/HUD visibles y captura no negra.
- StartupProfiler en `keys_test.txt`: TestWorld listo a 0.87 s con caché; después de limpiar `user://cache`, el reload tarda 8.82 s total y 7.77 s en tileset. Este camino frío supera el objetivo de 5 s; sigue como deuda, aunque el camino con caché está bajo el presupuesto.

## Estado y límites

K1.3a-ter aceptado para iniciar K1.3b. No demuestra conexión de muros finos al render, sorting de profundidad, ni migración de colisión/pathfinding: permanecen para K1.3b/c. La captura muestra juntas tenues en el suelo, diagnóstico pendiente. No se afirma que la escena menú→partida se haya automatizado; el smoke ejecutó menú y T0 cargó main directamente.

Los assets PNG recuperados coinciden por hash y tamaño con los objetos LFS declarados, pero el filtro LFS falla al iniciar en este sandbox Windows y `git status` los muestra modificados. Se excluyeron del stage. Push previo falló por Git Credential Manager y acceso API 403; no se cambiaron credenciales.
