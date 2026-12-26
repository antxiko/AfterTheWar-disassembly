# Part one: with your fists

[![the map of part one](imagenes/mapa_parte1_en_peq.png)](imagenes/mapa_parte1_en.png)

*The three stages in full, put together from the tape's data, with each enemy at the column where it comes in. Click for the real size. In the game everything is grey: the enemies are tinted to tell them apart, and the number is how much they take.*

You take **seven blows** per life and there are five lives. Energy does not come back and no lives can be won. When you die you go back to the start of the stage.

## What you can do

![every move](imagenes/p1_movimientos.gif)

| Keys | |
|---|---|
| P, O | walk forwards and backwards, always facing right |
| Q, with P or with O | jump on the spot, forwards or backwards |
| A | crouch |
| space | punch |
| O + space | blow to the rear |
| A + space, A + O + space | the same, crouching |
| GRAPH | kick |
| P + GRAPH | kick to the body |
| Q + GRAPH | **flying kick** |

Each blow is a script that runs to its end: while it lasts the keys are not looked at.

## The enemies

![the fighter](imagenes/p1_luchador.gif)

*The fighter. Closer than seven columns he lands two blows in a row; further away he fights, walks or watches for kicks. He ducks a punch and steps back from a kick to the body. They go from taking one blow to taking four.*

![the gunman](imagenes/p1_pistolero.gif)

*The gunman comes from behind.*

![the shot](imagenes/p1_tiro.gif)

*__His bullet takes the whole life__, whatever energy is left. If you crouch, it goes over you.*

![losing the gun](imagenes/p1_pierde_la_pistola.gif)

*One blow and he loses the gun, and then he grabs you. The blow to the rear gets you free.*

![the bomb](imagenes/p1_bomba.gif)

*The bomb takes the whole life too, and it cannot be hit: you have to be far away.*

**Do not hang around:** each enemy carries a skill number, from 80 for the first ones to 230 for the last. In those below 100, after 256 passes on screen it goes up to 255, and they hardly ever fail again (0xC43B in `programa_a.asm`).

## The three giants

![the first giant](imagenes/p1_gigante_1.gif)

![the second](imagenes/p1_gigante_2.gif)

![the third](imagenes/p1_gigante_3.gif)

They take 44, 53 and 53. **The flying kick takes off eight; any other blow, one** (0xC75E): six of them bring down the first. **Those of stages 2 and 3 [can be skipped](SECRETS-AND-BUGS.html).**

## The three stages, played

![stage 1 in full](imagenes/p1_entera_fase1.gif)

![stage 2 in full](imagenes/p1_entera_fase2.gif)

![stage 3 in full](imagenes/p1_entera_fase3.gif)

*Played with the keys and without touching the memory, fighting all three giants: 300,000 points and one life lost. A program searched for the way: it is not a person playing.*

## The ending

![the ending of part one](imagenes/p1_final.gif)

*The time left over is turned into points, `SE ACABO EL TIEMPO` ("time is up") comes up (it is a [bug](SECRETS-AND-BUGS.html)) and then the code: **11423**.*

![no lives left](imagenes/p1_sin_vidas.gif)

*When the lives run out: GAME OVER.*
