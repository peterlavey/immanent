# Diseño de la progresión

## Unidades de datos

Godot y el laboratorio calculan saldos, ingresos y costes en bytes enteros (B). Cada unidad de la escala decimal equivale a 1.000 de la anterior (B, KB, MB, GB, TB, PB, EB). La interfaz muestra hasta dos decimales sin redondear hacia arriba. Por ejemplo, 999.999 B se ven como 999,99 KB y el siguiente byte completa 1 MB. El saldo conserva todos los bytes al gastar o cambiar de unidad.

## Primer enlace en Godot

### Días Genezi

Un día equivale a un Hertz, una iteración del procesador virtual. En Godot, por decisión del autor, cada Hertz dura dos minutos de juego activo y contiene 120 pasos internos de producción de un segundo. Las reglas que hablan de ciclos en esta sección cuentan esos pasos. El laboratorio web conserva su escala experimental independiente.

La primera misión consiste en observar las cinco primeras entregas de un solo G0. Es una propuesta de ritmo para Godot. Las entregas se acumulan entre jornadas. La quinta habilita los nacimientos de forma permanente y otorga el premio diario. El núcleo produce desde el principio, pero reunir 10 B por sí solo aún no habilita el primer nacimiento. Con dos G0 ya se puede fusionar. La guía sugiere crear un tercero para conservar un recolector libre.

Cada mañana se omiten los objetivos ya resueltos. Tras las primeras entregas se propone activar el compilador si aún falta. Tras el compilador se puede instalar la baliza o el archivo. Después se busca el fragmento, se calibra el archivo y se lee el recuerdo, omitiendo lo ya resuelto. Tras la lectura se propone entregar tres orbes por jornada hasta que continúe la campaña.

La mañana y el cierre se leen sobre la colonia detenida. El primer monólogo tiene tres páginas. Bito escribe letra a letra y su voz sigue las vocales. Confirmar completa la página en curso o avanza si ya está escrita. El objetivo y su recompensa aparecen al completar la última página. El reloj de la colonia permanece detenido durante el diálogo. La pausa conserva la letra alcanzada. V o el indicador de voz permiten silenciar las vocalizaciones durante la sesión sin alterar la música. Cuando Bito no tiene nada que añadir, el resumen aparece directamente en silencio. La primera vez que se cumple, el juego muestra un aviso y abona el premio inmediatamente. El logro se conserva aunque se desmonte el módulo. Propuesta de equilibrio para Godot en esta versión del juego. Son 10 B por jornada lograda, el coste de crear un G0.

Al terminar el último paso, incluida su señal, la bitácora muestra el resultado y el premio obtenido. Si se cumple justo al cierre, el aviso aparece directamente en la bitácora. El Registro de días guarda el balance neto con el premio incluido, las entregas de orbes, las fusiones, las obras terminadas y las palabras de Bito. El cronista no consume población. No hay penalización por dejar algo pendiente. La colonia conserva obras, cargas y posiciones. El objetivo y la bitácora esperan confirmación sin acumular tiempo. La música sigue. Al cierre solo se muestra la jornada recién terminada. Continuar abre el próximo objetivo. El menú de pausa conserva los informes en Registro de días, del más reciente al más antiguo, mientras la colonia siga en memoria. Consultar el registro y volver a pausa mantiene el reloj detenido y la pantalla de origen intacta.

### Mejoras de software Godhead · pendiente

Regla fijada por el autor para la etapa Godhead. Cada mejora temporal del software alarga el día jugable de los Genezi. El día sigue siendo un Hertz y caben más acciones y pasos de producción antes del cierre. La ampliación debe ser útil desde que se obtiene e imprescindible para alcanzar los grandes hitos. Acumular días cortos no debe bastar para sustituirla. Quedan por definir las duraciones y los hitos concretos.

### Pausa y red

Esc, Start o el icono de pausa suspenden la colonia sin perder la fracción de ciclo, la pantalla del día ni la selección de red. Dentro de la red, Esc retrocede primero. La pausa permite cambiar la música, alternar la pantalla CRT y volver a portada. El CRT empieza activo en cada sesión. Cambiarlo tiene efecto inmediato y mantiene la pausa. Las notas de Bito explican los motivos de cada objetivo sin mencionar controles. Cada nodo es un punto de conexión donde el G1 instala un módulo. El compilador permite crear la baliza y el archivo.

### Producción y construcción

La colonia de Godot empieza con 0 B y un G0. El núcleo genera 1 B por ciclo. En esta versión los G0 aportan datos por entrega. La tasa fija de la tabla inferior para G0 se conserva en el laboratorio web.

Propuesta implementada. Los orbes flotan desde el exterior y tienen trayectorias propias. Al entrar en la esfera se asignan al G0 libre más cercano. La entrada tiene en cuenta la altura del orbe. La distancia para elegir al recolector se mide sobre el suelo, compensando la perspectiva isométrica. Los orbes se examinan en orden de aparición. Cada G0 reserva un solo orbe y mantiene la reserva durante el viaje. Si no hay un G0 libre, el orbe espera. Si se fusiona el recolector antes de recogerlo, el orbe vuelve a estar disponible. El G0 recoge la carga cuando desciende a su alcance y vuelve con ella visible. Solo se conecta durante los 0,55 segundos de descarga. Al terminar se abonan 4 B. El rendimiento depende de la duración de los viajes. Jugar con un G0 puede retrasar la entrega y fusionarlo antes de descargar consume al organismo con su carga. La tasa del encabezado cuenta el ingreso continuo. Un incremento aparte muestra cada descarga.

Se dibujan hasta ocho G0. A partir del noveno, los G0 adicionales se reparten por turnos entre las ocho figuras. Cada entrega abona un orbe por miembro del grupo en el momento de la descarga.

El autor ha pedido construcción por nodos, ramificación de mejoras, ampliación del soporte y cooperación entre clases. El siguiente árbol, sus cifras y el objetivo del fragmento son una propuesta jugable de Godot. Ningún edificio genera datos por sí mismo.

| Obra | Coste (B) | Ciclos base | Función |
| --- | --- | --- | --- |
| Compilador | 12 | 12 | Abre la baliza y el archivo. Cada orbe entregado descuenta un ciclo a la obra más antigua, hasta dejar un ciclo pendiente |
| Baliza | 24 | 20 | Amplía el soporte automáticamente. El G1 constructor permanece asignado hasta el desmontaje |
| Archivo | 30 | 24 | Cuenta tres orbes entregados tras su construcción para calibrar la lectura del G2 |

Se puede construir una unidad de cada tipo en cualquiera de los diez nodos. Los dos contiguos al compilador en el anillo reducen seis ciclos el tiempo de obra. El 10 y el 1 son vecinos. Las ramas pueden levantarse en cualquier orden o en paralelo. Cada obra ocupa un G1 y cobra su coste al confirmar. Cada G1 ocupado deja de producir 3 B por ciclo y queda fuera de las fusiones. Cancelar devuelve el coste completo y libera al constructor. Desmontar devuelve la mitad. Desmontar el archivo borra sus muestras. El compilador debe mantenerse mientras haya ramas construidas o en obra.

La cúpula parte de un radio de 178. Con la baliza instalada el semieje horizontal pasa a 258. La representación del suelo, la entrada de orbes y el límite del movimiento usan la misma elipse con margen para las patas. Al desmontarla, los G0 fuera del nuevo límite vuelven al borde y retroceden hacia su puerto. No hay muertes por exposición. Un fragmento violeta espera a 222 unidades al este. Con soporte activo un G0 libre lo recoge y lo descarga en su puerto. Si se pierde el portador antes de la descarga, el fragmento vuelve a su origen. Una vez recuperado se conserva aunque se desmonte la baliza. No cuenta como orbe ni como muestra.

Cada ciclo se cobra el ingreso continuo, se resuelven las obras y se comprueba la señal. Cada diez ciclos, un G2 puede interpretar el fragmento recuperado con el archivo calibrado. La primera lectura activa el recuerdo. Salir a portada o perder el foco conserva la fracción de ciclo y las obras. El plano no pausa la colonia.

## Reglas del laboratorio

La colonia refina datos automáticamente. El jugador decide cuándo convertir producción en población, alcance o protección. El núcleo genera 1 B por ciclo aunque muera el último trabajador. Siempre se puede reconstruir la población.

| Clase | Fusión | G0 equivalentes | Bytes por ciclo | Función propuesta para el juego |
| --- | --- | --- | --- | --- |
| G0 | 10 B por nacimiento | 1 | 1 | Explorar y transportar |
| G1 | 2 G0 | 2 | 3 | Reparar una pista cortada |
| G2 | 4 G1 | 8 | 15 | Interpretar recuerdos |
| G3 | 8 G2 | 64 | 150 | Mantener un segundo núcleo |
| G4 | 16 G3 | 1 024 | 3 200 | Tender circuitos |
| G5 | 32 G4 | 32 768 | 131 072 | Almacenar recuerdos |
| G6 | 64 G5 | 2 097 152 | 10 485 760 | Adaptarse a las monturas |
| G7 | 128 G6 | 268 435 456 | 1 610 612 736 | Escoltar al portador |
| G8 | 256 G7 | 68 719 476 736 | 481 036 337 152 | Sostener la salida al mundo físico |

La regla del autor requiere 2^n unidades de la clase anterior para obtener Gn. El coste acumulado es 2^(n(n+1)/2) G0. Desde G2 se habilitan lotes para la siguiente clase. Se consumen primero las unidades disponibles, de mayor a menor clase, y se compran los G0 que faltan. Al alcanzar G8 se pueden completar los cuatro escoltas G7 por la misma vía.

Cada circuito cuesta 15 B y cada punto de radio cuesta 18 B. El archivo queda a 6 pasos y añade 1 B por ciclo. La cantera queda a 8 y añade 5 B por ciclo. Elegir un circuito ocupa la única conexión disponible en el laboratorio. Ambos contienen el fragmento. El archivo permite salir antes y la cantera facilita la acumulación posterior.

El radio inicial es 3. El G0 viaja un paso por ciclo. Solo se cuenta el extremo de la ruta una vez. Para distancia d y radio r la exposición prevista es max(0, 2 × (d − r) − 1). El explorador muere al superar el límite. El radio se puede ampliar mientras viaja. La exposición ya sufrida se conserva. El primer viaje al archivo exige 5 ciclos fuera. Un punto adicional de radio reduce ese coste a 3.

El tiempo narrativo y el de control se distinguen. Un segundo humano equivale a un año Godhead. La tasa de la segunda simulación sigue abierta. En el laboratorio, Hz mide ciclos por segundo de pantalla y 24 ciclos forman un día Genezi. Solo avanza la colonia visible y activa. Subir, pausar u ocultar la pestaña suspende el avance. Volver no concede ciclos atrasados. El progreso con la aplicación cerrada queda pendiente.

Oru avisa en el ciclo 24. En el 36, tras producir, se pierde la mitad del saldo, redondeando el saldo restante hacia abajo, salvo que se hayan invertido 12 B en protección. Se puede gastar el saldo antes de la descarga y aceptar la pérdida residual.

## Música durante el zoom

Propuesta para Godot. Un reproductor global conserva el tiempo musical al cambiar de escena. La simulación puede detenerse o acelerarse sin modificar el tempo. Los latidos de los organismos pertenecen a su mundo y se controlan por separado.

1. Preparar los tres arreglos con la misma melodía, mapa de tempo, estructura, duración y puntos de bucle. Alinear el primer pulso y las notas largas que atraviesan los cambios.
2. Iniciar las tres pistas juntas en un único reloj de audio. Mantener las pistas inaudibles en reproducción. Al entrar o salir de un mundo, variar únicamente la mezcla.
3. Vincular los volúmenes al avance visual del zoom. Si el jugador invierte el movimiento, recorrer la misma mezcla en sentido contrario mientras la canción avanza. Ajustar el nivel combinado para que el centro de la transición no suene más fuerte.
4. Separar la música de los efectos locales. La pausa de la colonia conserva el estado de Eco sin congelar la canción. En la implosión, cortar también las colas de reverberación antes del latido humano.

## Convergencia

Los humanos reconstruyen las memorias. Los Godhead proporcionan hardware y reciben el fragmento recuperado por la colonia. Los Genezi proponen el rescate. Un G8 permite cruzar con cuatro G7. Los cinco salen del inventario. Si cae el G8 en la placa, cualquier escolta puede detonar la carga.

### Supervivencia en la placa

El recorrido dura diez tramos de 2,6 segundos con la pestaña visible. Cada jinete acumula desgaste individual. El terreno multiplica el desgaste base de 0,072 para el G8 y 0,115 para cada G7 por un factor aleatorio de 0,55 a 1,45. El soporte vital reduce la presión del terreno un 13 %. El pulso de reserva la reduce un 65 % adicional durante los dos tramos siguientes. Ninguno restaura tejido perdido.

- Por debajo de 0,32 se ven dos filamentos y un pulso doble.
- Desde 0,32 se pierde un filamento y la luz se contrae.
- Desde 0,55 el cuerpo se inclina, se desprenden partículas y el pulso falla. Solo quien empezó un tramo así puede caer al terminarlo.
- La probabilidad de caída se calcula por individuo con el desgaste actualizado. Es el menor valor entre 0,9 y (0,14 + 0,5 × (desgaste − 0,55)) × presión del terreno ajustada. Las tiradas de desgaste y caída son independientes.

El viaje se detiene al alcanzar el archivo. Basta una montura para detonar. La implosión consume a todos los que llegan. Las cifras son provisionales. El G0 del tutorial conserva un límite fijo para aprender la regla del radio.

## Extensiones propuestas

| Decisión | Efecto en otra capa | Cómo se percibe |
| --- | --- | --- |
| Mara sacrifica una lectura del reinicio para enviar una alerta precisa | Oru conoce la rama que se apagará y puede evacuarla | La sombra de su ojo ocupa el cielo de la colonia y las pistas afectadas laten en ámbar |
| Oru instala un compilador que automatiza nacimientos | Los Genezi mantienen una reserva de G0 elegida por el jugador | Los huevos dejan de abrirse cuando el saldo toca el suelo fijado |
| Nis ofrece energía a cambio de preservar un barrio | El jugador puede apagar una cantera y conservar un refugio para el viaje | Al regresar al laboratorio siguen encendidas las ventanas del barrio |
| Eco construye un repetidor en una bifurcación | Se habilita un segundo circuito y la ruta antigua sirve de vía de retorno | Dos ondas se superponen y el explorador recupera señal |
| Ivo incluye recuerdos compartidos en el archivo | Aumenta la carga de las monturas y se recuperan conversaciones en el epílogo | Dos humanos se llaman por sus nombres al despertar |

Para la versión larga, ensayar primero la automatización. El jugador define cuántos individuos deben quedar libres y cuántos datos reservar para emergencias. Así puede dejar crecer la colonia sin perder la capacidad de reaccionar a una advertencia.
