# Por dentro

| | |
|---|---|
| Bytes explicados | 32.768, el 100 % |
| Código | 10.371 bytes |
| Datos | 22.397 bytes |
| Instrucciones | 5.146 |
| Comentadas | 2.242, el 43,6 % |
| Rutinas y etiquetas | 486 |
| sha1 del volcado | `de6db54cef2cc4cbcc09c57c8ed0a1ff01347b6e` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 984 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato o qué rutina es cada cosa.

## Cómo apunta

Con la distancia a lo ancho y a lo alto, divide la menor entre la mayor y mira en cuál de tres tramos cae. Con eso y los dos signos sale **una de dieciséis direcciones** (`apunta_al_otro`, 0x5497).

## Una postura son dos dibujos

Un robot son cuatro sprites: piernas y cuerpo, a dos colores. Hay trece posturas, y **el fusil se pinta encima del cuerpo** cada vez, según a dónde apunte (`monta_un_robot`, 0x4C13). Se montan en dos juegos que se turnan, para no ver nunca uno a medias.

## Que no desaparezcan

El MSX solo enseña cuatro sprites por línea. El juego manda la lista **empezando cada vez por otro sitio** (`manda_los_sprites_2`, 0x4B74).

## El azar sale del propio cartucho

Un puntero va dando saltos **por dentro del programa**, y el byte que encuentra es el número (`al_azar`, 0x43FE).

## Media ROM de escenas

Las veinte ocupan catorce kilobytes. Cada una trae dónde salen los dos, sus casillas y **sus propios dibujos**, con las repeticiones contadas (`descomprime`, 0x6D35). También dice desde qué carácter algo es suelo, para los disparos o se rompe: el juego no sabe nada más de ellas.

![los dibujos](../imagenes/sprites.png)

*Los dibujos de los robots, en blanco.*

## Qué se ha comprobado

- Las escenas se han montado escribiendo en la memoria la escena, el sitio de los robots o su energía, y dejando luego correr el juego en nuestro emulador.
- Las cuatro escenas secretas con su cifra y con otra, el rombo y la cruz, los cambios en la pausa, las bolas, elegir escena y TAPE, todo con las teclas apretadas.
- Hay otros dos volcados con pocos bytes cambiados, una copia en disquete y varias versiones en cintas italianas con otros nombres. No los hemos mirado.
- No hemos probado a leer una escena de cinta, ni el juego en un MSX de verdad.
