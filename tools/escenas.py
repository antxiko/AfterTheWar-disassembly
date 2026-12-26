#!/usr/bin/env python3
"""Los GIF jugados: el juego ejecutado (tools/maquina.py) con las teclas de tests/ruta_*.json o con las de cada escena, una imagen por volcado de
la ventana (dos en la segunda parte: el sprite del disparo se quita al volcar) y cada una con los ciclos que ha durado. tools/coteja.py
comprueba que esas pantallas son, byte a byte, las que salen de dibujar la cinta.

En la memoria no se cambia nada en ninguna.

Uso: escenas.py carpeta [escena ...]
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pantalla import a_imagen  # noqa: E402
from partida import BUCLE, CLAVE, DE, HZ, MENU, PULSAR, RAIZ, SOLTAR, VOLCADO, Juego  # noqa: E402

LEE = 1.8                                                      # segundos que se deja leer un mensaje que espera una tecla
FICHAS = {"a": (0xBF62, 3), "b": (0x672A, 4)}
DATOS = {"a": "vidas energiaProta accion accionForzada balaPaso hayPistola quedaTiempo golpeEnemigo rotuloFase".split(),
         "b": "vidas energia arma piernas muriendo recarga hayRobot decoradoParado montacargas bolaCuenta misilVuelo cargador lado compuerta robotRevienta".split()}


class Camara:
    def __init__(self):
        self.im, self.t, self.info, self.extra = [], [], [], 0.0

    def __call__(self, g, lee=0.0):
        if not g.vr[1] & 0x40:                                 # la pantalla, apagada: el primer volcado de cada partida
            return
        self.im.append(g.indices().copy())
        self.t.append(g.ciclos / HZ + self.extra)
        d = {k: getattr(g, k) for k in DATOS[g.cara]}
        d["columna"], d["prota"] = g.palabra("columnaRecorrido"), g.palabra("columnaProta")
        d["lleno"] = g.palabra("pFondoGuardado")
        a, n = FICHAS[g.cara]
        d["fichas"] = [tuple(g.mem[a + 16 * k:a + 16 * k + 16]) for k in range(n)]
        d["tipos"] = {f[0] & 127 for f in d["fichas"] if f[0] & 128}
        self.info.append(d)
        self.extra += lee

    def trozo(self, a, b):
        c = Camara()
        a = max(0, a)
        c.im, c.t, c.info = self.im[a:b], self.t[a:b], self.info[a:b]
        return c

    def guarda(self, ruta, escala=2, cola=1.0):
        """Las imagenes iguales seguidas se juntan. El GIF cuenta en centesimas: se redondea el tiempo acumulado."""
        t = [x - self.t[0] for x in self.t] + [self.t[-1] - self.t[0] + cola]
        ims, ini = [], []
        for k, p in enumerate(self.im):
            if not ims or (p != ims[-1]).any():
                ims.append(p)
                ini.append(round(t[k] * 100))
        ini.append(round(t[-1] * 100))
        ok, ot = [], []
        for k, p in enumerate(ims):
            if ini[k + 1] - ini[k] >= 2:
                ok.append(a_imagen(p, escala))
                ot.append(ini[k])
        ot.append(ini[-1])
        ot[0] = 0
        ok[0].save(ruta, save_all=True, append_images=ok[1:], duration=[10 * (b - a) for a, b in zip(ot, ot[1:])], loop=0, disposal=1, optimize=False)
        print("%-30s %4d imagenes %6.1f s %6d KB" % (os.path.basename(ruta), len(ok), ot[-1] / 100, os.path.getsize(ruta) // 1024), flush=True)


def sigue(g, c, t=""):
    """Una vuelta, con sus imagenes. Devuelve "bucle", "espera" o "menu"."""
    g.pulsa(*[DE.get(x, x) for x in t])
    fines = (BUCLE[g.cara], PULSAR[g.cara], MENU[g.cara])
    soltar = SOLTAR[g.cara]
    prima, n = (0xB6C0,) if g.cara == "a" else (), 0           # la cuenta de la prima de tiempo pinta sin volcar
    while True:
        p = g.hasta_pc(VOLCADO[g.cara], *fines, *prima, soltar)
        if p == soltar:                                        # un mensaje: espera primero a que se suelte todo
            g.pulsa()
            continue
        if p in prima:
            n += 1
            if c is not None and n % 24 == 0:
                c(g)
            continue
        if p == VOLCADO[g.cara]:
            if c is not None:
                c(g)
            continue
        if p == fines[0]:
            if c is not None and g.cara == "b":
                c(g)
            return "bucle"
        return "espera" if p == fines[1] else "menu"


def ruta(nombre):
    with open(os.path.join(RAIZ, "tests", "ruta_%s.json" % nombre), encoding="utf-8") as f:
        return [t for t, n in json.load(f) for _ in range(n)]


def mensajes(g, c, r, n=6):
    """Los mensajes que esperan una tecla, hasta que vuelve al menu."""
    for _ in range(n):
        if r != "espera":
            break
        c(g, LEE)
        g.pulsa("z")
        while True:
            p = g.hasta_pc(SOLTAR[g.cara], MENU[g.cara])
            if p == MENU[g.cara]:
                g.pulsa()
                return
            g.pulsa()
            p = g.hasta_pc(PULSAR[g.cara], MENU[g.cara])
            if p == PULSAR[g.cara]:
                break


_G = {}


def grabada(cara):
    """La partida entera de una parte, con los mensajes del final."""
    if cara not in _G:
        g, c, r = Juego(cara, "partida"), Camara(), "bucle"
        for t in ruta(cara):
            r = sigue(g, c, t)
            if r != "bucle":
                break
        assert r == "espera", "no acaba en el mensaje: " + r
        c.fin = len(c.im)
        mensajes(g, c, r)
        _G[cara] = c
    return _G[cara]


def primera(c, cuando, desde=0):
    for k in range(desde, len(c.info)):
        if cuando(c.info[k]):
            return k
    raise SystemExit("no sale en la partida")


def cuando(cara, si, antes=12, despues=50, desde=0):
    def f():
        c = grabada(cara)
        i = primera(c, si, desde if isinstance(desde, int) else primera(c, desde))
        return c.trozo(i - antes, i + despues)
    return f


def rato(cara, tipo, fase=None, antes=6, despues=14, tope=260):
    """El rato mas largo con un enemigo de ese tipo."""
    def f():
        c, mejor, k = grabada(cara), (0, 0), 0

        def ve(x):
            return tipo in x["tipos"] and (fase is None or fase[0] <= x["columna"] <= fase[1])
        while k < len(c.info):
            i = k
            while k < len(c.info) and ve(c.info[k]):
                k += 1
            if k - i > mejor[1] - mejor[0]:
                mejor = (i, k)
            k += 1
        i, j = mejor
        assert j > i, (cara, tipo, fase)
        return c.trozo(max(i, j - tope) - antes, j + despues)
    return f


def fase(cara, n):
    """La fase entera, a tamano real."""
    def f():
        c = grabada(cara)
        lim = [0, 0x141, 0x281, 0x3C1]
        i = primera(c, lambda x: x["columna"] >= lim[n - 1]) if n > 1 else 0
        j = primera(c, lambda x: x["columna"] >= lim[n]) if n < 3 else c.fin
        return c.trozo(i, j)
    f.escala = 1
    return f


# -------------------------------------------------------- las que no salen de la partida
def elige(cara, tecla):
    """El menu y la eleccion de teclas (2) o de mando (3)."""
    def f():
        g, c = Juego(cara), Camara()
        espera, otra = {"a": (0xBD88, 0xBCE5), "b": (0xBAF9, 0xBA1F)}[cara]
        g.instrucciones(400000)
        g.hasta_pc(MENU[cara])
        c(g, 1.0)
        g.pulsa(tecla)
        for k in ("q", "a", "o", "p", "espacio", "graph", "h", "esc")[0 if tecla == "2" else 4:]:
            g.hasta_pc(espera)
            c(g, 0.6)
            g.pulsa(k)
            g.hasta_pc({"a": 0xBD40 if tecla == "3" else 0xBD79, "b": 0xBABB if tecla == "3" else 0xBAEF}[cara])
            g.pulsa()
        g.hasta_pc(otra)
        c(g, 1.0)
        return c
    return f


def clave(*textos):
    def f():
        g, c = Juego("b"), Camara()
        g.instrucciones(400000)
        g.hasta_pc(MENU["b"])
        c(g, 0.8)
        g.pulsa("1")
        g.hasta_pc(0xBA53)
        for texto in textos:
            g.pulsa()
            for q in texto:
                g.hasta_pc(PULSAR["b"])
                c(g, 0.35)
                g.pulsa(q)
                g.hasta_pc(0xD9F1)
                g.pulsa()
            g.hasta_pc(0xBA56)
            c(g, 0.7)
            if g.hasta_pc(0xBA42, 0xBA5D) == 0xBA42:
                g.hasta_pc(VOLCADO["b"])
                for _ in range(8):
                    sigue(g, c)
                break
            g.hasta_pc(0xBA53)
        return c
    return f


def quieto(cara, veces, si, antes=20, despues=0, teclas=()):
    """Nada pulsado (despues de esas teclas) hasta que pasa algo."""
    def f():
        g, c = Juego(cara, "partida"), Camara()
        r = "bucle"
        for t, n in teclas:
            for _ in range(n):
                r = sigue(g, c, t) if r == "bucle" else r
                if len(c.im) > 800:
                    c = c.trozo(400, len(c.im))
        for _ in range(veces):
            if r != "bucle" or si(c.info[-1] if c.info else {}):
                break
            r = sigue(g, c)
            if len(c.im) > 400:
                c = c.trozo(200, len(c.im))
        for _ in range(despues):
            if r != "bucle":
                break
            r = sigue(g, c)
        c = c.trozo(len(c.im) - antes - despues * (2 if cara == "b" else 1), len(c.im))
        if r == "espera":
            mensajes(g, c, r)
        return c
    return f


def guion(cara, *pasos):
    def f():
        g, c = Juego(cara, "partida"), Camara()
        for t, n in pasos:
            for _ in range(n):
                sigue(g, c, t)
        return c
    return f


def pistola():
    """Otra partida, tests/ruta_a_pistola.json: igual que la entera hasta el tercer pistolero, y ahi atras a golpearlo."""
    g, c = Juego("a", "partida"), Camara()
    for t in ruta("a_pistola"):
        sigue(g, c, t)
    return c.trozo(len(c.im) - 68, len(c.im))


def sin_gigante():
    """tests/ruta_a_sin_gigantes.json: con tres enemigos en pantalla, el gigante de la fase 2 no sale."""
    g, c = Juego("a", "partida"), Camara()
    for t in ruta("a_sin_gigantes"):
        sigue(g, c, t)
        if g.palabra("columnaRecorrido") >= 0x2A8:
            break
    return c.trozo(primera(c, lambda x: x["columna"] >= 0x272), len(c.im))


ESCENAS = {
    "p1_elige_teclas": elige("a", "2"), "p1_elige_mando": elige("a", "3"),
    "p1_movimientos": guion("a", ("", 4), ("D", 6), ("S", 1), ("", 10), ("DS", 1), ("", 11), ("B", 4), ("", 2), ("F", 1), ("", 6), ("FB", 1), ("", 4), ("FI", 1), ("", 6), ("G", 1), ("", 6),
                            ("GD", 1), ("", 6), ("GS", 1), ("", 11), ("I", 6), ("", 6)),
    "p1_rotulo_fase": cuando("a", lambda x: x["rotuloFase"] == 1, 2, 40),
    "p1_luchador": rato("a", 1, (0, 0x13F)), "p1_bomba": rato("a", 4, (0, 0x27F)), "p1_pistolero": rato("a", 2, (0x181, 0x27F), tope=110),
    "p1_tiro": cuando("a", lambda x: x["balaPaso"] == 1, 8, 24), "p1_pierde_la_pistola": pistola,
    "p1_gigante_1": rato("a", 3, (0x140, 0x140), tope=400), "p1_gigante_2": rato("a", 3, (0x280, 0x280), tope=400), "p1_gigante_3": rato("a", 3, (0x3C0, 0x3C0), tope=400),
    "p1_sin_gigante": sin_gigante,
    "p1_sin_vidas": quieto("a", 0, lambda x: False, 50, teclas=(("D", 6000),)),
    "p1_sin_tiempo": quieto("a", 7000, lambda x: False, 40),
    "p1_entera_fase1": fase("a", 1), "p1_entera_fase2": fase("a", 2), "p1_entera_fase3": fase("a", 3),
    "p2_elige_teclas": elige("b", "2"), "p2_clave": clave("12345", CLAVE),
    "p2_movimientos": guion("b", ("", 4), ("D", 8), ("S", 6), ("B", 6), ("F", 6), ("", 3), ("FS", 7), ("", 12), ("FB", 6), ("G", 4), ("GF", 5), ("G", 2), ("GD", 6), ("", 3), ("I", 8), ("F", 4), ("", 6)),
    "p2_platillo": rato("b", 5, (0, 0x13F), tope=200), "p2_torreta": rato("b", 4, tope=160), "p2_soldados": rato("b", 3, (0x180, 0x27E), tope=260),
    "p2_bola": cuando("b", lambda x: x["bolaCuenta"], 6, 110), "p2_misil": cuando("b", lambda x: 0x80 <= x["misilVuelo"] < 0xFF, 40, 40),
    "p2_robot_1": rato("b", 1, (0x140, 0x140), tope=420, despues=30), "p2_robot_2": rato("b", 1, (0x27F, 0x27F), tope=500, despues=30), "p2_robot_3": rato("b", 1, (0x3C0, 0x3C0), tope=500, despues=30),
    "p2_montacargas": cuando("b", lambda x: x["montacargas"], 10, 220), "p2_zancudo": rato("b", 2, tope=200),
    "p2_se_desborda": cuando("b", lambda x: x["lleno"] > 0x4C00, 16, 34),
    "p2_sin_vidas": quieto("b", 0, lambda x: False, 90, teclas=(("D", 6000),)), "p2_sin_tiempo": quieto("b", 9000, lambda x: False, 60),
    "p2_entera_fase1": fase("b", 1), "p2_entera_fase2": fase("b", 2), "p2_entera_fase3": fase("b", 3),
}


def final(cara):
    def f():
        c = grabada(cara)
        k = c.fin - 150
        if cara == "a":                                        # desde un poco antes de que empiece la cuenta
            k = primera(c, lambda x: x["prota"] >= 0x3B8) - 40
        return c.trozo(k, len(c.im))
    return f


ESCENAS["p1_final"] = final("a")
ESCENAS["p2_final"] = final("b")


def main(carpeta, nombres):
    os.makedirs(carpeta, exist_ok=True)
    for n in nombres or ESCENAS:
        f = ESCENAS[n]
        f().guarda(os.path.join(carpeta, n + ".gif"), getattr(f, "escala", 2))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web/gif", sys.argv[2:])
