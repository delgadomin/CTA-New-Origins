# Última actualización: K1.4-V3-R5 — tejado, z de muros y recorte por edificio

V3 no estaba aprobada. Al revisar las capturas se encontraron tres causas, no solo el fundido: el tejado se dibujaba en el plano del suelo de su planta; las piezas de muro duplicaban su `z_index` (`20×planta`) y tapaban el tejado; y la visibilidad de plantas/tejados se decidía globalmente por índice de planta. Además el mundo arrancaba en legacy (muros de 128 px) con altura de planta 192 px.

R5 sube el tejado 192 px, lo coloca entre los muros de su planta y los de la siguiente, separa la visibilidad del tinte de planta, oculta plantas superiores solo dentro del edificio ocupado usando su huella, conserva las casas vecinas y arranca en modo aristas. La tecla 7 sigue disponible como comparación legacy.

Resultados de esta ejecución: `phaseK1_4` **46/0**, `phaseK1_3b` **25/0**, `phaseK1_3a-ter` **53/0** y `tools/verify.ps1` **26 runners + smoke, VERIFY: ALL PASS**. Informe: `reports/K1.4-V3-R5/REPORT.md`. Capturas inspeccionadas fuera de Git: `C:\Users\cerbe\AppData\Local\Temp\opencode\r5_outside.png`, `r5_inside_ground.png`, `r5_upstairs.png`, `r5_inside_bar.png` y `r5_legacy.png`.

## QUÉ DEBES COMPROBAR TÚ

En GitHub Desktop, rama `main`, pulsa **Pull origin**. Abre el proyecto en Godot 4.7.2, pulsa **F5** y elige **Nueva partida**. No toques la tecla **7** para esta validación: el modo legacy es solo comparación y se ve más bajo.

1. **¿Sí/No?** Sin tocar 7, ¿la casa del tejado rojo se ve de dos plantas y el tejado apoya en la coronación de los muros, sin flotar ni tapar la planta baja?
2. **¿Sí/No?** Al entrar por la puerta sur en planta baja, ¿desaparece el tejado de la casa y se oculta la planta superior, dejando ver la habitación y la escalera?
3. **¿Sí/No?** Al subir por las escaleras, ¿se ve la planta superior y el tejado de la casa sigue oculto, mientras el tejado del bar sigue visible?
4. **¿Sí/No?** Al entrar en el bar, ¿solo se desvanece el tejado del bar y la casa vecina conserva su planta superior y su tejado?
5. **¿Sí/No?** La tecla **7** alterna aristas/legacy sin pantalla negra ni perder la cámara, y al volver a aristas el tejado recupera su altura. (En legacy se ve más bajo a propósito.)

Responde `OK V3` solo si las cinco son sí. Si falla alguna, indica el número y qué viste. No continúo con K1.5 antes de `OK V3`.

## Notas

- El interior se ve oscuro fuera del círculo de la linterna porque la iluminación de interiores es K1.5; no es un fallo de esta puerta.
- El fundido del tejado se mantiene: entrar en el bar funde solo el tejado del bar; entrar en la casa funde solo el de la casa.
- Las capturas de esta ejecución están en la carpeta temporal indicada; no se suben al repositorio.
