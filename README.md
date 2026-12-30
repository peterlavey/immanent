# Inmanent

Un idle narrativo sobre tres civilizaciones que se deben la vida. El primer dilema aparece en miniatura cuando una colonia aprende cuánto cuesta mantener con vida a alguien que ha salido de su núcleo.

## Presentación en Godot

Importa [project.godot](project.godot) en Godot 4 y pulsa F5. El prólogo humano se reproduce al abrir el juego. Puedes saltarlo con Enter, espacio, clic izquierdo, Start o Esc. Después aparece el logo del mundo más avanzado y espera a que pulses Start.

![Portada Genezi](docs/genezi.png)

En depuración, F1, F2 y F3 muestran respectivamente Genezi, Godhead y humanos sin escribir en la partida. Para ver el plano del botón, pulsa F3, Enter y Esc. Pulsa Enter otra vez para completar el gesto. En Mac puede hacer falta Fn. Las previsualizaciones terminan en una señal y permiten volver a la portada.

## Primer enlace en Godot

Pulsa Enter en la portada. La primera vez verás la introducción Genezi. Enter avanza y Esc la salta. Pulsa Enter en Despertar para abrir la colonia. Completar o saltar el relato lo marca como visto en `user://descubrimientos.cfg`. Las próximas veces entrarás directamente desde la portada, incluso tras cerrar y abrir el juego. La colonia avanza sola a un ciclo por segundo. **M** alterna la música. Esc vuelve a la portada y conserva la colonia en memoria hasta cerrar el juego.

![Reparación de la cantera](docs/colonia.png)

La señal se repite cada diez segundos. Sigue la acción destacada en cobre. Cuando se corte la cantera, envía un G1 a repararla. Puedes esperar a que vuelva o formar otro con dos G0. Fusiona cuatro G1 para crear un G2. Con ambas ramas activas, leerá la siguiente señal y entrará la batería. Pulsa los botones o usa **1** para crear un G0, **2** para fusionar dos G0, **3** para fusionar cuatro G1 y **4** para reparar. **5** alterna entre control manual y reparación automática con un mínimo de 0 a 4 G1 libres. El número de G1 de arriba cuenta solo los disponibles.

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
