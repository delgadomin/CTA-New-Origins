# Estado del overhaul visual (CTA: New Origins)

## Tarea actual
K1.3b implementado; puerta visual V1 pendiente de validación del usuario. Checkout activo: `C:\Users\PC\Documents\Codex\CTA-New-Origins`, rama `main`. Godot 4.7.2 estable está en `work/godot`; `APPDATA` se redirige a `src/.godot/appdata`. Lee también `AGENTS.md`, `LESSONS.md` y `reports/LATEST.md`.

## Tareas hechas y evidencia
- T0/K1.3a-ter: adaptador legacy, metadatos de cara en aperturas, puerta este del bar, `DOOR_OPEN`, reinicio KEY_0 y test de teclas. Casa: 6×5, N=10/W=10. Bar: 6×6, N=12/W=11. Tejado de prueba 8×7: N=16/W=14. InteriorGenerator: tres semillas, 32 tiles de pared y oráculo coincidente. K1.3a-ter 50/0; T0 17/0. Evidencias en `reports/T0/`.
- K1.3b: fábrica procedural de muros, renderer desde EdgeGrid, modo aristas/legacy con tecla 7, altura de planta 192 px, prueba de ordenación N/S/E/O. Test específico 24/0; `tools/verify.ps1`: 23 runners y smoke de menú de 300 fotogramas aprobados. T0 de teclado 17/0. Informe: `reports/K1.3b/REPORT.md`.
- Captura GUI real no headless: cuatro posiciones, `work/capture_sort_v1_0.png` a `_3.png`, fuera del repo. Se ven paredes y aberturas; las capturas no están negras ni reportan error de script. La oclusión del jugador queda pendiente de visto bueno visual.
- Tiempos T0 en `reports/K1.3b_startup_keys.txt`: TestWorld listo en 0,94 s con caché; 8,93 s tras KEY_0 limpiar caché. Crear el tileset consumió 7,78 s; cada una de las cinco texturas de pared, ~11 ms.
- Godot 4.7.2 y captura renderizada funcionan usando el ejecutable disponible fuera del repo. Los assets LFS aparecen modificados porque el filtro local falla; no stagearlos.

## Decisiones
- Mantener cubos legacy como modo de compatibilidad; `7` conmuta entre legacy y aristas. No eliminar legacy antes de la aprobación explícita en V2.
- Las piezas visuales son polígonos texturizados bajo `WallsN` y `WallsW`, nodos `Node2D` con Y-sort. La escena no usa TileMapLayers para estas piezas.
- Las aperturas se representan en aristas N/W vecinas conforme a la convención acordada. El flood fill usa máscara de huella.
- Godot usa almacenamiento local redirigido dentro de `src/.godot`.

## Problemas conocidos
- Arranque frío de TestWorld: 8,93 s, con 7,78 s en creación del tileset. Investigar optimización; el camino con caché medido fue 0,94 s.
- Juntas tenues entre losetas aún presentes y sin causa confirmada; faltan tiles de transición entre materiales.
- Oclusión/ordenación del jugador ante paredes pendiente de confirmación en V1.
- Colisión fina, pathfinding, visión e interacción quedan para K1.3c.
- Filtro `git-lfs` no puede iniciar su proceso auxiliar en este entorno. Cinco PNG restaurados localmente no deben entrar en commits.
- Publicación: Git Credential Manager falló desde la consola, pero GitHub Desktop publicó los cuatro commits en el fork `delgadomin/CTA-New-Origins`. Confirmado: `HEAD` y `origin/main` coinciden en `1474268`. El remoto original se conserva como `upstream`.

## Puertas pendientes
- V1: instrucciones y 4 preguntas sí/no en `reports/LATEST.md`; esperar respuesta del usuario.
- V2: K1.3c colisión/pathfinding/FOV/interacción.
- V3–V6: K1.4–K1.8.
- K1.3e espera aprobación explícita para borrar el legacy en V2.
- Informe global/K1.9 después de V6. La capa de jugabilidad criminal urbana queda pendiente de aprobación tras ese informe.
