# Inmanent

Un idle narrativo sobre tres civilizaciones que se deben la vida. El primer dilema aparece en miniatura cuando una colonia aprende cuánto cuesta mantener con vida a alguien que ha salido de su núcleo.

## Presentación en Godot

Importa [project.godot](project.godot) en Godot 4 y pulsa F5. El prólogo humano se reproduce al abrir el juego. Puedes saltarlo con Enter, espacio, clic izquierdo, Start o Esc. Después aparece el logo del mundo más avanzado y espera a que pulses Start.

![Portada Genezi](docs/genezi.png)

En depuración, F1, F2 y F3 muestran respectivamente Genezi, Godhead y humanos sin escribir en la partida. Para ver el plano del botón, pulsa F3, Enter y Esc. Pulsa Enter otra vez para completar el gesto. En Mac puede hacer falta Fn. Las previsualizaciones terminan en una señal y permiten volver a la portada.

## Unidades de datos

Godot y el laboratorio calculan saldos, ingresos y costes en bytes enteros (B). Cada unidad de la escala decimal equivale a 1.000 de la anterior (B, KB, MB, GB, TB, PB, EB). La interfaz muestra hasta dos decimales sin redondear hacia arriba. Por ejemplo, 999.999 B se ven como 999,99 KB y el siguiente byte completa 1 MB. El saldo conserva todos los bytes al gastar o cambiar de unidad.

## Primer enlace en Godot

Pulsa Enter en la portada. La primera vez que empieces a jugar en cada sesión verás la introducción Genezi. Enter avanza y Esc la salta. Pulsa Enter en Despertar para ver el [ciclo 00](docs/ciclo-00.png). Suena el tema habitual de la colonia. La melodía de alba se estrena en el ciclo 01. Al despertar, el primer G0 sale del núcleo y Bito te saluda. Si vuelves a la portada durante la partida, Enter reanuda la colonia. Al cerrar el juego se conserva el mayor descubrimiento para la portada. La colonia avanza sola con un paso de producción por segundo. Esc, Start o el icono de pausa abren el [menú de pausa](docs/crt-pausa.png). Desde allí puedes continuar, silenciar por separado la música y los efectos, desactivar o reactivar el efecto CRT y volver a la portada. La pantalla curva está activa por defecto y recuerda tu elección hasta que cierres el juego. La colonia se conserva en memoria hasta cerrar el juego.

[Ver a Bito recoger su primer cristal de datos](docs/bito.mp4). Al despertar, Bito señala un cristal de datos ámbar al otro lado de la cúpula. Con **Enter**, **A** o el botón en pantalla puedes completar el texto mientras aparece. Vuelve a pulsar para avanzar. **V** o un clic sobre el indicador de voz silencia o reactiva a Bito sin afectar a la música.

Los Genezi miden el tiempo en **ciclos del procesador**. Pulsa [Observar](docs/dia.png) al final del diálogo para seguir al G0. Tienes **2 minutos de juego por ciclo**. Al [completar el objetivo](docs/objetivo.png) recibes 10 B una sola vez ese ciclo. Puedes gastarlos en un G0 o reservarlos para construir. Arriba a la derecha se ve cuánto queda. Cuando faltan 5 segundos para cerrar el primer ciclo, Bito explica por qué para los Genezi un ciclo del procesador es un día.

[Ver el primer cierre y el despertar con sonido (numeración anterior)](docs/ciclo.mp4). Al cierre, los Genezi se recogen en el núcleo y el reloj se detiene. Suena una melodía de descanso mientras lees la [bitácora de Bito](docs/reposo.png). Pulsa **Despertar**. La bitácora se funde a negro y aparece el [número del ciclo siguiente](docs/ciclo-01.png). Los Genezi salen del núcleo y Bito presenta el próximo objetivo. La música habitual vuelve tras una breve melodía de bienvenida. **Comenzar** reanuda la colonia. Para consultar los informes de la sesión, abre **Pausa → [Registro de ciclos](docs/registro.png)**. Usa la rueda, arriba y abajo o los botones de desplazamiento. Las obras continúan al ciclo siguiente.

Empiezas con **un G0 y 0 B**. Sigue sus cinco primeras entregas. La guía indica cuándo sale a buscar un cristal, cuándo regresa y cuándo descarga. Tras la quinta entrega, [Bito presenta al primer G1](docs/consciencia.png). Crea otro G0 y elige **Formar G1**. Tras el susto y el destello, el ingeniero descubre que Bito ha reservado páginas de su cuaderno para sus hermanos. Pulsa Enter, A o el botón en pantalla para avanzar. Bito sigue escribiendo su bitácora y el nuevo G1 sabe mejorar el núcleo. Cada G1 y cada G2 tiene su propia consciencia, incluso entre individuos de la misma clase. Si fusionas la pareja te quedas sin recolectores. Si creas un tercero antes de fusionar, seguirá trayendo cristales mientras el G1 trabaja.

![Un G0 espera a que el cristal entre en la cúpula](docs/crt.png)

[Ver una pareja de recolectores en movimiento](docs/genezi-g0.gif). Los cristales llegan desde las placas exteriores. Al cruzar la cúpula de soporte, cada cristal atrae al G0 libre más cercano. Un tono breve señala la recogida. Dos notas al llegar al puerto indican que el cristal ha aportado 4 B. El ingreso continuo del núcleo es silencioso. El saldo se expresa en bytes (B) y cambia de unidad cada 1.000, de KB a MB, GB y unidades mayores. Arriba se ve el ingreso continuo por segundo y, al lado, cada entrega. Sigue con el puntero a uno de ellos hacia el borde circular iluminado para ver hasta dónde llega el soporte vital. Un clic junto a él lo hace saltar. La barra comienza con Crear G0. Formar G1 aparece tras las cinco entregas. Los botones atenuados muestran qué recursos necesitas. Al formar el primer G1 ya puedes instalar edificios y mejorar el núcleo.

Los botones hacen clic al activarse. Cada clase tiene su propio [sonido de nacimiento](docs/sonidos-genezi.wav). G0 suena al crearlo y G1 y G2 al aparecer en el destello de la fusión.

**1** crea un G0, **2** fusiona dos G0 y **3** fusiona cuatro G1 libres tras investigar. Al abrir el árbol se oculta la barra de población. Las teclas 1, 2 y 3 siguen funcionando.

**Tab** abre y cierra el [árbol de mejoras](docs/mejoras.png) durante el ciclo. En mando usa **Y**. Elige con las flechas, la cruceta o un clic y pulsa **Enter**, **A** o la acción indicada para instalar o subir de nivel. Los edificios aparecen automáticamente en la colonia. El reloj sigue en marcha.

El objetivo de esta etapa es **recuperar e interpretar el fragmento violeta**. El núcleo ya funciona al despertar. Mejorarlo aumenta el ingreso por segundo. El compilador permite crear router y archivo. Los G1 construyen un 25 %, 50 % o 75 % más rápido según el nivel del compilador.

**[Base rebelde Godhead](docs/refugio.png).** Tras pulsar **Observar** en el ciclo 00, haz clic en la lente de cobre abajo a la derecha del núcleo. Verás tu colonia en pausa en el monitor de los Godhead. Controlas al Godhead de lapislázuli y marfil con grietas reparadas en oro. Usa **WASD** para flotar por la base. Al arrancar tras una pausa, el marfil y el lapislázuli resuenan juntos durante unos segundos con el timbre de un waterphone tocado con arco. Acércate al aliado para oír sus placas al comenzar el siguiente barrido. Durante el barrido de nácar, el aliado se repliega y las placas cubren la abertura. Puedes seguir moviéndote. Acércate al monitor con **W** y pulsa **E** cuando aparezca «Volver a Genezi». Al cruzar el cristal continúa el mismo ciclo. El Exoscopio viene instalado y puedes reinstalarlo por 0 B con un G1 libre.

**[Elian Vey en el puente · vídeo con la base anterior](docs/modelos/Elian-puente.mp4).** En la base, ve hacia [los anillos de la derecha](docs/refugio-nadir.png) con **D**. Pulsa **E** cuando aparezca «Activar Nadir». El zoom termina sobre el hombro derecho de Elian, frente a la singularidad.

En el puente, mueve a Elian con **WASD** y gira o inclina la cámara con **las flechas**. Con mando, usa el **stick izquierdo** para caminar y el **derecho** para mirar. Puedes rodear a Elian sin moverlo. Gira la cámara hacia la singularidad para oír cómo crece el grave del prólogo. Prueba a caminar de lado para ver la estela violeta de los ojos. Al detenerte verás y oirás cómo recupera el aliento.

Avanza hacia la consola que muestra a los Godhead. Pulsa **E** o **✕ / A** en el mando para volver junto a Nadir. En el laboratorio ve a la izquierda con **A** y acércate al monitor central con **W** para regresar a la colonia con **E**.

Para acelerar una obra, forma otro G1, abre el árbol con **Tab**, selecciona el edificio en construcción y elige **Asignar otro G1**. Los dos trabajan al doble de velocidad. Mientras ayudan, dejan de producir datos. También puedes reservar el segundo G1 para construir las dos ramas a la vez.

- El **router** amplía la cúpula y mantiene a un G1 ocupado hasta que lo desmontes. Deja que un G0 traiga el fragmento. Mejorar el router aumenta los bytes de cada cristal.
- El **archivo** reúne muestras mientras haya G0 entregando cristales. Si empiezas por él, el constructor queda libre para levantar el router. Cada entrega aporta 1 punto de investigación (PI) por nivel del archivo. Las tres primeras también lo calibran.

Al reunir **5 PI**, el ingeniero y Bito explican cómo traer a su hermano. Al terminar la conversación aparece **Formar G2**. Fusiona cuatro G1 libres para conocerlo. Con el archivo calibrado, el fragmento y un G2, la siguiente señal revelará el recuerdo. La señal llega cada diez segundos.

Para cancelar una obra o desmontar un edificio, selecciónalo, pulsa **X** y confirma con Enter o A. Esc o clic derecho retrocede. Retira primero las ramas que dependan del compilador. El núcleo permanece siempre.

La campaña continúa pendiente tras este primer recuerdo. Puedes visitar las tres escalas desde el ciclo 00. Llegar al laboratorio y después al puente actualiza la portada mediante `Discoveries`. El mayor descubrimiento se guarda en `user://descubrimientos.cfg`. El laboratorio web tiene su propio estado.

La escena [intro.tscn](game/intro/intro.tscn) usa los dibujos de letras de `tools/intro_art.py` y los planos cinematográficos de `game/intro/`. Ejecutar [galeria.tscn](game/intro/galeria.tscn) en depuración regenera las cuatro vistas previas y el [montaje del prólogo humano](docs/secuencia.png). Para ver la animación en Godot, pulsa F3 y Enter y deja avanzar las seis tomas durante 39 segundos.

[Ver el prólogo con sonido](docs/Inmanent.mp4) · [Genezi](docs/genezi.png) · [Godhead](docs/godhead.png) · [Humanos](docs/humanos.png)

## Laboratorio web independiente

Abre [el laboratorio](harness/index.html) directamente en un navegador. Funciona sin servidor ni dependencias. La partida vive en la pestaña. Recargar la página o pulsar Reiniciar vuelve al comienzo.

Pulsa **Activar sonido** para escuchar el logotipo. La tecla **M** alterna el sonido incluso en el desierto.

### Primera partida en el laboratorio

1. Ejecuta Genezis en la nave. En el laboratorio Godhead elige una mejora y entra en la colonia.
2. Observa la producción por paso. Conecta una ruta y manda un G0 a recuperar un fragmento. Si la distancia supera su autonomía, amplía primero el radio o mejora el soporte desde el laboratorio.
3. Usa el zoom para llevar el fragmento a la nave. Los pasos se detienen al salir. Vuelve y forma un G2 para desbloquear fusiones en lote. Prepara un G8 y cuatro G7. La puerta de salida muestra lo que falta.
4. Prueba el escenario de frontera para ver una pérdida en segundos. Para ir directo a la cabalgata, elige Convergencia, pulsa «256 G7 → G8» y cruza. La marcha es automática. Cuando las luces empiecen a fallar, puedes liberar un único pulso de reserva. Cambiar de escenario sustituye la partida actual.

El laboratorio comprime la historia y representa la travesía en tiempo real. Sirve para decidir reglas antes de producir las escenas. Los números son provisionales. El desarrollo del juego continúa en Godot.

## Material de trabajo

- [Guía para agentes](AGENTS.md)
- [Historia, personajes y dirección visual](docs/mundo.md)
- [Diseño de los Godhead](docs/guion/godhead.md) · [Unión](docs/referencias/godhead/01-union.png) · [Corazas 11 a 14](docs/referencias/godhead/02-corazas-11-14.png) · [El paso del nácar](docs/referencias/godhead/03-paso-del-nacar.png)
- [Referencias oficiales de Elian Vey](docs/referencias/elian/README.md)
- [Modelo 3D de Elian Vey](docs/modelos/README.md) · [Giro de 360°](docs/modelos/Elian-giro.mp4) · [Blender](docs/modelos/Elian-Vey.blend) · [GLB](game/human/elian.glb)
- [Reglas y decisiones de diseño](docs/sistemas.md)
- [Estado, escenarios y próximas tareas](docs/plan.md)
- [Modelo de simulación](harness/model.js)
- [Escena del desierto](harness/desert.js)
