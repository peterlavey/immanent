# Inmanent

Un idle narrativo sobre tres civilizaciones que se deben la vida. El primer dilema aparece en miniatura cuando una colonia aprende cuánto cuesta mantener con vida a alguien que ha salido de su núcleo.

## Presentación en Godot

Importa [project.godot](project.godot) en Godot 4 y pulsa F5. El prólogo humano se reproduce al abrir el juego. Puedes saltarlo con Enter, espacio, clic izquierdo, Start o Esc. Después aparece el logo del mundo más avanzado y espera a que pulses Start.

![Portada Genezi](docs/genezi.png)

En depuración, F1, F2 y F3 muestran respectivamente Genezi, Godhead y humanos sin escribir en la partida. Para ver el plano del botón, pulsa F3, Enter y Esc. Pulsa Enter otra vez para completar el gesto. En Mac puede hacer falta Fn. Las previsualizaciones terminan en una señal y permiten volver a la portada.

## Unidades de datos

Godot y el laboratorio calculan saldos, ingresos y costes en bytes enteros (B). Cada unidad de la escala decimal equivale a 1.000 de la anterior (B, KB, MB, GB, TB, PB, EB). La interfaz muestra hasta dos decimales sin redondear hacia arriba. Por ejemplo, 999.999 B se ven como 999,99 KB y el siguiente byte completa 1 MB. El saldo conserva todos los bytes al gastar o cambiar de unidad.

## Primer enlace en Godot

Pulsa Enter en la portada. La primera vez verás la introducción Genezi. Enter avanza y Esc la salta. Pulsa Enter en Despertar para abrir la colonia. Completar o saltar el relato lo marca como visto en `user://descubrimientos.cfg`. Las próximas veces entrarás directamente desde la portada, incluso tras cerrar y abrir el juego. La colonia avanza sola a un ciclo por segundo. Esc, Start o el icono de pausa abren el [menú de pausa](docs/crt-pausa.png). Desde allí puedes continuar, cambiar la música, desactivar o reactivar el efecto CRT y volver a la portada. La pantalla curva está activa por defecto y recuerda tu elección hasta que cierres el juego. La colonia se conserva en memoria hasta cerrar el juego.

[Ver y escuchar el monólogo de Bito](docs/bito.mp4). Al despertar, Bito señala una luz ámbar al otro lado de la cúpula. Con **Enter**, **A** o el botón en pantalla puedes completar el texto mientras aparece. Vuelve a pulsar para avanzar. **V** o un clic sobre el indicador de voz silencia o reactiva a Bito sin afectar a la música.

Cada día Genezi es una iteración del procesador llamada **Hertz**. Pulsa [Observar](docs/dia.png) al final del diálogo para seguir al G0. Tienes **2 minutos de juego por día**. Al [completar el objetivo](docs/objetivo.png) recibes 10 B una sola vez ese día. Puedes gastarlos en un G0 o reservarlos para construir. Arriba a la derecha se ve cuánto queda. Al cierre se detiene el reloj. La [nota de Bito](docs/bitacora.png) cambia según lo que haya visto. Pulsa **Continuar** para ver el próximo objetivo. Para consultar los informes de la sesión, abre **Pausa → [Registro de días](docs/registro.png)**. Usa la rueda, arriba y abajo o los botones de desplazamiento. Las obras continúan al día siguiente.

Empiezas con **un G0 y 0 B**. Sigue sus cinco primeras entregas. La guía indica cuándo sale a buscar un orbe, cuándo regresa y cuándo descarga. La quinta entrega habilita **Crear G0**. Si fusionas la pareja te quedas sin recolectores. Si creas un tercero antes de fusionar, seguirá trayendo orbes mientras el G1 trabaja.

![Un G0 espera a que el orbe entre en la cúpula](docs/crt.png)

[Ver una pareja de recolectores en movimiento](docs/genezi-g0.gif). Los orbes llegan desde las placas exteriores. Al cruzar la cúpula de soporte, cada orbe atrae al G0 libre más cercano. El orbe ámbar que lleva cada uno aporta 4 B al descargarlo en su puerto. El saldo se expresa en bytes (B) y cambia de unidad cada 1.000, de KB a MB, GB y unidades mayores. Arriba se ve el ingreso continuo por segundo y, al lado, cada entrega. Sigue con el puntero a uno de ellos hacia el borde circular iluminado para ver hasta dónde llega el soporte vital. Un clic junto a él lo hace saltar. La barra inferior mantiene los tres botones de Genezi en posiciones fijas. Los atenuados muestran qué recursos necesitas. Al formar el primer G1 puedes abrir el [menú de construcción](docs/construccion.png).

**1** crea un G0, **2** fusiona dos G0 y **3** fusiona cuatro G1 libres. Puedes seguir usando los tres botones o sus teclas mientras eliges un nodo.

**4** abre y cierra el plano en el lateral izquierdo. Elige un módulo y pulsa uno de los diez nodos. Revisa su efecto y confirma con Instalar. Con teclado o cruceta cambia de módulo con arriba y abajo y de nodo con izquierda y derecha. Enter o A confirma. Esc o clic derecho vuelve. La colonia sigue funcionando mientras eliges.

El objetivo de esta etapa es **recuperar e interpretar el fragmento violeta**. Instala el [compilador](docs/obra.png) para abrir dos ramas. Puedes empezar por el archivo para reunir muestras mientras levantas la baliza o ampliar primero la cúpula. Cada orbe que entrega un G0 acelera la obra más antigua. Los nodos vecinos al compilador ahorran seis ciclos.

La [baliza](docs/baliza.png) mantiene a un G1 ocupado mientras amplía la zona habitable. Deja que un G0 traiga el fragmento. La baliza funciona automáticamente mientras esté instalada. Forma otro G1 para construir el archivo si aún te falta. Cuando el archivo haya recibido tres orbes y tengas el fragmento y un G2, la siguiente señal revelará el recuerdo. La señal llega cada diez ciclos.

Para cancelar una obra o desmontar un módulo, selecciona su nodo y confirma en dos pasos. Retira primero las ramas que dependan del compilador.

La campaña continúa pendiente tras este primer recuerdo. Cuando ocurra cada encuentro, llamar a `Discoveries.discover(Discoveries.World.GODHEAD)` o `Discoveries.discover(Discoveries.World.HUMAN)`. El mayor descubrimiento se guarda en `user://descubrimientos.cfg`. El laboratorio web tiene su propio estado.

La escena [intro.tscn](game/intro/intro.tscn) usa los dibujos de letras de `tools/intro_art.py` y los planos cinematográficos de `game/intro/`. Ejecutar [galeria.tscn](game/intro/galeria.tscn) en depuración regenera las cuatro vistas previas y el [montaje del prólogo humano](docs/secuencia.png). Para ver la animación en Godot, pulsa F3 y Enter y deja avanzar las seis tomas durante 39 segundos.

[Ver el prólogo con sonido](docs/Inmanent.mp4) · [Genezi](docs/genezi.png) · [Godhead](docs/godhead.png) · [Humanos](docs/humanos.png)

## Laboratorio web independiente

Abre [el laboratorio](harness/index.html) directamente en un navegador. Funciona sin servidor ni dependencias. La partida vive en la pestaña. Recargar la página o pulsar Reiniciar vuelve al comienzo.

Pulsa **Activar sonido** para escuchar el logotipo. La tecla **M** alterna el sonido incluso en el desierto.

### Primera partida en el laboratorio

1. Ejecuta Genezis en la nave. En el laboratorio Godhead elige una mejora y entra en la colonia.
2. Observa la producción por ciclo. Conecta una ruta y manda un G0 a recuperar un fragmento. Si la distancia supera su autonomía, amplía primero el radio o mejora el soporte desde el laboratorio.
3. Usa el zoom para llevar el fragmento a la nave. Los ciclos se detienen al salir. Vuelve y forma un G2 para desbloquear fusiones en lote. Prepara un G8 y cuatro G7. La puerta de salida muestra lo que falta.
4. Prueba el escenario de frontera para ver una pérdida en segundos. Para ir directo a la cabalgata, elige Convergencia, pulsa «256 G7 → G8» y cruza. La marcha es automática. Cuando las luces empiecen a fallar, puedes liberar un único pulso de reserva. Cambiar de escenario sustituye la partida actual.

El laboratorio comprime la historia y representa la travesía en tiempo real. Sirve para decidir reglas antes de producir las escenas. Los números son provisionales. El desarrollo del juego continúa en Godot.

## Material de trabajo

- [Guía para agentes](AGENTS.md)
- [Historia, personajes y dirección visual](docs/mundo.md)
- [Reglas y decisiones de diseño](docs/sistemas.md)
- [Estado, escenarios y próximas tareas](docs/plan.md)
- [Modelo de simulación](harness/model.js)
- [Escena del desierto](harness/desert.js)
