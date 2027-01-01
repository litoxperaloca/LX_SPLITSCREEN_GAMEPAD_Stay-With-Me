<div align="center">

[English](README.md) · **Español** · [Русский](README.ru.md)

`Project Zomboid B42.23+` · [Cambios](CHANGELOG.md) · `CC0`

</div>

# LX Stay With Me: pantalla dividida y mandos

Parche de pantalla dividida (splitscreen, coop local) y mandos para [Stay With Me](https://steamcommunity.com/sharedfiles/filedetails/?id=3800989007), en Project Zomboid Build 42: de 1 a 4 jugadores, una PC, un mando cada uno.

Stay With Me está hecho para un jugador con mouse. En pantalla dividida, el segundo jugador no podía hablarle a la compañera, ella le disparaba si se cruzaba, lo asustaba como un zombi y se iba si moría el primero. Con mando, sus ventanas no respondían.

> [!NOTE]
> **Versión temprana.** Por ahora probada fuera del juego, con 1, 2, 3 y 4 jugadores y mandos simulados. Si algo falla, contame en qué ventana y con qué jugador.

## Qué hace

- **Una compañera para todos.** Sigue a quien le dice «Ven conmigo» y obedece a quien dio la última orden hasta terminarla.
- **Si muere uno, se queda con los demás.** El duelo empieza cuando no queda nadie.
- **Cada uno tiene su rueda, su menú y su ventana**, en su parte de la pantalla.
- **Todo con el mando.** Ropa, aspecto, habilidades, casa, tareas, botín, ajustes, marcar zonas y escribirle el nombre.
- **No le dispara a ningún jugador** ni los asusta, y a todos les da compañía.
- **Globo de diálogo, subtítulos, barra de progreso y marcas** se dibujan para cada jugador y no pisan la otra mitad.
- **Su inventario** aparece en la ventana de botín de cualquiera que esté al lado.
- **No se va si hay alguien cerca**, ni molesta al que duerme.
- **Más liviano.** Con 300 zombis cargados, el trabajo por cuadro del mod baja un 29 % en nuestras mediciones.
- **No se redistribuye nada de Stay With Me.** Sus archivos se leen de tu copia instalada y se parchean en memoria. Si una actualización cambia un fragmento, ese parche se omite y se avisa en pantalla al empezar.

## Mando

La rueda de ella se abre con <kbd>cruceta arriba</kbd>. Se cambia en las opciones de la partida, en Stay With Me. Si el juego ya usa esa dirección (un vehículo, un animal), se abre la rueda del juego con ella como una opción más.

| Botón | En la rueda | En una ventana |
|---|---|---|
| <kbd>Stick derecho</kbd> o <kbd>cruceta</kbd> | Apuntar a una opción | <kbd>Cruceta</kbd>: ir de un control a otro |
| <kbd>A</kbd> | Elegir | Elegir, marcar, abrir una lista |
| <kbd>B</kbd> | Volver o cerrar | Volver o cerrar |
| <kbd>LB</kbd> <kbd>RB</kbd> | Elegir | Hoja anterior y siguiente |

En la rueda, **Menú completo** abre la misma lista que el clic derecho del mouse, y **Ventana** abre su ficha. Al marcar una zona, el stick izquierdo mueve, <kbd>A</kbd> marca las esquinas y <kbd>B</kbd> cancela.

El jugador 1 puede usar teclado y mouse o un mando; los demás necesitan mando.

## Instalación

**Necesita:** [Stay With Me](https://steamcommunity.com/sharedfiles/filedetails/?id=3800989007).

1. Copiá la carpeta a `C:\Users\<vos>\Zomboid\mods\` (Linux: `~/Zomboid/mods/`, macOS: `~/Library/Application Support/Zomboid/mods/`).
2. En **Mods**, en el menú principal, activá los dos y dejá este después de Stay With Me. Cada partida guardada tiene su propia lista: cambiala también ahí.

Hecho para Stay With Me 0.7.8.1. No trae parte Java.

## Límites conocidos

- Es una sola compañera. La amistad, el romance y las habilidades también se comparten.
- En un servidor en línea sigue siendo la compañera del jugador 1, como en el original. No está probado ahí.
- Crear su personaje antes de empezar la partida queda como en el original, con mouse.
- Con cuatro jugadores en 1280x720 las ventanas entran justo.

## Licencia

CC0 1.0, dominio público, para el código de este mod. Stay With Me es de Albrecht y ComeAndSee, con todos los derechos reservados: pediles permiso antes de usar sus archivos.
