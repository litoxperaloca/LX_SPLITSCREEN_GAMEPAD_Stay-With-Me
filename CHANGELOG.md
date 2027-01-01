# Cambios

## 0.1.0 (2027-01-01)

Primera versión, para Stay With Me 0.7.8.1 y el juego 42.23. Probada solo fuera del juego, con 1, 2, 3 y 4 jugadores.

### Pantalla dividida

- Cualquier jugador puede hablarle, curarla, vestirla y darle trabajo. Antes solo el jugador 1.
- Sigue a quien se lo pide y obedece a quien dio la última orden hasta terminarla.
- Si muere quien la lleva, sigue con otro. El duelo empieza cuando no queda nadie.
- No le dispara a ningún jugador, no los asusta y les da compañía a todos.
- No se va ni aparece según dónde esté o duerma el jugador 1: cuenta el que está más cerca.
- Globo, subtítulos, progreso, cansancio, disparos y marca de espera se dibujan para cada jugador.
- Cada ventana entra en la parte de quien la abrió. Un clic del jugador 1 no cierra las de los demás.
- Marcar una zona ya no le saca el menú del mundo al otro.

### Mando

- Rueda propia por jugador, con las órdenes del original, el menú completo y la ventana.
- Ventana, equipo, aspecto, novedades y avisos: la cruceta elige, A activa, LB y RB cambian de hoja, B cierra.
- Dar y sacar ropa sin arrastrar, y ver las capas de cada lugar.
- Teclado en pantalla para el nombre, angostado para que entre en media pantalla de 1280.
- El menú del mundo mira lo que el personaje tiene delante, no lo que hay debajo del mouse.

### Errores del original corregidos

- Al terminar de guardar cosas vuelve a decir cuántas guardó, y si se quedó sin lugar.
- El registro de zonas de trabajo ya dice el trabajo.
- Algunas cortinas fallaban en silencio al moverlas.

### Rendimiento

- A los zombis comunes se los revisa en menos del 10 % de los cuadros, con el mismo resultado. Con 300 zombis cargados, el trabajo por cuadro baja un 29 % (medido fuera del juego).
- Sin nada que decir, no se recorre cada pantalla para dibujar el globo ni los subtítulos.
