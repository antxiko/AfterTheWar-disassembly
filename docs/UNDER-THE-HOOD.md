# Under the hood

## Rebuilding the tapes

The tapes are not distributed. With yours in the root as `afterwar_a.tsx` (48,254 bytes, sha1 `82ba0195fade2d8b0716ff03bf396269972e3576`) and `afterwar_b.tsx` (48,461 bytes, sha1 `47fe6fef4508c74fe51d935ff8d7e7b93c59413e`):

    make              # trace, listings, the tapes put together byte by byte and checks
    make test         # the listing tests
    make test_juego   # the game tests (they need gcc and an MSX BIOS)
    make imagenes     # the pictures (needs PIL)
    make gif          # the games played and the GIFs
    make sonidos      # the MP3s (needs lameenc)
    make coteja       # what is drawn against what is run
    make web          # the pages, with Jekyll

`make verify` reassembles the fourteen listings, puts both tapes together from them and compares them whole with the originals.

## The figures

| | |
|---|---|
| bytes in the fourteen listings | 87,635 |
| of which, code | 16,401 |
| and data, named | 71,234 |
| unidentified bytes | 0 |
| instructions | 8,625 |
| commented instructions | 3,902 (45.2%) |
| routines and labels | 1,019 |

Both parts played to the end, drawn from the tape: 3,115 screens compared with the game running, **0 bytes different**. It has not been tried on a real MSX.

## The listings

| | What it is |
|---|---|
| `ranuras.asm` | looks for the RAM, slot by slot |
| `pantalla.asm` | the loading screen |
| `traslado_1.asm`, `traslado_2.asm`, `traslado_3a.asm` and `traslado_3b.asm` | take each file to its place |
| `mudanza_a.asm` and `mudanza_b.asm` | the last copy and the start |
| `datos_a.asm` and `datos_b.asm` | the drawings, maps and sounds of each part |
| `programa_a.asm` and `programa_b.asm` | the program of each part |
| `sobra_a.asm` and `sobra_b.asm` | two bytes that nobody copies |

| In `programa_a.asm` | |
|---|---|
| `gigante` (0xC13E) | the giant |
| `bomba` (0xC280) | the bomb |
| `pistolero` (0xC304) | the gunman |
| `luchador` (0xC3EB) | the fighter |

| In `programa_b.asm` | |
|---|---|
| `protagonista_sube_arma` (0xB69B) | raising the weapon |
| `interrupcion_juego` (0xB772) | the shots, in the interrupt |
| `pide_clave` (0xBA4D) | asking for the code |
| `torreta` (0xC149) | the turret |
| `robot` (0xC220) | the robot |
| `zancudo` (0xC6FD) | the walker |
| `soldado` (0xC84D) | the soldier |
| `platillo` (0xCA49) | the saucer |
| `montacargas_mira` (0xD2CB) | the goods lift |
| `bola` (0xD3BA) | the ball |

## Loading a game on top of BASIC

The loader is one line of BASIC with five `BLOAD`s. The game takes the place of BASIC itself, so the pieces are put away where they do no harm: the second big one ends up **at address 0, underneath the BIOS**. The last piece puts everything in place at once, and there is no way back to BASIC.

## How it moves

- **Everything is composed apart and then sent over.** The picture is built in memory, in a strip 40 characters wide by 104 lines, and on each pass the leftmost 32 go to the screen. The enemies and the scenery come in through the eight that are not seen.
- **The background runs four dots at a time** with forty `rld` in a row per line (0xD1A7 in `programa_a.asm`): an instruction that passes half a byte from each one to its neighbour.
- **The panel and whatever the figures cover share the same memory.** The panel is painted once, and when the game ends it is read back from the screen itself so that it can be painted for the next.
- **Part two keeps each piece once** and flips it when needed. In part one nobody turns round.
- **Only three enemies fit at a time.** If the column of one arrives and there is no room, that one does not come out.

## A house library

Behind both programs goes the same library of routines carried by the Dinamic games made in compiled BASIC, such as [Army Moves](https://antxiko.github.io/ArmyMoves-disassembly/). Here it is called straight from assembly, and more than half of it goes unused.
