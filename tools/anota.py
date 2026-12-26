#!/usr/bin/env python3
"""Hace src/<modulo>.notes de lo escrito a mano (src/*.mano).

"0xB5E0.2" es la instruccion que va dos detras de la de 0xB5E0. A lo escrito a mano se le suma lo que se puede decir leyendo las tablas:
que variable carga o guarda cada instruccion, que dato de su ficha lee cada enemigo y que escrituras caen dentro del propio codigo.
"""
import json
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
from condiciones import Lector  # noqa: E402
from modulos import MODULOS  # noqa: E402
from z80trace import Tracer  # noqa: E402

S, W = os.path.join(RAIZ, "src"), os.path.join(RAIZ, "work")
MANO = {n: [n] for n in MODULOS}
MANO.update({"programa_a": ["programa_a", "detalle_a", "biblioteca_a"], "programa_b": ["programa_b", "detalle_b", "comun_b", "biblioteca_b"]})

# Lo que hay fuera de los listados: la zona de trabajo del BASIC que la biblioteca usa para sus parametros, y variables en la RAM.
RAM = {0xF975: "el valor (o la columna)", 0xF976: "la linea", 0xF977: "el puntero", 0xF97D: "el alto", 0xF97F: "el ancho", 0xFCC1: "EXPTBL, que ranuras estan ampliadas",
       0xFEE4: "el gancho de escribir letras de la BIOS", 0xFFFF: "la ranura secundaria", 0xFA75: "las ranuras de antes", 0xFA76: "la ranura secundaria con RAM",
       0xFA77: "ranuras con RAM en las paginas 0 y 1", 0xFA78: "ranuras con RAM en la pagina 1",
       0x4102: "fila del cursor", 0x4103: "columna del cursor", 0x4104: "las filas del teclado", 0x410F: "numero de la tecla", 0x4110: "su letra",
       0x4111: "cuadros", 0x4113: "tercer byte de los cuadros", 0x4114: "la semilla", 0x411A: "el resto", 0x411C: "la rutina que decide",
       0x411E: "cifras que caben, o 0xC9 al imprimir", 0x411F: "la base", 0x4121: "que mando", 0x4122: "hay signo menos", 0x4123: "con que tecla acabo",
       0x4146: "las cifras tecleadas", 0x4141: "donde salta la interrupcion", 0x4AB0: "el bufer de la ventana", 0x42B0: "lo guardado de debajo de las figuras",
       0x6300: "la tabla de medio byte"}
# Los 16 bytes de la ficha de un enemigo.
FICHA = {"a": {0: "tipo", 1: "donde entra", 2: "altura o lo que avanza", 3: "habilidad", 4: "golpes que aguanta", 5: "su columna", 6: "su columna, el byte alto",
               7: "su altura", 8: "su accion", 9: "su guion", 10: "su guion, el byte alto", 11: "su figura", 12: "su columna en la ventana", 13: "13: siempre 0", 15: "vueltas en pantalla"},
         "b": {0: "tipo", 1: "lo que aguanta", 2: "donde entra", 3: "cada cuanto dispara", 4: "lo que avanza y hacia donde", 5: "su columna", 6: "su columna, el byte alto",
               7: "su columna en la ventana", 8: "su altura", 9: "su blanco", 10: "su blanco, el byte alto", 12: "hacia donde mira", 13: "su paso o su figura", 14: "lo que falta para el disparo"}}


def lee(n):
    r = os.path.join(S, n + ".mano")
    if not os.path.exists(r):
        return []
    with open(r, encoding="utf-8") as f:
        return [x.rstrip("\n") for x in f if x.strip() and not x.startswith("#")]


class Codigo:
    def __init__(self, m):
        self.org = MODULOS[m][0]
        with open(os.path.join(W, m + ".raw"), "rb") as f:
            self.raw = f.read()
        with open(os.path.join(W, m + ".trace.json"), encoding="utf-8") as f:
            tr = json.load(f)
        self.t, self.ini, self.de = Tracer(self.raw, self.org), [], {}
        for k, a, b in tr["blocks"]:
            while k == "c" and a < b:
                n = self.t.ilen(a)
                self.ini.append(a)
                for i in range(n):
                    self.de[a + i] = a
                a += n
        self.orden = {a: i for i, a in enumerate(self.ini)}

    def sitio(self, x):
        """0xB5E0.2 -> la direccion de la segunda instruccion detras."""
        a, _p, n = x.partition(".")
        a = int(a, 16)
        return self.ini[self.orden[a] + int(n)] if n else a


def resuelve(c, lineas, m):
    out = []
    for ln in lineas:
        p = ln.split(None, 2)
        if "." in p[1]:
            try:
                ln = "%s 0x%04x %s" % (p[0], c.sitio(p[1]), p[2])
            except (KeyError, IndexError):
                print("%s: %s no es una instruccion" % (m, p[1]))
                continue
        out.append(ln)
    return out


def automaticos(c, m, lineas, extra):
    va = dict(RAM)
    for ln in lineas + extra:
        p = ln.split(None, 4)
        if p[0] == "D":
            va[int(p[1], 0)] = p[3]
            if p[3] in ("fichas",):
                continue
    hechos = {int(x.split()[1], 0) for x in lineas if x[0] == "C"}
    marca = {int(x.split()[1], 0) for x in lineas if x[0] == "L"}
    cara = m[-1]
    out = []
    enem = {"a": (0xC13E, 0xC7F8), "b": (0xBE94, 0xCC1F)}.get(cara, (0, 0))
    for a in c.ini:
        op = c.raw[a - c.org]
        op2 = c.raw[a - c.org + 1] if a - c.org + 1 < len(c.raw) else 0
        v = None
        if op in (0x3A, 0x2A, 0x32, 0x22, 0x21, 0x01, 0x11):
            v = c.t.word(a + 1)
        elif op == 0xED and op2 in (0x4B, 0x5B, 0x43, 0x53, 0x7B, 0x73):
            v = c.t.word(a + 2)
        elif op in (0xDD, 0xFD) and op2 in (0x21, 0x2A, 0x22):
            v = c.t.word(a + 2)
        if a in hechos:
            continue
        guarda = op in (0x32, 0x22) or (op == 0xED and op2 in (0x43, 0x53, 0x73)) or (op in (0xDD, 0xFD) and op2 == 0x22)
        if v is not None and v in va and v >= 0x4000:
            out.append("C 0x%04x %s%s" % (a, "a " if guarda else "", va[v]))
        elif v is not None and v in c.de and guarda:
            out.append("C 0x%04x escribe dentro de la instruccion de 0x%04X" % (a, c.de[v]))
        elif op == 0xDD and m[:8] == "programa" and enem[0] <= a < enem[1]:
            d = None
            if op2 == 0xCB:
                d = c.raw[a - c.org + 2]
            elif op2 in ({0x34, 0x35, 0x36, 0x46, 0x4E, 0x56, 0x5E, 0x66, 0x6E, 0x7E, 0x86, 0x96, 0xAE, 0xB6, 0xBE} | set(range(0x70, 0x78))):
                d = c.raw[a - c.org + 2]
            if d in FICHA[cara]:
                out.append("C 0x%04x %s%s" % (a, "a " if op2 in range(0x70, 0x78) or op2 == 0x36 else "", FICHA[cara][d]))
    _ = marca
    return out


TECLA = {"tecla_golpe": "golpear", "tecla_patada": "la patada", "tecla_arriba": "arriba", "tecla_abajo": "abajo", "tecla_izquierda": "izquierda",
         "tecla_derecha": "derecha", "tecla_disparo": "disparar", "tecla_agacharse": "agacharse"}


def condiciones(c, m, lineas, extra):
    """De que depende cada salto con condicion, y a donde van los que z80dasm deja como $+n."""
    nom, eti = {}, {}
    for ln in lineas + extra:
        p = ln.split(None, 4)
        if p[0] == "D" and int(p[2], 0) - int(p[1], 0) <= 2:
            nom[int(p[1], 0)] = p[3]
        elif p[0] == "L":
            eti[int(p[1], 0)] = p[2]
    for d, n in RAM.items():
        nom.setdefault(d, n)
    with open(os.path.join(W, m + ".trace.json"), encoding="utf-8") as f:
        saltos = set(json.load(f)["entries"])
    tras = {}
    for d, n in eti.items():
        if n in TECLA:
            tras[d] = (None, ("si no se pulsa " + TECLA[n], "si se pulsa " + TECLA[n]), None)
        elif n == "mira_tecla":
            tras[d] = (None, ("si no esta pulsada", "si esta pulsada"), None)
        elif n == "compara_hl_de":
            tras[d] = "compara"
        elif n == "distancia":
            tras[d] = ("lo que los separa", None, None)
        elif n == "con_habilidad":
            tras[d] = (None, None, ("si el azar no baja de su habilidad", "si el azar es menor que su habilidad"))
        elif n == "columna_en_ventana":
            tras[d] = ("la columna en la ventana", None, None)
        elif n == "busca_blanco":
            tras[d] = (None, None, ("si no da en nada", "si da en un blanco"))
        elif n in ("blanco_libre",):
            tras[d] = (None, None, ("si lo hay", "si no lo hay"))
    ficha = {k: v for k, v in FICHA.get(m[-1], {}).items()} if m[:8] == "programa" else {}
    sitios = {int(x.split()[1], 0): x.split()[3] for x in lineas + extra if x[0] == "D"}
    con = Lector(c, nom, ficha, saltos, tras, eti, sitios).lee()
    hechos = {int(x.split()[1], 0) for x in lineas if x[0] == "C"}
    out = []
    for a in c.ini:
        op = c.raw[a - c.org]
        t = con.get(a)
        if op in (0x18, 0x20, 0x28, 0x30, 0x38):
            d = a + 2 + (c.raw[a - c.org + 1] ^ 128) - 128
            if not -128 < d - a - 2 < 0x7E and False:
                t = t
            if d in eti and d < a - 40 or d in eti and d > a + 40:
                t = "%s%s" % (t + ": " if t else "", "a " + eti[d])
        if t and a not in hechos:
            out.append("C 0x%04x %s" % (a, t))
    return out


SONIDOS = {"a": {0: "la caida", 1: "el tiro", 5: "el estallido", 6: "la bomba"}, "b": {0: "la explosion", 1: "el disparo", 2: "la bola"}}


def giros(c, m, lineas):
    """Las frases hechas del Z80: cuantas veces da un bucle, la palabra que se saca de una tabla, los puertos del VDP y lo que se pide a una rutina."""
    hechos = {int(x.split()[1], 0) for x in lineas if x[0] == "C"}
    eti = {int(x.split()[1], 0): x.split()[2] for x in lineas if x[0] == "L"}
    out, ini = [], c.ini
    B = lambda i: c.raw[ini[i] - c.org:ini[i] - c.org + 4]  # noqa: E731
    veces, vdp = None, 0
    for i, a in enumerate(ini):
        b, t = B(i), None
        if a in eti and i and a != ini[i - 1] + c.t.ilen(ini[i - 1]):
            veces = None
        if b[0] == 0x06:
            veces = b[1]
        elif b[0] == 0x10 and veces is not None:
            t = "%d veces" % veces
            veces = None
        elif b[0] in (0xCD, 0x41, 0x47, 0xC1) and b[0] != 0xCD:
            veces = None
        if b[0] == 0xD3 and b[1] == 0x99:
            t, vdp = ("al VDP: el byte bajo de la direccion, o el valor", 1) if not vdp else ("y el byte alto, o el numero de registro", 0)
        elif b[0] == 0xD3 and b[1] == 0x98:
            t, vdp = "a la VRAM", 0
        elif b[0] == 0xDB and b[1] == 0x98:
            t = "de la VRAM"
        elif i + 3 < len(ini) and b[0] == 0x7E and B(i + 1)[0] == 0x23 and B(i + 2)[0] == 0x66 and B(i + 3)[0] == 0x6F:
            t = "HL = la palabra que hay ahi"
        elif b[0] in (0xA7, 0xB7) and i + 1 < len(ini) and B(i + 1)[0] == 0xED and B(i + 1)[1] in (0x42, 0x52):
            t = "sin acarreo, para restar"
        elif b[0] == 0x3E and i + 1 < len(ini):
            for k in (1, 2, 3):
                if i + k < len(ini) and B(i + k)[0] in (0xCD, 0xC3):
                    q = eti.get(B(i + k)[1] | B(i + k)[2] << 8, "")
                    if q == "toca_sonido" and b[1] in SONIDOS.get(m[-1], {}):
                        t = "el sonido de " + SONIDOS[m[-1]][b[1]]
                    elif q in ("dibuja_figura",):
                        t = "la figura %d" % (b[1] & 127)
                    elif q == "pausa_veces":
                        t = "%d veces 27 milisegundos" % b[1]
                    break
                if i + k >= len(ini) or B(i + k)[0] not in (0x01, 0x11, 0x21, 0x1E, 0x16):
                    break
        if t and a not in hechos:
            out.append("C 0x%04x %s" % (a, t))
    return out


def main():
    for m, fs in MANO.items():
        c = Codigo(m)
        pro, puestas = [], set()
        for f in fs:                                           # lo del fichero de cada parte manda sobre lo comun
            for ln in resuelve(c, lee(f), m):
                p = ln.split(None, 2)
                k = (p[0], int(p[1], 16))
                if f != fs[0] and k in puestas:
                    continue
                pro.append((f, k, ln))
            puestas |= {k for g, k, _l in pro if g == f}
        L = [x[2] for x in pro]
        extra = lee("datos_" + m[-1]) if m[:8] == "programa" else []
        L += automaticos(c, m, L, extra)
        if m[:8] == "programa":
            L += condiciones(c, m, L, extra)
            L += giros(c, m, L)
        with open(os.path.join(S, m + ".notes"), "w", encoding="utf-8", newline="\n") as f:
            f.write("# Generado por tools/anota.py a partir de src/*.mano. No se edita.\n" + "\n".join(L) + "\n")


if __name__ == "__main__":
    main()
