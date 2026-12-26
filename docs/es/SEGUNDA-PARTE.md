# La segunda parte: con el arma

[![el mapa de la segunda parte](../imagenes/mapa_parte2_peq.png)](../imagenes/mapa_parte2.png)

*Las tres fases enteras, con cada enemigo donde entra y lo que aguanta. La flecha dice hacia dónde va. Al pinchar, a tamaño real.*

![la clave](../imagenes/p2_clave.gif)

*Al elegir JUGAR pide la clave, **11423**. Se puede fallar sin límite.*

## El arma

![lo que sabe hacer](../imagenes/p2_movimientos.gif)

- Q y A suben y bajan el arma, en seis inclinaciones. O y P andan, y aquí sí se da la vuelta.
- El cargador tiene **trece disparos**; al vaciarse se llena solo.
- **GRAPH y la dirección a la que se mira es cubrirse**: las balas no hacen nada, pero no se puede disparar.
- **El disparo no viaja.** En el mismo instante llega al primer blanco, o al borde, y ahí sale una chispa (0xB772 de `programa_b.asm`).

La energía son 32 líneas, una por bala, y hay cuatro vidas. **Tocar a un soldado, al robot, el misil o la bola quita la vida entera.**

## Los enemigos

![los platillos](../imagenes/p2_platillo.gif)

![la torreta](../imagenes/p2_torreta.gif)

![los soldados](../imagenes/p2_soldados.gif)

*Los soldados corren, se paran y disparan de pie o rodilla en tierra.*

![el zancudo](../imagenes/p2_zancudo.gif)

*El zancudo, en la tercera fase: un platillo con piloto sobre dos patas que no se pueden romper.*

![la bola](../imagenes/p2_bola.gif)

*La bola que sueltan los platillos persigue al protagonista, pita dos veces y estalla.*

## Los tres robots

![el primer robot](../imagenes/p2_robot_1.gif)

*El primero solo tiene el lanzamisiles, que aguanta 64 disparos.*

![el segundo](../imagenes/p2_robot_2.gif)

![el tercero](../imagenes/p2_robot_3.gif)

*Los otros dos llevan además un piloto y una plancha en el costado; cada parte aguanta 32 en el segundo y 64 en el tercero.*

- **Al piloto no se le hace nada hasta romper el lanzamisiles**: mientras está entero, el juego le repone la energía en cada pasada (0xC5C3).
- Sin la plancha del costado, **el robot deja de andar** (0xC321).
- Al caer el piloto se deshace entero.

![el misil](../imagenes/p2_misil.gif)

*El misil se parte en dos, y una mitad cae.*

## Las tres fases, jugadas

![la fase 1 entera](../imagenes/p2_entera_fase1.gif)

![la fase 2 entera](../imagenes/p2_entera_fase2.gif)

![el montacargas](../imagenes/p2_montacargas.gif)

*De la segunda fase a la tercera se baja en un montacargas.*

![la fase 3 entera](../imagenes/p2_entera_fase3.gif)

*Con las teclas, sin tocar la memoria y sin perder una vida: 635.280 puntos. El camino lo ha buscado un programa.*

## El final

![el final](../imagenes/p2_final.gif)

*Al ganar sale `GAME  OVER` y, detrás, `TO BE CONTINUED`: continuará.*

![sin vidas](../imagenes/p2_sin_vidas.gif)

*Al quedarse sin vidas.*
