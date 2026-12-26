"""El juego ejecutado en tools/maquina.py contra lo que dicen el listado y el informe. Hacen falta numpy, gcc y la BIOS de un MSX1 (MSX_BIOS):
sin ella, estos tests fallan."""
import itertools
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import coteja  # noqa: E402
import escenas  # noqa: E402
import sonidos  # noqa: E402
from maquina import CUADRO, HZ, Maquina  # noqa: E402
from modulos import FIN, memoria  # noqa: E402
from partida import CLAVE, MENU, PULSAR, Juego  # noqa: E402

_K = {}


def entera(c):
    """La partida entera de una parte, cotejada volcado a volcado. Guarda lo que pasa en cada vuelta."""
    if c not in _K:
        k = coteja.empieza(c)
        k.pasos, k.t0 = [], k.g.ciclos
        for t in coteja.ruta(c):
            k.t1 = k.g.ciclos                                  # sin contar la ultima, que sigue con los mensajes del final
            k.r = k.vuelta(t)
            g = k.g
            f = fichas(g)
            k.pasos.append((g.vidas, g.energiaProta if c == "a" else g.energia, g.puntos_v, g.palabra("columnaRecorrido"), f))
            if k.r != "bucle":
                break
        k.fin = (k.g.acabada, bool(k.g.quedaTiempo)) if c == "b" else None
        k.foto = k.g.guarda()
        k.fue, k.leida = bytes(k.g.fue), bytes(k.g.leida)
        _K[c] = k
    return _K[c]


def fichas(g):
    a, n = (0xBF62, 3) if g.cara == "a" else (0x672A, 4)
    return [tuple(g.mem[a + 16 * k:a + 16 * k + 16]) for k in range(n)]


class Carga(unittest.TestCase):
    def test_la_mudanza_se_para_sola(self):
        g = Maquina().carga("a", 0xDC18)
        self.assertEqual((g.z.d << 8 | g.z.e, g.z.b << 8 | g.z.c), (0xC000, 0x1E84))
        g.hasta_pc(0xDC1A)
        self.assertEqual((g.z.d << 8 | g.z.e, g.z.b << 8 | g.z.c), (0xDC19, 0x026B))   # le faltaban 0x26B bytes
        self.assertEqual(bytes(g.mem[0xDC18:0xDC1A]), b"\x80\xb0")

    def test_con_otro_byte_no_arranca(self):
        """El mismo sitio con un 0xC9 (ret) en 0xA509."""
        g = Maquina().carga("a", 0xDC18)
        g.mem[0xA509] = 0xC9
        try:
            g.hasta_pc(0xB5A4, tope=3_000_000)
        except RuntimeError:
            pass
        self.assertNotEqual(bytes(g.mem[0x8000:0xB5A4]), bytes(memoria("a")[0x8000:0xB5A4]))   # A2 no ha llegado a su sitio

    def test_la_pila_del_basic_cae_en_la_biblioteca(self):
        for c, sitio in (("a", (0xDA70, 0xDA89)), ("b", (0xDAD4, 0xDAED))):
            g, r = Juego(c), memoria(c)
            d = [i for i in range(0xD9B6, FIN[c]) if g.mem[i] != r[i]]
            self.assertEqual((min(d), max(d)), sitio)


class Pantallas(unittest.TestCase):
    def test_fijas(self):
        """Portada, menus y marcadores: ni un punto distinto."""
        self.assertEqual(set(coteja.fijas().values()), {0})

    def test_partida_a(self):
        k = entera("a")
        self.assertEqual(k.mal, [])
        self.assertGreater(k.volcados, 1100)

    def test_el_almacen_se_desborda(self):
        """Lo que tapan las figuras cabe en 2.048 bytes (0x42B0-0x4AAF). En la segunda parte se pasa y cae en las primeras lineas de la ventana."""
        self.assertLess(entera("a").lleno, 2048)
        self.assertGreater(entera("b").lleno, 2048)

    def test_partida_b(self):
        k = entera("b")
        self.assertEqual(k.mal, [])
        self.assertGreater(k.volcados, 1100)


class Primera(unittest.TestCase):
    def test_principio(self):
        g = Juego("a", "partida")
        self.assertEqual((g.vidas, g.energiaProta, g.puntos_v), (5, 7, 0))
        self.assertEqual(bytes(g.mem[g.v["tiempo"]:g.v["tiempo"] + 4]), bytes((0, 0, 3, 2)))

    def test_se_acaba_y_da_la_clave(self):
        """Al llegar al final el tiempo se cambia por puntos, y tras pulsar una tecla sale SE ACABO EL TIEMPO antes que la clave."""
        g = Juego("a")
        entera("a")
        g.vuelve(_K["a"].foto)
        self.assertEqual(entera("a").r, "espera")
        self.assertEqual((g.hayClave, g.quedaTiempo), (0xFF, 0))
        g.pulsa("espacio")
        self.assertEqual(g.hasta_pc(0xB670, 0xB66B), 0xB670)
        g.pulsa()
        g.hasta_pc(PULSAR["a"])
        g.pulsa("espacio")
        g.hasta_pc(0xB686)
        g.pulsa()

    def test_la_prima_de_tiempo(self):
        """200 puntos por cada cuatro vueltas de tiempo que quedaran."""
        k = entera("a")
        g = Juego("a", "partida")
        for t in coteja.ruta("a")[:len(k.pasos) - 1]:
            g.vuelta(t)
        m = g.v["tiempo"]
        d, s, ds, mi = g.mem[m:m + 4]
        dec = d + 10 * s + 100 * ds + 600 * mi
        g.hasta_pc(0xB6AE)
        antes = g.puntos_v
        g.hasta_pc(0xB6B4, tope=400_000_000)
        self.assertLessEqual(abs((g.puntos_v - antes) // 200 - dec), 2, (dec, g.puntos_v - antes))

    def test_la_bala_mata_de_un_tiro(self):
        """Con la energia que sea: con la bala cerca y de pie, la accion pasa a ser la 19."""
        k = entera("a")
        self.assertTrue(any(f[0] == 0x82 for p in k.pasos for f in p[4]))
        g = Juego("a", "partida")
        for a, pos in ((0, True), (1, False)):
            g = Juego("a", "partida")
            for _ in range(10):
                g.vuelta()
            g.mem[g.v["balaSitio"]], g.mem[g.v["balaSitio"] + 1] = 6, 38                    # aqui si se escribe: una bala
            g.mem[g.v["balaPaso"]] = 1
            murio = False
            for _ in range(15):
                g.vuelta("B" if a else "")
                murio |= g.accion == 19
            self.assertEqual(murio, pos)
            self.assertEqual(g.energiaProta if a else 7, 7)

    def test_el_luchador_aprende(self):
        """A las 256 vueltas en pantalla la habilidad pasa a 255. Se pone el contador a punto en la memoria."""
        g = Juego("a", "partida")
        while not any(f[0] == 0x81 for f in fichas(g)):
            g.vuelta("D")
        self.assertEqual(g.mem[0xBF65], 80)
        g.mem[0xBF62 + 15] = 255
        g.vuelta()
        self.assertEqual(g.mem[0xBF65], 255)

    def test_golpes_al_gigante(self):
        """En la partida entera, los golpes le quitan 1 o, con la patada en el aire, 8."""
        quita = set()
        k = entera("a")
        for p, q in zip(k.pasos, k.pasos[1:]):
            for f, h in zip(p[4], q[4]):
                if f[0] == h[0] == 0x83 and f[4] != h[4] and h[4] < 128:
                    quita.add(f[4] - h[4])
        self.assertTrue(quita)
        self.assertLessEqual(quita, {1, 8})

    def test_el_gigante_que_no_sale(self):
        """Con las tres fichas ocupadas al llegar a su columna, ni el de la fase 2 ni el de la 3 salen, y se llega al final sin pelear con ellos."""
        g, vistos, llenas = Juego("a", "partida"), set(), {}
        for t in coteja.ruta("a_sin_gigantes"):
            antes = [f[0] for f in fichas(g)]
            r = g.vuelta(t)
            col = g.palabra("columnaRecorrido")
            if col in (0x280, 0x3C0) and col not in llenas:
                llenas[col] = all(antes)
            if any(f[0] == 0x83 for f in fichas(g)):
                vistos.add(col)
        self.assertEqual((r, g.hayClave), ("espera", 0xFF))
        self.assertLess(max(vistos), 0x160)
        self.assertEqual(llenas, {0x280: True, 0x3C0: True})

    def test_sin_tiempo(self):
        """Sin tocar nada, 6.004 vueltas despues se acaba."""
        g, n, r = Juego("a", "partida"), 0, "bucle"
        while r == "bucle":
            r, n = g.vuelta(), n + 1
        self.assertEqual((r, g.quedaTiempo), ("espera", 0))
        self.assertTrue(5990 < n < 6015, n)


class Segunda(unittest.TestCase):
    def test_la_clave(self):
        g = Juego("b")
        self.assertFalse(g.da_clave("12345"))
        self.assertEqual(g.resultado, 12345)
        g = Juego("b")
        self.assertTrue(g.da_clave(CLAVE))

    def test_solo_vale_una(self):
        """Todas las respuestas de hasta cinco letras: cifras del 0 al 8, el menos y una que corta (el 9 o cualquier otra)."""
        g, bien, n = Juego("b"), [], 0
        g.z.iff = 0
        g.mem[0x411F], g.mem[0x4120] = 10, 0
        for lar in range(6):
            for t in itertools.product(b"012345678-9", repeat=lar):
                g.mem[0x4146:0x4147 + lar] = bytes(t) + b"\xff"
                g.llama(0xDA0F)
                n += 1
                if g.z.h << 8 | g.z.l == 11423:
                    bien.append(bytes(t).decode())
        self.assertEqual((n, bien), (177156, ["11423"]))

    def test_el_nueve_corta(self):
        g = Juego("b")
        self.assertFalse(g.da_clave("19000"))
        self.assertEqual(g.resultado, 10)

    def test_principio(self):
        g = Juego("b", "partida")
        self.assertEqual((g.vidas, g.energia, g.cargador, g.puntos_v), (3, 32, 13, 0))
        self.assertEqual(bytes(g.mem[g.v["tiempo"]:g.v["tiempo"] + 2]), bytes((9, 2)))

    def test_puntos_sin_disparar(self):
        """Andando y sin un disparo: 31.260 puntos por los enemigos que se quedan atras."""
        g = Juego("b", "partida")
        for _ in range(600):
            g.vuelta("D")
        self.assertEqual((g.puntos_v, g.vidas, g.cargador), (31260, 2, 13))

    def test_cubierto_no_le_hacen_nada(self):
        g = Juego("b", "partida")
        for _ in range(4):
            g.vuelta("GD")
        self.assertEqual(g.arma, 6)
        e = g.energia
        for x in (0, 1):
            g.mem[0x67C0:0x67C5] = bytes((1, g.columnaVentana + 2, 80, 0, 0))               # aqui si se escribe: una bala encima
            g.vuelta("GD" if not x else "")
            self.assertEqual(g.mem[0x67C0], 0)
            self.assertEqual(e - g.energia, x)

    def test_se_acaba(self):
        """Al final sale GAME  OVER y despues TO BE CONTINUED."""
        k = entera("b")
        self.assertEqual(k.r, "espera")
        self.assertEqual(k.fin, (1, True))

    def test_dos_enemigos_con_el_mismo_blanco(self):
        """Un blanco a cero se da por libre aunque su duenio no haya caido: si entra otro enemigo en ese momento, lo comparten."""
        g = Juego("b", "partida")
        g.vuelta()
        g.mem[0x67FC] = 0                                      # el blanco de uno que acaba de quedarse sin golpes, y otro que pide sitio
        g.z.iff = 0
        g.llama(0xC82C)
        self.assertEqual(g.z.d << 8 | g.z.e, 0x67FC)

    def test_los_puntos_dan_la_vuelta(self):
        """El marcador guarda los puntos entre diez en 16 bits: detras de 655.350 viene el 0. Aqui se escriben los puntos."""
        g = Juego("b", "partida")
        g.mem[g.v["puntos"]], g.mem[g.v["puntos"] + 1] = 0xFF, 0xFF
        g.z.iff, g.z.d, g.z.e = 0, 0, 1
        g.llama(0xB549)
        self.assertEqual(g.puntos_v, 0)

    def test_sin_tiempo(self):
        g, n, r = Juego("b", "partida"), 0, "bucle"
        while r == "bucle":
            r, n = g.vuelta(), n + 1
        self.assertEqual((r, g.quedaTiempo), ("espera", 0))
        self.assertTrue(7400 < n <= 7680 + 256, n)


class Lodemas(unittest.TestCase):
    def test_sonidos(self):
        """Cada uno acaba y escribe en el PSG; y nadie mas lo hace: la partida sin nada que suene no escribe volumenes."""
        for c in "ab":
            for n in sonidos.EFECTOS[c]:
                self.assertGreater(sum(len(x) for x in sonidos.efecto(c, n)), 3)
            g = Juego(c, "partida")
            for _ in range(20):
                g.vuelta()
            g.sonido()
            for _ in range(20):
                g.vuelta()
            self.assertEqual([x for x in g.sonido() if x[1] < 14], [])

    def test_ritmo(self):
        """Segundos por vuelta, de media en las partidas enteras: lo que duran los cuadros de las animaciones."""
        import imagenes
        for c in "ab":
            k = entera(c)
            self.assertAlmostEqual((k.t1 - k.t0) / (len(k.pasos) - 1) / HZ, imagenes.VUELTA[c], delta=0.002)

    def test_lo_que_se_ejecuta(self):
        """De lo que se ha dicho que nadie llama, nada se ejecuta en las dos partidas enteras."""
        for c, sitios in (("a", (0xD46E, 0xD4F5, 0xD69C, 0xD79C, 0xD872, 0xD8C3, 0xDA53, 0xC4A6, 0xB500)), ("b", (0xD53F, 0xD779, 0xBC85, 0xD074, 0xD879, 0xDB37))):
            k = entera(c)
            for s in sitios:
                self.assertFalse(k.fue[s], hex(s))
            self.assertFalse(any(k.leida[0x5CC8:0x60E0]), "el trozo de dibujo que sobra")


_ = escenas, CUADRO
if __name__ == "__main__":
    unittest.main()
