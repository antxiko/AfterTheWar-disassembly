# The sound

**There is no music**, neither on the menu nor while playing. The MP3s come from running the game and synthesising what it writes to the sound chip (`tools/sonidos.py`): they are not recorded from an MSX.

| Part one | |
|---|---|
| Somebody falls (0x6400 in `datos_a.asm`) | <audio controls src="audio/p1_caida.mp3"></audio> |
| The gunman's shot (0x6426) | <audio controls src="audio/p1_tiro.mp3"></audio> |
| A blow (0x6472) | <audio controls src="audio/p1_golpe_1.mp3"></audio> |
| The other blow (0x648C): one or the other, at random | <audio controls src="audio/p1_golpe_2.mp3"></audio> |
| The bomb goes off (0x64A6) | <audio controls src="audio/p1_estallido.mp3"></audio> |
| The bomb blinking, and choosing a key (0x64D0) | <audio controls src="audio/p1_pitido_bomba.mp3"></audio> |

| Part two | |
|---|---|
| An explosion (0x60E0 in `datos_b.asm`) | <audio controls src="audio/p2_explosion.mp3"></audio> |
| The hero's shot (0x6140) | <audio controls src="audio/p2_disparo.mp3"></audio> |
| The ball, when it is about to blow up (0x6162) | <audio controls src="audio/p2_bola.mp3"></audio> |

The tape also holds four sounds that nobody asks for, two in each part.
