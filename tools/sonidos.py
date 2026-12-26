#!/usr/bin/env python3
"""Los efectos de sonido: se piden como los pide el programa (A 0xBAA1, B 0xB9C7), se apunta lo que la interrupcion escribe en el PSG cuadro a
cuadro y se sintetiza. No hay musica: nadie mas escribe en el PSG.

Los que duran menos de seis decimas llevan silencio detras hasta llegar a ellas. Uso: sonidos.py carpeta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import CUADRO, HZ  # noqa: E402
from partida import Juego  # noqa: E402

TOCA = {"a": 0xBAA1, "b": 0xB9C7}
# numero: (fichero, que es). Los que el programa no pide (A 2 y 7, B 3 y 4) no estan
EFECTOS = {"a": {0: ("p1_caida", "caen un enemigo o el protagonista"), 1: ("p1_tiro", "tiro del pistolero"), 3: ("p1_golpe_1", "un golpe"),
                 4: ("p1_golpe_2", "otro golpe"), 5: ("p1_estallido", "estalla la bomba"), 6: ("p1_pitido_bomba", "pitido de la bomba, y al elegir una tecla")},
           "b": {0: ("p2_explosion", "explosion"), 1: ("p2_disparo", "disparo del protagonista"), 2: ("p2_bola", "pitido de la bola")}}


def por_cuadros(log, t0, t1):
    out = [[] for _ in range(int((t1 - t0) // CUADRO) + 1)]
    for t, r, v in log:
        if t0 <= t <= t1 and r < 14:                           # el 14 y el 15 son el mando
            out[int((t - t0) // CUADRO)].append((r, v))
    return out


def callado(g, n):
    voz = "A" if g.w(g.v["sonidos"] + 2 * n) & 0x8000 else "B"
    return g.mem[g.palabra("pVoz" + voz)] == 0xFF and not g.mem[g.v["esperaVoz" + voz]]


def efecto(cara, n):
    """[escrituras en el PSG por cuadro] de un efecto, con el resto del juego parado."""
    g = Juego(cara, "partida")
    g.instrucciones(200000)
    g.mem[0xFE00], g.mem[0xFE01] = 0x18, 0xFE                  # jr a si mismo: solo queda la interrupcion
    g.z.a = n
    g.z.iff = 0
    g.llama(TOCA[cara])
    g.z.iff = 1
    g.z.pc = 0xFE00
    g.sonido()
    t0 = g.ciclos
    for _ in range(3000):
        g.instrucciones(3000)
        if callado(g, n):
            return por_cuadros(g.sonido(), t0, g.ciclos)
    raise RuntimeError("no acaba")


def main(c):
    import numpy as np
    from psg_sintesis import MUESTREO, a_mp3, sintetiza
    os.makedirs(c, exist_ok=True)
    for cara in "ab":
        for n, (f, _q) in EFECTOS[cara].items():
            cu = efecto(cara, n)
            w = sintetiza(cu, hz=HZ / CUADRO, psg0={6: 0x1F, 7: 0xBF})
            largo = len(w)
            w = np.concatenate([w, np.zeros(max(int(0.12 * MUESTREO), int(0.6 * MUESTREO) - largo), np.int16)])
            a_mp3(w, os.path.join(c, f + ".mp3"))
            print("%-18s sonido %d  %4d cuadros  %5.2f s  %3d escrituras  pico %d" % (f, n, len(cu), largo / MUESTREO, sum(len(x) for x in cu), int(abs(w).max())))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web/audio")
