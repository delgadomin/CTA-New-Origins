# Último informe

## T0 — Revisión de K1.3a-ter (2026-12-01)

**Veredicto: no verificado; bloqueado por entorno y procedencia.** La copia local indicada (`C:\Users\cerbe\.gemini\antigravity\scratch\CTA-New-Origins`) no existe aquí. El `main` remoto disponible termina en `5dfea79`; `git status` no muestra cambios de trabajo versionables. Los artefactos K1.3a-ter descritos como pendientes no están en esa revisión. La lectura directa de tests y adaptador confirma que esta revisión no contiene la cobertura solicitada.

**Hallazgos comprobables:** el test K1.3a solo prueba cargas y nulos; el test T0 todavía envía teclas 1, 2, 3, 4 y 0 y no comprueba las condiciones visuales descritas; `FloorLevel.FLOOR_HEIGHT_PX=64` y `IsoConfig.LEVEL_HEIGHT_PX=192`. No se puede resolver el tamaño de la casa, W=20, geometría de puerta/ventana, pruebas de mutación ni tiempos sin los artefactos locales y el motor.

**Ejecución:** no se ejecutaron tests ni smoke test. No se encontró `C:\Godot\Godot_v4.7.2-stable_win64_console.exe`; por ello no se midieron arranque, caché, render ni captura. Todos los números de informes anteriores siguen no verificados en esta ejecución. K1.3b no comenzó.

**Siguiente paso requerido:** aportar la copia que contiene los cambios sin commit, o hacer disponible/instalar Godot 4.7.2 en la ruta indicada. Al reanudar, comenzar de nuevo por el oráculo independiente K1.3a-ter y la prueba T0; no saltar a V1 con estos resultados.

## Qué debes comprobar tú

Aún no aplica: no se alcanzó ninguna puerta visual.

## Sincronización pendiente
- El commit documental local `ad4d432` sigue sin llegar a `origin/main`, cuyo último SHA observado es `5dfea79`. En esta reanudación, `git push` no pudo iniciar Git Credential Manager y la API GitHub respondió 403 «Resource not accessible by integration» al crear un blob. No se modificaron credenciales; no reintentar por otra vía sin acceso de escritura.
- Godot sigue ausente y la copia local original sigue sin estar disponible. No se ejecutaron pruebas ni se inició K1.3b.
