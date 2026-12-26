# The game

![the loading screen](imagenes/portada.png)

*The loading screen (0x8900 in `pantalla.asm`). The same on both sides of the tape.*

These are **two different games on the same engine**, one on each side. In part one you walk the streets with your fists; in part two you carry a heavy weapon through an underground railway and some installations. Each has three stages in a row, and at the end of every stage waits a big enemy that has to be beaten. Finishing part one gives the code that part two asks for.

- [Part one](PART-ONE.html): the blows, the enemies and the map.
- [Part two](PART-TWO.html): the weapon, the robots and the map.

![the menu of part one](imagenes/menu_1.png)

![the menu of part two](imagenes/menu_2.png)

*PLAY, KEYBOARD, JOYSTICK, and the names of the authors.*

## The keys

| | As supplied | With the joystick |
|---|---|---|
| Up and down | Q and A | stick |
| Left and right | O and P | stick |
| Punch (part 1), fire (part 2) | space | the one you choose, and always the button |
| Kick (part 1), crouch (part 2) | GRAPH | the one you choose |
| Pause | H | the one you choose |
| Abandon the game | ESC | the one you choose |

Option 2 lets you choose all eight; option 3 sets the stick and asks for the last four. The joystick button always punches or fires, even when playing on the keyboard.

![choosing the keys](imagenes/p1_elige_teclas.gif)

![choosing with the joystick](imagenes/p1_elige_mando.gif)

![choosing them in part two](imagenes/p2_elige_teclas.gif)

## The time

- **Part one starts at 2:30:0, but those are not minutes.** Every four passes of the game a "tenth" goes: about fourteen minutes of real time in all.
- Part two starts at 2:9 and loses one every 256 passes: about eighteen minutes.

![running out of time in part one](imagenes/p1_sin_tiempo.gif)

![running out in part two](imagenes/p2_sin_tiempo.gif)
