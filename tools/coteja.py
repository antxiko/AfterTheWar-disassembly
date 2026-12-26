#!/usr/bin/env python3
"""Lo que dibuja tools/pintor.py contra lo que pinta el juego en nuestro emulador.

  Calco   sigue una partida: cada vez que el juego repone el fondo, corre el decorado o pinta una figura, hace lo mismo con el pintor, que lee
          la cinta, y en cada volcado compara la ventana entera con la VRAM. Del juego solo se toman que figura, donde y si se ve
  fijas   la portada, los dos menus y los dos marcadores
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np  # noqa: E402
import pintor as P  # noqa: E402
from maquina import Maquina  # noqa: E402
from pantalla import indices  # noqa: E402
from partida import BUCLE, DE, MENU, PULSAR, RAIZ, SOLTAR, VOLCADO, Juego  # noqa: E402

DIR = {"a": dict(figura=0xCB3C, pinta=0xCB69, vacio=0xCF3F, deshace=0xCF66, columna=0xCFDE, fase=0xCEBF),
       "b": dict(figura=0xCC77, pinta=0xCCCF, vacio=0xCD51, deshace=0xCD78, columna=0xCDD2, fase=0xCD1B, suelo=0xD2E3, fijo=0xB650)}


class Calco:
    def __init__(self, g):
        self.g, self.d = g, DIR[g.cara]
        self.volcados, self.figuras, self.mal, self.vistas, self.lleno = 0, 0, [], {}, 0
        self.v = None
        self.al_volcar = None

    def _pasa(self, pc):
        g, d, z = self.g, self.d, self.g.z
        if pc == d["fase"]:
            fase = {0: 0, 0x140: 1, 0x280: 2}[z.d << 8 | z.e]
            self.v = P.Ventana(g.cara, fase)
        elif pc == d["deshace"]:
            self.lleno = max(self.lleno, self.v.libre // 8)
            self.v.deshace()
        elif pc == d["columna"]:
            assert self.v.columna == g.palabra("columnaRecorrido")
            assert not self.v.tapado, "corre con figuras puestas"
            self.v.entra()
        elif pc == d.get("fijo"):                              # al salir del montacargas, el suelo se pinta sin guardar lo que tapa: se queda
            assert not self.v.tapado
            self.v.pieza(0x8C, z.l, z.h, g.espejo > 127)
        elif pc in (d["figura"], d.get("suelo")):
            if pc != d["figura"]:
                self.v.pieza(0x8C, z.l, z.h, g.espejo > 127, guarda=True)     # del reves si la ultima figura lo estaba (0xD2DE no lo mira)
            else:
                self.v.figura(z.a, z.e, z.d, g.w(d["pinta"]) != d["vacio"])
                self.figuras += 1
                self.vistas[z.a] = self.vistas.get(z.a, 0) + 1

    def _compara(self):
        b = np.packbits(self.v.visible(), axis=1).reshape(13, 8, 32).transpose(0, 2, 1).reshape(-1)
        s = np.frombuffer(bytes(self.g.vram[:13 * 256]), np.uint8)
        n = int((b != s).sum()) + int((np.frombuffer(bytes(self.g.vram[0x2000:0x2000 + 13 * 256]), np.uint8) != 0xE1).sum())
        self.volcados += 1
        if n:
            self.mal.append((self.volcados, self.g.palabra("columnaRecorrido"), n))

    def vuelta(self, t=""):
        """Como Juego.vuelta, siguiendo lo que pinta."""
        g, d = self.g, self.d
        g.pulsa(*[DE.get(c, c) for c in t])
        fines = (BUCLE[g.cara], PULSAR[g.cara], MENU[g.cara])
        sitios = [x for k, x in d.items() if k in ("figura", "deshace", "columna", "fase", "suelo", "fijo")] + [VOLCADO[g.cara]]
        while True:
            pc = g.hasta_pc(*sitios, *fines, SOLTAR[g.cara])
            if pc == SOLTAR[g.cara]:
                g.pulsa()
                continue
            if pc == VOLCADO[g.cara]:
                if self.v is not None:
                    self._compara()
                    if self.al_volcar:
                        self.al_volcar(self)
            elif pc in fines:
                return "bucle" if pc == fines[0] else "espera" if pc == fines[1] else "menu"
            else:
                self._pasa(pc)


def empieza(cara):
    """Una partida desde el menu, con el calco puesto antes de preparar la primera fase."""
    g = Juego(cara)
    if cara == "b":
        assert g.da_clave()
    c = Calco(g)
    while c.vuelta("1" if cara == "a" else "") != "bucle":
        pass
    return c


def ruta(nombre):
    with open(os.path.join(RAIZ, "tests", "ruta_%s.json" % nombre), encoding="utf-8") as f:
        return [t for t, n in json.load(f) for _ in range(n)]


def partida_entera(cara, tope=None):
    c = empieza(cara)
    for t in ruta(cara)[:tope]:
        if c.vuelta(t) != "bucle":
            break
    return c


def fijas():
    """Puntos distintos de la portada, los menus y los marcadores."""
    out = {}
    g = Maquina().carga("a", 0x88B8)                           # el tercer fichero acaba de cargarse: la portada esta puesta
    out["portada"] = int((indices(g.vram, g.vr) != P.portada()).sum())
    for c in "ab":
        g = Juego(c)
        out["menu_" + c] = int((g.indices() != P.menu(c).indices()).sum())
        s = P.Pantalla(c)
        s.marcador()
        if c == "b":
            assert g.da_clave()
        else:
            g.pulsa("1")
        g.hasta_pc({"a": 0xBAF0, "b": 0xBD2A}[c])
        n = 0
        f0 = 13 if c == "a" else 14
        for base, t in ((0, s.pat), (0x2000, s.col)):
            n += sum(a != b for a, b in zip(g.vram[base + 256 * f0:base + 0x1800], t[256 * f0:]))
        out["marcador_" + c] = n
    return out


def main():
    print("fijas:", fijas())
    for c in "ab":
        if os.path.exists(os.path.join(RAIZ, "tests", "ruta_%s.json" % c)):
            k = partida_entera(c)
        else:
            k = empieza(c)
            for i in range(120):
                k.vuelta("D")
        print("partida %s: %d volcados, %d figuras, %d volcados distintos; el almacen de lo tapado (2.048 bytes) llega a %d" % (c, k.volcados, k.figuras, len(k.mal), k.lleno), k.mal[:8])


if __name__ == "__main__":
    main()
