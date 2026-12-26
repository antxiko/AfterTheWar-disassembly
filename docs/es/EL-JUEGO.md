# El juego

![la pantalla de carga](../imagenes/portada.png)

*La pantalla de carga (0x8900 de `pantalla.asm`). La misma en las dos caras de la cinta.*

Son **dos juegos distintos con el mismo motor**, uno en cada cara. En la primera parte se va por la calle a golpes; en la segunda, con un arma pesada, por un metro y unas instalaciones. Cada una tiene tres fases seguidas, y al final de cada fase espera un enemigo grande que hay que vencer. Al acabar la primera sale la clave que pide la segunda.

- [La primera parte](PRIMERA-PARTE.html): los golpes, los enemigos y el mapa.
- [La segunda parte](SEGUNDA-PARTE.html): el arma, los robots y el mapa.

![el menú de la primera parte](../imagenes/menu_1.png)

![el menú de la segunda](../imagenes/menu_2.png)

## Las teclas

| | De fábrica | Con el mando |
|---|---|---|
| Arriba y abajo | Q y A | palanca |
| Izquierda y derecha | O y P | palanca |
| Golpear (parte 1), disparar (parte 2) | espacio | la que se elija, y siempre el botón |
| Patada (parte 1), agacharse (parte 2) | GRAPH | la que se elija |
| Pausa | H | la que se elija |
| Abandonar la partida | ESC | la que se elija |

La opción 2 deja elegir las ocho; la 3 pone la palanca y pregunta las cuatro últimas. El botón del mando golpea o dispara siempre, también jugando con el teclado.

![elegir las teclas](../imagenes/p1_elige_teclas.gif)

![elegir con el mando](../imagenes/p1_elige_mando.gif)

![elegirlas en la segunda parte](../imagenes/p2_elige_teclas.gif)

## El tiempo

- **La primera parte empieza en 2:30:0, pero no son minutos.** Cada cuatro pasadas del juego baja una «décima»: en total, unos catorce minutos de reloj.
- La segunda empieza en 2:9 y baja uno cada 256 pasadas: unos dieciocho minutos.

![se acaba el tiempo en la primera parte](../imagenes/p1_sin_tiempo.gif)

![se acaba en la segunda](../imagenes/p2_sin_tiempo.gif)
