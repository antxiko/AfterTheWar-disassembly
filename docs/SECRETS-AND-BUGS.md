# Secrets and bugs

## The loader that wipes itself out

At the end of loading side A, a scrap of program puts the game in its place with a single copy instruction, `ldir`. The count is wrong: it asks for 629 bytes too many, **and among what it overwrites is the very instruction doing the copying** (0xDC15 in `mudanza_a.asm`).

It ought to crash, but it does not: the byte that lands on it is a 0x80, which turns `ldir` into two harmless operations. **The copy stops by itself and the program carries on as if nothing had happened.** We tried another byte there, 0xC9, and the game no longer starts. On side B the count is right.

## The giants that never show up

![the giant does not come out](imagenes/p1_sin_gigante.gif)

Only three enemies fit in the game at a time, and the giants have no reserved place. **If three enemies are still on screen when you reach the one in stage 2 or the one in stage 3, the giant does not come out** and you just walk on (0xBF25 in `programa_a.asm`). One of our games finishes part one without seeing either of them, and gets the code.

## Win part one and read "time is up"

![the ending of part one](imagenes/p1_final.gif)

Whoever beats the last giant reads `SE ACABO EL TIEMPO`, "time is up". The message is chosen by looking at a processor register, and what is in it is the letter of the last key pressed (0xB660 in `programa_a.asm`). The code comes up afterwards.

## Those who get away score too

In part two the soldiers and the turrets give their points when they leave the screen, whether you brought them down or not. And before each robot the game removes any that are left, and they count as brought down (0xB579 in `programa_b.asm`). **Walking to the first robot without firing once makes 15,630 points**, and as many again in each life.

## The fighter who learns

If you take too long, the first fighters become almost perfect: after 256 passes on screen their skill jumps from around 80 to 255. [It is in part one](PART-ONE.html).

## The code, and the nine that does not exist

The code is always **11423** and no other works: we tried all 177,156 possible answers with the game's own routine. But that routine **does not understand the digit 9**: when it meets one it stops reading (0xDA31 in `programa_b.asm`). As the code has none, it does not show.

## Two soldiers with the same life

An enemy gives up its slot as soon as its energy reaches zero, even if it has not fallen yet. If another comes in right then, **the two share the energy**, and one may end up with 255 shots instead of its own. Seen in play, with the cause checked in the routine.

## Too many explosions

![the screen gets dirty](imagenes/p2_se_desborda.gif)

What each figure covers is kept in a corner of 2,048 bytes, and nobody checks whether it fits. Part two gets to 2,504, and **what is left over lands at the top of the screen** as rubbish, until the scenery pushes it out (0x42B0).

## 655,350 and start again

The points of part two are kept in 16 bits, counted in tens. **After 655,350 comes 0** (0xB549 in `programa_b.asm`), and spending two lives in stage three is enough to get there.

## Remains of other computers

- **From the Amstrad CPC.** Part one still holds a piece of the sound routine that talks to the chip through the ports of an Amstrad CPC (0xB500 in `datos_a.asm`). Nobody uses it. That the MSX version came from that one is a guess of ours.
- **From the Spectrum.** The loading screen is in the exact format of its display, and the program puts it where a Spectrum would have it before moving it to the MSX screen. The colours of the panels come in its format too.

## What was left on the tape

![the panel of part one](imagenes/marcador_1.png)

![the one of part two](imagenes/marcador_2.png)

- **The panels were saved in the middle of a game**: 5,500 points and 2:29:7 on the first; 5,432 on the second.
- Part one has `DINAMIC 1989` written for its menu, but it only paints seven texts out of eight and **it is never seen** (0xBE3B).
- Two texts from an earlier panel, `000000 0:00:0` and seven balls (0xBB94).
- A piece of a large drawing, repeated in both parts, that belongs to nothing in the game.
- A way out to the MSX that waits for P, G or R, and that no key can reach.
