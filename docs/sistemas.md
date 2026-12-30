# Diseño de la progresión

## Primer enlace en Godot

Escenario de prueba con valores provisionales. El núcleo empieza en marcha con 0 D, cuatro G1 y las dos ramas ya conectadas. Usa los costes y rendimientos de la tabla hasta G2. El archivo suma 1 D y la cantera 5 D por ciclo. El escenario dura lo que dure la sesión. No incluye la descarga de Oru ni expediciones.

Cada segundo activo produce un ciclo. Primero se cobra la producción. Al terminar C4 se corta la cantera. La reparación ocupa un G1 durante los seis ciclos siguientes a su asignación. Mientras tanto se dejan de ingresar 5 D de la rama y 3 D del trabajador por ciclo. El G1 vuelve al inventario al terminar la obra. En automático se asigna en cuanto sea posible dejar libre el mínimo elegido. Una orden manual puede gastar esa reserva.

Cada diez ciclos, después de resolver la reparación, un G2 puede leer la señal si ambas ramas funcionan. La primera lectura deja un recuerdo en pantalla. La colonia avanza sin pausa manual. Al perder el foco o salir a portada se conserva la fracción de ciclo pendiente. Al volver se reanuda sola. La sugerencia en cobre se recalcula según los G1 libres, la avería y el G2. Se puede elegir cualquier acción habilitada.

## Reglas del laboratorio

La colonia refina datos automáticamente. El jugador decide cuándo convertir producción en población, alcance o protección. El núcleo genera 1 D por ciclo aunque muera el último trabajador. Siempre se puede reconstruir la población.

| Clase | Fusión | G0 equivalentes | Datos por ciclo | Función propuesta para el juego |
| --- | --- | --- | --- | --- |
| G0 | 10 D por nacimiento | 1 | 1 | Explorar y transportar |
| G1 | 2 G0 | 2 | 3 | Reparar una pista cortada |
| G2 | 4 G1 | 8 | 15 | Interpretar recuerdos |
| G3 | 8 G2 | 64 | 150 | Mantener un segundo núcleo |
| G4 | 16 G3 | 1 024 | 3 200 | Tender circuitos |
| G5 | 32 G4 | 32 768 | 131 072 | Almacenar recuerdos |
| G6 | 64 G5 | 2 097 152 | 10 485 760 | Adaptarse a las monturas |
| G7 | 128 G6 | 268 435 456 | 1 610 612 736 | Escoltar al portador |
| G8 | 256 G7 | 68 719 476 736 | 481 036 337 152 | Sostener la salida al mundo físico |

La regla del autor requiere 2^n unidades de la clase anterior para obtener Gn. El coste acumulado es 2^(n(n+1)/2) G0. Desde G2 se habilitan lotes para la siguiente clase. Se consumen primero las unidades disponibles, de mayor a menor clase, y se compran los G0 que faltan. Al alcanzar G8 se pueden completar los cuatro escoltas G7 por la misma vía.

Cada circuito cuesta 15 D y cada punto de radio cuesta 18 D. El archivo queda a 6 pasos y añade 1 D por ciclo. La cantera queda a 8 y añade 5. Elegir un circuito ocupa la única conexión disponible en el laboratorio. Ambos contienen el fragmento. El archivo permite salir antes y la cantera facilita la acumulación posterior.

El radio inicial es 3. El G0 viaja un paso por ciclo. Solo se cuenta el extremo de la ruta una vez. Para distancia d y radio r la exposición prevista es max(0, 2 × (d − r) − 1). El explorador muere al superar el límite. El radio se puede ampliar mientras viaja. La exposición ya sufrida se conserva. El primer viaje al archivo exige 5 ciclos fuera. Un punto adicional de radio reduce ese coste a 3.

El tiempo narrativo y el de control se distinguen. Un segundo humano equivale a un año Godhead. La tasa de la segunda simulación sigue abierta. En el laboratorio, Hz mide ciclos por segundo de pantalla y 24 ciclos forman un día Genezi. Solo avanza la colonia visible y activa. Subir, pausar u ocultar la pestaña suspende el avance. Volver no concede ciclos atrasados. El progreso con la aplicación cerrada queda pendiente.

Oru avisa en el ciclo 24. En el 36, tras producir, se pierde la mitad del saldo, redondeando el saldo restante hacia abajo, salvo que se hayan invertido 12 D en protección. Se puede gastar el saldo antes de la descarga y aceptar la pérdida residual.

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
