# After the War - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **After the War** (Dinamic, 1989) para MSX, una cinta de dos caras, con un juego distinto en cada una.

- **100 %** del binario explicado: 16.401 bytes de código y 71.234 de datos con nombre; ni un byte sin asignar.
- **45,2 %** de las instrucciones comentadas, 1.019 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Las dos partes, con su mapa, sus enemigos y jugadas enteras: [PRIMERA PARTE](docs/es/PRIMERA-PARTE.md) y [SEGUNDA PARTE](docs/es/SEGUNDA-PARTE.md).
- La carga que se borra a sí misma, los puntos sin disparar y otros hallazgos: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la cinta o de ejecutarla en nuestro propio emulador.

La web: <https://antxiko.github.io/AfterTheWar-disassembly/es/>
(en inglés: <https://antxiko.github.io/AfterTheWar-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `afterwar_a.tsx` (sha1 `82ba0195...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
