# Elian Vey en 3D

[Abrir en Blender](Elian-Vey.blend) · [Modelo GLB](../../game/human/elian.glb) · [Giro de 360°](Elian-giro.mp4) · [En el puente](Elian-puente.mp4)

![Elian Vey de tres cuartos, cuerpo y rostro](Elian-vista.png)

## Comparar con las láminas oficiales

Las [láminas 01, 02 y 05](../referencias/elian/README.md) fijan el contrapicado, los planos del rostro y la silueta del traje. En los ángulos intermedios se han interpretado el volumen del pelo y la continuidad de los pliegues. Las luces y las sombras principales se dibujan en las caras de la malla. El sombreado del puente añade reflejos sobre esa base.

![Frente, tres cuartos y perfil del modelo 3D](Elian-rostro.png)

![Cuerpo de frente, de perfil y de espaldas](Elian-cuerpo.png)

## Revisar el modelo en Blender

Abre [Elian-Vey.blend](Elian-Vey.blend) y pulsa **Espacio**. El giro dura diez segundos. Los marcadores de la línea de tiempo señalan el frente en el fotograma 1, tres cuartos en el 31, perfil derecho en el 61, espalda en el 121 y perfil izquierdo en el 181.

El archivo contiene la textura y las cámaras **Cuerpo** y **Retrato**. Para editar, selecciona la pieza en el listado de objetos. El pelo y los iris dependen de la cabeza. La cabeza y los brazos siguen el torso. El giro se controla desde **Giro · 360°**.

La [escafandra](Elian-escafandra.png) es un estudio basado en la lámina 04. Para probarla, activa la colección **02 · Escafandra** tanto en la vista como en el render y pulsa **F12** para ver el cristal. El GLB jugable lleva el cuello abierto.

## Regenerar los archivos

Desde la raíz del proyecto, con Python 3, NumPy, Pillow y Blender 5.1, ejecuta los comandos en este orden. El primero reemplaza el GLB y el segundo reemplaza el archivo de Blender. Guarda las ediciones manuales con otro nombre si quieres conservarlas.

```sh
python3 tools/elian.py
blender -b --factory-startup --python tools/elian_blender.py
```

El GLB incluye la pose de reposo y diez mallas con sus pivotes. Godot articula esas piezas en [elian.gd](../../game/human/elian.gd) y lee la paleta y las tramas desde el material importado. El segundo canal UV identifica los acabados, los iris y las puntas del cabello. La marcha y la [estela violeta](Elian-estela.png) se ejecutan en el juego.
