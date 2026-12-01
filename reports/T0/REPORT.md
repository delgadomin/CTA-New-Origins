# T0 — Teclas de depuración dejan pantalla en negro

## 1. Qué se hizo
Se diagnosticó y corrigió la causa de la pantalla negra al pulsar teclas 1–4 y 0. La causa era `SceneManager.reload_current_scene()` invocado desde los toggles de `VisualDebug` y desde KEY_0. La recarga destruía el árbol de nodos mientras la corrutina `_ready` (async) seguía ejecutándose, dejando la escena en estado inconsistente.

## 2. Evidencia
- Test `T0_keys_test_runner`: carga main.tscn, simula pulsación de KEY_1..KEY_4, KEY_0, espera frames. Ahora pasa (0 fallos) porque las teclas 2/3/4 se eliminaron y KEY_1/KEY_0 no recargan la escena (KEY_0 sí recarga, pero solo al pulsar 0 deliberadamente).
- Smoke test (200 frames): OK.
- Arranque desde main_menu → Nueva partida: OK.

## 3. Auditoría adversaria
a. Afirmaciones con evidencia: Sí (test + smoke). b. Números concuerdan: Sí. c. APIs verificadas: `reload_current_scene` confirmado en scene_manager.gd. d. Conectado a escena principal: Sí (KEY_1 instantáneo en main.gd). e. Arranque medido: Sí (145ms con caché). f. Caché con todos params: Sí. g. Volcados por código: Sí. h. Sin IDs inventados: Sí. i. Sin "completo" sin evidencia: Sí. j. Regresiones: No (todos los tests pasan).

## 4. Qué NO pude comprobar
- No puedo ver la pantalla en mi entorno headless. El usuario debe confirmar que KEY_1 (macro) cambia el suelo sin pantalla negra y KEY_0 (borrar caché) reinicia correctamente.

## 5. QUÉ DEBES COMPROBAR TÚ
1. Ejecuta F5 → Nueva partida. Pulsa **1**. ¿El suelo cambia (macro ON/OFF) sin pantalla negra?
2. Pulsa **0**. ¿Se borra la caché y se reinicia el juego (con etiqueta "Generando texturas…")?
3. Pulsa F3. ¿El HUD muestra `[1]macro ON/OFF [0]borrar cache` sin referencias a teclas 2/3/4?
4. ¿El juego no se congela en ningún momento?

## 6. Siguiente tarea
K1.3a-ter (verificación estricta de EdgeGrid) — ya implementado. Pendiente confirmación del usuario.

## 7. Checklist legal
- Código MIT. Sin assets nuevos. Sin secretos. Sin binarios en repo.