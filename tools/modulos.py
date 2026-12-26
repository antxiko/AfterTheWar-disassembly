"""Los listados de las dos cintas: nombre -> (org, [(cara, bloque, desde, hasta), ...]).

Cada cara trae cinco BIN: slots, scr, A1, A2 y A3. Los tres ultimos se cargan en el mismo sitio (0x88B8) y cada uno trae delante el
programa que lo lleva a donde va: A1 a 0x4000, A2 a 0x0000 (y de ahi, ya con A3 cargado, a 0x8000) y A3 a 0xC000. Al acabar, el juego
ocupa seguido de 0x4000 en adelante, y asi se lista: datos_X (dibujos, mapas y fases) y programa_X, cortados donde arranca el programa.
desde y hasta son posiciones dentro del BIN, sin contar la cabecera de seis bytes.
"""
import json
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W = os.path.join(RAIZ, "work")

INICIO = {"a": 0xB5A4, "b": 0xB3B0}                    # donde arranca el programa de cada parte
FIN = {"a": 0xDC0F, "b": 0xDCEF}                       # el primer byte detras del juego
CARGA = 0x88B8                                         # donde se cargan A1, A2 y A3
_MUDA = {"a": 0xDC0F, "b": 0xDCF0}                     # adonde se aparta el final de A3 para copiar el resto
_C = {c: INICIO[c] - 0x8000 + 0x1E for c in "ab"}

MODULOS = {
    "ranuras":    (0x9000, [("a", 7, 0, None)]),
    "pantalla":   (0x8800, [("a", 9, 0, None)]),
    "traslado_1": (CARGA, [("a", 11, 0, 0x1E)]),
    "traslado_2": (CARGA, [("a", 13, 0, 0x1E)]),
}
for _c in "ab":
    MODULOS["traslado_3" + _c] = (CARGA, [(_c, 15, 0, 0x1A)])
    MODULOS["mudanza_" + _c] = (_MUDA[_c], [(_c, 15, 0x1A, 0x39)])
    MODULOS["datos_" + _c] = (0x4000, [(_c, 11, 0x1E, 0x401E), (_c, 13, 0x1E, _C[_c])])
    MODULOS["programa_" + _c] = (INICIO[_c], [(_c, 13, _C[_c], 0x401E), (_c, 15, 0x39, None)])
    MODULOS["sobra_" + _c] = (0xC8D6, [(_c, 11, 0x401E, None), (_c, 13, 0x401E, None)])

# Los BIN de cada cara: nombre en la cinta, carga, fin, arranque y los trozos (listado, desde, hasta) que lo forman.
FICHEROS = {c: [("slots ", 0x9000, 0x909F, 0x9000, [("ranuras", 0, None)]),
                ("scr   ", 0x8800, 0xA401, 0x8800, [("pantalla", 0, None)]),
                ("A1    ", CARGA, 0xC8D6, CARGA, [("traslado_1", 0, None), ("datos_" + c, 0, 0x4000), ("sobra_" + c, 0, 1)]),
                ("A2    ", CARGA, 0xC8D6, CARGA, [("traslado_2", 0, None), ("datos_" + c, 0x4000, None),
                                                  ("programa_" + c, 0, 0xC000 - INICIO[c]), ("sobra_" + c, 1, 2)]),
                ("A3    ", CARGA, {"a": 0xA4FF, "b": 0xA5E0}[c], CARGA, [("traslado_3" + c, 0, None), ("mudanza_" + c, 0, None),
                                                                       ("programa_" + c, 0xC000 - INICIO[c], None)])] for c in "ab"}
BASIC = {"a": b"after ", "b": b"after "}
SHA = {"a": "9eb6be20cdfebc88e4b0a9b3a561d1b66cdac8e405e382db390e416705a8a0a3",
       "b": "76c88a2e0d70da19e03b9c1b49a2fef1665cad06f48a0d971f628e3ffd50c466"}


def memoria(cara):
    """64 KB con el juego de esa cara en su sitio, tal como sale de la cinta (lo demas, a cero)."""
    m = bytearray(65536)
    for n in ("datos_" + cara, "programa_" + cara):
        with open(os.path.join(W, n + ".raw"), "rb") as f:
            d = f.read()
        org = MODULOS[n][0]
        m[org:org + len(d)] = d
    return m


def traza(n):
    with open(os.path.join(W, n + ".trace.json"), encoding="utf-8") as f:
        return json.load(f)
