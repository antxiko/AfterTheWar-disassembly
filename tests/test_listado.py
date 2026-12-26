"""Lo que dicen los listados, comprobado sin ejecutar el juego. Sin numpy ni PIL."""
import glob
import hashlib
import json
import os
import re
import shutil
import sys
import tempfile
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import monta_cintas  # noqa: E402
from formatos import Cinta, guion  # noqa: E402
from modulos import FIN, MODULOS, SHA  # noqa: E402

A, B = Cinta("a"), Cinta("b")


def lee(*p):
    with open(os.path.join(RAIZ, *p), encoding="utf-8") as f:
        return f.read()


def crudo(m):
    with open(os.path.join(RAIZ, "work", m + ".raw"), "rb") as f:
        return f.read()


class Cintas(unittest.TestCase):
    def test_las_dos_cintas_se_montan(self):
        """Con los trozos y los metadatos sale el sha256 de cada original. make verify lo hace con lo reensamblado."""
        d = tempfile.mkdtemp(dir=os.path.join(RAIZ, "work"))
        try:
            for m in MODULOS:
                with open(os.path.join(d, m + ".bin"), "wb") as f:
                    f.write(crudo(m))
            for c in "ab":
                self.assertEqual(hashlib.sha256(monta_cintas.monta(c, d)).hexdigest(), SHA[c])
        finally:
            shutil.rmtree(d)

    def test_lo_comun_de_las_dos_caras(self):
        for n in ("07", "09"):                                 # slots y scr
            a, b = (lee_bin("cinta_%s/block%s.raw" % (c, n)) for c in "ab")
            self.assertEqual(a, b)
        for n in ("11", "13"):                                 # la cabecera y el traslado de A1 y A2
            a, b = (lee_bin("cinta_%s/block%s.raw" % (c, n)) for c in "ab")
            self.assertEqual(a[:36], b[:36])

    def test_la_mudanza_de_la_cara_a_copia_de_mas(self):
        for c, ini, cuantos in (("a", 0xDC0F, 0x1E84), ("b", 0xDCF0, 0x1CEF)):
            m = crudo("mudanza_" + c)
            self.assertEqual(m[7] | m[8] << 8, cuantos)
            hay = FIN[c] - 0xC000
            self.assertEqual(cuantos - hay, 0x275 if c == "a" else 0)
            self.assertEqual(MODULOS["mudanza_" + c][0], ini)
        # lo que se escribe encima del ldir (0xDC18) sale de 0xA509, que es de A2: 0x80, y detras queda 0xB0
        a2 = lee_bin("cinta_a/block13.raw")[6:]
        self.assertEqual(0xA500 + (0xDC18 - 0xDC0F), 0xA509)
        self.assertEqual(a2[0xA509 - 0x88B8], 0x80)
        self.assertEqual(crudo("mudanza_a")[9:11], b"\xed\xb0")


def lee_bin(r):
    with open(os.path.join(RAIZ, "work", *r.split("/")), "rb") as f:
        return f.read()


class Listados(unittest.TestCase):
    def test_todo_explicado(self):
        for m, (org, _t) in MODULOS.items():
            n = len(crudo(m))
            hecho = bytearray(n)
            for k, a, b in json.loads(lee("work", m + ".trace.json"))["blocks"]:
                if k == "c":
                    hecho[a - org:b - org] = b"\1" * (b - a)
            for ln in lee("src", m + ".notes").splitlines():
                if ln.startswith("D "):
                    a, b = (int(x, 0) for x in ln.split()[1:3])
                    hecho[max(0, a - org):b - org] = b"\1" * (min(b, org + n) - max(a, org))
            self.assertEqual(hecho.count(0), 0, m)

    def test_comentarios(self):
        """Las cuarenta copias seguidas de rld y dec hl que corren el bufer (160 instrucciones en cada parte) no se cuentan."""
        for m, minimo in (("programa_a", 48), ("programa_b", 46)):
            ins = [x for x in lee("src", m + ".asm").splitlines() if re.match(r"^\t(?!defb|defw|org).*;[0-9a-f]{4}", x)]
            con = [x for x in ins if re.search(r";[0-9a-f]{4}\s+;", x)]
            self.assertGreaterEqual(100 * len(con) / (len(ins) - 160), minimo, m)

    def test_ninguna_rutina_llamada_sin_nombre(self):
        for m in MODULOS:
            self.assertEqual(re.findall(r"call L_[0-9A-F]{4}", lee("src", m + ".asm")), [], m)

    def test_nada_de_otros_juegos(self):
        """Ni nombres ni frases de los desensamblados de donde viene la maquinaria. tests/test_web.py lleva la lista de nombres y no se mira."""
        malos = ["game " + "over (dinamic)", "army " + "moves", "mega" + "nova", "phan" + "tis", "freddy", "hun" + "dra", "nona" + "med", "sevi" + "lla", "aspar", "dus" + "tin", "gree" + "nshot",
                 "arke" + "os", "true" + "no", "navy " + "moves"]
        for f in glob.glob(os.path.join(RAIZ, "src", "*")) + glob.glob(os.path.join(RAIZ, "tools", "*.*")) + [os.path.join(RAIZ, "Makefile")]:
            if os.path.isfile(f):
                with open(f, encoding="utf-8", errors="replace") as h:
                    t = h.read().lower()
                for x in malos:
                    self.assertNotIn(x, t, os.path.basename(f))


class Datos(unittest.TestCase):
    def test_las_piezas_van_seguidas(self):
        for c, fin in ((A, 0xB500), (B, 0xB3A2)):
            a = 0x6F54
            for n in range(c.p["n_piezas"]):
                self.assertEqual(c.w(c.p["piezas"] + 2 * n), a)
                an, al, masc, _f = c.pieza(n)
                a += 2 + an * al * (2 if masc else 1)
            self.assertEqual(a, fin)

    def test_las_figuras_piden_piezas_que_hay(self):
        for c in (A, B):
            for n in range(c.p["n_figuras"]):
                if c.w(c.p["figuras"] + 2 * n):
                    for p, _x, _y in c.figura(n):
                        self.assertTrue(0x31 <= p < c.p["n_piezas"])

    def test_los_decorados(self):
        self.assertEqual([len([x for x in A.tramo(z)[0] if x[0] < (z + 1) * 0x140]) for z in range(3)], [88, 103, 104])
        self.assertEqual([len([x for x in B.tramo(z)[0] if x[0] < (z + 1) * 0x140]) for z in range(3)], [33, 33, 44])

    def test_los_enemigos(self):
        def cuenta(c, z, fin):
            t = [s[1] for s in c.salidas(z)[0] if s[0] <= fin and (z == 0 or s[0] > z * 0x140)]
            return [t.count(k) for k in range(1, 6)]
        self.assertEqual([cuenta(A, z, (z + 1) * 0x140) for z in range(3)], [[11, 0, 1, 5, 0], [9, 5, 1, 6, 0], [10, 4, 1, 7, 0]])
        self.assertEqual([cuenta(B, z, (z + 1) * 0x140) for z in range(3)], [[1, 0, 0, 6, 15], [1, 0, 15, 3, 9], [1, 6, 11, 4, 5]])
        # a cada gigante le quedan 44, 53 y 53; cada parte de un robot aguanta 64, 32 y 64
        self.assertEqual([s[5] for s in A.salidas(0)[0] if s[1] == 3], [44, 53, 53])
        self.assertEqual([s[4] for s in B.salidas(0)[0] if s[1] == 1], [64, 32, 64])

    def test_la_clave(self):
        self.assertIn(b"LA CLAVE ES 11423\0", bytes(A.m))
        self.assertEqual(B.m[0xBA57] | B.m[0xBA58] << 8, 11423)

    def test_los_golpes_del_protagonista(self):
        """Solo la patada en el aire da por encima de la linea 32, que es lo que cuenta por ocho en el gigante (0xC75E)."""
        altos = []
        for n in range(1, 20):
            y = 32
            for _f, _v, _dx, dy, g in guion("protagonista", n):
                y += dy
                if g and y + g[1] < 32:
                    altos.append(n)
        self.assertEqual(altos, [13])

    def test_restos(self):
        self.assertEqual(crudo("datos_a")[0x5CC8 - 0x4000:0x60E0 - 0x4000], crudo("datos_b")[0x5CC8 - 0x4000:0x60E0 - 0x4000])
        # el trozo de rutina de sonido con los puertos del Amstrad: ld b,0F4h / out (c),a / ld b,0F6h / in a,(c)
        self.assertEqual(bytes(A.m[0xB59B:0xB5A3]), bytes.fromhex("06f4ed7906f6ed78"))
        # es la misma rutina de 0xD34D, menos las direcciones, hasta donde escribe en el PSG
        dif = [i for i in range(0xB59B - 0xB51C) if A.m[0xB51C + i] != A.m[0xD34D + i]]
        self.assertEqual(len(dif) % 2, 0)
        for i in range(0, len(dif), 2):
            viejo, nuevo = (A.m[x + dif[i]] | A.m[x + dif[i] + 1] << 8 for x in (0xB51C, 0xD34D))
            self.assertEqual(nuevo - viejo, 0xD33C - 0xD78A)

    def test_sin_tecla_de_codigo_5(self):
        """Solo esa tecla llevaria a 0xD69C y 0xD779."""
        for c, a in ((A, 0xD3F1), (B, 0xD4CE)):
            self.assertNotIn(5, c.m[a:a + 72])

    def test_menu_sin_el_octavo_texto(self):
        self.assertEqual((A.m[0xBE3C], B.m[0xBBA2]), (7, 8))
        for c, a in ((A, 0xBE67), (B, 0xBBAB)):
            t = bytes(c.m[a:a + 160]).split(b"\0")
            self.assertIn(b"DINAMIC 1989", t[7])


if __name__ == "__main__":
    unittest.main()
