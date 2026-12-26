"""Los formatos del juego, leidos de la cinta: piezas, figuras, bloques, tramos del mapa y salidas de enemigos.

Las dos partes comparten motor y cambian de sitio las tablas (PARTE). Una columna es medio caracter: cuatro puntos.
"""
from modulos import FIN, memoria

ALTO = 104                                              # lineas de la ventana de juego

PARTE = {
    "a": dict(piezas=0x684C, n_piezas=0x92, figuras=0xCB6F, n_figuras=0x43, bloques=0x65F4, resta=-0x2B5C, base=0x31,
              zonas=[(0x0000, 0x6991, 0xBF9A), (0x0140, 0x6B49, 0xC011), (0x0280, 0x6D4C, 0xC0A4)], n_bloques=40),
    "b": dict(piezas=0x65D6, n_piezas=0xA3, figuras=0x6C98, n_figuras=0x56, bloques=0x6978, resta=0x03E8, base=0x31,
              zonas=[(0x0000, 0x682E, 0xBF2C), (0x0140, 0x6891, 0xBFC6), (0x0280, 0x68F4, 0xC08A)], n_bloques=24),
}
TOPE = 0x03C0                                           # ultima columna del recorrido


def signo(v):
    return v - 256 if v > 127 else v


class Cinta:
    def __init__(self, cara):
        self.cara, self.m, self.p = cara, memoria(cara), PARTE[cara]
        self.fin = FIN[cara]

    def w(self, a):
        return self.m[a] | self.m[a + 1] << 8

    # ---- piezas: alto en lineas, ancho en caracteres (bit 4: con mascara; bit 7, solo en la segunda parte: esta al reves) y los bytes
    def pieza(self, n):
        """(ancho en caracteres, alto, con mascara, filas de (dibujo, mascara)). En la mascara, un 1 deja ver el fondo."""
        d = self.w(self.p["piezas"] + 2 * n)
        alto, f = self.m[d], self.m[d + 1]
        ancho, masc = f & 15, bool(f & 16)
        q, filas = d + 2, []
        for _y in range(alto):
            fila = []
            for _x in range(ancho):
                if masc:
                    fila.append((self.m[q], self.m[q + 1]))
                    q += 2
                else:
                    fila.append((self.m[q], 0))
                    q += 1
            filas.append(fila)
        if f & 128:
            filas = [espejo(x) for x in filas]
        return ancho, alto, masc, filas

    def figura(self, n):
        """[(pieza, dx, dy)] de una figura; los desplazamientos, en columnas y en lineas."""
        q, out = self.w(self.p["figuras"] + 2 * n), []
        while self.m[q] != 0xFF:
            out.append((self.m[q] + self.p["base"], signo(self.m[q + 1]), signo(self.m[q + 2])))
            q += 3
        return out

    # ---- mapa
    def bloque(self, n):
        """[(pieza, al reves, dx, dy, veces en horizontal, veces en vertical)]"""
        q = (self.w(self.p["bloques"] + 2 * n) - self.p["resta"]) & 0xFFFF
        out = []
        for i in range(self.m[q]):
            z, dx, dy, rx, ry = self.m[q + 1 + 5 * i:q + 6 + 5 * i]
            if self.cara == "a":
                out.append((z if z < 9 else z - 4, False, signo(dx), signo(dy), rx, ry))
            else:
                out.append((z & 127, z > 127, signo(dx), signo(dy), rx, ry))
        return out

    def tramo(self, z):
        """[(columna del recorrido, bloque, linea, dx)] de una de las tres fases."""
        ini, q, _s = self.p["zonas"][z]
        out = []
        while True:
            c = self.w(q)
            if c < ini or c > 0x7000 or (out and c < out[-1][0]):
                return out, q
            if self.cara == "a":
                out.append((c, self.m[q + 4], self.m[q + 2], signo(self.m[q + 3])))
                q += 5
            else:
                out.append((c, self.m[q + 2], 0, 0))
                q += 3

    def salidas(self, z):
        """[(columna, tipo, dx, y, vida o arma, dato)] de los enemigos de una fase."""
        q, out = self.p["zonas"][z][2], []
        while True:
            c = self.w(q)
            if c > TOPE or (out and c < out[-1][0]):
                return out, q
            out.append((c,) + tuple(self.m[q + 2:q + 7]))
            q += 7


def espejo(fila):
    r = [(int("{:08b}".format(a)[::-1], 2), int("{:08b}".format(b)[::-1], 2)) for a, b in fila]
    return r[::-1]


# ---- guiones de la primera parte: (tabla, cuantos, figura que se suma)
GUIONES = {"protagonista": (0xB8F8, 19, 0), "luchador": (0xC833, 12, 0), "gigante": (0xC8FD, 13, 44), "bomba": (0xCA22, 3, 54), "pistolero": (0xCA72, 6, 30)}


def guion(quien, n):
    """[(figura, se ve, avance, altura, golpe)] de la accion n, contada desde el 1. golpe, (columna, linea) o None."""
    c = Cinta("a")
    tabla, _k, base = GUIONES[quien]
    q, out = c.w(tabla + 2 * (n - 1)), []
    while True:
        b, dx, dy = c.m[q:q + 3]
        q += 3
        g = None
        if b & 64:
            g = (signo(c.m[q]), signo(c.m[q + 1]))
            q += 2
        out.append(((b & 31) + base, not b & 32, signo(dx), signo(dy), g))
        if b & 128:
            return out
