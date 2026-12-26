#!/usr/bin/env python3
"""Busca las teclas con las que se acaba cada parte, sin tocar la memoria: el propio juego, ejecutado en tools/maquina.py, dice que pasa.

Que se puede hacer en cada momento sale del listado (las acciones de A 0xB70D; en la segunda parte, andar, agacharse, cubrirse y apuntar).
Desde cada postura se prueban esas jugadas y se siguen las mejores, repartidas por sitios. El azar del juego sale de su reloj y del registro
R, asi que las mismas teclas dan siempre la misma partida.

tests/ruta_a.json salio con `ruta.py a 24 0x230`, desde la partida sin gigantes; tests/ruta_b.json, con DANIO=70 PESO=150 `ruta.py b 40` hasta la
vuelta 1550 y DANIO=100 PESO=60 `ruta.py b 60 1550` desde ahi.

Uso: ruta.py a|b [ancho [columna de a, o vueltas de b]]        escribe tests/ruta_a.json o tests/ruta_b.json: [[teclas, vueltas], ...]
"""
import heapq
import json
import os
import pickle
import sys
import time

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
from partida import Juego  # noqa: E402

FICHAS = {"a": (0xBF62, 3), "b": (0x672A, 4)}


def fichas(g):
    a, n = FICHAS[g.cara]
    return [bytes(g.mem[a + 16 * k:a + 16 * k + 16]) for k in range(n)]


# ---------------------------------------------------------------- primera parte
# las teclas de cada accion: se aprietan en la vuelta en que se elige y se sueltan
JUGADAS_A = ["D", "D", "F", "G", "GD", "GS", "FB", "FI", "FBI", "B", "SD", "SDG", "I", "", "GDx", "SI"]


def jugada_a(g, t):
    """Hace la accion entera. Devuelve las teclas de cada vuelta, o None si se acaba la partida. Si se pierde una vida, sigue hasta empezar otra."""
    vidas, out = g.vidas, []
    k = t.replace("x", "")
    for i in range(24):
        # la patada alargada necesita la tecla durante el salto; las demas, solo al empezar
        q = k if i == 0 or t == "SDG" else ""
        r = g.vuelta(q)
        out.append(q)
        if r != "bucle":
            return (out, r) if g.palabra("columnaProta") == 0x3B8 or g.hayClave else None
        if g.vidas != vidas or g.accion == 19:
            return muere(g, out, lambda: g.vidas != vidas and g.accion == 0)
        if g.accion == 0 and i >= (1 if k and t != "" else 2):
            break
    return out, "bucle"


def muere(g, out, ya):
    """Una vida menos: nada pulsado hasta que empieza la siguiente. El juego vuelve al principio de la fase con la energia entera."""
    for _ in range(60):
        if ya():
            return out, "bucle"
        if g.vuelta() != "bucle":
            return None
        out.append("")
    return None


def nota_a(g, vueltas):
    n = 12 * g.palabra("columnaRecorrido") + 6 * g.palabra("columnaProta") + 60 * g.energiaProta + 220 * g.vidas - 0.5 * vueltas
    n += 45 * sum(e for a, e in ((0xC011, 44), (0xC0A4, 53), (0xC13E, 53)) if g.palabra("pSalidas") >= a)
    for f in fichas(g):
        if f[0] & 0x80:
            tipo = f[0] & 127
            if tipo == 3:                                      # lo que le queda; la suma de abajo ya cuenta su muerte entera
                n -= 45 * f[4]
            elif tipo in (1, 2):
                n -= 35 * f[4]
                if f[12] < 0x60 and f[12] < g.palabra("columnaProta") - g.palabra("columnaRecorrido") + 64 and tipo == 1:
                    n += 20 * f[4]                             # ya ha quedado atras
    return n


def sitio_a(g):
    c = g.palabra("columnaProta")
    e = tuple((f[0] & 127, f[4], f[12] // 6) for f in fichas(g) if f[0] & 0x80 and f[0] & 127 != 4)
    return c // 3, g.energiaProta, g.vidas, e


# ---------------------------------------------------------------- segunda parte
JUGADAS_B = ["D", "DF", "F", "FS", "FB", "G", "GF", "GD", "GI", "I", "IF", "DS", "DB", ""]


def jugada_b(g, t):
    vidas, out = g.vidas, []
    for _ in range(3):
        r = g.vuelta(t)
        out.append(t)
        if r != "bucle":
            return (out, r) if g.acabada else None
        if g.muriendo or g.vidas != vidas:
            return muere(g, out, lambda: g.vidas != vidas and not g.muriendo)
    return out, "bucle"


def ya_salidos():
    """{direccion de la lista: lo que restarian enteros los enemigos de antes}: que salga uno no quita nota, y que caiga la da."""
    from formatos import Cinta
    c, out, n = Cinta("b"), {}, 0
    for q in range(0xBF2C, 0xC147, 7):
        out[q] = n
        tipo, vida = c.m[q + 2], c.m[q + 3]
        n += 25 * vida if tipo == 2 else 16 * min(vida, 9) if tipo > 2 else 0
    out[0xC147] = n
    return out


SALIDOS = {}
DANIO = int(os.environ.get("DANIO", 14))                   # y lo que vale cada disparo al robot
PESO = int(os.environ.get("PESO", 14))                     # lo que vale cada linea de energia: mas, para llegar entero al ultimo robot


def nota_b(g, vueltas):
    n = 12 * g.palabra("columnaRecorrido") + 6 * g.palabra("columnaProta") + PESO * g.energia + 260 * g.vidas - 0.7 * vueltas
    m = g.mem
    if not SALIDOS:
        SALIDOS.update(ya_salidos())
    n += SALIDOS.get(g.palabra("pSalidas"), 0)
    r = fichas(g)[3]
    if r[0] == 0x81:                                           # lo que le queda al robot
        n -= DANIO * (m[0x67E8] + (m[0x67ED] if r[1] & 2 else 0))
        if not m[0x67E8] and m[0x67ED]:                        # al piloto se le da desde unas veinte columnas, con el arma en 3 o 4
            n -= DANIO / 4 * abs(m[0xC686] - g.columnaVentana - 20)
    n += DANIO * sum(e for a, e in ((0xBFC6, 64), (0xC08A, 64), (0xC147, 128)) if g.palabra("pSalidas") >= a)
    dados = set()
    for f in fichas(g)[:3]:
        if f[0] & 0x80 and f[0] & 127 > 2:
            b = f[9] | f[10] << 8
            if f[0] == 0x83 and not f[15]:                     # cayendo: su blanco vale 255 mientras tanto
                continue
            n -= 16 * min(m[b], 9)
            if b in dados or m[b] > 100 and f[15] and f[13] < 7:   # comparten blanco (0xC82C): uno se queda con 255
                n -= 1500
            dados.add(b)
    f = fichas(g)[3]
    if f[0] == 0x82:
        n -= 25 * m[f[9] | f[10] << 8]
    return n


def sitio_b(g):
    m = g.mem
    f = tuple((x[0] & 127, m[x[9] | x[10] << 8] // 2) for x in fichas(g)[:3] if x[0] & 0x80)
    return (g.palabra("columnaProta") // 3, g.vidas, g.energia // 3, g.arma // 2, g.lado, g.cargador // 5, f, (m[0x67E8] + m[0x67ED] + (m[0x67F2] & 127)) // 4 if g.hayRobot else 0)


JUEGO = {"a": (JUGADAS_A, jugada_a, nota_a, sitio_a), "b": (JUGADAS_B, jugada_b, nota_b, sitio_b)}


def busca(cara, ancho, previo=(), tope=6000):
    jugadas, hace, nota, sitio = JUEGO[cara]
    g = Juego(cara, "partida")
    for q in previo:
        g.vuelta(q)
    ini = len(previo) // 3 * 3
    cubos = {ini: [(0, 0, g.guarda(), (list(previo), None))]}  # por vueltas gastadas: [(nota, orden, foto, camino)]
    orden, t0, vistos = 1, time.time(), {}
    t = 0
    while cubos:
        t = min(cubos)
        lote = cubos.pop(t)
        por = {}
        for q in lote:                                         # uno por sitio
            k = q[4] if len(q) > 4 else 0
            if k not in por or q[0] > por[k][0]:
                por[k] = q
        lote = heapq.nlargest(ancho, [q for k, q in por.items() if vistos.get(k, -1e9) < q[0] + 100], key=lambda q: q[0])
        if not lote:
            continue
        for q in lote:                                         # solo cuentan como vistas las que se siguen
            k = q[4] if len(q) > 4 else 0
            vistos[k] = max(q[0], vistos.get(k, -1e9))
        for _n, _o, foto, cam, *_k in lote:
            for j in jugadas:
                g.vuelve(foto)
                r = hace(g, j)
                if not r:
                    continue
                out, fin = r
                nuevo = (out, cam)
                if fin != "bucle":
                    return nuevo, t + len(out)
                n = nota(g, t + len(out))
                k = sitio(g)
                cubos.setdefault((t + len(out)) // 3 * 3 + 3 if (t + len(out)) // 3 * 3 <= t else (t + len(out)) // 3 * 3, []).append((n, orden, g.guarda(), nuevo, k))
                orden += 1
        if t % 60 == 0:
            m = lote[0]
            g.vuelve(m[2])
            print("%5d vueltas: %6.0f  columna %03X/%03X  energia %d  puntos %d  %d posturas  %.0f s" % (
                t, m[0], g.palabra("columnaProta"), g.palabra("columnaRecorrido"), g.energiaProta if cara == "a" else g.energia, g.puntos_v, len(lote), time.time() - t0), flush=True)
            with open(os.path.join(RAIZ, "work", "ruta_%s.pickle" % cara), "wb") as f:
                pickle.dump((t, m[3]), f)
        if t > tope:
            break
    return None, t


def gigante(g):
    return next((f for f in fichas(g) if f[0] == 0x83), None)


# Los tramos de la primera parte: que salga cada gigante y que caiga. Si las tres fichas estan ocupadas al llegar a su columna, no sale (0xBF25)
# y la fase se pasa sin pelear: tests/ruta_a_sin_gigantes.json es una partida asi. Aqui se busca la que pelea con los tres.
def tramos_a():
    out = []
    for col, lista in ((0x140, 0xC011), (0x280, 0xC0A4), (0x3C0, 0xC13E)):
        out.append((lambda g, L=lista: gigante(g) and g.palabra("pSalidas") >= L, lambda g, L=lista: not gigante(g) and g.palabra("pSalidas") >= L))
        out.append((lambda g, C=col: not gigante(g) and g.palabra("columnaRecorrido") >= C and g.palabra("pSalidas") > 0xC011 - (C == 0x140), lambda g: False))
    return out + [(lambda g: False, lambda g: False)]


def por_tramos(ancho, previo):
    """previo: las teclas de donde se parte. Cada tramo sigue desde las mejores posturas con las que se acaba el anterior."""
    g = Juego("a", "partida")
    for q in previo:
        g.vuelta(q)
    salidas = [(0, g.guarda(), (previo, None), len(previo))]
    tr = tramos_a()
    if g.palabra("pSalidas") >= 0xC011 and not gigante(g):     # el primero ya ha caido
        tr = tr[2:]
    t0 = time.time()
    for n, (meta, mal) in enumerate(tr):
        cubos, vistos, hechas, limite = {}, {}, [], None
        for q in salidas:
            cubos.setdefault(q[3] // 3 * 3, []).append(q)
        while cubos and (limite is None or min(cubos) < limite):
            t = min(cubos)
            por = {}
            for q in cubos.pop(t):
                g.vuelve(q[1])
                k = sitio_a(g)
                if k not in por or q[0] > por[k][0]:
                    por[k] = q
            for _n, foto, cam, vu in heapq.nlargest(ancho, por.values(), key=lambda q: q[0]):
                for j in JUGADAS_A:
                    g.vuelve(foto)
                    r = jugada_a(g, j)
                    if not r or mal(g) and r[1] == "bucle":
                        continue
                    v, nuevo = vu + len(r[0]), (r[0], cam)
                    if r[1] != "bucle":
                        if len(tr) - n <= 2:
                            return nuevo, v
                        continue
                    x = (nota_a(g, v), g.guarda(), nuevo, v)
                    if meta(g):
                        hechas.append(x)
                        limite = limite or t + 24
                        continue
                    k = sitio_a(g)
                    if vistos.get(k, -1e9) >= x[0] + 100:
                        continue
                    vistos[k] = max(x[0], vistos.get(k, -1e9))
                    cubos.setdefault(max(v // 3 * 3, t + 3), []).append(x)
        if not hechas:
            print("tramo %d: no lo encuentra" % n)
            return None, 0
        salidas = heapq.nlargest(8, hechas, key=lambda q: q[0])
        g.vuelve(salidas[0][1])
        print("tramo %d: vuelta %d, columna %03X, energia %d, vidas %d, puntos %d, %.0f s" % (n, salidas[0][3], g.palabra("columnaRecorrido"), g.energiaProta, g.vidas, g.puntos_v, time.time() - t0), flush=True)
    return None, 0


def desenrolla(cam):
    out = []
    while cam:
        out = cam[0] + out
        cam = cam[1]
    return out


def comprime(t):
    out = []
    for x in t:
        if out and out[-1][0] == x:
            out[-1][1] += 1
        else:
            out.append([x, 1])
    return out


def main():
    cara, ancho = sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 40
    sys.setrecursionlimit(10000)
    if cara == "a":
        previo = []
        if len(sys.argv) > 3:                                  # una partida ya hecha, hasta esa columna
            with open(os.path.join(RAIZ, "tests", "ruta_a_sin_gigantes.json"), encoding="utf-8") as f:
                todo = [x for x, k in json.load(f) for _ in range(k)]
            g = Juego("a", "partida")
            while g.palabra("columnaRecorrido") < int(sys.argv[3], 0) or g.accion:
                previo.append(todo[len(previo)])
                g.vuelta(previo[-1])
        cam, n = por_tramos(ancho, previo)
    else:
        previo = []
        if len(sys.argv) > 3:                                  # desde donde se quedo otra busqueda, unas vueltas antes
            with open(os.path.join(RAIZ, "work", "ruta_b.pickle"), "rb") as f:
                previo = desenrolla(pickle.load(f)[1])[:int(sys.argv[3])]
        cam, n = busca(cara, ancho, previo)
    if not cam:
        raise SystemExit("no lo encuentra")
    with open(os.path.join(RAIZ, "tests", "ruta_%s.json" % cara), "w", encoding="utf-8") as f:
        json.dump(comprime(desenrolla(cam)), f)
    print("%s: %d vueltas" % (cara, n))


if __name__ == "__main__":
    main()
