#!/usr/bin/env python3
"""Los mapas de las dos partes: las tres fases enteras, una debajo de otra, con cada enemigo en la columna por la que entra.

El decorado lo monta tools/pintor.py desde la cinta (tools/coteja.py comprueba que es el del juego) y los enemigos salen de las listas de A
0xBF9A y B 0xBF2C. Van tenidos de un color por clase para distinguirlos; en el juego son grises como todo lo demas.
Uso: mapas.py carpeta
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pintor as P  # noqa: E402
from formatos import ALTO, signo  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402
from vdp import PALETA  # noqa: E402

COL = {"amarillo": (245, 214, 74), "cian": (90, 230, 240), "rojo": (255, 120, 110), "verde": (120, 230, 130), "rosa": (245, 150, 230)}
# tipo: (letra, color, nombre en espanol, nombre en ingles)
CLASES = {"a": {1: ("L", "amarillo", "luchador; el numero, los golpes que aguanta", "fighter; the number is the hits it takes"),
                2: ("P", "cian", "pistolero, que llega por detras; los golpes que aguanta", "gunman, coming from behind; the hits it takes"),
                3: ("G", "rojo", "gigante; la energia que tiene", "giant; its energy"),
                4: ("B", "verde", "bomba", "bomb")},
          "b": {1: ("R", "rojo", "robot; lo que aguanta cada una de sus partes", "robot; what each of its parts takes"),
                2: ("Z", "rosa", "zancudo; los disparos que aguanta", "walker; the shots it takes"),
                3: ("S", "amarillo", "soldado; los disparos que aguanta. La flecha, hacia donde corre", "soldier; the shots it takes. The arrow, the way it runs"),
                4: ("T", "verde", "torreta del techo; los disparos que aguanta", "ceiling turret; the shots it takes"),
                5: ("P", "cian", "platillo; los disparos que aguanta. La flecha, hacia donde vuela", "saucer; the shots it takes. The arrow, the way it flies")}}
TXT = {"es": {"a": "PRIMERA PARTE", "b": "SEGUNDA PARTE", "fase": "FASE %d", "col": "columna"},
       "en": {"a": "PART ONE", "b": "PART TWO", "fase": "PHASE %d", "col": "column"}}


def letra(t):
    for f in ("C:/Windows/Fonts/consolab.ttf", "DejaVuSansMono-Bold.ttf"):
        try:
            return ImageFont.truetype(f, t)
        except OSError:
            continue
    return ImageFont.load_default()


def figuras(cara, s):
    """(columna, [(figura, dx, y)], etiqueta) de una salida de enemigo."""
    c, t = s[0], s[1]
    if cara == "a":
        _c, t, dx, y, hab, vida = s
        dx = signo(dx)
        if t == 1:
            return c, [(0x14, dx, 0x20)], "L%d" % vida
        if t == 2:
            return c + dx, [(0x21 if hab & 1 else 0x1E, 0, 0x20)], "P%d>" % vida
        if t == 3:
            return c + dx, [(0x2C, 0, 0x10)], "G%d" % vida
        return c + dx, [(0x3A, 0, y)], "B"
    _c, t, vida, dx, cada, av = s
    if t == 1:
        v = [(0x0B, 0, 34), (0x0C, 0, 34), (0x0C, 0, 34), (0x10, -2, 42)]
        if dx:                                                 # los de las fases 2 y 3 llevan piloto; su dato 2 dice cual es
            v = [(0x13, 0, 34)] + v
        return c - 1, v, "R%d" % cada
    if t == 2:
        return c - 1, [(0x12, 2, 50), (0x0F, 0, 18), (0x0D, 0, 18)], "Z%d" % vida
    dx = signo(dx)
    m = av & 128
    fl = ">" if dx < -40 else "<"
    if t == 3:
        return c + dx, [(0x19 | (0x80 if av < 128 else 0), 0, 0x34)], "S%d%s" % (vida, fl)
    if t == 4:
        return c + dx, [(0x1F, 0, 16), (0x22 | m, 0, 16)], "T%d" % vida
    return c + dx, [(0x24, 0, 0x20), (0x21 | (0x80 if fl == ">" else 0), 0, 0x20)], "P%d%s" % (vida, fl)


def mapa(cara, idioma):
    c, t = P.cinta(cara), TXT[idioma]
    f1, f2 = letra(13), letra(20)
    mar, cab, alto_f = 24, 40, 24 + 32 + ALTO + 34
    leyenda = 22 * len(CLASES[cara]) + 14
    im = Image.new("RGB", (1280 + 2 * mar, cab + 3 * alto_f + leyenda), (24, 24, 28))
    d = ImageDraw.Draw(im)
    d.text((mar, 8), "AFTER THE WAR - " + t[cara], font=f2, fill=(255, 255, 255))
    gris, negro = PALETA[14], PALETA[1]
    for z in range(3):
        y0 = cab + z * alto_f
        ini = c.p["zonas"][z][0]
        fondo = P.recorrido(cara, z)
        rgb = np.where(fondo[:, :, None], np.array(gris, np.uint8) // 2 + 20, np.array(negro, np.uint8)).astype(np.uint8)
        eti = []
        fin = 0x3C0 if z == 2 else c.p["zonas"][z + 1][0]
        sal = [s for s in c.salidas(z)[0] if s[0] < fin]
        jefe = [s for s in (c.salidas(z)[0]) if s[0] == fin]
        for s in sal + jefe:
            x, figs, e = figuras(cara, s)
            color = CLASES[cara][s[1]][1]
            x -= ini
            x = min(max(x, 0), 306 if s[1] != 1 or cara == "a" else 300)
            for n, dx, y in figs:
                a, b = (q[150:, :] for q in P.suelta(cara, [(n, 0, y)]))
                for yy, xx in zip(*np.nonzero((b[:ALTO] == 0))):
                    X = 4 * (x + dx - 80) + xx
                    if 0 <= X < 1280:
                        rgb[yy, X] = COL[color] if a[yy, xx] else (0, 0, 0)
            eti.append((4 * x, e, color))
        d.text((mar, y0), t["fase"] % (z + 1), font=f2, fill=(255, 255, 255))
        d.text((mar + 120, y0 + 5), "%s 0x%03X - 0x%03X" % (t["col"], ini, fin), font=f1, fill=(170, 170, 180))
        im.paste(Image.fromarray(rgb), (mar, y0 + 56))
        ocupado = [-99] * 4
        filas = (y0 + 40, y0 + 56 + ALTO + 1, y0 + 26, y0 + 56 + ALTO + 15)
        for x, e, color in sorted(eti):
            fila = next((k for k in range(4) if x > ocupado[k]), 3)
            ocupado[fila] = x + 8 * len(e) + 2
            d.text((mar + x, filas[fila]), e, font=f1, fill=COL[color])
    y = cab + 3 * alto_f + 4
    for _t, (l, color, es, en) in CLASES[cara].items():
        d.text((mar, y), l, font=f1, fill=COL[color])
        d.text((mar + 24, y), es if idioma == "es" else en, font=f1, fill=(220, 220, 225))
        y += 22
    return im


def main(c):
    os.makedirs(c, exist_ok=True)
    for cara, n in (("a", "mapa_parte1"), ("b", "mapa_parte2")):
        for idioma, suf in (("es", ""), ("en", "_en")):
            im = mapa(cara, idioma)
            im.save(os.path.join(c, n + suf + ".png"), optimize=True)
            im.resize((im.width // 2, im.height // 2), Image.BOX).save(os.path.join(c, n + suf + "_peq.png"), optimize=True)
        print(n, im.size)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web/imagenes")
