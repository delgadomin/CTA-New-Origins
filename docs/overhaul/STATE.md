# Estado del overhaul visual (CTA: New Origins)

## Tarea actual
T0 de cola: revisar la entrega disponible de K1.3a-ter. La copia local indicada por el usuario no existe en este equipo; se clonó `main` en `C:\Users\PC\Documents\Codex\CTA-New-Origins`. El checkout remoto es `5dfea79` (`Update STATE.md`). La rama está limpia respecto al contenido de Git; los cambios descritos como pendientes no están en este remoto. No asumirlos ni validarlos por sus informes previos.

## Trabajo y evidencia de esta ejecución
- Confirmados `git log --oneline -10`, cabecera `5dfea79`, contenido de `EdgeGrid`, `LegacyWallAdapter`, `T0_keys_test.gd`, `phaseK1_3a_tests.gd` y `tools/verify.ps1`.
- No existen en la entrega `reports/LATEST.md`, `reports/K1.3a-ter/` ni `src/tests/phaseK1_3a_ter_tests.gd`/runner/`.uid`.
- El T0 test versionado aún simula KEY_1, KEY_2, KEY_3, KEY_4 y KEY_0; no verifica cámara, celdas del suelo ni captura no negra.
- El test K1.3a versionado solo prueba carga del adaptador, llamada nula y carga del overlay; no contiene oráculo de huellas, estanqueidad, simetría ni mutaciones.
- `LegacyWallAdapter.convert_doors_and_windows` infiere celda y arista por offset del centro, pero aquí no hay datos de auditoría que resuelvan la puerta del bar ni conteos del oráculo.
- `FloorLevel.FLOOR_HEIGHT_PX` sigue en 64 frente a `IsoConfig.LEVEL_HEIGHT_PX` en 192.
- El binario `C:\Godot\Godot_v4.7.2-stable_win64_console.exe` no está instalado. `tools/verify.ps1`, pruebas, smoke test, render, captura y tiempos no se ejecutaron. K1.3a-ter queda no verificado; K1.3b no iniciado.
- La recuperación inicial del checkout encontró el filtro LFS bloqueado al lanzar un proceso auxiliar. Los archivos de texto se pudieron inspeccionar; la causa y estado de cada asset binario quedan no verificados.

## Decisiones
- No reconstruir de memoria los cambios locales ausentes ni presentar informes previos como evidencia.
- Mantener la cola en T0 hasta disponer de una copia con esos cambios y del ejecutable Godot, o autorizar una instalación.
- La calidad visual seguirá siendo prioridad; sandbox criminal urbano contemporáneo de Cáceres, sin supervivencia/apocalipsis como eje.

## Problemas conocidos
- K1.3a-ter y T0 quedan pendientes de auditoría real.
- Suelo, muros, escena conectada, caché y arranque requieren comprobación con el motor.
- Acceso a LFS puede fallar en este entorno por el filtro de Git.

## Números medidos
- Ninguna medición de rendimiento ni prueba de ejecución en esta sesión; valores anteriores siguen sin verificar.

## Puertas pendientes
- V1–V6: no alcanzadas. No pedir validación visual hasta completar implementación y captura verificable.

## Sincronización
El commit documental `ad4d432` existe solo en el checkout local. El remoto observado continúa en `5dfea79`. El push falló al iniciar Git Credential Manager; el conector de GitHub respondió 403 al crear un blob. No cambiar credenciales; queda pendiente acceso de escritura para sincronizar.
