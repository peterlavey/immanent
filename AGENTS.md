# Trabajar en Inmanent

Responde en español. Lee README.md y docs/plan.md al retomar una tarea. Consulta docs/mundo.md para narrativa y arte, docs/sistemas.md para reglas. El encargo del autor prevalece. Distingue los hechos fijados de las propuestas de diseño. Usa Inmanent para el juego, Genezis para el proyecto, Genezi para los organismos y Godhead para sus creadores.

## Ciclo de trabajo

1. Identifica la decisión del jugador que cambia y el escenario más corto que la muestra. Revisa el estado de Git para conservar el trabajo local.
2. Desarrolla el juego en Godot 4 con GDScript. La presentación vive en game/intro. Para cambios del laboratorio web, mantén los parámetros y las transiciones en harness/model.js. La vista en harness/index.html presenta el estado, solicita acciones y controla el tiempo de pantalla. Conserva la apertura local sin servidor mientras se trabaje en este laboratorio.
3. Al modificar una regla, actualiza su descripción y el escenario afectado. Si se solicita verificación, anota escenario, acciones, resultado observado y cualquier diferencia con el esperado. Distingue resultados medidos de previsiones.
4. Deja en docs/plan.md el estado real de la entrega y la siguiente decisión pendiente. Si cambia el canon por indicación del autor, actualiza docs/mundo.md.

## Invariantes

- Una fusión consume exactamente 2 elevado a la clase de destino. Los organismos de expedición están fuera del inventario disponible.
- Un ciclo pertenece a un solo mundo. Los mundos suspendidos conservan sus contadores, incluso durante transiciones y al volver de otra pestaña.
- Genezi usa pixel art de 32 bits con estética SNES. El tema principal sigue durante el zoom y cambia de arreglo según el mundo. Consulta docs/mundo.md y docs/sistemas.md antes de tocar música o transiciones.
- La salida requiere una aportación de cada civilización. El plan de la implosión nace de los Genezi.
- El prólogo humano se muestra al abrir el juego y se puede saltar. La portada posterior refleja el mayor avance de Discoveries. La introducción Genezi solo se reproduce al comenzar la primera partida. El prólogo humano usa pixel art sombrío de 32 bits, con adultos de aspecto joven, sombras angulares, luz fría y paralaje muy leve. Conserva la mirada ausente y el pelo blanco corto de Elian. Evita la estética animé y el fotorrealismo.
- Mantén la revelación de los grises y el origen de nuestro mundo fuera de textos iniciales para jugadores.
- El historial anterior al vaciado es material de referencia. La versión activa se describe en README.md.
