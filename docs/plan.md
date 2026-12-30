# Estado y próxima iteración

Godot abre con el prólogo humano. Al terminar o saltarlo aparece la portada del mayor descubrimiento guardado. La portada espera sin reproducir relatos automáticamente. Elian narra el prólogo en primera persona. El doble latido del logo enlaza la despedida de Elian con el despertar Genezi. El prólogo humano consta de seis tomas con paralaje leve y animación ambiental en pixel art por capas con una paleta de carbón, acero, marfil y cobre. La luz del botón señala la última decisión de Elian. La primera entrada en la colonia presenta el relato Genezi. Completarlo o saltarlo guarda intro_genezi antes de Despertar. En las siguientes entradas Start abre la colonia directamente. La escena emite `project_started` después de la activación. Despertar desde la portada Genezi normal abre la colonia. Falta continuar la campaña después del primer recuerdo y registrar los dos encuentros mediante Discoveries. Las previsualizaciones no guardan cambios.

Hay un laboratorio local de reglas con gráficos esquemáticos y controles para avanzar por ciclos. La guerra, el descubrimiento de los escritos y la salida a través de las pantallas están condensados. El arte final, las escenas cinematográficas, la música, el guardado y el progreso sin conexión quedan pendientes.

El laboratorio incluye pulsos digitales en el logotipo, los nacimientos, las fusiones y la marcha. El epílogo usa un efecto de latido humano generado con Sound.

Las portadas comparten la marca de cobre. El [prólogo humano](Inmanent.mp4) tiene una pista ambiental de 39 segundos generada con Sound, con ajuste de intensidad y fundido al acercarse al botón. En reproducción automática la pista continúa a través de los seis planos. Saltar la apertura detiene la música y da paso al doble pulso del logo. Genezi ya tiene dos arreglos instrumentales de 40 segundos generados con Sound. El primer recuerdo da paso a la batería mediante un fundido de 3,5 segundos. Quedan pendientes los arreglos de los otros mundos y la mezcla durante el zoom.

## Próxima prueba musical en Godot

Pendiente de producción. Preparar una frase de ocho compases en los tres estilos. Salir de Genezi durante una nota larga, invertir el zoom a mitad de camino y después llegar a la nave cruzando el final del bucle. La frase debe continuar sin reinicios, golpes duplicados ni cortes. Al volver, el contador de la colonia debe seguir donde estaba.

## Primer enlace jugable en Godot

[La cantera en reparación](colonia.png) muestra el primer corte. La composición usa la regla 60/30/10 como guía visual. Predomina el carbón, el acero frío dibuja la red y el cobre destaca la interrupción y la acción. La rotura de las pistas y el texto repiten la alerta. Las siluetas representan hasta ocho individuos por clase. Los contadores muestran todos los disponibles.

Resultados observados en Godot 4.7.2 al ejecutar [test.tscn](../game/colony/test.tscn) en depuración. Añadir `-- --capture` con ventana para regenerar la captura.

| Escenario | Acciones | Resultado observado |
| --- | --- | --- |
| Manual | Avanzar a C4, reparar, intentar fusionar y volver a fusionar al terminar en C10 | 76 D al corte. Quedan tres G1 libres y la fusión se bloquea. 142 D en C10. Primera lectura en C20 con 362 D |
| Automático | Fijar reserva 0 antes del corte y repetir sin ordenar la reparación | Mismos saldos y lectura que en manual |
| Fusión temprana | Fusionar en C0. En C4 fijar reserva 1, crear dos G0 y fusionarlos. Ordenar reparación manual | La reserva impide la asignación automática. La orden manual permite llegar a C10 con 170 D, un G1, un G2 y el recuerdo |
| Suspensión | Entrar en la colonia desde la portada. Perder el foco en C3,5 durante cinco segundos simulados y salir a portada en C5 | Se conserva el medio ciclo. Al volver siguen pendientes seis ciclos de reparación iniciada en C5. Las previsualizaciones quedan fuera de la partida |
| Guía y música | En C5 pulsar 4, volver desde portada, pulsar 1, 1, 2 y 3. Esperar hasta C20 y pulsar M | Las sugerencias coinciden con los botones. La reparación termina en C11 y el recuerdo activa el cambio de arreglo en C20. La colonia continúa hasta C21 con la música silenciada |

Se grabó una prueba de nueve segundos en Godot desde el segundo 36 del tema. Al activar la batería antes del final del bucle se oyó el cambio sin corte perceptible. La próxima escucha debe valorar la fatiga tras varias repeticiones.

## Escenarios reproducibles del laboratorio web

Estos son resultados esperados para revisión manual. Reiniciar restaura el escenario seleccionado.

| Escenario | Acciones | Resultado esperado |
| --- | --- | --- |
| Origen | Activar sonido, entrar en la colonia, crear G0 y fusionar | El ritmo del logo vuelve al nacer y dos voces se sincronizan al fusionar |
| Origen | Ejecutar, elegir reloj, entrar y pausar. Avanzar 2 ciclos y fusionar 2 G0 | 10 D, 2 G0, 1 G1 y 6 D por ciclo contando el núcleo |
| Frontera | Enviar G0 con radio 3 y avanzar 8 ciclos | En C30 muere en el regreso. Quedan 3 G0 y el fragmento sigue fuera |
| Frontera | Ampliar radio una vez, enviar G0 y avanzar 12 ciclos | En C34 regresa con el fragmento y vuelven a estar disponibles 4 G0 |
| Frontera | Sin enviar, avanzar 2 ciclos, subir al laboratorio y volver | El aviso sigue en C24 con 12 ciclos de margen. La pausa manual continúa |
| Frontera | Avanzar 14 ciclos sin gastar | 36 D iniciales más 84 D de producción dejan 60 D tras la descarga |
| Convergencia | Fusionar 256 G7 y cruzar | Parten cuatro G7 y un G8 coronado. Se ocultan los paneles y la marcha avanza sola |
| Convergencia | Observar las caídas durante varias partidas | Cada caída va precedida por el deterioro visible del jinete. El orden y la cantidad pueden variar |
| Convergencia | Liberar el pulso de reserva al ver un jinete inclinado | Un halo cubre a los vivos y el botón desaparece. La protección dura hasta dos tramos |
| Convergencia | Llegar con al menos una montura y detonar | Se corta el coro. Tras 2,2 segundos de silencio suena un corazón si el audio está activo. Si todos caen antes, se puede reiniciar |

## Siguiente decisión

La fusión temprana sigue siendo ventajosa. Los 20 D para reponer un G1 se consiguen antes del corte. La comparación anterior prueba la automatización, sin demostrar que esperar a C10 sea la mejor estrategia manual. Próxima prueba propuesta por diseño, comparar una interrupción con menos aviso y una incubación que ocupe varios ciclos. Medir cuándo compensa conservar un G1 sin imponer la decisión.

La reserva automática ya funciona en la colonia. Queda vincularla a Oru cuando ocurra el encuentro. Después, dar a cada rama una consecuencia visible en la nave para que Ivo identifique a una persona y preparar el cambio de escala continuo con la colonia suspendida en el monitor.
