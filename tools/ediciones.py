#!/usr/bin/env python3
"""Compara los BIN de estas dos cintas con los de otras (.cas o .tsx), por bytes y por textos. Solo lee.   Uso: ediciones.py fichero..."""
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CAS = bytes.fromhex("1fa6debacc137d74")
RANGOS = {(0x9000, 0x909F): "slots", (0x8800, 0xA401): "scr", (0x88B8, 0xC8D6): "A1/A2", (0x88B8, 0xA4FF): "A3 (cara A)", (0x88B8, 0xA5E0): "A3 (cara B)"}


def bins(d):
    """[(nombre, principio, fin, arranque, contenido)]: la cabecera va detras de diez 0xD0 y un nombre de seis letras."""
    out = []
    for m in re.finditer(b"\xd0{10}(.{6})", d, re.S):
        for q in range(m.end(), m.end() + 200):
            i, f, e = (d[q + 2 * k] | d[q + 2 * k + 1] << 8 for k in range(3))
            if (i, f) in RANGOS or (0x8000 <= i < f < 0xE400 and i <= e <= f and d[q - 8:q] == CAS):
                out.append((m[1].decode("latin1").strip(), i, f, e, d[q + 6:q + 7 + f - i]))
                break
    return out


def textos(d):
    return {x.decode("latin1").strip() for x in re.findall(rb"[ -Z]{5,}", d) if re.search(rb"[A-Z]{4}", x)}


def donde(carga, nombre):
    """De direccion de carga a la del juego."""
    base = {"A1": 0x4000 - 0x88D6, "A2": 0x8000 - 0x88D6, "A3": 0xC000 - 0x88F1}.get(nombre, 0)
    return carga + base


def main():
    propias = {c: bins(open(os.path.join(RAIZ, "afterwar_%s.tsx" % c), "rb").read()) for c in "ab"}
    for f in sys.argv[1:]:
        with open(f, "rb") as h:
            d = h.read()
        print("\n" + os.path.basename(f), len(d))
        for nom, i, fi, _e, cont in bins(d):
            mejor = None
            for c, b in propias.items():
                for x in b:
                    if x[0] == nom and x[1:3] == (i, fi):
                        n = [q for q in range(min(len(cont), len(x[4]))) if cont[q] != x[4][q]]
                        if mejor is None or len(n) < len(mejor[2]):
                            mejor = (c, x, n)
            if not mejor:
                print("  %-3s %04X-%04X  sin pareja; textos %s" % (nom, i, fi, sorted(textos(cont))[:10]))
                continue
            c, x, n = mejor
            print("  %-3s %04X-%04X  como el de la cara %s: %s" % (nom, i, fi, c.upper(), "IGUAL" if not n else "%d bytes distintos" % len(n)))
            if n:
                tr, a = [], n[0]
                for p, q in zip(n, n[1:] + [10 ** 9]):
                    if q - p > 8:
                        tr.append((a, p))
                        a = q
                print("     en el juego:", " ".join("%04X-%04X" % (donde(i + a, nom), donde(i + b, nom)) for a, b in tr[:40]))
                t0, t1 = textos(x[4]), textos(cont)
                print("     se van:", sorted(t0 - t1), "\n     llegan:", sorted(t1 - t0))


if __name__ == "__main__":
    main()
