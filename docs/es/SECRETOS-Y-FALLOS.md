# Secretos y fallos

## La carga que se borra a sí misma

Al final de la carga de la cara A, un trozo de programa coloca el juego en su sitio con una sola instrucción de copiar, `ldir`. La cuenta está mal: manda copiar 629 bytes de más, **y entre lo que pisa está la propia instrucción que copia** (0xDC15 de `mudanza_a.asm`).

Debería colgarse, pero no: el byte que le cae encima es un 0x80, que convierte `ldir` en dos operaciones sin importancia. **La copia se para sola y el programa sigue como si nada.** Hemos probado a poner otro byte en ese sitio, un 0xC9, y el juego ya no arranca. En la cara B la cuenta está bien.

## Los gigantes que no salen

![el gigante no sale](../imagenes/p1_sin_gigante.gif)

En el juego solo caben tres enemigos a la vez, y los gigantes no tienen sitio reservado. **Si al llegar al de la fase 2 o al de la 3 quedan tres enemigos en pantalla, el gigante no sale** y se sigue andando (0xBF25 de `programa_a.asm`). Hay una partida que acaba la primera parte sin ver a ninguno de los dos y se lleva la clave.

## Ganar la primera parte y que ponga «se acabó el tiempo»

![el final de la primera parte](../imagenes/p1_final.gif)

Quien vence al último gigante lee `SE ACABO EL TIEMPO`. El mensaje se elige mirando un registro del procesador, y ahí lo que hay es la letra de la última tecla pulsada (0xB660 de `programa_a.asm`). La clave sale después.

## Los que se escapan también puntúan

En la segunda parte, los soldados y las torretas dan sus puntos al salir de la pantalla, los hayas derribado o no. Y antes de cada robot el juego quita a los que queden, que cuentan como derribados (0xB579 de `programa_b.asm`). **Andando hasta el primer robot sin disparar una sola vez se hacen 15.630 puntos**, y otros tantos en cada vida.

## El luchador que aprende

Si se tarda, los primeros luchadores se vuelven casi perfectos: a las 256 pasadas en pantalla su habilidad salta de unos 80 a 255. [Está en la primera parte](PRIMERA-PARTE.html).

## La clave, y el nueve que no existe

La clave es siempre **11423** y no hay otra que valga: probadas las 177.156 respuestas posibles con la rutina del juego. Pero esa rutina **no entiende la cifra 9**: al llegar a una deja de leer (0xDA31 de `programa_b.asm`). Como la clave no lleva ninguna, no se nota.

## Dos soldados con la misma vida

Un enemigo deja libre su sitio en cuanto su energía llega a cero, aunque aún no haya caído. Si justo entonces entra otro, **los dos comparten la energía**, y uno puede quedarse con 255 disparos en vez de los suyos. Visto jugando, y comprobada la causa en la rutina.

## Demasiadas explosiones

![la pantalla se ensucia](../imagenes/p2_se_desborda.gif)

Lo que tapa cada muñeco se guarda en un rincón de 2.048 bytes, y nadie mira si cabe. En la segunda parte se llega a 2.504, y **lo que sobra cae en lo alto de la pantalla** como basura, hasta que el decorado la empuja fuera (0x42B0).

## 655.350 y vuelta a empezar

Los puntos de la segunda parte se guardan en 16 bits, contados de diez en diez. **Detrás de 655.350 viene el 0** (0xB549 de `programa_b.asm`), y con dos vidas gastadas en la tercera fase se llega.

## Restos de otros ordenadores

- **Del Amstrad CPC.** En la primera parte quedó un trozo de la rutina de sonido que habla con el chip por los puertos de un Amstrad CPC (0xB500 de `datos_a.asm`). Nadie lo usa. Que la versión de MSX saliera de ésa es una suposición nuestra.
- **Del Spectrum.** La pantalla de carga está en el formato exacto de la suya, y el programa la pone donde la tendría un Spectrum antes de pasarla a la del MSX. Los colores de los marcadores también vienen en su formato.

## Lo que se quedó en la cinta

![el marcador de la primera parte](../imagenes/marcador_1.png)

![el de la segunda](../imagenes/marcador_2.png)

- **Los marcadores están guardados a mitad de una partida**: 5.500 puntos y 2:29:7 en el primero; 5.432 en el segundo.
- La primera parte lleva escrito `DINAMIC 1989` en su menú, pero solo pinta siete textos de ocho y **no se ve** (0xBE3B).
- Dos textos de un marcador anterior, `000000 0:00:0` y siete bolas (0xBB94).
- Un trozo de un dibujo grande, repetido en las dos partes, que no es de ninguna pieza del juego.
- Una salida al MSX que espera P, G o R, y a la que no se llega con ninguna tecla.
