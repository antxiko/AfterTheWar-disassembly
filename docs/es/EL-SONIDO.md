# El sonido

**No hay música**, ni en el menú ni jugando. Los MP3 salen de ejecutar el juego y sintetizar lo que escribe en el chip de sonido (`tools/sonidos.py`): no están grabados de un MSX.

| La primera parte | |
|---|---|
| Cae alguien (0x6400 de `datos_a.asm`) | <audio controls src="../audio/p1_caida.mp3"></audio> |
| El tiro del pistolero (0x6426) | <audio controls src="../audio/p1_tiro.mp3"></audio> |
| Un golpe (0x6472) | <audio controls src="../audio/p1_golpe_1.mp3"></audio> |
| El otro golpe (0x648C): sale uno u otro al azar | <audio controls src="../audio/p1_golpe_2.mp3"></audio> |
| Estalla la bomba (0x64A6) | <audio controls src="../audio/p1_estallido.mp3"></audio> |
| La bomba parpadeando, y elegir una tecla (0x64D0) | <audio controls src="../audio/p1_pitido_bomba.mp3"></audio> |

| La segunda parte | |
|---|---|
| Una explosión (0x60E0 de `datos_b.asm`) | <audio controls src="../audio/p2_explosion.mp3"></audio> |
| El disparo del protagonista (0x6140) | <audio controls src="../audio/p2_disparo.mp3"></audio> |
| La bola, cuando está a punto de estallar (0x6162) | <audio controls src="../audio/p2_bola.mp3"></audio> |

En la cinta hay además cuatro sonidos que nadie pide, dos en cada parte.
