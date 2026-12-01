# Estado del overhaul visual (CTA: New Origins)

## Tarea actual
K1.3b, preparando la puerta visual V1. Checkout activo: `C:\Users\PC\Documents\Codex\CTA-New-Origins`, rama `main`. Godot 4.7.2 estable está en `work/godot`; por política del entorno, `APPDATA` se redirige a `src/.godot/appdata`. Lee también `AGENTS.md`, `LESSONS.md` y `reports/LATEST.md`.

## Tareas hechas y evidencia
- T0/K1.3a-ter: corregido adaptador legacy, metadatos de cara en aperturas, puerta este del bar, `DOOR_OPEN`, reinicio KEY_0 y test de teclas. Casa: 6×5, N=10/W=10. Bar: 6×6, N=12/W=11. Tejado de prueba 8×7: N=16/W=14. InteriorGenerator: tres semillas, 32 tiles de pared y oráculo coincidente. K1.3a-ter 50/0; T0 17/0; `tools/verify.ps1` 22 runners más smoke de 300 fotogramas: todo pasa en esta ejecución. Ver `reports/T0/` y `reports/LATEST.md`.
- Render GUI no headless: captura `work/capture_k13a.png`, no negra, inspeccionada. Se aprecian líneas de junta del suelo; aún no diagnosticadas.
- T0 mide TestWorld listo en 0.87 s con caché; tras KEY_0 limpiar cache, 8.82 s, con generación de tileset de 7.77 s. El arranque frío supera el objetivo de 5 s; reducir antes de aceptación visual. Evidencia: `reports/T0/keys_test.txt`.
- Godot 4.7.2 y captura renderizada funcionan usando el ejecutable descargado/disponible fuera del repo. Los assets LFS son correctos por hash y tamaño, pero status los reporta modificados porque el filtro LFS falla al iniciar; no stagearlos.

## Decisiones
- Mantener cubos legacy como modo de compatibilidad durante K1.3b/c; no eliminarlos sin aprobación explícita en V2.
- Máscara de huella de tejado/planta para que el flood fill no convierta aperturas en exterior. E/S del edificio se representa en las aristas N/W vecinas según la convención acordada.
- El test de estanqueidad comprueba la barrera antes de decidir si el vecino cae fuera del rectángulo. Semillas del generador son explícitas solo en pruebas; la escena de juego mantiene la semilla derivada.
- Godot usa almacenamiento local redirigido dentro de `src/.godot`; evitar escrituras en AppData inaccesible.

## Problemas conocidos
- Arranque frío de TestWorld: 8.82 s; objetivo jugable con caché <5 s. Perfil atribuye 7.77 s al atlas/tileset tras borrar cache.
- Juntas punteadas entre losetas aún presentes y sin causa confirmada.
- Bordes dentados entre materiales; faltan tiles de transición.
- `FloorLevel.FLOOR_HEIGHT_PX` sigue en 64 y `IsoConfig.LEVEL_HEIGHT_PX` en 192; K1.3b debe unificar con cautela.
- Muros siguen siendo cubos legacy en render/collider; EdgeGrid solo es adaptador/debug. Pared fina aún no conectada.
- Herramientas LFS no pueden iniciar filter-process en este sandbox Windows; cinco PNG recuperados localmente no deben entrar en commits.
- Los commits locales `ad4d432` y `2de1ca8` y los siguientes no están sincronizados a remoto. Push previo falló por Git Credential Manager y API GitHub 403; no alterar credenciales.

## Puertas pendientes
- V1: K1.3b (piezas de pared finas, alturas y sort test) antes de pedir revisión del usuario.
- V2: K1.3c colisión/pathfinding/FOV/interacción.
- V3–V6: K1.4–K1.8.
- K1.3e debe esperar aprobación explícita de borrado legacy en V2.
- Informe global/K1.9 después de V6. La capa de jugabilidad criminal urbana queda pendiente de aprobación tras ese informe.
