#!/usr/bin/env python3
"""Las imagenes fijas y las animaciones sueltas, dibujadas desde la cinta (tools/pintor.py, tools/formatos.py). Los mapas, en tools/mapas.py.

Las animaciones de la primera parte salen de los guiones del juego (0xB8F8 y siguientes), con lo que avanzan y suben en cada vuelta; las de la
segunda, de las tablas que se citan. Cada imagen dura lo que una vuelta del juego, la media de las partidas enteras de tests/ruta_*.json.
Uso: imagenes.py carpeta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np  # noqa: E402
import mapas  # noqa: E402
import pintor as P  # noqa: E402
from formatos import guion  # noqa: E402
from pantalla import a_imagen  # noqa: E402

VUELTA = {"a": 0.144, "b": 0.142}                              # segundos por vuelta: tests/test_juego.py, test_ritmo


def de_guion(quien, n, quieto=False, sigue=0):
    """Los cuadros de una accion: [[(figura, columna, linea)]]. quieto: sin avanzar, para las que se repiten andando."""
    out, x, y = [], 0, 0
    for f, ve, dx, dy, _g in guion(quien, n):
        x, y = (0 if quieto else x + dx), y + dy
        out.append([(f, x, y)] if ve else [])
    return out + [out[-1]] * sigue


def veces(cu, n):
    return [x for x in cu for _ in range(n)]


def robot(postura=None, alto=0, compuerta=0, piloto=None, sin_lanza=False, costado=False):
    """El robot como lo monta B 0xC40C: piloto, cuerpo, patas, costado y lanzamisiles. postura, de 0 a 16; o alto, de 0 a 2."""
    m = P.cinta("b").m
    if postura is None:
        a, y = alto, 34 - 8 * alto
    else:
        a = m[0xC698 + postura]
        y = 18 + {7: 2, 13: 2, 8: 4, 14: 4}.get(a, 0)
    v = [(0x12 + piloto[0], 0, y + piloto[1])] if piloto else []
    v += [(0x0B, 0, y), (0x0B + m[0xC6C5 + 2 * a], 0, y), (0x0B + m[0xC6C6 + 2 * a], 0, y)]
    if costado:
        v.append((0x11, 0, y))
    if not sin_lanza:
        r = m[0xC6AE + compuerta]
        v.append((0x10, (r - 256 if r > 127 else r) - 2, y + 8))
    return v


def zancudo(postura, abajo=0):
    """B 0xC784: el platillo, 32 lineas por debajo del sitio de la ficha, y las patas del robot."""
    m = P.cinta("b").m
    a = m[0xC698 + postura]
    return [(0x12 + abajo, 2, 50), (0x0B + m[0xC6C5 + 2 * a], 0, 18), (0x0B + m[0xC6C6 + 2 * a], 0, 18)]


def prota(piernas, arma, reves=False):
    r = 0x80 if reves else 0
    return [(0x07 + piernas | r, 0, 0), (arma | r, 0, 8 if piernas == 3 else 0)]


def explota(ini, fin):
    return [[(f, 0, 0)] for f in range(ini, fin)] + [[]] * 3


def animaciones():
    """{nombre: (cara, cuadros)}"""
    m = P.cinta("b").m
    A = {"protagonista_anda": de_guion("protagonista", 1, True), "protagonista_anda_atras": de_guion("protagonista", 2, True),
         "protagonista_salta": de_guion("protagonista", 4, sigue=3), "protagonista_salta_adelante": de_guion("protagonista", 5, sigue=3),
         "protagonista_salta_atras": de_guion("protagonista", 6, sigue=3), "golpe": de_guion("protagonista", 7, sigue=3), "golpe_agachado": de_guion("protagonista", 8, sigue=3),
         "golpe_atras": de_guion("protagonista", 9, sigue=3), "golpe_atras_agachado": de_guion("protagonista", 10, sigue=3),
         "patada_corta": de_guion("protagonista", 11, sigue=3), "patada_alta": de_guion("protagonista", 12, sigue=3), "patada_en_el_aire": de_guion("protagonista", 13, sigue=3),
         "encaja_arriba": de_guion("protagonista", 14, sigue=3), "encaja_en_el_cuerpo": de_guion("protagonista", 15, sigue=3),
         "encaja_agachado": de_guion("protagonista", 16, sigue=3), "protagonista_muere": de_guion("protagonista", 19, sigue=3),
         "luchador_anda": de_guion("luchador", 1, True), "luchador_golpe_alto": de_guion("luchador", 5, sigue=3), "luchador_golpe_medio": de_guion("luchador", 6, sigue=3),
         "luchador_golpe_agachado": de_guion("luchador", 7, sigue=3), "luchador_dos_golpes": de_guion("luchador", 8, sigue=3), "luchador_encaja_arriba": de_guion("luchador", 9, sigue=3),
         "luchador_encaja_en_el_cuerpo": de_guion("luchador", 10, sigue=3), "luchador_encaja_agachado": de_guion("luchador", 11, sigue=3), "luchador_muere": de_guion("luchador", 12, sigue=3),
         "pistolero_anda": de_guion("pistolero", 1, True), "pistolero_con_pistola": de_guion("pistolero", 2, True), "pistolero_golpea": de_guion("pistolero", 4, sigue=3),
         "pistolero_encaja": de_guion("pistolero", 5, sigue=3), "pistolero_muere": de_guion("pistolero", 6, sigue=3),
         "gigante_anda": veces(de_guion("gigante", 1, True), 1), "gigante_tres_series": de_guion("gigante", 3, True, 3), "gigante_punietazo": de_guion("gigante", 4, sigue=3),
         "gigante_dos_punietazos": de_guion("gigante", 5, sigue=3), "gigante_salta": de_guion("gigante", 6, sigue=3), "gigante_salta_y_golpea": de_guion("gigante", 7, sigue=3),
         "gigante_se_cubre": de_guion("gigante", 8, sigue=3), "gigante_se_tambalea": de_guion("gigante", 9, sigue=3), "gigante_golpe_corto": de_guion("gigante", 11, sigue=3),
         "gigante_muere": de_guion("gigante", 10, sigue=3), "bomba": de_guion("bomba", 1) + [[(0x38, 0, 0)]] * 3 + de_guion("bomba", 3, sigue=3),
         "fogonazo_de_la_pistola": [[(0x26 + k, 0, 0)] for k in range(3)] + [[]] * 2,
         "rotulo_fase": [[(0x40, 0, 0)] if k & 4 == 0 else [] for k in range(1, 9)]}
    ciclo = [m[0xCA1E + k] for k in range(8)]
    vuelta = [[(m[0xCC59 + 2 * k], 0, 0), (m[0xCC5A + 2 * k], 0, 0)] for k in range(8)]
    B = {"soldado_del_arma_anda": [prota(k, 0) for k in range(3)], "arma_sube_y_baja": veces([prota(0, k) for k in (0, 1, 2, 3, 4, 5, 4, 3, 2, 1)], 2),
         "se_agacha_y_se_cubre": veces([prota(0, 0), prota(3, 0), prota(3, 6)], 6),
         "robot_anda": [robot(p, piloto=(1, 0)) for p in range(17)], "robot_se_levanta": veces([robot(alto=k, piloto=(int(k < 2), 0)) for k in (0, 1, 2, 1)], 5),
         "robot_primero_dispara": [robot(alto=0, compuerta=k) for k in range(11)] + [robot(alto=0)] * 4,
         "piloto_asoma": [robot(alto=0, piloto=(1, 24 - 2 * k)) for k in range(13)] + [robot(alto=0, piloto=(1, 0))] * 5,
         "costado_golpeado": [robot(alto=0, costado=True)] * 3 + [robot(alto=0)] * 5,
         "zancudo_anda": [zancudo(p) for p in range(17)], "soldado_corre": [[(f, 0, 0)] for f in ciclo[:3]], "soldado_dispara_de_pie": veces([[(ciclo[3], 0, 0)]], 6) + [[(ciclo[4], 0, 0)]] * 2,
         "soldado_dispara_rodilla": veces([[(ciclo[5], 0, 0)]], 6) + [[(ciclo[6], 0, 0)]] * 2,
         "soldado_muere": [[(ciclo[7], 0, 0)]] * 2 + [[(m[0xCA27 + 2 * k], k, m[0xCA26 + 2 * k] - (256 if m[0xCA26 + 2 * k] > 127 else 0))] for k in range(8)] + [[]] * 3,
         "torreta_apunta": veces([[(0x1F, 0, 0), (0x20 + k, 0, 0)] for k in (0, 1, 2, 3, 2, 1)], 3), "platillo_apunta": veces([[(0x24, 0, 0), (0x20 + k, 0, 0)] for k in (0, 1, 2, 3, 2, 1)], 3),
         "platillo_da_la_vuelta": [[(0x24, 0, 0), (0x20, 0, 0)]] * 3 + vuelta + [[(0xA4, 0, 0), (0xA0, 0, 0)]] * 3,
         "bola": [[(m[0xD3AE + (4 | 3 - k % 4) - 4], 0, 0)] for k in range(16)] + [[(m[0xD3AE + (8 | k & 3 if k > 3 else 4 | k & 3)], 0, 0)] for k in range(7, -1, -1)],
         "misil_partido": [[(0x3E, 0, 0)]] * 3 + [[(m[0xD2C3 + k], -2 * k, 0), (0x3E, -2 * k, sum(range(1, k + 1)))] for k in range(1, 8)] + [[]] * 3,
         "llamarada": explota(0x2C, 0x30), "estallido_diagonal": explota(0x30, 0x34), "fogonazo_del_soldado": explota(0x34, 0x37), "fogonazo": explota(0x37, 0x3A),
         "bola_blanca": explota(0x4A, 0x4D), "chispa": explota(0x52, 0x56), "bala_enemiga": [[(0x29 + k, 0, 0)] for k in range(3)],
         "montacargas": [[(0x40, 0, 0)]]}
    return {**{k: ("a", v) for k, v in A.items()}, **{k: ("b", v) for k, v in B.items()}}


FIJOS = {"protagonista_agachado": ("a", [(6, 0, 0)]), "sujetado_por_detras": ("a", [(9, 0, 0)]), "sujetado_por_el_gigante": ("a", [(10, 0, 0)]), "pistola": ("a", [(0x24, 0, 0)]), "bala": ("a", [(0x25, 0, 0)]),
         "estrella_golpe": ("a", [(0x3F, 0, 0)]), "estrella_golpe_recibido": ("a", [(0x3E, 0, 0)]), "luchador_agachado": ("a", [(0x17, 0, 0)]), "gigante_encogido": ("a", [(0x34, 0, 0)])}


def lienzo(cara, cuadros):
    """Pinta los cuadros sobre negro, todos con el mismo encuadre."""
    d = [P.suelta(cara, c) if c else (np.zeros((400, 800), np.uint8), np.ones((400, 800), np.uint8)) for c in cuadros]
    todo = np.logical_or.reduce([m == 0 for _a, m in d])
    ys, xs = np.nonzero(todo)
    y0, y1, x0, x1 = ys.min() - 4, ys.max() + 5, xs.min() - 4, xs.max() + 5
    return [np.where(a[y0:y1, x0:x1], P.GRIS, P.NEGRO).astype(np.uint8) for a, _m in d]


def anima(ruta, cara, cuadros, escala=3):
    ims = lienzo(cara, cuadros)
    junt, ini = [], []
    for k, p in enumerate(ims):
        if not junt or (p != junt[-1]).any():
            junt.append(p)
            ini.append(k)
    ini.append(len(ims))
    t = [round(k * VUELTA[cara] * 100) for k in ini]
    v = [a_imagen(p, escala) for p in junt]
    if len(v) == 1:
        v[0].save(ruta[:-4] + ".png")
        return 1
    v[0].save(ruta, save_all=True, append_images=v[1:], duration=[10 * (b - a) for a, b in zip(t, t[1:])], loop=0, disposal=1, optimize=False)
    return len(v)


def main(c):
    g = os.path.join(c, "dibujos")
    os.makedirs(g, exist_ok=True)

    def fija(nombre, ind, escala=2):
        a_imagen(ind, escala).save(os.path.join(c, nombre + ".png"))
    fija("portada", P.portada())
    fija("menu_1", P.menu("a").indices())
    fija("menu_2", P.menu("b").indices())
    for cara, n, f in (("a", "marcador_1", 104), ("b", "marcador_2", 112)):
        s = P.Pantalla(cara)
        s.marcador()
        fija(n, s.indices()[f:192])
    for n, (cara, figs) in FIJOS.items():
        a_imagen(lienzo(cara, [figs])[0], 3).save(os.path.join(g, n + ".png"))
    for k, (dx, n) in enumerate(((None, "robot_1"), (1, "robot_2"), (0, "robot_3"))):
        v = robot(alto=0 if k == 0 else 2, piloto=None if dx is None else (0, 0))
        a_imagen(lienzo("b", [v])[0], 3).save(os.path.join(g, n + ".png"))
    t = animaciones()
    for n, (cara, cu) in t.items():
        anima(os.path.join(g, n + ".gif"), cara, cu)
    print("%d fijas, %d animaciones" % (5 + len(FIJOS) + 3, len(t)))
    mapas.main(c)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web/imagenes")
