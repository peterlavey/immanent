# Estado y próxima iteración

## Guion por capítulos

El autor aprobó [La otra orilla](guion/02-la-otra-orilla.md). [La trama](guion/03-la-trama.md) dificultaba la orientación y [La Corona](guion/03-la-corona.md) recordaba demasiado a edificios humanos. La [nueva panorámica](guion/tecnologia-godhead/panoramica.png) explora una ciudad orientada por corrientes y escamas de vigilancia.

El autor aprobó el [diseño definitivo de los Godhead](referencias/godhead/01-union.png). La lámina fija la posición lateral de los ojos y los tres momentos de la unión. La masa adaptable pasa de tentáculos a una superficie de contacto ancha y se recoge al cerrarse el rostro. La [ficha de anatomía](guion/godhead.md) reúne las vistas y la maqueta de Blender. En Godot se usa la postura cerrada del fotograma 133.

Verificación en Blender 5.1.1. En el [primer fotograma a escala del dibujo](modelos/Godhead-13-perfil-masa.png) los centros de las cuatro pupilas se proyectan a menos de un píxel de sus posiciones de referencia. En el fotograma 84 se distinguen las prolongaciones, en el 107 se ensanchan hasta tocarse y en el 133 las placas completan el rostro. Entre los fotogramas 82 y 133 la variación de volumen medida en las mallas cerradas fue inferior al 0,05 % en ambas mitades. La [vista desde tres ángulos](modelos/Godhead-13-angulos-masa.png) usa la misma postura. Los iris siguen pintados y se aprecia algo de estiramiento de textura. El movimiento está animado sin simulación de colisiones.

El autor eligió desarrollar las [seis tecnologías ilustradas](guion/tecnologia-godhead.md). El color de la carne da pistas sobre las emociones y puede ocultarse con la coraza. Los individuos varían en silueta, color y material. El protagonista conserva el aspecto de lapislázuli y marfil. Sus grietas de guerra están reparadas con oro.

Lo que parece una nariz y una boca son [perforaciones que los propios Godhead hacen en la coraza](guion/godhead.md#perforaciones-de-la-coraza). El autor fijó su origen cultural. Queda abierto qué significado les dan. Las láminas elegidas se conservan sin cambios.

El autor eligió conservar la [lámina de corazas 11 a 14](referencias/godhead/02-corazas-11-14.png) como referencia de personajes y [El paso del nácar](referencias/godhead/03-paso-del-nacar.png) como referencia de ambiente. La [ficha de materiales y formas](guion/godhead.md#materiales-y-formas) conserva la propuesta de estatus. Queda por definir el rango del protagonista y decidir si el jugador puede aprovechar el paso que las escamas abren para el 14. La primera adaptación jugable se describe en [Base rebelde](#base-rebelde).

## Sonido de la singularidad y las corazas

El autor reservó el [bucle de 16 s](../game/godhead/coraza.wav) para el ambiente de la base y eligió el timbre de un waterphone tocado con arco para las dos corazas de cada individuo. Ambas suenan a la vez y la disonancia se prolonga después de retirar el arco. La [singularidad](../game/human/singularidad.wav) mantiene su bucle de 20 s en el puente y su entrada en el cuarto plano del prólogo.

Propuesta en Godot. Al iniciar el movimiento desde reposo, el [protagonista](../game/godhead/marfil_lapislazuli.wav) eleva el tono y lo deja caer. El marfil y el lapislázuli se deslizan con un pequeño desfase durante los 2,65 s de la llamada. El siguiente arranque puede sonar a partir de un segundo después de terminar la resonancia. Al empezar cada nuevo barrido, el [aliado](../game/godhead/porcelana.wav) baja de tono y remonta al final de sus 2,35 s. Las dos placas de porcelana de distinto grosor toman como referencia el 12 de la ficha de materiales. Su identidad sigue abierta.

La mezcla utiliza exclusivamente dos tomas de waterphone con arco generadas con Sound. La toma grave sostiene la vibración de fondo. La aguda aporta el roce de las varillas y la resonancia que se oye al retirar el arco. Cada placa sigue su propia curva de tono. Se eliminó por completo la pista de aire. El reloj local modula la altura de cada nueva emisión hasta un 4,5 % para el protagonista y un 5 % para el aliado. La espera entre llamadas del protagonista se calcula con la duración ajustada al tono. Al cambiar de mundo, las resonancias en curso se atenúan con el ambiente de la base.

Verificado sin ventana en Godot 4.7.2 con `game/colony/test.tscn`. Al entrar solo se activó el ambiente entre los tres sonidos de la base. Iniciar la marcha activó la primera pareja. Mantener el rumbo o volver a arrancar a los 2,7 s no la repitió. Al retomar la marcha hacia Nadir tras la espera volvió a sonar. Al pasar de despejado a barrido sonó la segunda una vez. Con efectos silenciados no sonó ninguna. Tras simular el 37,5 % del cruce de Nadir el nivel de la voz estaba por debajo de −10 dB. En el centro del cruce las dos voces y los bucles locales estaban detenidos. Al volver a Genezi ambos bucles seguían detenidos. Se mantuvieron las pruebas del giro de cámara, el foco y el salto del prólogo. Resultado OK tras reimportar ambas voces. Se escucharon por separado y se probaron juntas en dos emisiones sin música. La muestra conjunta de 6,25 s alcanzó un pico de −6,2 dBFS.

Siguiente decisión de sonido. Escuchar con música si conviene reservar la llamada del protagonista para gestos menos frecuentes que el arranque y si se reconoce el repliegue del aliado sin leer el aviso.

## Base rebelde

El autor fijó que los protagonistas se ocultan en bases rebeldes durante la guerra civil. En Godot ya se puede recorrer [el laboratorio de una de ellas](refugio.png). Las cavidades ámbar, las corrientes turquesa y coral, los disparos y las placas que se cierran durante la vigilancia son una propuesta de puesta en escena. El barrido se repite cada siete segundos del reloj local. No afecta a las acciones ni a los inventarios.

El [exportador de Blender](../tools/godhead_game.py) reduce el [modelo del 13](../game/godhead/oru.glb) a 9.841 triángulos y una textura de 384 × 256. Los iris están pintados. El aliado ciruela usa la misma geometría con otra silueta y paleta en el sombreador. La apertura de las mitades y la manipulación con tentáculos siguen pendientes.

Verificado en Godot 4.7.2 con ventana a 30 pasos por segundo, en `game/colony/test.tscn` con `-- --passage --refuge`. Al cruzar por el Exoscopio se vio el aviso de barrido. Con D apareció [Activar Nadir](refugio-nadir.png). Con S se alcanzó [el fondo](refugio-atras.png) una vez despejado el paso. Con A y W se volvió hacia el monitor y E devolvió la colonia al mismo instante. La prueba completa sin ventana también terminó en OK, incluidos Nadir, la pérdida de foco y la suspensión de los relojes.

Siguiente decisión. Probar si se reconoce la vigilancia por el giro del nácar y la reacción del aliado sin leer el aviso. Decidir después si el jugador deberá ocultar su tejido o esperar para salir.

## Estado de la presentación

El [icono de Inmanent](../game/intro/icon.png) combina el eclipse azul del prólogo con las tres líneas de cobre de la portada. Godot 4.7.2 cargó la textura de 512 × 512 desde `application/config/icon` en una prueba aislada. Las tres líneas se distinguen a 48 × 48.

Godot abre con el prólogo humano. Al terminar o saltarlo aparece la portada del mayor descubrimiento guardado. La portada espera sin reproducir relatos automáticamente. Elian narra el prólogo en primera persona. El doble latido del logo enlaza la despedida de Elian con el despertar Genezi. El prólogo humano consta de seis tomas con paralaje leve y animación ambiental en pixel art por capas con una paleta de carbón, acero, marfil y cobre. La luz del botón señala la última decisión de Elian. La primera partida de cada sesión presenta el relato Genezi. Completarlo o saltarlo se recuerda en memoria hasta cerrar el juego. Se ignora la antigua marca intro_genezi del archivo de descubrimientos. En las siguientes entradas Start abre la colonia directamente. La escena emite `project_started` después de la activación. Despertar desde la portada Genezi normal abre la colonia. Llegar al laboratorio registra el descubrimiento Godhead y llegar al puente registra el humano. Falta continuar la campaña después del primer recuerdo. Las previsualizaciones no guardan cambios.

Hay un laboratorio local de reglas con gráficos esquemáticos y controles para avanzar por pasos. La guerra, el descubrimiento de los escritos y la salida a través de las pantallas están condensados. El arte final, las escenas cinematográficas, la música, el guardado y el progreso sin conexión quedan pendientes.

El laboratorio incluye pulsos digitales en el logotipo, los nacimientos, las fusiones y la marcha. El epílogo usa un efecto de latido humano generado con Sound.

Las portadas comparten la marca de cobre. El [prólogo humano](Inmanent.mp4) tiene una pista ambiental de 39 segundos generada con Sound, con ajuste de intensidad y fundido al acercarse al botón. En reproducción automática la pista continúa a través de los seis planos. Saltar la apertura detiene la música y da paso al doble pulso del logo. Genezi ya tiene dos arreglos instrumentales de 40 segundos generados con Sound. El primer recuerdo da paso a la batería mediante un fundido de 3,5 segundos. Los arreglos Godhead y humano conservan la melodía durante ambos cambios de escala.

## Referencias 2D de Elian Vey

El autor aprobó [tres referencias oficiales](referencias/elian/README.md) de Elian Vey. La lámina 01 muestra el contrapicado, la 02 fija el rostro a la altura de los ojos y la 05 define el cuerpo completo de frente, de perfil y de espaldas. Las láminas 03 y 04 se conservan como estudios auxiliares.

## Modelo 3D de Elian Vey

El puente ya usa la [malla de diez piezas](../game/human/elian.glb). El [archivo de Blender](modelos/Elian-Vey.blend) contiene el mismo diseño, dos cámaras y un giro de diez segundos. La mandíbula, la nariz, los mechones y los pliegues tienen volumen. Las sombras principales y la trama diagonal están fijadas a los polígonos. El [sombreador](../game/human/elian.gdshader) añade los reflejos del puente y el parpadeo. El traje se lleva abierto en el cuello. La escafandra opcional queda en Blender. No cambian los controles ni las reglas.

| Escenario | Acciones | Resultado observado |
| --- | --- | --- |
| [Giro de estudio](modelos/Elian-giro.mp4) | Renderizar el GLB con cámara ortográfica, comparar las vistas frontal, lateral y posterior con las láminas y revisar la mandíbula desde abajo | Se corrigió la separación de las marcas de cobre al girar. Las tres siguen el pómulo derecho. El pelo y los pliegues se reconstruyeron entre vistas. El giro muestra el resultado en 240 fotogramas a 24 FPS |
| Archivos independientes | Abrir el GLB y volver a abrir el proyecto en Blender 5.1.1. Renderizar la cámara de retrato y comprobar el giro | Textura incluida en ambos archivos. El GLB tiene 37.737 triángulos. La escafandra está oculta al abrir el proyecto |
| Puente y regreso | Ejecutar la suite de Godot 4.7.2 con y sin ventana en una copia aislada. Grabar el viaje con `-- --nadir --elian` en Metal | Ambas ejecuciones terminaron con OK. La grabación completó el regreso en 1.425 fotogramas. El [extracto del puente](modelos/Elian-puente.mp4) dura 21 s. Se observan el giro, la marcha, la respiración y las estelas |

**Siguiente decisión.** Decidir si se adopta la [escafandra del estudio 04](referencias/elian/04-traje-con-casco.png) para las escenas con casco.

## Elian Vey en el puente humano

[Recorrido con sonido](modelos/Elian-puente.mp4) · [Estela de los ojos](modelos/Elian-estela.png) · [Prototipo anterior](elian.mp4)

En el ciclo 00, pulsa Observar y abre el Exoscopio. En el laboratorio, D lleva a los anillos de la derecha. E activa Nadir. El viaje termina sobre el hombro de Elian. Con las flechas se puede mirar hacia popa sin abandonar la consola. Al pulsar W, Elian avanza hacia donde apunta la cámara. El stick izquierdo controla la marcha y el derecho la vista. E o ✕ / A junto al monitor permiten regresar al laboratorio.

El [modelo de Elian](../game/human/elian.glb) se genera con [Python, NumPy y Pillow](../tools/elian.py). Godot importa el GLB directamente. La [animación en GDScript](../game/human/elian.gd) enlaza el paso, los giros, el balanceo del torso y el parpadeo. Dos estelas siguen las posiciones anteriores de los ojos en el espacio de la nave. El trazador dibuja el puente y la cámara 3D dibuja el personaje con la misma perspectiva. Comparten el pase de brillo. La pared de popa completa la vista al girar.

Se editaron dos respiraciones de una grabación de Sound para crear un bucle de ocho segundos. El pecho y los hombros suben en la inspiración. La marcha acelera el ritmo y eleva el volumen. Al detenerse, ambos vuelven gradualmente al reposo. La música de los tres mundos conserva su reloj.

Resultados en Godot 4.7.2. La [suite](../game/colony/test.tscn) terminó con OK con ventana y en modo headless.

| Escenario | Acciones | Resultado observado |
| --- | --- | --- |
| Explorar sin perder la posición | Girar a la derecha durante 39 fotogramas a 60 Hz. Soltar y pulsar W y arriba durante 21 fotogramas | El giro de unos 90° dejó los pies en el sitio. Después Elian avanzó más de 0,5 m hacia la derecha del puente mientras subía la vista. Aparecieron las dos estelas y se apagaron en reposo |
| Mando | Inyectar los cuatro ejes de un mando virtual a la vez, soltarlos y probar el botón inferior junto a la consola | Se combinaron el desplazamiento parcial, el giro y la inclinación. La velocidad volvió a cero y el botón inició el regreso. Falta probar un DualSense físico |
| Respiración y foco | Esperar cuatro segundos, caminar, quitar el foco durante 120 s simulados y repetir con los efectos silenciados | El pecho se desplazó más de 19 mm en reposo. La suspensión conservó la fase del paso, la cámara y la respiración. Al silenciar efectos se mantuvieron la animación y la música |
| Cámara y retorno | Orbitar en el límite delantero derecho e inclinar la cámara. Proyectar las esquinas del cristal en 181 puntos desde los extremos de la zona de interacción | Se corrigió un cambio de tamaño del cristal en sentido inverso. La cámara mantuvo la cabeza a la izquierda y quedó por detrás del respaldo. El zoom conservó el marco y se recuperaron los relojes del laboratorio y la colonia |
| Grabación | Movie Maker a 30 FPS con `-- --nadir --elian`. Recorrer las tres escalas y volver. Revisar la imagen y escuchar la mezcla | Regreso confirmado en la toma de 47,5 s. El extracto del puente dura 21 s, con 630 fotogramas a 1280 × 720 y sonido estéreo de 48 kHz. Pico de −9,7 dBFS |

**Siguiente decisión.** Probar con mando físico si conviene ajustar la sensibilidad de la cámara en giros cortos. La primera acción de Elian que afectará a la simulación sigue pendiente.

## Nadir y puente humano en Godot

[Viaje original por las tres escalas con sonido](nadir.mp4) · [El laboratorio dentro de la consola](monitor-humano.png) · [Encuadre anterior](puente-humano.png)

El laboratorio permanece visible en el monitor humano, incluida la colonia en pausa. Al volver desde la nave se recupera el mismo punto del laboratorio. El nombre del instrumento y los seis segundos de cada cruce son propuestas. Las capturas y mediciones de esta sección corresponden a la versión previa a la incorporación de Elian.

En la primera versión el disco negro tapaba la revelación. Ahora la [distorsión](../game/human/abyss.gdshader) se concentra en Nadir durante 1,44 s. Después, la [cámara](../game/human/bridge.gd) se aleja del cristal durante 4,56 s. La distancia aumenta de forma exponencial para que se pueda seguir el cambio de tamaño. Al volver, el cristal ocupa toda la pantalla antes de que se distorsione el laboratorio. El coro y la caída de 19 dB en la música conservan la sensación de vacío. Ambos efectos de cruce mezclan material de Sound con las voces del primer viaje. Vigilia combina la frase de Genezi, cuerdas graves y ambiente del prólogo.

El [puente](../game/human/cabin.gd) usa geometría tridimensional. Un [trazador de rayos](../game/human/rays.gdshaderinc) en la GPU recorre una jerarquía de volúmenes para resolver visibilidad, sombras de la luz exterior y un rebote de reflexión. El [sombreador](../game/human/bridge.gdshader) añade niebla, polvo y neones. El segundo pase suaviza los bordes y da brillo a la luz. Usa el renderizador de compatibilidad, sin unidades RT dedicadas. No se ha evaluado en PS5.

Resultados en Godot 4.7.2 con [test.tscn](../game/colony/test.tscn) y una copia aislada para la prueba de guardado.

| Escenario | Acciones | Resultado observado |
| --- | --- | --- |
| Entrar y salir | Cruzar a los 0,45 s y repetir a los 32 s con una obra pendiente, sin CRT y con los efectos silenciados | La suite terminó con OK con ventana y sin ella. Se conservaron la posición y el reloj del Godhead, el tiempo de la colonia y los 24 pasos de obra. El control de efectos respetó el silencio y la música siguió activa |
| Suspensión | Perder el foco 120 s simulados a mitad del cruce. Recuperarlo, alejarse de la consola y pulsar E. Pasar 180 s simulados a bordo y acercarse para volver | El viaje esperó al 50 %. E a distancia no cambió de mundo. La nave dejó de avanzar al iniciar el regreso |
| Encuadre | Proyectar las cuatro esquinas en 181 puntos del viaje y probar también las cuatro esquinas de la zona de interacción. Revisar el vídeo desde el segundo 9 y desde el 22 | Desde el extremo izquierdo se cortaba parte del marco. Al adelantar la alineación lateral, el cristal cubrió todo el encuadre durante el pulso y sus esquinas quedaron dentro de la imagen durante el zoom. El laboratorio siguió visible en ambos sentidos |
| Descubrimientos | Llegar al puente, volver hasta la portada y reabrir con un archivo de prueba | Se guardó el mundo 2 y apareció la portada humana en las dos entradas |
| Rendimiento | Recorrer el puente en un Apple M5, sin sincronización vertical, 180 fotogramas después de calentar, a 2048 × 1152 internos | En ventana de 1280 × 720 se midieron 2,64 s, unos 68 FPS. Es una medición local durante la exploración |
| Grabación | Movie Maker a 30 FPS con `-- --nadir`. En la copia de captura a 1080p se forzó el dibujado de cada cuadro para evitar la suspensión de la ventana. Se usó el audio del mismo recorrido a 720p | Vídeo de 37,9 s, 1137 fotogramas a 1920 × 1080 y mezcla estéreo de 48 kHz con pico de −7,9 dBFS |

**Siguiente decisión.** Elegir qué puede hacer la tripulación en el puente además de volver al laboratorio y cómo se refleja esa acción en la simulación.

## Exoscopio y laboratorio Godhead en Godot

[Viaje con sonido en la versión anterior del laboratorio](exoscopio.mp4). Durante el ciclo 00, pulsar Observar y hacer clic en la lente del Exoscopio, abajo a la derecha del núcleo. La onda nace en la lente y la cámara retrocede desde el cristal del monitor hasta mostrar a dos Godhead. Caminar con WASD hasta la consola y pulsar E. La distorsión parte esta vez del monitor y se recupera la misma colonia. La sala en tercera persona, E y los 4,8 s de cada trayecto son propuestas de diseño.

El [laboratorio](../game/godhead/lab.gd) se dibuja a 640 × 360. El monitor utiliza la imagen de la partida al pulsar la lente. La [transición](../game/godhead/passage.gd) combina el recorrido de la cámara con refracción, separación de color y estelas radiales. Dos muestras originales de Sound, una grave y otra de voces agudas, se mezclaron con distintas alturas, panoramas y ecos para las dos direcciones. El arreglo Godhead sigue las notas del tema Genezi con timbres corales y comparte su bucle de 40 segundos.

Resultados observados en Godot 4.7.2. La suite de game/colony/test.tscn terminó con OK con ventana y sin ella.

| Escenario | Acciones | Resultado observado |
| --- | --- | --- |
| Primera salida | Clic a los 0,45 s con 0 B y sin G1. Perder el foco 45 s simulados a mitad del zoom, recuperarlo y esperar 180 s simulados en la sala | El cruce se mantuvo en el 50 %. E a distancia, los clics y las órdenes de colonia quedaron sin efecto. Al acercarse y pulsar E se recuperaron los 0,45 s, el mismo saldo y la posición del G0 |
| Segunda salida | Repetir con el compilador en construcción a los 32 s, sin CRT y con los efectos silenciados | Ambos coros permanecieron en silencio. La música siguió activa. Quedaron los mismos 24 pasos de obra y el filtro siguió apagado |
| Pantalla y portada | En una copia con archivo de descubrimientos aislado, cruzar con ventanas de 960 × 720 y 1440 × 650. Volver a portada y reabrir | La captura del monitor midió 960 × 540 y 1155 × 650 respectivamente, sin las bandas de la ventana. Se guardó el mundo 1 y apareció la portada Godhead en las dos entradas |
| Recorrido audiovisual | Grabar con Movie Maker a 30 FPS y el argumento `-- --passage`. Caminar en las cuatro direcciones y regresar con E | El G0 se quedó con el cristal y el saldo quedó en 2 B. Al volver completó la entrega de 4 B. Vídeo de 19,93 s a 1280 × 720, sonido estéreo a 48 kHz y pico de −9,4 dBFS |

**Siguiente decisión.** Probar dos viajes seguidos con jugadores y decidir si mantener los 4,8 segundos completos al repetir. Falta elegir la primera intervención de los Godhead sobre la colonia desde la consola.

## Próxima prueba musical en Godot

Los tres mundos ya comparten el bucle. Falta decidir si permitir invertir el zoom antes de llegar. Si se habilita, salir de Genezi durante una nota larga, invertir el zoom a mitad de camino y después llegar a la nave cruzando el final del bucle. La frase debe continuar sin reinicios, golpes duplicados ni cortes. Al volver, el contador de la colonia debe seguir donde estaba.

## Efectos de la colonia

[Escuchar el clic y los nueve nacimientos en orden de G0 a G8](sonidos-genezi.wav). El clic y los motivos comparten el control de efectos. Propuesta de sonido a partir de dos muestras de Sound editadas en mono. G0 pregunta con un salto ascendente, G1 marca cuatro notas precisas y G2 desciende una tercera menor. Para las clases futuras se prepararon una respuesta en armonía para G3, un eco flotante para G4, quintas firmes para G5, notas entrelazadas para G6, un ascenso sereno para G7 y un acorde grave que vuelve al origen para G8. Solo G0, G1 y G2 se crean en la colonia actual.

En Godot 4.7.2, test.tscn comprueba el silencio de los botones bloqueados a los 6 s, el clic y el motivo al crear G0, la espera hasta el destello de G1 y el sonido de G2 al encadenar fusiones. Las animaciones retiradas antes del destello no dejan sonidos pendientes. Queda valorar si el ritmo del ingeniero se distingue bien de la primera frase de su diálogo.

Propuesta sonora integrada en Godot. Tres muestras de Sound recortadas en mono, con variaciones de altura y volumen, acompañan la pausa, el salto manual, la recogida, la descarga, la recuperación del fragmento y la red de construcción. Se agrupan eventos iguales mientras suena la muestra. El recuerdo corta los efectos para dejar paso al doble latido.

En Godot 4.7.2, con game/colony/test.tscn, se silenciaron y reactivaron los efectos desde la pausa sin cambiar la voz ni la música. Se comprobó la reproducción al recoger el cristal antes del abono, al descargar los 4 B y al iniciar y terminar el compilador. El recuerdo llegó a los 480 s. Se escucharon las muestras por separado. Queda probar la mezcla con ocho grupos para decidir si conviene espaciar más las descargas.

## Pausa y red Genezi

La [colonia](crt.png) usa una pantalla CRT con trama de píxeles. La curvatura quedó en un tercio de la original en ambos ejes sin cambiar las líneas de barrido. En Godot 4.7.2, ejecutar game/colony/test.tscn con ventana y `-- --crt` reproduce las capturas a 1280 × 720. A los 32 s se desactivó el CRT desde la pausa, se reanudó y se volvió a pausar. El filtro siguió desactivado al volver de portada. Al reactivarlo, la colonia seguía en pausa a los 32 s con 24 pasos de obra pendientes. Queda valorar la legibilidad de la trama en ventanas pequeñas.

[Inicio con Bito](dia.png), [árbol de mejoras](mejoras.png) y [pausa](crt-pausa.png). Probado en Godot 4.7.2. Abrir y cerrar la pausa en el objetivo conservó la mañana. A los 32 s se pausó la instalación del compilador, se intentó crear un G0 y se simularon 30 segundos. El contador quedó a los 32 s y faltaban los mismos 24 pasos. Volver a portada y entrar conservó la instalación. M no cambió la música durante el juego. Elegir Silenciar música en pausa y continuar mantuvo el silencio. La señal llegó a los 480 s.

Próxima prueba con jugadores. Comprobar si tras cinco viajes se distingue el ingreso del núcleo del abono de cada cristal y si se entiende por qué conviene conservar un recolector al fusionar.

## Investigación y bienvenida del G2

En Godot, Bito reserva páginas para sus hermanos y el ingeniero prepara un lápiz para el primero que pueda leer la luz. El archivo aporta hasta 5 PI. La conversación de descubrimiento habilita la fusión y el primer G2 responde a Bito con voz propia. El diálogo y el umbral son propuestas de diseño.

Con Godot 4.7.2 y game/colony/test.tscn, cuatro G1 libres y 4 PI no permitieron formar G2. El desmontaje conservó los PI y reinició las muestras. Al simular el quinto punto al cierre, el diálogo apareció al abrir el ciclo siguiente sin consumir tiempo. En el recorrido desde cero, el botón siguió oculto durante el descubrimiento al inicio del ciclo 03 (6 min 17 s de juego activo). Apareció al confirmar. La bienvenida detuvo el reloj durante cuatro intervenciones y el recuerdo llegó al final del ciclo 03.

## Identidad de los Genezi

Cada Genezi a partir de G1 tiene consciencia individual, incluso entre individuos de la misma clase. Bito conserva su vínculo con los G0. Actualizados el tutorial, la guía y la bitácora. En Godot 4.7.2 la prueba creó cuatro G1 con identidades distintas. El G1 asignado al router quedó fuera de la fusión y volvió con su identidad al desmontarlo. Dos G2 recibieron identidades distintas. En la prueba de juego se ve a Bito presentar al primer G1 y seguir hablando tras consumir los últimos dos G0.

El [vídeo anterior](primer-g1.mp4) recoge los tres turnos originales. En la versión actual se verificaron los cinco turnos, la voz más grave del G1, la pausa del tiempo de colonia durante la conversación y el regreso a la colonia. Para grabar solo la llegada, usar test.tscn con Movie Maker a 30 FPS y `-- --arrival`. La toma completa se obtuvo con Metal. El proyecto conserva su renderizador habitual. Pendiente decidir qué recuerda el G2 al despertar.

## Ciclos y bitácora en Godot

[Primer amanecer](ciclo-00.png). En Godot 4.7.2, con test.tscn y `-- --opening`, se avanzó hasta la frase del núcleo y se pulsó Despertar. A los 1,2 s se capturó CICLO 00. Enter no adelantó el rótulo. A los 2,4 s se comprobó que sonaba el tema habitual con Alba detenida. Se prepararon las tres páginas de Bito con 0 B y 0 s de juego. En una nueva instancia, Esc saltó el relato hasta Despertar. Al volver a la portada con una obra en curso, Enter recuperó la misma colonia sin repetir la apertura. Alba se activó desde el ciclo 01 y en los siguientes despertares. El recorrido de cuatro ciclos conservó el recuerdo a los 480 s. En el contador web, los pasos 0 y 23 mostraron 00, el 24 mostró 01 y el 48 mostró 02.

Cuando se implemente el guardado de la colonia, decidir cómo distinguir Nueva partida de Continuar en la portada.

[Primer cierre y despertar con sonido (numeración anterior)](ciclo.mp4). Bito explica la relación entre día y ciclo del procesador cuando quedan 5 segundos del primer ciclo. Al cerrar cada ciclo, el núcleo recibe a los Genezi. Durante la [bitácora](reposo.png), Bito habla más bajo, con los ojos cerrados. Despertar separa la bitácora del saludo con un [rótulo de ciclo](ciclo-01.png) sobre fondo oscuro. El fundido y el rótulo duran 2,4 s en total. Después se abre el núcleo. El saludo especial del segundo ciclo empieza tras 1,6 s y los siguientes amaneceres conservan la frase asociada al objetivo.

Música instrumental creada con Sound. [Reposo](reposo.mp3) tiene un fundido de 0,4 s en la unión para formar un bucle de 23,6 s. [Alba](alba.mp3) dura 5 s. Se conserva el reloj musical de los dos arreglos de la colonia y se recupera la mezcla correspondiente al avance de la partida.

Verificado en Godot 4.7.2 con test.tscn. El aviso a los 115 s mantuvo el saldo y el reloj durante las tres páginas. A los 120 s se activó la música de descanso. Se comprobó el silencio de las pistas, la recuperación del volumen, la pausa a los 0,75 s de la animación y el retorno del tema principal. Al pausar el rótulo a los 1,2 s y simular cuatro segundos, el fundido se mantuvo en el mismo punto. Enter no adelantó el saludo. Al continuar se conservaban el saldo, el número de ciclo y el tiempo de juego. El recorrido completo conservó el recuerdo a los 480 s. Para grabar la escena con tres G0 y un G1, usar Movie Maker a 30 FPS con Metal y `-- --cycle`. Se revisaron la entrada, la salida y la mezcla del vídeo de 38,3 s a 1280 × 720 y el [cambio de ciclo de 13 s](cambio-de-ciclo.mp4). Próxima decisión pendiente de prueba con jugadores. Valorar si los 2,4 s separan bien la despedida y el saludo tras varios ciclos.

El reloj, los diálogos, la pausa y el registro usan «ciclo» para una iteración del procesador Genezi. En Godot, un ciclo dura 120 segundos activos. En el laboratorio se conservan 24 pasos por ciclo. Las capturas anteriores aún muestran la terminología previa. Próxima revisión de interfaz pendiente de comprobar la legibilidad del contador en ciclos de tres cifras.

Propuesta narrativa implementada en Godot. Tras la pregunta sobre el límite de la luz, el G0, la cúpula y el cristal ámbar quedan a la vista. En el [tutorial hasta la primera descarga](bito.mp4) Bito se presenta, señala el cristal ámbar que llega desde fuera de la cúpula y decide minar sus datos para descubrir qué hay más allá. La presentación ocupa tres páginas de texto progresivo. Tras cinco entregas, [Bito explica que el G1 puede mejorar el núcleo](consciencia.png) y enseña a formar al primer ingeniero. Bito tiene un [retrato propio de diálogo](dia.png) de 80 × 96 píxeles, dibujado a doble escala en la esquina inferior izquierda. El visor, la antena, el receptor de cobre, las manos, el lápiz y el cuaderno se dibujan aparte del G0 de la colonia. Bito levanta el lápiz al preguntar, rebota al entusiasmarse y baja la voz al recordar la llamada. El objetivo y el premio aparecen al final. Observar inicia el primer ciclo sin añadir una pantalla. La bitácora al cierre conserva el encuadre. El desglose de cifras y obras está en el registro de ciclos.

Verificado en Godot 4.7.2 con test.tscn. Se probó la pausa a mitad de frase, el cambio de voz con V, la confirmación para completar una página y el avance entre páginas sin consumir tiempo. El vídeo de 16,5 s muestra la apertura y la primera descarga de un cristal de datos. El último plano tiene una entrega, 8 B de saldo y el aviso de 4 B recibidos. La grabación se interrumpió antes de la fusión. Para grabar el recorrido completo, usar Movie Maker a 30 FPS y `-- --bito --tutorial`. Se comprobó la pista estéreo a 48 kHz y se midió un pico de −10,3 dBFS en la mezcla. Queda escuchar varios ciclos para ajustar el timbre y el nivel de la voz respecto a la música.

Al dejar trabajar al único G0 durante 120 pasos con semilla 42 desde antes de crear el cristal, se contaron 25 entregas. Bito dibujó el primer cristal y anotó que contenía cuatro bytes. Al ciclo siguiente señaló la luz violeta. En el recorrido con fusión a los 24 s anotó que le enseñó su cuaderno al G1 y que este le corrigió la primera página. En el segundo cierre anotó la vuelta con el fragmento, en el tercero la señal distinguida por el archivo y en el cuarto respondió en voz baja a la llamada. El registro conservó las notas y cifras de los cuatro ciclos. Se revisaron con ventana la apertura, el aviso, el cierre y el registro.

Implementados el [objetivo de apertura](dia.png), el reloj y la [bitácora de Bito](reposo.png) con el botón Despertar. El [registro de ciclos](registro.png) se consulta desde la pausa. Cada ciclo dura dos minutos. El reloj muestra minutos y segundos. Para obtener las capturas, ejecutar test.tscn con ventana y `-- --days`.

Verificado en Godot 4.7.2 con test.tscn. En el recorrido desde el inicio de la tabla inferior se confirmó cada inicio de ciclo y cada cierre. A los 119,75 segundos simulados aún no había informes. A los 120 s el primer ciclo terminó con cinco cristales, una fusión, compilador y +344 B. A los 24 s se abonaron 10 B. Durante las tres páginas de Bito se simularon 60 segundos y se intentó crear y fusionar sin que avanzaran el ciclo ni las entregas. El saldo siguió en 54 B. Al continuar apareció el [aviso y el botón de G1](objetivo.png). Se comprobó por separado que una quinta entrega justo al cierre deja la explicación para el siguiente ciclo. El cierre conservó el premio sin duplicarlo. En otra prueba, entregar tres cristales durante dos ciclos consecutivos otorgó 10 B en cada uno, incluso al comprobar el objetivo varias veces. Se probaron esperas de 50 segundos simulados en ambas pantallas sin avance. El recuerdo entró en la cuarta bitácora a los 480 s. Izquierda y derecha mantuvieron el cierre. Al abrir el registro en pausa se vieron los ciclos 03, 02 y 01. Bajar dos veces detuvo el desplazamiento en el ciclo 00 y subir devolvió el registro al inicio. Tras simular 50 segundos, volver a pausa y cerrar el menú, la bitácora seguía a los 480 s. También se probó el registro vacío antes del primer ciclo. En una prueba aparte, encargar el compilador a los 119 s dejó 23 segundos pendientes al cierre y la obra terminó al ciclo siguiente. La primera entrada conservó el resultado pendiente.

Próxima prueba de interfaz. Observar si se encuentra el registro desde la pausa y si tres informes visibles bastan para comparar ciclos.

Siguiente decisión de ritmo. Probar si cinco entregas dan tiempo suficiente para observar al G0 sin alargar la espera. El compilador se puede instalar el mismo ciclo. Si sigue pendiente, Bito lo propone el siguiente ciclo.

## Pendiente para la etapa Godhead

Al implementar las mejoras de software, ampliar el tiempo jugable por ciclo según la [regla de progresión](sistemas.md#mejoras-de-software-godhead--pendiente). El ciclo inicial dura dos minutos. Elegir el primer gran hito que exija la ampliación y comparar la misma colonia antes y después de mejorar el software. Comprobar que el tiempo adicional permite hacer más tareas cotidianas y que el hito resulta imposible con ciclos cortos, incluso acumulando recursos entre ciclos.

## Primer enlace jugable en Godot

Primera fusión. Al pulsar 2 o 3 los Genezi [se asustan](susto.png), abren los ojos e intentan escapar dos veces. Tras el destello aparece un nuevo Genezi. El [primer G1](ingeniero.png) comenta la velocidad del viaje, escucha el saludo de Bito y propone instalar el compilador. La animación dura 1,8 segundos. La orden se aplica al instante y se puede encadenar con otra. Si el nuevo cuerpo se usa antes de terminar, se retira su animación.

Verificado en Godot 4.7.2. En la prueba, al tener dos G0 se destacó Formar G1. Después de la fusión se habilitaron las compras. Formar G2 siguió oculto. En test.tscn, al encadenar tres fusiones de G1 y confirmar G2 queda una sola animación con cuatro participantes. Desaparece al terminar y el recuerdo llega a los 480 s.

[Apertura de la colonia](colonia.png) y [vuelo, recogida y descarga de cristales](genezi-g0.gif). Los cristales llegan desde fuera de la cúpula. Las sombras, la estela y una ondulación al cruzar el límite muestran su altura y dirección. El G0 libre más cercano sale a buscarlos. Se mantienen los saltos, las colisiones y el regreso al borde. Los G0 solo se conectan durante la descarga.

[Árbol de mejoras](mejoras.png). Tab o Y abre el menú sin botón en la colonia. La posición de cada edificio es automática. El núcleo y los tres edificios tienen tres niveles con los [costes y efectos propuestos](sistemas.md#producción-y-construcción). El árbol ocupa el espacio de la barra de población. Se mantienen los atajos 1, 2 y 3. Las fichas omiten la duración de instalación y explican el efecto de cada nivel. El compilador abre las ramas del router y el archivo. El objetivo sigue siendo recuperar e interpretar el fragmento.

El terreno isométrico muestra placas a varias alturas, pistas, una cavidad con un anillo roto y un puente hacia el exterior. Son propuestas visuales para el futuro mapa. Todavía no hay desplazamiento de cámara ni expediciones jugables en Godot.

Resultados observados en Godot 4.7.2 al ejecutar [test.tscn](../game/colony/test.tscn) en depuración. Con ventana, usar `-- --tree` para regenerar el árbol o `-- --capture` para incluir la apertura, la obra y el router.

| Escenario | Acciones | Resultado observado |
| --- | --- | --- |
| Árbol y población | Pulsar 4 y enviar Tab dos veces por el viewport. Tras desmontar el router, crear dos G0 y fusionar con el árbol abierto | 4 no abrió el menú. Tab lo abrió y cerró. La barra quedó oculta y sin zonas de clic. La fusión por teclado conservó la selección. Al volver a abrir y mejorar el núcleo con Enter, el ingreso subió 2 B por segundo |
| Dos constructores | Comparar uno y dos G1 desde el inicio del compilador. En otra prueba, añadir un G1 tras ocho pasos de construcción del router con el compilador de nivel 1 | El compilador tardó 24 y 12 pasos respectivamente. El router terminó tras nueve pasos adicionales. El ayudante quedó libre y el constructor original siguió en el router |
| Niveles | Con 1000 B y dos G1, mejorar el núcleo, instalar y mejorar el compilador, construir ambas ramas, mejorarlas y entregar un cristal | Con el compilador de nivel 2 el router terminó en 22 pasos y el archivo en 24. Con ambas ramas a nivel 2 se recibieron 5 B, 2 PI y una muestra. Los cuatro elementos rechazaron un cuarto nivel. Desmontar el router de nivel 3 devolvió 102 B y liberó al G1 |
| Cambio de unidad | Con 999.999 B, entregar un cristal y crear un G0 | El saldo pasó de 999,99 KB a 1 MB. Tras gastar 10 B quedaron exactamente 999.993 B |
| Primeras entregas | Empezar con un G0, fijar la semilla 42 tras la aparición del primer cristal, intentar crear y fusionar a los 6 s y esperar | A los 6 s había 10 B y una entrega. Ambas acciones siguieron bloqueadas. A los 24 s la quinta entrega habilitó Crear G0 con 54 B, incluidos los 10 B del premio |
| Espera | Simular veinte segundos con dos G0 y semilla 42 | 7 entregas más 20 B del núcleo dieron 48 B |
| Alcance | Con semilla 81 dejar un G0 ocho segundos sin router, ampliar, retirar al portador y crear otro | El primero solo superó el antiguo límite tras ampliar. El sustituto recuperó el fragmento |
| Ramas | Con 4 G1 y 200 B, terminar el compilador, iniciar router y archivo y entregar cuatro cristales | Los cristales no cambiaron el avance. Con el compilador de nivel 1, al cabo de 26 pasos el router estaba listo y al archivo le quedaban 3,5 unidades de trabajo. Quedaron tres G1 libres al terminar. Sin fragmento no hubo lectura aunque el archivo tuviera tres muestras |
| Recorrido desde el inicio | Crear el segundo G0 y fusionar a los 24 s, encargar compilador a los 32 s, salir y volver, construir router a los 123 s y crear dos G0. Tras recuperar el fragmento, pulsar 5, formar otro G1, crear dos G0, construir archivo, reunir 5 PI, confirmar el descubrimiento, formar G2 y completar la bienvenida | La tecla 5 no tuvo efecto y la cúpula siguió ampliada hasta el recuerdo. Sin inyectar recursos, la señal activó el recuerdo y la música a los 480 s. Es el tiempo de la secuencia de prueba con esperas programadas. Se conservaron la obra y el salto durante las suspensiones. Pasaron el silencio y la confirmación de desmontaje |
| Asignación | Colocar al G0 derecho junto al cristal izquierdo, dejar entrar ambos cristales y retirar al primer recolector | El G0 derecho reservó el izquierdo. El otro reservó el segundo cristal. Al volver a estar libre pudo reservar el cristal sin dueño |
| Soporte vital | Atraer a cada G0 hacia su extremo desde cerca del borde y comprobar a los 0,5 s y 2 s | En ambos lados se activó el retorno y después terminó el aviso |
| Contacto | Enfrentar dos G0, simular un toque y simular 30 G0 en ocho grupos durante 3600 fotogramas a 60 Hz | Choque, salto y rebote correctos. Las ocho figuras se mantuvieron en la plataforma y completaron entregas. El abono coincidió con los tamaños de los grupos |

Se grabó una prueba de nueve segundos en Godot desde el segundo 36 del tema. Al activar la batería antes del final del bucle se oyó el cambio sin corte perceptible. La próxima escucha debe valorar la fatiga tras varias repeticiones.

## Escenarios reproducibles del laboratorio web

En el modelo web se verificaron los cambios de unidad hasta PB, el saldo de 60 B tras la descarga de Frontera y la producción inicial de 418,75 GB por paso en Convergencia.

Estos son resultados esperados para revisión manual. Reiniciar restaura el escenario seleccionado.

| Escenario | Acciones | Resultado esperado |
| --- | --- | --- |
| Origen | Activar sonido, entrar en la colonia, crear G0 y fusionar | El ritmo del logo vuelve al nacer y dos voces se sincronizan al fusionar |
| Origen | Ejecutar, elegir reloj, entrar y pausar. Avanzar 2 pasos y fusionar 2 G0 | 10 B, 2 G0, 1 G1 y 6 B por paso contando el núcleo |
| Frontera | Enviar G0 con radio 3 y avanzar 8 pasos | En el paso 30 muere en el regreso. Quedan 3 G0 y el fragmento sigue fuera |
| Frontera | Ampliar radio una vez, enviar G0 y avanzar 12 pasos | En el paso 34 regresa con el fragmento y vuelven a estar disponibles 4 G0 |
| Frontera | Sin enviar, avanzar 2 pasos, subir al laboratorio y volver | El aviso sigue en el paso 24 con 12 pasos de margen. La pausa manual continúa |
| Frontera | Avanzar 14 pasos sin gastar | 36 B iniciales más 84 B de producción dejan 60 B tras la descarga |
| Convergencia | Fusionar 256 G7 y cruzar | Parten cuatro G7 y un G8 coronado. Se ocultan los paneles y la marcha avanza sola |
| Convergencia | Observar las caídas durante varias partidas | Cada caída va precedida por el deterioro visible del jinete. El orden y la cantidad pueden variar |
| Convergencia | Liberar el pulso de reserva al ver un jinete inclinado | Un halo cubre a los vivos y el botón desaparece. La protección dura hasta dos tramos |
| Convergencia | Llegar con al menos una montura y detonar | Se corta el coro. Tras 2,2 segundos de silencio suena un corazón si el audio está activo. Si todos caen antes, se puede reiniciar |

## Siguiente decisión

Probar con jugadores si las dos entregas adicionales tras calibrar el archivo dan suficiente tiempo para anticipar al hermano y si se entiende que conviene mantener un G0.

Primera decisión narrativa. Determinar dónde permanece Bito sin cuerpos G0 y qué recuerdos tiene el G1 al despertar. Probar si su primer intercambio permite reconocer a ambos. Valorar al escuchar a Bito si se distinguen la pregunta, el entusiasmo y la respuesta en voz baja. Probar el recorrido desde la despedida de Elian sin saltos. Observar si la mirada sigue el cristal ámbar cuando Bito la menciona y si se entiende su papel de cronista. Comprobar también el ritmo de las cinco entregas y la elección entre fusionar la pareja o crear un tercer G0.

Queda por decidir qué motivo se dibujará de memoria en el epílogo. El guion todavía alude a la espiral que se ha retirado de la cubierta. Se conserva la silueta del G2.

El edificio que amplía la cúpula se llama Router en el árbol, la guía y la bitácora. En Godot 4.7.2 se regeneró la captura del árbol y se comprobó que el nombre cabe en la ficha y en la descripción del compilador.

Próxima prueba de interfaz. Comprobar si se entiende antes de instalar el router que su G1 permanecerá ocupado.

Siguiente decisión jugable. Probar si compensa dedicar un segundo G1 al compilador frente a conservar su ingreso de 3 B por segundo. Valorar si los aumentos de velocidad propuestos del 25 %, 50 % y 75 % justifican mejorar el compilador antes de iniciar ambas ramas. Comparar invertir los primeros 30 B en el núcleo o reservarlos para instalar el archivo. Medir cuándo se recupera el fragmento en cada ruta y si se entiende que el router ocupa un G1. Revisar si el archivo de nivel 3 resulta útil dado el límite de 5 PI. Probar si la altura y la ondulación permiten anticipar cuándo saldrá un G0. Con semilla 42 el nuevo recorrido produjo 48 B en veinte segundos frente a los 72 de la prueba anterior. Queda valorar el ritmo con más partidas antes de ajustar la recompensa.

La reserva automática ya funciona en la colonia. Queda vincularla a Oru cuando ocurra el encuentro. Después, dar a cada rama una consecuencia visible en la nave para que Ivo identifique a una persona.
