# La primera parte: a golpes

[![el mapa de la primera parte](../imagenes/mapa_parte1_peq.png)](../imagenes/mapa_parte1.png)

*Las tres fases enteras, montadas con los datos de la cinta, con cada enemigo en la columna por la que entra. Al pinchar, a tamaño real. En el juego todo es gris: los enemigos van teñidos para distinguirlos, y el número es lo que aguantan.*

Se aguantan **siete golpes** por vida y hay cinco vidas. La energía no se recupera y no se ganan vidas. Quien muere vuelve al principio de la fase.

## Lo que sabe hacer

![todos los movimientos](../imagenes/p1_movimientos.gif)

| Teclas | |
|---|---|
| P, O | andar adelante y atrás, siempre mirando a la derecha |
| Q, con P o con O | saltar en el sitio, adelante o atrás |
| A | agacharse |
| espacio | puñetazo |
| O + espacio | golpe hacia atrás |
| A + espacio, A + O + espacio | los mismos, agachado |
| GRAPH | patada |
| P + GRAPH | patada al cuerpo |
| Q + GRAPH | **patada en el aire** |

Cada golpe es un guion que se hace entero: mientras dura no se miran las teclas.

## Los enemigos

![el luchador](../imagenes/p1_luchador.gif)

*El luchador. A menos de siete columnas da dos golpes seguidos; más lejos pelea, anda o vigila las patadas. De un puñetazo se agacha; de una patada al cuerpo se aparta. Va de aguantar un golpe a aguantar cuatro.*

![el pistolero](../imagenes/p1_pistolero.gif)

*El pistolero llega por detrás.*

![el tiro](../imagenes/p1_tiro.gif)

*__Su bala quita la vida entera__, quede la energía que quede. Agachado, pasa por encima.*

![pierde la pistola](../imagenes/p1_pierde_la_pistola.gif)

*Con un golpe pierde la pistola, y entonces agarra. De ahí se sale con el golpe hacia atrás.*

![la bomba](../imagenes/p1_bomba.gif)

*La bomba también quita la vida entera, y no se le puede dar: hay que estar lejos.*

**Cuidado con entretenerse:** cada enemigo trae un número de habilidad, de 80 los primeros a 230 el último. En los que tienen menos de 100, a las 256 pasadas en pantalla sube a 255, y ya casi no falla (0xC43B de `programa_a.asm`).

## Los tres gigantes

![el primer gigante](../imagenes/p1_gigante_1.gif)

![el segundo](../imagenes/p1_gigante_2.gif)

![el tercero](../imagenes/p1_gigante_3.gif)

Aguantan 44, 53 y 53. **La patada en el aire les quita ocho; cualquier otro golpe, uno** (0xC75E): con seis cae el primero. **Los de las fases 2 y 3 [se pueden saltar](SECRETOS-Y-FALLOS.html).**

## Las tres fases, jugadas

![la fase 1 entera](../imagenes/p1_entera_fase1.gif)

![la fase 2 entera](../imagenes/p1_entera_fase2.gif)

![la fase 3 entera](../imagenes/p1_entera_fase3.gif)

*Jugadas con las teclas y sin tocar la memoria, peleando con los tres gigantes: 300.000 puntos y una vida perdida. El camino lo ha buscado un programa: no es la partida de una persona.*

## El final

![el final de la primera parte](../imagenes/p1_final.gif)

*El tiempo que sobra se cambia por puntos, sale `SE ACABO EL TIEMPO` (es un [fallo](SECRETOS-Y-FALLOS.html)) y después la clave: **11423**.*

![sin vidas](../imagenes/p1_sin_vidas.gif)

*Al quedarse sin vidas.*
