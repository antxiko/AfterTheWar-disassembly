#!/usr/bin/env python3
"""Pinta lo que pinta el juego, leyendo la cinta: el bufer de la ventana con su decorado y sus figuras, el marcador, los textos y la portada.

El bufer se lleva como en el juego: 104 lineas de 80 columnas (cuatro puntos cada una) seguidas, asi que lo que se sale por un lado de una
linea entra por el otro de la de al lado. tools/coteja.py comprueba que sale lo mismo que en la VRAM.
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from formatos import ALTO, Cinta  # noqa: E402
from modulos import W  # noqa: E402

GRIS, NEGRO = 14, 1
ALMACEN = 2048 * 8                                              # puntos del almacen de lo tapado
SPECTRUM = [(1, 1), (4, 4), (6, 8), (13, 13), (12, 2), (7, 7), (10, 11), (15, 15)]          # A 0xBB65, B 0xBCFF: sin brillo y con el
CARGA = [1, 4, 6, 13, 2, 7, 10, 15]                                                        # 0x88B4: la portada no mira el brillo
_C = {}


def cinta(cara):
    if cara not in _C:
        _C[cara] = Cinta(cara)
    return _C[cara]


_P = {}


def puntos(cara, n, reves=False):
    """(dibujo, mascara) de una pieza, en puntos: dos matrices de alto x ancho."""
    k = (cara, n, reves)
    if k not in _P:
        an, al, _m, filas = cinta(cara).pieza(n)
        b = np.array([[x for p in f for x in p] for f in filas], np.uint8).reshape(al, an, 2)
        d, m = (np.unpackbits(b[:, :, i], axis=1) for i in (0, 1))
        if reves:
            d, m = d[:, ::-1], m[:, ::-1]
        _P[k] = d, m
    return _P[k]


class Ventana:
    """El bufer de la ventana y el paso del decorado por el.

    Delante del bufer (0x4AB0) estan los 2.048 bytes donde el juego guarda lo que tapan las figuras (0x42B0). Nadie mira si se llenan: con muchas
    en pantalla lo guardado sigue por encima de las primeras lineas del bufer. Aqui pasa lo mismo.
    """

    def __init__(self, cara, fase=0):
        self.cara, self.c = cara, cinta(cara)
        self.empieza(fase)

    def empieza(self, fase):
        self.m = np.zeros(ALMACEN + ALTO * 320 + 4096, np.uint8)     # un punto por casilla
        self.b = self.m[ALMACEN:]
        self.tapado, self.libre = [], 0                        # rectangulos guardados y donde se guarda el siguiente
        self.columna, lis, _s = self.c.p["zonas"][fase]
        self.lista, self.i = self.c.tramo(fase)[0], 0
        self.pintadas, self.suelo = 0, 7
        _ = lis

    def pieza(self, n, x, y, reves=False, guarda=False, pinta=True):
        """x, en columnas; y, en lineas. Recorta por arriba y por abajo como 0xD0B9. guarda: apunta antes lo que tapa (0xCF40)."""
        d, m = puntos(self.cara, n, reves)
        y &= 255
        al = d.shape[0]
        if y < ALTO:
            sal, nl = 0, min(al, ALTO - y)
        else:
            nl = y + al - 256
            if nl <= 0:
                return
            sal, y = 256 - y, 0
        if guarda:
            an, o = d.shape[1] + 8 * (x & 1), ALMACEN + y * 320 + 8 * (x // 2)
            self.tapado.append((o, an, nl, self.libre))
            for i in range(nl):
                self.m[self.libre:self.libre + an] = self.m[o + 320 * i:o + 320 * i + an].copy()
                self.libre += an
        for i in range(nl if pinta else 0):
            o = (y + i) * 320 + 4 * x
            t = self.b[o:o + d.shape[1]]
            t[:] = (t & m[sal + i][:len(t)]) | d[sal + i][:len(t)]

    def deshace(self):
        """Repone lo tapado, del ultimo al primero (0xCF66)."""
        while self.tapado:
            o, an, nl, q = self.tapado.pop()
            for i in range(nl):
                self.m[o + 320 * i:o + 320 * i + an] = self.m[q + an * i:q + an * (i + 1)].copy()
        self.libre = 0

    def figura(self, n, x, y, pinta=True):
        """x, la columna; y, la linea, las dos como bytes. El bit 7 de n, en la segunda parte, la da del reves."""
        rev = self.cara == "b" and n > 127
        for p, dx, dy in self.c.figura(n & 127):
            if rev:
                dx = 6 - 2 * self.c.pieza(p)[0] - dx
            e, d = (x + dx) & 255, (y + dy) & 255
            if e & 128:
                e, d = (e + 80) & 255, (d - 1) & 255
            if self.cara == "b" and p == 0x49:
                d = min(d, 0x5E)                               # 0xCCB6: la sombra de los pies, como mucho en la 94
            self.pieza(p, e, d, rev, True, pinta)

    def bloque(self, n, x, y):
        for z, rev, dx, dy, rx, ry in self.c.bloque(n):
            an, al, _m, _f = self.c.pieza(z)
            for j in range(max(ry, 1)):
                for i in range(max(rx, 1) if rx or ry else 1):
                    self.pieza(z, (x + dx + i * 2 * an) & 255, y + dy + j * al, rev)

    def entra(self):
        """Una columna mas de recorrido: lo que se pinta a la derecha y, con la ventana llena, el paso a la izquierda."""
        if self.cara == "a":
            if self.suelo == 7:
                self.suelo = 0
                for i in range(2 if not self.pintadas else 1):  # la primera vez de cada fase, dos: 0xCFF4
                    self.bloque(0, self.pintadas + (0 if not self.pintadas and not i else 8), 0x58)
            else:
                self.suelo += 1
        while self.i < len(self.lista) and self.lista[self.i][0] == self.columna:
            _c, n, y, dx = self.lista[self.i]
            self.bloque(n, self.pintadas + dx, y)
            self.i += 1
        self.columna += 1
        if self.pintadas < 64:
            self.pintadas += 1
        else:
            m = self.b[:ALTO * 320].reshape(ALTO, 320)
            m[:, :-4] = m[:, 4:].copy()
            m[:, -4:] = 0

    def visible(self):
        """Los 256 x 104 puntos que van a la pantalla."""
        return self.b[:ALTO * 320].reshape(ALTO, 320)[:, :256]


class Pantalla:
    """24 filas de 32 caracteres: un byte de dibujo y otro de color por linea."""

    def __init__(self, cara):
        self.cara, self.c = cara, cinta(cara)
        self.pat, self.col = bytearray(0x1800), bytearray(b"\x11" * 0x1800)

    def ventana(self, v):
        b = np.packbits(v.visible(), axis=1)
        for y in range(ALTO):
            for x in range(32):
                q = 256 * (y // 8) + 8 * x + y % 8
                self.pat[q], self.col[q] = int(b[y, x]), 0xE1

    def marcador(self):
        """El dibujo de 0x42B2 y los colores de 0x4150, once filas en la primera parte y diez en la segunda."""
        m, f0, n = self.c.m, *((13, 11) if self.cara == "a" else (14, 10))
        self.pat[256 * f0:256 * (f0 + n)] = m[0x42B2:0x42B2 + 256 * n]
        for i in range(0x160 if self.cara == "a" else 0x140):
            x = m[0x4150 + i]
            q = SPECTRUM[x & 7][x >> 6 & 1] << 4 | SPECTRUM[x >> 3 & 7][x >> 6 & 1]
            self.col[256 * f0 + 8 * i:256 * f0 + 8 * i + 8] = bytes([q]) * 8

    def letra(self, ch, fila, col):
        a, q = 0x59F0 + 8 * ord(ch), 256 * fila + 8 * col
        self.pat[q:q + 8] = self.c.m[a:a + 8]
        self.col[q:q + 8] = self.c.m[0xD3DD:0xD3E5] if self.cara == "a" else self.c.m[0xD4BA:0xD4C2]

    def texto(self, a):
        """Un texto del programa: fila, columna y letras hasta un 0. El 9 salta al multiplo de ocho siguiente."""
        m, fila, col = self.c.m, self.c.m[a], self.c.m[a + 1]
        a += 2
        while m[a]:
            if m[a] == 9:
                col = (col // 8 + 1) * 8
            else:
                self.letra(chr(m[a]), fila, col)
                col += 1
            a += 1
        return a + 1

    def pieza(self, n, linea, col):
        an, al, masc, filas = self.c.pieza(n)
        for y in range(al):
            for x in range(an):
                self.pat[256 * ((linea + y) // 8) + 8 * (col + x) + (linea + y) % 8] = filas[y][x][0]

    def indices(self):
        p = np.unpackbits(np.frombuffer(bytes(self.pat), np.uint8).reshape(24, 32, 8), axis=2).reshape(24, 32, 8, 8)
        c = np.frombuffer(bytes(self.col), np.uint8).reshape(24, 32, 8)[:, :, :, None]
        return np.where(p, c >> 4, c & 15).astype(np.uint8).transpose(0, 2, 1, 3).reshape(192, 256)


def menu(cara):
    s = Pantalla(cara)
    s.col[:] = b"\xE1" * 0x1800
    a = {"a": 0xBE67, "b": 0xBBAB}[cara]
    for _ in range(7 if cara == "a" else 8):
        a = s.texto(a)
    return s


def portada():
    with open(os.path.join(W, "pantalla.raw"), "rb") as f:
        d = f.read()
    dib, col = np.frombuffer(d[0x100:0x1900], np.uint8), np.frombuffer(d[0x1900:0x1C00], np.uint8)
    out = np.zeros((192, 256), np.uint8)
    for y in range(192):
        o = (y & 0xC0) * 32 + (y & 7) * 256 + (y & 0x38) * 4
        b = np.unpackbits(dib[o:o + 32])
        a = np.repeat(col[y // 8 * 32:y // 8 * 32 + 32], 8)
        t = np.array(CARGA)
        out[y] = np.where(b, t[a & 7], t[a >> 3 & 7])
    return out


def recorrido(cara, fase):
    """El decorado de una fase entera, sin ventana: 320 columnas (1.280 puntos) mas las 64 de la ventana si la fase es la ultima."""
    c = cinta(cara)
    ini = c.p["zonas"][fase][0]
    ancho = 320
    out = np.zeros((ALTO, (ancho + 80) * 4), np.uint8)

    def pone(z, x, y, rev):
        d, _m = puntos(cara, z, rev)
        for i in range(d.shape[0]):
            if 0 <= y + i < ALTO:
                x0 = 4 * x
                a = max(0, -x0)
                b = min(d.shape[1], out.shape[1] - x0)
                if b > a:
                    out[y + i, x0 + a:x0 + b] = d[i, a:b]
    lis, i = c.tramo(fase)[0], 0
    for col in range(ini, min(ini + ancho, 0x3C0)):
        que = []
        if cara == "a" and (col - ini) % 8 == 0:
            if col == ini:
                que.append((0, 0x58, 0))
            que.append((0, 0x58, 8))
        while i < len(lis) and lis[i][0] == col:
            que.append(lis[i][1:])
            i += 1
        for n, y, dx in que:
            for z, rev, px, py, rx, ry in c.bloque(n):
                an, al, _m, _f = c.pieza(z)
                for j in range(max(ry, 1)):
                    for k in range(max(rx, 1) if rx or ry else 1):
                        pone(z, col - ini + dx + px + 2 * an * k, y + py + al * j, rev)
    return out[:, :ancho * 4]


def suelta(cara, figs, margen=2):
    """Figuras sueltas sobre transparente: figs, [(figura, x, y)]. Devuelve (dibujo, mascara) recortados a lo que ocupan."""
    d = np.zeros((400, 800), np.uint8)
    m = np.ones((400, 800), np.uint8)
    for n, x, y in figs:
        rev = cara == "b" and n > 127
        for p, dx, dy in cinta(cara).figura(n & 127):
            a, b = puntos(cara, p, rev)
            if rev:
                dx = 6 - 2 * cinta(cara).pieza(p)[0] - dx
            if cara == "b" and p == 0x49:
                dy = min(y + dy, 0x5E) - y
            Y, X = 150 + y + dy, 4 * (80 + x + dx)
            h, w = a.shape
            d[Y:Y + h, X:X + w] = d[Y:Y + h, X:X + w] & b | a
            m[Y:Y + h, X:X + w] &= b
    return d, m
