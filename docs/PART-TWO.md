# Part two: with the weapon

[![the map of part two](imagenes/mapa_parte2_en_peq.png)](imagenes/mapa_parte2_en.png)

*The three stages in full, with each enemy where it comes in and how much it takes. The arrow says which way it goes. Click for the real size.*

![the code](imagenes/p2_clave.gif)

*Choosing PLAY asks for the code (`CLAVE DE ACCESO`), **11423**. You can get it wrong as often as you like.*

## The weapon

![what it can do](imagenes/p2_movimientos.gif)

- Q and A raise and lower the weapon through six angles. O and P walk, and here you do turn round.
- The magazine holds **thirteen shots**; when empty it refills by itself.
- **GRAPH and the direction you are facing is taking cover**: bullets do nothing, but you cannot fire.
- **The shot does not travel.** In the same instant it reaches the first target, or the edge, and a spark shows there (0xB772 in `programa_b.asm`).

Energy is 32 lines, one per bullet, and there are four lives. **Touching a soldier, the robot, the missile or the ball takes the whole life.**

## The enemies

![the saucers](imagenes/p2_platillo.gif)

![the turret](imagenes/p2_torreta.gif)

![the soldiers](imagenes/p2_soldados.gif)

*The soldiers run, stop and fire standing or kneeling.*

![the walker](imagenes/p2_zancudo.gif)

*The walker, in stage three: a saucer with a pilot on two legs that cannot be broken.*

![the ball](imagenes/p2_bola.gif)

*The ball dropped by the saucers chases you, beeps twice and blows up.*

## The three robots

![the first robot](imagenes/p2_robot_1.gif)

*The first has only the missile launcher, which takes 64 shots.*

![the second](imagenes/p2_robot_2.gif)

![the third](imagenes/p2_robot_3.gif)

*The other two also carry a pilot and a plate on the side; each part takes 32 in the second and 64 in the third.*

- **Nothing hurts the pilot until the missile launcher is broken**: while it is whole, the game refills the pilot's energy on every pass (0xC5C3).
- Without the plate on its side, **the robot stops walking** (0xC321).
- When the pilot falls the whole thing comes apart.

![the missile](imagenes/p2_misil.gif)

*The missile splits in two, and one half drops.*

## The three stages, played

![stage 1 in full](imagenes/p2_entera_fase1.gif)

![stage 2 in full](imagenes/p2_entera_fase2.gif)

![the goods lift](imagenes/p2_montacargas.gif)

*A goods lift takes you down from stage two to stage three.*

![stage 3 in full](imagenes/p2_entera_fase3.gif)

*With the keys, without touching the memory and without losing a life: 635,280 points. A program searched for the way.*

## The ending

![the ending](imagenes/p2_final.gif)

*Winning shows `GAME  OVER` and then `TO BE CONTINUED`.*

![no lives left](imagenes/p2_sin_vidas.gif)

*When the lives run out.*
