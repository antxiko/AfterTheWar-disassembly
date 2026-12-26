#!/usr/bin/env python3
"""Jugar a After the War con las teclas, una vuelta del juego cada vez. Lo usan ruta.py, escenas.py, coteja.py y los tests.

Las direcciones son las del listado. Las teclas son las que trae la cinta (0xBE28 en la primera parte, 0xBB92 en la segunda): Q arriba, A
abajo, O izquierda, P derecha, espacio golpear o disparar, GRAPH patada o agacharse, H pausa y ESC abandonar.
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
from maquina import CUADRO, HZ, TECLA, Maquina  # noqa: E402,F401

DE = {"D": "p", "I": "o", "S": "q", "B": "a", "F": "espacio", "G": "graph", "H": "h", "X": "esc"}
MENU = {"a": 0xBCE5, "b": 0xBA1F}
BUCLE = {"a": 0xB5E6, "b": 0xB411}
VOLCADO = {"a": 0xB5E9, "b": 0xB414}                           # justo despues de pasar el bufer a la pantalla
SOLTAR = {"a": 0xDA21, "b": 0xDB05}                            # y antes, a que se suelte todo
PULSAR = {"a": 0xDA2B, "b": 0xDB0F}                            # todo suelto ya: espera a que se pulse una tecla
CLAVE = "11423"


def variables(cara):
    """Los nombres de las variables, de las notas del listado."""
    v = {}
    for f in ("datos_", "programa_"):
        with open(os.path.join(RAIZ, "src", f + cara + ".notes"), encoding="utf-8") as h:
            for ln in h:
                if ln[:2] == "D ":
                    p = ln.split()
                    v[p[3]] = int(p[1], 16)
    return v


V = {c: variables(c) for c in "ab"}
_FOTO = {}


class Juego(Maquina):
    def __init__(self, cara, donde="menu"):
        super().__init__()
        self.cara, self.v = cara, V[cara]
        if cara not in _FOTO:
            self.carga(cara, MENU[cara])
            _FOTO[cara] = self.guarda()
        self.vuelve(_FOTO[cara])
        self.pulsa()
        if donde == "partida":
            self.a_jugar()

    def __getattr__(self, n):
        v = self.__dict__.get("v")
        if v and n in v:
            return self.mem[v[n]]
        raise AttributeError(n)

    def palabra(self, n):
        return self.w(self.v[n])

    def espera_y_pulsa(self, tecla):
        """Donde el programa pide una tecla: espera a que las vea sueltas y pulsa."""
        self.pulsa()
        self.hasta_pc(PULSAR[self.cara])
        self.pulsa(tecla)

    def da_clave(self, texto=CLAVE):
        """Desde el menu, en la segunda parte: 1 y la clave. True si la da por buena."""
        self.pulsa("1")
        self.hasta_pc(0xBA53)
        self.pulsa()
        for c in texto:
            self.espera_y_pulsa(c)
            self.hasta_pc(0xD9F1, 0xDA01, 0xDA4C, 0xD9D6)
        if len(texto) < 5:
            self.espera_y_pulsa("return")
        self.hasta_pc(0xBA56)
        self.pulsa()
        self.resultado = self.z.h << 8 | self.z.l
        return self.hasta_pc(0xBA42, 0xBA5D) == 0xBA42

    def a_jugar(self):
        if self.cara == "b" and not self.claveDada:
            assert self.da_clave()
        else:
            self.pulsa("1")
        self.hasta_pc(BUCLE[self.cara])
        self.pulsa()

    def vuelta(self, t=""):
        """Una vuelta con esas teclas ("DF": derecha y fuego). Devuelve "bucle", "espera" (pide una tecla) o "menu"."""
        self.pulsa(*[DE.get(c, c) for c in t])
        p = self.hasta_pc(BUCLE[self.cara], SOLTAR[self.cara], PULSAR[self.cara], MENU[self.cara])
        if p == SOLTAR[self.cara]:
            self.pulsa()
            p = self.hasta_pc(PULSAR[self.cara])
        return "bucle" if p == BUCLE[self.cara] else "espera" if p == PULSAR[self.cara] else "menu"

    @property
    def puntos_v(self):
        if self.cara == "a":
            a = self.v["puntos"]
            return int("".join(str(x) for x in self.mem[a:a + 4])) * 100
        return self.palabra("puntos") * 10


if __name__ == "__main__":
    for c in "ab":
        g = Juego(c, "partida")
        print(c, "columna", hex(g.palabra("columnaProta")), "vidas", g.vidas, "puntos", g.puntos_v)
        t0 = g.ciclos
        for _ in range(60):
            g.vuelta("D")
        print("   60 vueltas a la derecha: columna", hex(g.palabra("columnaProta")), "decorado", hex(g.palabra("columnaRecorrido")), "%.2f cuadros por vuelta" % ((g.ciclos - t0) / 60 / CUADRO))
        g.hasta_pc(VOLCADO[c])
        g.imagen(2).save(os.path.join(RAIZ, "work", "p_%s.png" % c))
