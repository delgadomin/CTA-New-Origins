# Instrucciones del proyecto CTA: New Origins

## Concepto y límites
- Sandbox criminal urbano contemporáneo ambientado en Cáceres. Simulación profunda en 2D isométrico; sociedad activa, sin apocalipsis ni zombis. La supervivencia es una capa secundaria, no el eje.
- Prioridad actual: calidad visual y conexión comprobable de sistemas al juego. La capa de ciudad viva, delitos, economía, vehículos y encargos queda para después del informe global y aprobación del usuario.
- Arte y código originales. No copiar ni trazar recursos, nombres, interfaces, relatos o código de otros juegos. No usar marcas, negocios, cuerpos policiales ni personas reales como contenido. Contenido adulto sin instrucciones delictivas utilizables.
- Código MIT; assets originales CC BY 4.0 o CC0. Registrar recursos nuevos en `ASSETS_MANIFEST.csv` con autor, URL, licencia y fecha. No inventar identificadores ni URLs.
- Datos OSM requieren atribución visible y los extraídos quedan fuera de Git. Catastro: solo INSPIRE público y con atribución exigida. No incluir secretos ni cachés.

## Diseño visual
- Proyección 2:1, suelo 128×64 px; cámara 30°/45°; valores centralizados en `IsoConfig`; altura de planta objetivo 192 px.
- Muros finos sobre aristas; las aristas S/E se almacenan como N/W de la celda vecina. Un tabique lleva una arista; contorno exterior sin duplicados. Plantas/capas con ordenación estable; tejados y cutaway deben ser comprobables en juego.
- Arte desaturado urbano, sin contorno negro ni rejilla. Fábricas procedurales usan caché cuya clave incluye todo parámetro visual y registran tiempos en `StartupProfiler`.
- Diseñar para muchos NPC/vehículos: pools, LOD y chunks.

## Trabajo y evidencia
- Antes de cada tarea, leer `docs/overhaul/STATE.md`, `docs/overhaul/LESSONS.md` y `reports/LATEST.md`; comprobar `git status` y `git log`.
- Plan breve con aceptación medible; cambios pequeños y un commit por subtarea, mensaje en español: `<id>: <qué>`.
- Ejecutar `tools/verify.ps1` y comprobaciones específicas cuando el motor esté disponible. La escena principal, no solo tests, debe mostrar el sistema. Las afirmaciones llevan evidencia generada en esta ejecución; lo no comprobado se etiqueta «no verificado».
- Antes de cada commit, confirmar que arranca. Si falla, revertir ese commit. Hacer revisión adversaria de conteos, cachés, regresiones y conexión efectiva.
- Actualizar `STATE.md`, informe de tarea y `reports/LATEST.md`; push y comprobar que llegó cuando sea posible. No subir datos OSM/Catastro extraídos.
- Riesgos de muros, profundidad y colisión se implementan por subpasos con interruptor entre sistema nuevo y legacy. No borrar el legacy K1.3d sin aprobación explícita.
- No inventar volcados o tablas: generarlos por código y comprobar que coinciden con HUD/tests. Tests deben demostrar fallo ante mutación relevante.
- Teclas de depuración no recargan la escena ni dejan pantalla negra. Efectos del suelo se calculan en espacio mundo. Incluir todos los parámetros de píxeles en claves de caché.

## Puertas y parada
- Cola visual: K1.3a-ter (auditoría) → K1.3b (PUERTA V1) → K1.3c (V2) → K1.3e → K1.4 (V3) → K1.5 (V4) → K1.6 (V5) → K1.7 → K1.8 (V6) → K1.9 → informe global.
- En cada puerta visual, dejar en `reports/LATEST.md` 3–5 preguntas sí/no e instrucciones exactas para que el usuario valide; detenerse y esperar su respuesta.
- Detenerse también tras tres intentos fallidos en una tarea, tests rojos irremediables, imposibilidad de arrancar/revertir, regresión de rendimiento fuera de presupuesto, decisión irreversible, o acción del usuario necesaria (instalar software, descargar assets, credenciales).
- Presupuestos: menú <2 s; menú→jugable <5 s con caché; primer arranque sin congelar; 60 FPS en vista habitual.

## Memoria detallada
- Estado y números: `docs/overhaul/STATE.md`.
- Lecciones: `docs/overhaul/LESSONS.md`.
- Último veredicto/instrucciones de continuación: `reports/LATEST.md`.
