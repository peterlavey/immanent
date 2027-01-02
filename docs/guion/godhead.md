# Godhead · Anatomía y traje de contacto

Material interno de autor. Las notas de contacto anticipan el epílogo.

## Diseño definitivo · Una consciencia en dos mitades

La [lámina aprobada por el autor](../referencias/godhead/01-union.png) fija la anatomía de los Godhead. Las tres figuras muestran al mismo individuo en distintos momentos de la unión.

![De izquierda a derecha, las dos mitades con los tentáculos extendidos, el contacto ancho entre ellas y el rostro cerrado](../referencias/godhead/01-union.png)

1. **Apertura.** En el costado sin coraza de cada mitad queda expuesta una masa azul adaptable. Suele formar tentáculos para manipular materiales y construir. Su número y su forma pueden variar.
2. **Contacto.** Las prolongaciones se ensanchan y forman una superficie continua en cada mitad. Ambas superficies se encuentran en el centro.
3. **Cierre.** El tejido se recoge detrás de las placas. Al juntarse los bordes, las perforaciones de ambas mitades se alinean y se reconoce un solo rostro. Los ojos conservan su posición lateral.

### Perforaciones de la coraza

Los propios Godhead se hacen estas perforaciones como práctica cultural. En la [lámina de las cuatro corazas](../referencias/godhead/02-corazas-11-14.png) se aprecia un pequeño orificio a cada lado de la junta y, más abajo, una ranura fina que la atraviesa. Desde nuestra perspectiva parecen una nariz y una boca.

En otras vistas, conservar cada abertura en su placa al separar las mitades. El borde de las perforaciones sigue el material de la coraza, sin añadir un puente nasal ni labios.

### Vistas del mismo individuo

Cada mitad tiene un ojo negro con dos iris. En reposo un ojo vigila hacia delante y el otro hacia atrás. De frente apenas se distingue un iris en cada borde del rostro unido. Al girar hacia el [perfil de referencia](godhead-13-iris.png) aparecen los dos iris en diagonal dentro del mismo ojo. La [comparación frontal](../modelos/Godhead-13-comparacion-masa.png) muestra el diseño aprobado a la derecha.

![Frente, tres cuartos y perfil del rostro unido](../modelos/Godhead-13-angulos-masa.png)

El color de la carne da indicios de lo que siente un Godhead. Puede orientar una placa para ocultárselo a un observador y cerrar ambas para cubrir casi toda la carne. Las [seis propuestas de tecnología](tecnologia-godhead.md) exploran cómo aprovechar esa anatomía. Los significados concretos de cada tono y la adaptación de los ojos al traje de contacto siguen en estudio.

[Perfil a la escala del dibujo](../modelos/Godhead-13-perfil-masa.png) · [Mitades abiertas](../modelos/Godhead-13-abierto-masa.png) · [Rostro unido](../modelos/Godhead-13-rostro-masa.png) · [Secuencia de unión](../modelos/Godhead-13-union-masa.mp4) · [Maqueta de Blender](../modelos/Godhead-13-union-masa.blend)

**Límites de la maqueta de Blender.** La masa se anima con deformaciones de una malla cerrada por mitad. Puede haber solapamientos durante el giro. Los iris y parte de los pliegues están pintados en la superficie y la textura se estira en algunos ángulos. La [ilustración de la unión anterior](godhead-13-union.png), la [primera maqueta](../modelos/Godhead-13-vistas.png) y la [variante de tres orificios](godhead-13-orificios.png) quedan como antecedentes.

Para regenerar el estudio desde la raíz con Blender 5.1, el [generador de la cubierta](../../tools/godhead_study.py) llama al [modelo de encaje](../../tools/godhead_contact.py) y a la [superficie adaptable](../../tools/godhead_mass.py). La primera orden genera la variante anterior para la comparación.

```sh
blender -b --factory-startup --python tools/godhead_study.py -- --union --lateral
blender -b --factory-startup --python tools/godhead_study.py -- --masa --video
blender -b --factory-startup --python tools/godhead_study.py -- --masa --comparar
```

### Materiales y formas

El azul y el blanco de la lámina oficial identifican al protagonista. Las grietas doradas son reparaciones de guerra inspiradas en el kintsugi. En los demás individuos cambian la silueta, el material y la combinación de colores. La [primera exploración de contornos](tecnologia-godhead/07-10-corazas.png) muestra dos corazas intactas y dos reparadas. El [primer estudio de acabados](tecnologia-godhead/11-14-materiales.png) mantenía la misma forma para aislar el efecto del material.

![Referencia elegida para las siluetas y los materiales de los Godhead 11 a 14](../referencias/godhead/02-corazas-11-14.png)

| Diseño | Silueta | Material | Estatus propuesto |
| --- | --- | --- | --- |
| 11 | Compacta, de extremos romos | Pizarra y arenisca | Popular |
| 12 | Dos curvas arriba y punta larga abajo | Porcelana esmaltada en ciruela y lavanda | Acomodado |
| 13 · Protagonista | Estrecha, apuntada en ambos extremos | Lapislázuli y marfil con reparaciones de oro | Por definir |
| 14 | Ancha, con el borde ondulado | Nácar iridiscente verde y rosa | Élite |

### El paso del nácar

![El protagonista observa cómo las escamas dejan pasar a un Godhead de nácar](../referencias/godhead/03-paso-del-nacar.png)

**Referencia de ambiente.** El 13 ocupa el primer plano, mientras el 11 y el 12 se distinguen por sus contornos a contraluz en una cavidad ámbar. Las escamas guían la mirada hacia el 14. Al fondo, las dos corrientes siguen visibles entre las superficies curvas.

**Propuesta de juego.** El 14 podría atravesar la vigilancia sin exponerse. El jugador tendría que reconocer el gesto de las escamas y decidir si sigue al portador antes de que se cierre el paso.

[Panorámica y tecnologías](tecnologia-godhead.md) · [Indicaciones de generación](tecnologia-godhead/indicaciones.md)

### Una pista en la mirada

Propuesta de puesta en escena para el capítulo II. Cuando Bito sale por dos puertas, un iris lo sigue hacia la izquierda. El otro se queda en la puerta de la derecha. Bito detiene un cuerpo y mueve solo el otro. Dentro del mismo ojo negro, una de las dos miradas se detiene con él. La escena se puede contar sin diálogos nuevos.

### Un lenguaje que se ve venir

Propuesta para interpretar gestos. El color sugiere una emoción y la postura permite anticipar una acción. Por miedo, un individuo podría protegerse, atacar o cubrir la retirada de otro. La lámina explora cuatro combinaciones posibles. Las fibras representan pliegues temporales de una misma masa que en reposo vuelve al índigo.

![Cuatro intenciones expresadas por el color y la forma del tejido de un mismo Godhead](godhead-13-intenciones.png)

| Gesto | Una lectura posible en contexto | Decisión del jugador |
| --- | --- | --- |
| 01 · Turquesa, fibras abiertas | Puedes acercarte. Deja espacio para recibir otras fibras. | Ofrecer las propias o mantener la distancia. |
| 02 · Ámbar, trenza tensa | Voy a sostener esto. | Soltar la pieza para trabajar en el otro extremo. |
| 03 · Violeta, espiral cerrada | Voy a protegerme. | Darle espacio o cubrir su retirada. |
| 04 · Rojo, puntas desplegadas | Voy a atacar. | Apartarse antes de que se extiendan las puntas. |

La lámina muestra las dos mitades de un solo individuo. Un Godhead puede trenzar sus propias fibras para sujetar una pieza. La propuesta para colaborar es que dos individuos prolonguen esa misma trenza sin perder su identidad.

### La primera vez que alguien sostiene el otro extremo

Oru forma dos tentáculos para alinear los bordes de una lámina rota. Los ensancha hasta cubrir la grieta. Cada vez que recoge parte del tejido para ajustar el otro extremo, la grieta vuelve a abrirse. Al otro lado espera un desconocido. Sus fibras se vuelven turquesa y se abren. Si Oru acerca las suyas, el desconocido las entrelaza con las de Oru. El ámbar recorre la trenza y la lámina deja de temblar. Ahora Oru puede soltarla.

Más adelante, en plena retirada, el jugador ve el mismo gesto al otro lado de una grieta. Esta vez quien ofrece sostenerlo lleva los distintivos del bando contrario.

**Prueba pendiente.** Comprobar si se reconoce el momento de soltar la pieza sin texto, también en escala de grises. Queda abierto cuánto control tienen sobre el tono de la carne cuando está expuesta.

## Archivo de exploración · Propuestas 07 a 23

El autor eligió explorar la dualidad de la 05, las referencias 02 y 03 y el potencial de combate. Se descartan el cristal como accesorio y la forma de abanico de la 04. Cada mitad tiene un ojo y ambas comparten una consciencia. En reposo vigilan sentidos opuestos. Algunas poses de ataque alteran esa orientación.

[07 a 12](godhead-07-12.png) · [13 a 16 originales](godhead-13-16.png) · [Variante con 13 sin facciones y 16 con miradas opuestas](godhead-13-16-b.png)

### 17 · Salto alterno

![La forma de la 12 con la textura, los ojos y la paleta de la 07](godhead-17.png)

La mitad que toca tierra determina el próximo impulso. Mientras la otra está en el aire, el jugador decide si aterriza delante para encadenar el ataque o detrás para cubrir la retirada. Dejar ambas en el suelo permite frenar. Es una propuesta de combate para evaluar el diseño.

### 18 a 23 · Variantes de la 13 y la 15

![Seis combinaciones de cuerpos, colores y ojos](godhead-18-23.png)

| Variante | Ojos y color | Posible acción de combate |
| --- | --- | --- |
| 18 | Sol dorado sobre negro, marfil y bermellón | Las dos corazas se unen para resistir el impacto o se abren para rodear al adversario. |
| 19 | Lunas cian, carbón y azul | Las puntas se cierran sobre una trayectoria para interceptar una carga. |
| 20 | Pupila vertical, jade y miel | Ambas mitades intercambian posiciones y cortan en sentidos opuestos. |
| 21 | Iris amarillo, azul translúcido | Cede masa a la parte adelantada para que golpee más fuerte a costa de la retaguardia. |
| 22 | Anillos rosas, nácar y tinta | Ambas se deforman al esquivar y recuperan su forma para contraatacar. |
| 23 | Pupila romboidal, carmesí y coral | La mitad pequeña atrae al rival mientras la mayor despliega sus placas. |

## Archivo · Seis anatomías iniciales

![Seis formas de manipular un cristal de datos](godhead-seis-anatomias.png)

Son alternativas para una sola especie. En cada vista lateral, un ojo mira en el sentido de avance y el otro vigila la retaguardia. La lámina explora la forma natural. Los ajustes del traje son hipótesis para dibujar después de elegir los rasgos.

| Forma | Movimiento y trabajo | Qué le exige el traje |
| --- | --- | --- |
| 01 · Aro | Las placas externas avanzan como una oruga alrededor del centro estable. Las pinzas interiores trabajan al abrigo del aro. | Abrir el aro por una junta y curvar los extremos oculares hacia el frente. |
| 02 · Velo | Se descuelga de una fibra y regula la presión de la membrana para cerrar la pinza inferior. | Recoger la membrana en pliegues y mantener sus dos bordes oculares juntos. |
| 03 · Compás | Tres apoyos elevan el cuerpo. La pinza ventral queda suspendida mientras el entorno se mueve. | Girar hacia delante los dos extremos flexibles del lomo y plegar los apoyos. |
| 04 · Abanico | Una onda bajo el vientre lo desliza. Los radios del abanico se emparejan para atrapar objetos y su membrana vibra para hablar. | Curvar la base muscular y recoger el abanico. Perdería parte de su capacidad de expresión. |
| 05 · Par | Una consciencia en dos mitades. Cada una lleva un ojo. La distancia entre ambas regula la fuerza con que sostienen un objeto en el espacio intermedio. | Sujetar las mitades lado a lado, forzar la mirada frontal y renunciar a la distancia que les da precisión. |
| 06 · Arco | Alterna anclajes para avanzar. Los pequeños dedos interiores se pasan el objeto y cada segmento recuerda un gesto distinto. | Enrollar los segmentos dentro del traje y orientar los extremos mediante dos soportes en el cuello. |

## Archivo · Bandas musculares y traje anterior

El primer estudio muestra el movimiento y los pliegues. La segunda lámina explora cómo adaptar al mismo individuo para la visita final.

![Oru examina un mineral, cambia de apoyo y se repliega](oru-pliegues.png)

## Un cuerpo que recuerda cómo moverse

La cabeza de Oru se sostiene sobre cuatro bandas musculares anchas. Al tensarse de canto, una banda soporta peso. Extendida sobre una superficie, percibe vibraciones con los pliegues claros de la cara interna. La punta se abre en dos labios capaces de recoger una esquirla sin romperla. El estudio ilustra las posturas generales. Antes de modelarlo habrá que dibujar el nacimiento de las cuatro bandas y seguir cada una hasta la punta en las tres poses.

Oru camina de lado. Apoya dos bandas, arquea el cuerpo y deja que el siguiente par reciba su peso. Puede cambiar de rumbo sin apartar la mirada. Para manipular un objeto delicado planta tres apoyos y trabaja con el cuarto. Cambiar de apoyo en mitad de una operación le cuesta precisión.

Proponemos que los ojos se repartan la atención. El que vemos sigue el detalle. El posterior detecta desplazamientos. Al invertir la inclinación de la cabeza, intercambian funciones. Solo un lado enfoca con precisión a la vez. La primera lámina oculta el segundo ojo.

## La postura de contacto

![Estudio interno de Oru de costado, plegado de la cabeza y traje de contacto](oru-contacto.png)

A la izquierda vemos a Oru de costado. El eje largo de la cabeza va de la parte anterior a la posterior. En el centro lo vemos desde arriba. La cabeza flexible se curva en U hasta que el ojo posterior queda junto al anterior. El traje mantiene ese esfuerzo. El cuello largo sostiene el pliegue y una cubierta completa el contorno del cráneo, la nariz y la mandíbula. La abertura del costado muestra cómo se recogen las bandas dentro de la envoltura. Queda por resolver cómo accionan los miembros del traje.

La lámina ensancha la cabeza para explicar el pliegue. Para las escenas previas a la visita interesa conservar el escorzo del primer estudio. Las tres luces cambian de posición entre vistas y habrá que fijar su recorrido antes del modelado.

**Gesto propuesto para el epílogo.** Alguien se acerca por detrás. Por costumbre, Oru espera ver quién es. Tarda un instante en comprender que ahora tiene que girarse. Al hacerlo se acomoda el cuello con el mismo gesto que usaba para ajustar la lente sobre la colonia. Por primera vez entendemos cuánto le cuesta mirarnos como nosotros lo miramos.

## Aprender un gesto

Cada banda puede aprender un movimiento y seguir repitiéndolo mientras Oru dirige la atención a otra cosa. Conserva la presión, la trayectoria y el ritmo. Si cambia la resistencia del material, insiste en el gesto aprendido hasta que Oru interviene.

Los pequeños aprenden a andar con una banda extendida sobre la de un adulto. Al principio es el adulto quien mueve las dos. Poco a poco deja de hacer fuerza. El primer paso propio llega cuando la cría, sin darse cuenta, empieza a llevar al adulto.

Dos adultos pueden enseñarse del mismo modo. Quien aprende tiene que exponer la cara sensible y dejar que otro guíe su cuerpo. Es un gesto de confianza. Una persona puede conocer a la perfección la técnica de alguien a quien jamás ha visto porque su maestro la aprendió de esa persona. La cadencia delata el parentesco.

## Hablar y guardar silencio

A distancia se comunican plegando y desplegando las superficies claras. El orden de los gestos cambia el sentido. Por contacto transmiten matices de presión que se pierden a simple vista. Dos Godhead pueden tener una conversación pública y otra privada con quien les toca.

Cuando se asustan cubren el cuerpo con las bandas y dejan el ojo al descubierto hasta el último instante. Cuando se sienten a salvo, duermen con una banda extendida. Las tres luces ámbar identifican a Oru. Una de sus bandas es más corta y al copiar un gesto largo necesita la ayuda de otra. Es un rasgo individual propuesto para la siguiente lámina.

## Una escena para probar la especie

Oru sostiene una lente sobre la colonia. Cada vez que el pequeño recolector corre, una banda corrige el ángulo. Oru oye tres golpes, desvía la atención hacia el pasillo y la banda repite el último recorrido. Esta vez el recolector se ha detenido. La lente sigue sola hasta el borde del cristal.

Oru recoge la banda con brusquedad. Al volver a mirar encuentra al pequeño en el mismo sitio, imitando con su lápiz el vaivén de la lente.

La prueba busca que el jugador distinga la atención de Oru de la memoria de sus extremidades. Es un ensayo independiente del cierre aprobado del capítulo II.

## Pregunta pendiente del estudio de bandas

Falta decidir si un gesto aprendido puede sobrevivir a quien lo enseñó y qué parte de una persona reconocería Oru en ese gesto. La primera prueba visual pendiente es una secuencia de transferencia entre dos individuos, con atención al momento en que cambia quién guía a quién.
