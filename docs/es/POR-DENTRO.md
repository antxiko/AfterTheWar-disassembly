# Por dentro

## Rehacer las cintas

Las cintas no se distribuyen. Con las tuyas en la raíz como `afterwar_a.tsx` (48.254 bytes, sha1 `82ba0195fade2d8b0716ff03bf396269972e3576`) y `afterwar_b.tsx` (48.461 bytes, sha1 `47fe6fef4508c74fe51d935ff8d7e7b93c59413e`):

    make              # trazado, listados, las cintas montadas byte a byte y comprobaciones
    make test         # las pruebas del listado
    make test_juego   # las pruebas del juego (necesitan gcc y una BIOS de MSX)
    make imagenes     # las imágenes (necesita PIL)
    make gif          # las partidas y los GIF
    make sonidos      # los MP3 (necesita lameenc)
    make coteja       # lo dibujado contra lo ejecutado
    make web          # las páginas, con Jekyll

`make verify` reensambla los catorce listados, vuelve a montar las dos cintas con ellos y las compara enteras con las originales.

## Las cifras

| | |
|---|---|
| bytes en los catorce listados | 87.635 |
| de ellos, código | 16.401 |
| y datos, con nombre | 71.234 |
| bytes sin identificar | 0 |
| instrucciones | 8.625 |
| instrucciones comentadas | 3.902 (45,2 %) |
| rutinas y etiquetas | 1.019 |

Las dos partes jugadas enteras, dibujadas desde la cinta: 3.115 pantallas comparadas con el juego ejecutado, **0 bytes distintos**. No se ha probado en un MSX de verdad.

## Los listados

| | Qué es |
|---|---|
| `ranuras.asm` | busca la RAM, ranura por ranura |
| `pantalla.asm` | la pantalla de carga |
| `traslado_1.asm`, `traslado_2.asm`, `traslado_3a.asm` y `traslado_3b.asm` | llevan cada fichero a su sitio |
| `mudanza_a.asm` y `mudanza_b.asm` | la última copia y el arranque |
| `datos_a.asm` y `datos_b.asm` | los dibujos, los mapas y los sonidos de cada parte |
| `programa_a.asm` y `programa_b.asm` | el programa de cada parte |
| `sobra_a.asm` y `sobra_b.asm` | dos bytes que nadie copia |

| En `programa_a.asm` | |
|---|---|
| `gigante` (0xC13E) | el gigante |
| `bomba` (0xC280) | la bomba |
| `pistolero` (0xC304) | el pistolero |
| `luchador` (0xC3EB) | el luchador |

| En `programa_b.asm` | |
|---|---|
| `protagonista_sube_arma` (0xB69B) | subir el arma |
| `interrupcion_juego` (0xB772) | los disparos, en la interrupción |
| `pide_clave` (0xBA4D) | pedir la clave |
| `torreta` (0xC149) | la torreta |
| `robot` (0xC220) | el robot |
| `zancudo` (0xC6FD) | el zancudo |
| `soldado` (0xC84D) | el soldado |
| `platillo` (0xCA49) | el platillo |
| `montacargas_mira` (0xD2CB) | el montacargas |
| `bola` (0xD3BA) | la bola |

## Cargar un juego encima del BASIC

El cargador es una línea de BASIC con cinco `BLOAD`. El juego ocupa el sitio del propio BASIC, así que los trozos se van guardando donde no molestan: el segundo grande acaba **en la dirección 0, debajo de la BIOS**. El último trozo lo coloca todo de golpe, y ya no se vuelve al BASIC.

## Cómo se mueve

- **Todo se compone aparte y luego se vuelca.** El dibujo se monta en memoria, en una tira de 40 caracteres por 104 líneas, y en cada pasada se pasan a la pantalla los 32 de la izquierda. Los enemigos y el decorado entran por los ocho que no se ven.
- **El fondo corre de cuatro en cuatro puntos** con cuarenta `rld` seguidos por línea (0xD1A7 de `programa_a.asm`): una instrucción que pasa medio byte de cada uno al de al lado.
- **El marcador y lo que tapan los muñecos comparten memoria.** El marcador se pinta una vez, y al acabar la partida se lee de la propia pantalla para poder pintarlo en la siguiente.
- **La segunda parte guarda cada pieza una vez** y le da la vuelta cuando hace falta. En la primera nadie se da la vuelta.
- **Solo caben tres enemigos a la vez.** Si llega la columna de uno y no hay sitio, ese no sale.

## Una biblioteca de la casa

Detrás de los dos programas va la misma biblioteca de rutinas que llevan los juegos de Dinamic hechos en BASIC compilado, como [Army Moves](https://antxiko.github.io/ArmyMoves-disassembly/es/). Aquí se llama directamente desde ensamblador, y más de la mitad no se usa.
