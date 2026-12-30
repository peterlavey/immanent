# Estado y próxima iteración

Godot abre con el prólogo humano. Al terminar o saltarlo aparece la portada del mayor descubrimiento guardado. La portada espera sin reproducir relatos automáticamente. Elian narra el prólogo en primera persona. El doble latido del logo enlaza la despedida de Elian con el despertar Genezi. El prólogo humano consta de seis tomas con paralaje leve y animación ambiental en pixel art por capas con una paleta de carbón, acero, marfil y cobre. La luz del botón señala la última decisión de Elian. La primera entrada en la colonia presenta el relato Genezi. Completarlo o saltarlo guarda intro_genezi antes de Despertar. En las siguientes entradas Start abre la colonia directamente. La escena emite `project_started` después de la activación. Despertar desde la portada Genezi normal abre la colonia. Falta continuar la campaña después del primer recuerdo y registrar los dos encuentros mediante Discoveries. Las previsualizaciones no guardan cambios.

Hay un laboratorio local de reglas con gráficos esquemáticos y controles para avanzar por ciclos. La guerra, el descubrimiento de los escritos y la salida a través de las pantallas están condensados. El arte final, las escenas cinematográficas, la música, el guardado y el progreso sin conexión quedan pendientes.

El laboratorio incluye pulsos digitales en el logotipo, los nacimientos, las fusiones y la marcha. El epílogo usa un efecto de latido humano generado con Sound.

Las portadas comparten la marca de cobre. El [prólogo humano](Inmanent.mp4) tiene una pista ambiental de 39 segundos generada con Sound, con ajuste de intensidad y fundido al acercarse al botón. En reproducción automática la pista continúa a través de los seis planos. Saltar la apertura detiene la música y da paso al doble pulso del logo. Genezi ya tiene dos arreglos instrumentales de 40 segundos generados con Sound. El primer recuerdo da paso a la batería mediante un fundido de 3,5 segundos. Quedan pendientes los arreglos de los otros mundos y la mezcla durante el zoom.

## Próxima prueba musical en Godot

Pendiente de producción. Preparar una frase de ocho compases en los tres estilos. Salir de Genezi durante una nota larga, invertir el zoom a mitad de camino y después llegar a la nave cruzando el final del bucle. La frase debe continuar sin reinicios, golpes duplicados ni cortes. Al volver, el contador de la colonia debe seguir donde estaba.

## Pausa y red Genezi

La [colonia](crt.png) usa una pantalla CRT con trama de píxeles. La curvatura quedó en un tercio de la original en ambos ejes sin cambiar las líneas de barrido. En Godot 4.7.2, ejecutar game/colony/test.tscn con ventana y `-- --crt` reproduce las capturas a 1280 × 720. En C32 se desactivó el CRT desde la pausa, se reanudó y se volvió a pausar. El filtro siguió desactivado al volver de portada. Al reactivarlo, la colonia seguía en pausa en C32 con 12 pasos de obra pendientes. Queda valorar la legibilidad de la trama en ventanas pequeñas.

[Inicio con Bito](dia.png), [red de módulos](construccion.png) y [pausa](crt-pausa.png). Probado en Godot 4.7.2. Abrir y cerrar la pausa en el objetivo conservó la mañana. En C32 se pausó la instalación del compilador, se intentó crear un G0 y se simularon 30 segundos. El contador quedó en C32 y faltaban los mismos 12 pasos. Volver a portada y entrar conservó la instalación. M no cambió la música durante el juego. Elegir Silenciar música en pausa y continuar mantuvo el silencio. La señal llegó en C480.

Próxima prueba con jugadores. Comprobar si tras cinco viajes se distingue el ingreso del núcleo del abono de cada orbe y si se entiende por qué conviene conservar un recolector al fusionar.

## Días y bitácora en Godot

Propuesta narrativa implementada en Godot. Tras la pregunta sobre el límite de la luz, el G0, la cúpula y el orbe ámbar quedan a la vista. En el [monólogo de apertura](bito.mp4) Bito se presenta, se pregunta por la luz y decide minar los datos de cada orbe para buscar pistas. El texto aparece letra a letra en tres páginas. Bito escribe, levanta el lápiz al preguntar, rebota al entusiasmarse y baja la voz al recordar la llamada. El objetivo y el premio aparecen al final. Observar inicia el primer Hertz sin añadir una pantalla. La bitácora al cierre conserva el encuadre. El desglose de cifras y obras está en el registro de días.

Verificado en Godot 4.7.2 con test.tscn. Se probó la pausa a mitad de frase, el cambio de voz con V, la confirmación para completar una página y el avance entre páginas sin consumir ciclos. Para repetir la toma, ejecutar la escena con Movie Maker a 30 FPS y `-- --bito`. El vídeo dura 15,9 s con 477 fotogramas. Se comprobó la pista estéreo a 48 kHz y se midió un pico de −10,7 dBFS en la mezcla. Queda escuchar varias jornadas para ajustar el timbre y el nivel de la voz respecto a la música.

Al dejar trabajar al único G0 durante 120 pasos con semilla 42 desde antes de crear el orbe, se contaron 25 entregas. Bito tachó la palabra nada y dibujó el primer orbe. Al día siguiente señaló la luz violeta. En el recorrido con fusión en C24 recordó a los dos G0 de su dibujo. En el segundo cierre anotó la vuelta con el fragmento, en el tercero la señal distinguida por el archivo y en el cuarto respondió en voz baja a la llamada. El registro conservó las notas y cifras de los cuatro Hertz. Se revisaron con ventana la apertura, el aviso, el cierre y el registro.

Implementados el [objetivo de apertura](dia.png), el reloj y la [bitácora de Bito](bitacora.png) con un único botón para continuar. El [registro de días](registro.png) se consulta desde la pausa. Cada Hertz dura dos minutos. El reloj muestra minutos y segundos. Para obtener las capturas, ejecutar test.tscn con ventana y `-- --days`.

Verificado en Godot 4.7.2 con test.tscn. En el recorrido desde el inicio de la tabla inferior se confirmó cada mañana y cada cierre. A los 119,75 segundos simulados aún no había informes. En C120 el primer día terminó con cinco orbes, una fusión, compilador y +380 B. En C24 apareció el [aviso de objetivo completado](objetivo.png) y se abonaron 10 B. El cierre conservó el premio sin duplicarlo. En otra prueba, entregar tres orbes durante dos jornadas consecutivas otorgó 10 B en cada una, incluso al comprobar el objetivo varias veces. Se probaron esperas de 50 segundos simulados en ambas pantallas sin avance. El recuerdo entró en la cuarta bitácora en C480. Izquierda y derecha mantuvieron el cierre. Al abrir el registro en pausa se vieron los días 4, 3 y 2. Bajar dos veces detuvo el desplazamiento en el día 1 y subir devolvió el registro al inicio. Tras simular 50 segundos, volver a pausa y cerrar el menú, la bitácora seguía en C480. También se probó el registro vacío antes del primer día. En una prueba aparte, encargar el compilador en C119 dejó once ciclos pendientes al cierre y la obra terminó al día siguiente. La primera entrada conservó el resultado pendiente.

Próxima prueba de interfaz. Observar si se encuentra el registro desde la pausa y si tres informes visibles bastan para comparar jornadas.

Siguiente decisión de ritmo. Probar si cinco entregas dan tiempo suficiente para observar al G0 sin alargar la espera. El compilador se puede instalar el mismo día. Si sigue pendiente, Bito lo propone la mañana siguiente.

## Pendiente para la etapa Godhead

Al implementar las mejoras de software, ampliar el tiempo jugable por Hertz según la [regla de progresión](sistemas.md#mejoras-de-software-godhead--pendiente). El día inicial dura dos minutos. Elegir el primer gran hito que exija la ampliación y comparar la misma colonia antes y después de mejorar el software. Comprobar que el tiempo adicional permite hacer más tareas cotidianas y que el hito resulta imposible con días cortos, incluso acumulando recursos entre jornadas.

## Primer enlace jugable en Godot

[Fusiones de G1 y G2](fusion.gif). Al pulsar 2 o 3 los Genezi abren los ojos, intentan huir dos veces y estallan al chocar. El nuevo organismo sale del destello. La animación dura 1,8 segundos. La orden se aplica al instante y se puede encadenar con otra. Si el nuevo organismo se usa antes de terminar, se retira su animación.

Verificado en Godot 4.7.2. En la captura se ven dos G0 en la primera fusión y cuatro G1 en la segunda, preparada con cuatro libres. En test.tscn, al encadenar tres fusiones de G1 y confirmar G2 queda una sola animación con cuatro participantes. Desaparece al terminar y el recuerdo llega en el ciclo 120. Queda valorar si el susto se distingue igual de bien con varias fusiones simultáneas.

[Apertura de la colonia](colonia.png) y [vuelo, recogida y descarga de orbes](genezi-g0.gif). Los orbes llegan desde fuera de la cúpula. Las sombras, la estela y una ondulación al cruzar el límite muestran su altura y dirección. El G0 libre más cercano sale a buscarlos. Se mantienen los saltos, las colisiones y el regreso al borde. Los G0 solo se conectan durante la descarga.

[Árbol del compilador y elección de nodo](construccion.png), [obra](obra.png) y [baliza activa](baliza.png). El lateral izquierdo solo permite abrir la red. Los botones conservan los atajos del 1 al 4 sin mostrar sus números. La baliza funciona mientras esté instalada y carece de interruptor. La barra de Genezi mantiene sus tres posiciones y se puede usar con el plano abierto. Los nodos vacíos y las pistas se dibujan en el suelo. El núcleo, los edificios, las obras, las vistas previas y los Genezi comparten un orden de profundidad según la posición de su base en pantalla. Saltar no cambia ese orden. El objetivo de la etapa es recuperar el fragmento violeta y leerlo. El compilador abre la rama territorial y la de lectura. Las entregas ayudan a construir y calibrar. La baliza mantiene ocupado a un G1. La guía propone la siguiente acción y evita recomendar el sacrificio del portador. Esta prueba sustituye la cantera y el relé de producción.

El terreno isométrico muestra placas a varias alturas, pistas, una cavidad con un anillo roto y un puente hacia el exterior. Son propuestas visuales para el futuro mapa. Todavía no hay desplazamiento de cámara ni expediciones jugables en Godot.

Resultados observados en Godot 4.7.2 al ejecutar [test.tscn](../game/colony/test.tscn) en depuración. Con ventana, usar `-- --capture` para regenerar el plano, la obra y la baliza o `-- --capture-start` para la apertura.

| Escenario | Acciones | Resultado observado |
| --- | --- | --- |
| Menús independientes | Con el plano abierto en el nodo 1 tras desmontar la baliza, pulsar 1, 1, 2 y cerrar con 4 | Se creó un G1 sin perder el tipo de obra ni el nodo. Crear G0 conservó su posición. Se revisaron las capturas del plano abierto y cerrado |
| Cambio de unidad | Con 999.999 B, entregar un orbe y crear un G0 | El saldo pasó de 999,99 KB a 1 MB. Tras gastar 10 B quedaron exactamente 999.993 B |
| Primeras entregas | Empezar con un G0, fijar la semilla 42 tras la aparición del primer orbe, intentar crear y fusionar en C6 y esperar | En C6 había 10 B y una entrega. Ambas acciones siguieron bloqueadas. En C24 la quinta entrega habilitó Crear G0 con 54 B, incluidos los 10 B del premio |
| Espera | Simular veinte ciclos con dos G0 y semilla 42 | 7 entregas más 20 B del núcleo dieron 48 B |
| Alcance | Con semilla 81 dejar un G0 ocho segundos sin baliza, ampliar, retirar al portador y crear otro | El primero solo superó el antiguo límite tras ampliar. El sustituto recuperó el fragmento |
| Ramas | Con 4 G1 y 200 B, terminar el compilador en 1, iniciar baliza en 10 y archivo en 4 y entregar cuatro orbes | La baliza pasó de 14 a 10 ciclos y el archivo mantuvo 24. Quedaron tres G1 libres al terminar. Se crearon dos G0 y se fusionaron para completar los cuatro G1 libres sin retirar al operario. Sin fragmento no hubo lectura aunque el archivo tuviera tres muestras |
| Recorrido desde el inicio | Crear el segundo G0 y fusionar en C24, encargar compilador en C32, salir y volver, construir baliza en C123 y crear dos G0. Tras recuperar el fragmento, pulsar 5, formar otro G1, crear dos G0, construir archivo, reunir muestras y formar G2 | La tecla 5 no tuvo efecto y la cúpula siguió ampliada hasta el recuerdo. Sin inyectar recursos, la señal activó el recuerdo y la música en C480. Es el tiempo de la secuencia de prueba con esperas programadas. Se conservaron la obra y el salto durante las suspensiones. Pasaron el silencio y la confirmación de desmontaje |
| [Profundidad](profundidad.png) | Ejecutar con ventana y `-- --depth`. Situar al G0 primero en Y 196 y después en Y 233 junto al compilador del nodo 7, con base en Y 224 | El compilador oculta parte de las patas en la primera toma. En la segunda el G0 tapa la fachada. La etiqueta de soporte se aparta de los nodos inferiores |
| Capas | Capturar el plano con el G1 en el nodo superior izquierdo y después la baliza activa | Se ven el G1 sobre el nodo y el operario junto a la baliza. La cúpula incluye el fragmento al ampliarse |
| Asignación | Colocar al G0 derecho junto al orbe izquierdo, dejar entrar ambos orbes y retirar al primer recolector | El G0 derecho reservó el izquierdo. El otro reservó el segundo orbe. Al volver a estar libre pudo reservar el orbe sin dueño |
| Soporte vital | Atraer a cada G0 hacia su extremo desde cerca del borde y comprobar a los 0,5 s y 2 s | En ambos lados se activó el retorno y después terminó el aviso |
| Contacto | Enfrentar dos G0, simular un toque y simular 30 G0 en ocho grupos durante 3600 fotogramas a 60 Hz | Choque, salto y rebote correctos. Las ocho figuras se mantuvieron en la plataforma y completaron entregas. El abono coincidió con los tamaños de los grupos |

Se grabó una prueba de nueve segundos en Godot desde el segundo 36 del tema. Al activar la batería antes del final del bucle se oyó el cambio sin corte perceptible. La próxima escucha debe valorar la fatiga tras varias repeticiones.

## Escenarios reproducibles del laboratorio web

En el modelo web se verificaron los cambios de unidad hasta PB, el saldo de 60 B tras la descarga de Frontera y la producción inicial de 418,75 GB por ciclo en Convergencia.

Estos son resultados esperados para revisión manual. Reiniciar restaura el escenario seleccionado.

| Escenario | Acciones | Resultado esperado |
| --- | --- | --- |
| Origen | Activar sonido, entrar en la colonia, crear G0 y fusionar | El ritmo del logo vuelve al nacer y dos voces se sincronizan al fusionar |
| Origen | Ejecutar, elegir reloj, entrar y pausar. Avanzar 2 ciclos y fusionar 2 G0 | 10 B, 2 G0, 1 G1 y 6 B por ciclo contando el núcleo |
| Frontera | Enviar G0 con radio 3 y avanzar 8 ciclos | En C30 muere en el regreso. Quedan 3 G0 y el fragmento sigue fuera |
| Frontera | Ampliar radio una vez, enviar G0 y avanzar 12 ciclos | En C34 regresa con el fragmento y vuelven a estar disponibles 4 G0 |
| Frontera | Sin enviar, avanzar 2 ciclos, subir al laboratorio y volver | El aviso sigue en C24 con 12 ciclos de margen. La pausa manual continúa |
| Frontera | Avanzar 14 ciclos sin gastar | 36 B iniciales más 84 B de producción dejan 60 B tras la descarga |
| Convergencia | Fusionar 256 G7 y cruzar | Parten cuatro G7 y un G8 coronado. Se ocultan los paneles y la marcha avanza sola |
| Convergencia | Observar las caídas durante varias partidas | Cada caída va precedida por el deterioro visible del jinete. El orden y la cantidad pueden variar |
| Convergencia | Liberar el pulso de reserva al ver un jinete inclinado | Un halo cubre a los vivos y el botón desaparece. La protección dura hasta dos tramos |
| Convergencia | Llegar con al menos una montura y detonar | Se corta el coro. Tras 2,2 segundos de silencio suena un corazón si el audio está activo. Si todos caen antes, se puede reiniciar |

## Siguiente decisión

Prioridad de la apertura. Valorar al escuchar a Bito si se distinguen la pregunta, el entusiasmo y la respuesta en voz baja. Probar el recorrido desde la despedida de Elian sin saltos. Observar si la mirada sigue la luz ámbar cuando Bito la menciona y si se entiende su papel de cronista. Comprobar también el ritmo de las cinco entregas y la elección entre fusionar la pareja o crear un tercer G0.

Queda por decidir qué motivo se dibujará de memoria en el epílogo. El guion todavía alude a la espiral que se ha retirado de la cubierta. Se conserva la silueta del G2.

Próxima prueba de interfaz. Comprobar si se entiende antes de instalar la baliza que su G1 permanecerá ocupado.

Siguiente decisión jugable. Comparar archivo primero y baliza primero. Valorar cuándo conviene formar un segundo G1 para el archivo. Propuesta pendiente de validar con el autor. Dar acceso a nuevos nodos exteriores mientras se sostenga la baliza y decidir qué pasa con las obras al desmontar la baliza. Probar si la altura y la ondulación permiten anticipar cuándo saldrá un G0. Con semilla 42 el nuevo recorrido produjo 48 B en veinte ciclos frente a los 72 de la prueba anterior. Queda valorar el ritmo con más partidas antes de ajustar la recompensa.

La reserva automática ya funciona en la colonia. Queda vincularla a Oru cuando ocurra el encuentro. Después, dar a cada rama una consecuencia visible en la nave para que Ivo identifique a una persona y preparar el cambio de escala continuo con la colonia suspendida en el monitor.
