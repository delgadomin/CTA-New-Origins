# K1.3e — Generación directa y streaming de aristas

## Resultado

InteriorGenerator y los chunks pueden alimentar EdgeGrid directamente. El adaptador de tiles legacy se conserva como fuente reemplazable de compatibilidad. ChunkStreamer registra cada chunk bajo una fuente propia de EdgeGrid, extiende los límites del pathfinder y retira su fuente al descargarlo; no borra contribuciones manuales u otras fuentes. Las caras que tocan el rectángulo protegido no se importan.

## Evidencia de esta ejecución

- Test de integración K1.3e: **14 aprobadas, 0 fallidas**. Confirma chunk cargado, caras N/W, bloqueo de paso, renderer, collider, límites AStar2D, enlace bloqueado, descarga y conservación/eliminación de arista superpuesta. Registro: `evidence/k13e_test.txt`.
- K1.3a-ter: **53 aprobadas, 0 fallidas**. Los tres interiores con semillas distintas coinciden con el oráculo, y las mutaciones relevantes fallan como se espera. Registro: `evidence/oracle_test.txt`.
- `tools/verify.ps1`: **25 runners headless y smoke del menú de 300 fotogramas aprobados**, `VERIFY: ALL PASS`. Registro: `evidence/verify.txt`.
- Escaneo headless del proyecto en editor completado; no aparecen errores ni advertencias de script en su salida: `evidence/editor_scan.txt`.
- El test de Python para rectángulo, coordenadas negativas y demo está escrito en `tools/pipeline/test_generate_chunks.py`, pero **no verificado**: Windows bloqueó el inicio de `python.exe` desde `WindowsApps`.
- El pipeline OSM real no se ejecutó: los datos extraídos no están en el repositorio y deben permanecer fuera de Git.

## Límites

- El contenido OSM generado aún requiere una validación con datos locales reales; no se subieron datos brutos ni generados.
- La medición de arranque en máquina del usuario y los 60 FPS sostenidos no forman parte de esta evidencia; no verificados.
- Se conserva la representación legacy y el interruptor de aristas.
- Los cinco PNG que reporta Git LFS y `reports/K1.3b_test_first.txt` no son parte de esta tarea y no se incluyen.
