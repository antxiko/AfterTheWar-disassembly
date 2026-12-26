#!/usr/bin/env python3
"""Escribe src/datos_a.mano y src/datos_b.mano: que es cada trozo de los dibujos, mapas y sonidos de las dos partes.

Los principios y los largos salen de las tablas del juego (tools/formatos.py); los nombres los ha puesto quien los ha mirado: el juego solo
tiene numeros. Uso: piezas.py
"""
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
from formatos import PARTE, Cinta  # noqa: E402

PIEZAS = {
    "a": """suelo|edificios al fondo|edificios al fondo, con una torre|estatua rota, mitad izquierda|estatua rota, mitad derecha|letrero MANHATTAN STATION|letrero SUBWAY
remate de esquina|barandilla|pared rayada|cornisa|ladrillo con arco|ladrillo con dos franjas|ladrillo con franja|reja|borde de la reja|persiana|persiana con zocalo|farola caida
coche, la trasera|coche, la delantera|cubo de basura|escombros|escombros con hueco|boquete|cornisa de otro edificio|pared desconchada|borde de la pared desconchada|pared con metralla
grieta|tablon|puerta con ventana|ventana|cristal roto|ladrillos con sombra|ladrillos|ladrillos con sombra 2|ladrillos claros|ladrillos con junta|hormigon|escaparate|ventana enrejada
pared en sombra|pared gris|bordillo|acera rota|acera|acera con raya|un hueco negro
torso de frente|punio|torso con el brazo encogido|punio adelantado|torso encogido|mano|torso girado|brazo estirado|torso echado atras|torso doblado|piernas andando 1|piernas andando 2
piernas andando 3|piernas de rodillas|piernas en el aire|pierna encogida|pierna estirada de lado|pierna a media altura|cintura|pie|pierna de apoyo|punta del pie|bota estirada|tacon
piernas del luchador, cadera|piernas del luchador 1|piernas del luchador de rodillas|piernas del luchador 2|piernas del luchador 3|cabeza con cresta|brazos del luchador|torso del pistolero
punio del pistolero|cabeza de espaldas|torso con el brazo en alto|torso encajando|cuello|hombros del pistolero|pistola en la mano|pistola|porra|muslos del pistolero|piernas del pistolero 1
pierna del pistolero|muslos del pistolero 2|piernas del pistolero 2|luchador de rodillas, piernas|torso del luchador|punio del luchador|torso del luchador, golpe alto|punio del luchador, golpe alto
torso del luchador, golpe medio|punio del luchador, golpe medio|cabeza del luchador|torso del luchador, encaja arriba|melena|torso del luchador, encaja abajo|bomba lejos 1|bomba lejos 2|bomba 3
bomba 4|bomba 5|estallido 1|estallido 2|estallido 3|estrella grande|estrella|FASE|1|2|3|piernas del gigante|pies del gigante|muslo del gigante|piernas del gigante 2|muslos del gigante, salto
pierna del gigante, salto|pierna del gigante, salto 2|rodillas del gigante|cabeza del gigante|torso del gigante|gigante cubriendose|cintura del gigante|gigante de frente|gigante encogido
mano del gigante|punio del gigante|cabeza del gigante, golpe|brazos del gigante, golpe corto|gigante con el brazo estirado|cintura del gigante 2|gigante de lado|punio del gigante 2
fogonazo 1|fogonazo 2|fogonazo 3|bala""",
    "b": """suelo de rejilla|andamio|pared de losas|panel gris|borde del panel|borde del panel 2|engranaje|columna|borde de la columna|tubos|tubos 2|tubos y escombros|remache|remache 2|suelo de tubos
suelo de tubos 2|foco|motor|cables 1|cables 2|cables 3|grietas del techo|instrumentos|maquina|tubo retorcido|aparato|cristal|cristal con letras|franja de luz|franja de luz 2|cristal en diagonal
cristal en diagonal 2|panel con botones|borde del cristal|borde del cristal 2|cristal pequenio|rejilla 1|rejilla 2|rejilla 3|rejilla 4|rejilla 5|rejilla 6|rejilla 7|trama 1|trama 2|circuitos
trama 3|armario de maquinas|un hueco negro
cabeza del protagonista|arma horizontal|arma, inclinacion 1|punta|arma, inclinacion 2, arriba|arma, inclinacion 2|punta 2|arma, inclinacion 3|punta 3|arma, inclinacion 4|arma, inclinacion 5
canion vertical|arma recogida|piernas agachado|piernas andando 1|talon|piernas andando 2|piernas andando 3|chispa 1 (sprite)|chispa 2 (sprite)|cuerpo del robot|panel del robot|costado del robot
lanzamisiles|sombra de los pies|muslo del robot 1|muslo del robot 2|muslo del robot 3|pie del robot 1|pie del robot, abajo|pie del robot 2|dedos del robot|fogonazo del soldado 1
fogonazo del soldado 2|fogonazo del soldado 3|misil partido 1|misil partido 2|misil partido 3|misil partido 4|misil|piloto|platillo del piloto|piloto levantado|canion del piloto|panza del platillo
piloto con el canion recto|punta del canion|canion corto|punta del canion 2|platillo 1|platillo 2|platillo 3|platillo con el canion a la derecha|platillo con el canion a la izquierda
cabeza de la torreta|brazo de la torreta|canion recto|canion, inclinacion 1|boca del canion|canion, inclinacion 2|boca del canion 2|boca del canion 3|peonza 1|peonza 2|peonza 3|peonza 4
bola 1|bola 2|bola 3|bola negra|bola blanca|chispa blanca|torso del soldado|fusil del soldado|torso del soldado disparando|fusil disparando|piernas del soldado corriendo 1
piernas del soldado de rodillas|piernas del soldado corriendo 2|piernas del soldado de pie|piernas del soldado corriendo 3|casco|soldado doblado|piernas del soldado doblado|soldado cayendo 1
soldado cayendo 2|fogonazo 1|fogonazo 2|fogonazo 3|protagonista de frente, cabeza|protagonista de frente|plataforma 1|plataforma 2|hueco del montacargas|llamarada 1|llamarada 2|llamarada 3
llamarada 4|estallido en diagonal 1|estallido en diagonal 2|estallido en diagonal 3|estallido en diagonal 4|bala 1|bala 2|bala 3|barra del cargador|barra de energia|barra del robot
protagonista del marcador|hueco del marcador|chispa 3|chispa 4|chispa 5|chispa 6""",
}

SONIDOS = {"a": [("sonidoCaida", "La caida de un enemigo o del protagonista (0). Voz A"), ("sonidoTiro", "El tiro del pistolero (1)"), ("sonido2", "El 2. No lo pide nadie"),
                 ("sonidoGolpe1", "Un golpe (3)"), ("sonidoGolpe2", "Otro golpe (4)"), ("sonidoEstallido", "El estallido de la bomba (5)"),
                 ("sonidoBomba", "El pitido de la bomba, y el de elegir una tecla (6)"), ("sonido7", "El 7, vacio")],
           "b": [("sonidoExplosion", "La explosion (0). Voz A"), ("sonidoDisparo", "El disparo (1)"), ("sonidoBola", "El pitido de la bola (2). Voz A"),
                 ("sonido3", "El 3. No lo pide nadie"), ("sonido4", "El 4. No lo pide nadie; es el de la caida de la primera parte")]}


def largo_sonido(m, a):
    q = a
    while m[q] != 0xFF:
        q += 3 if m[q] == 15 else 2 if m[q] < 16 or m[q] > 127 else 3 if m[q] & 64 else 1
    return q - a + 1


def hace(cara):
    c, p = Cinta(cara), PARTE[cara]
    fin_datos = 0xB5A4 if cara == "a" else 0xB3B0
    out = ["# Hecho por tools/piezas.py. No se edita."]
    D = lambda a, b, n, t: out.append("D 0x%04x 0x%04x %s %s" % (a, b, n, t))  # noqa: E731
    F = lambda a, f: out.append("F 0x%04x %s" % (a, f))                       # noqa: E731
    out.append("B 0x4000 ===== %s PARTE: DIBUJOS, MAPAS Y SONIDOS =====" % ("PRIMERA" if cara == "a" else "SEGUNDA"))
    out.append("B 0x4000 Por donde se cruzan el marcador y las variables: el marcador se carga encima de lo que luego es el bufer de la ventana")
    D(0x4000, 0x4101, "tablaInterrupcion", "Al arrancar, 257 bytes iguales a 0x41: la tabla del modo 2 de interrupciones, que manda a 0x4141. La cinta ya la trae puesta")
    D(0x4101, 0x4150, "variablesBiblioteca", "Variables de la biblioteca: el cursor (0x4102), las filas del teclado (0x4104), la tecla (0x410F), los cuadros (0x4111), la semilla (0x4114) "
      "y el salto a la interrupcion (0x4141). La cinta trae lo que habia")
    D(0x4150, 0x42B0, "marcadorColores", "Los colores del marcador, once filas de 32, con el formato del Spectrum")
    F(0x4150, "32")
    D(0x42B0, 0x42B2, "fondoGuardado", "Desde aqui se guarda jugando lo que tapan las figuras, encima del dibujo del marcador")
    D(0x42B2, 0x4DB2, "marcadorDibujo", "El dibujo del marcador, once filas de 32 caracteres%s. Desde 0x4AB0 lo pisa el bufer de la ventana"
      % ("" if cara == "a" else "; se pintan diez"))
    F(0x42B2, "16")
    D(0x4DB2, 0x5AF0, "bufer", "El resto del bufer de la ventana: 104 lineas de 40 bytes desde 0x4AB0. La cinta trae la ultima imagen que tuvo")
    F(0x4DB2, "16")
    D(0x5AF0, 0x5CC8, "letras", "La letra: ocho bytes por caracter, del espacio a la Z. El asterisco de la primera parte es la bola de la energia" if cara == "a"
      else "La letra: ocho bytes por caracter, del espacio a la Z. Cambian las cifras y algun signo respecto a la primera parte")
    F(0x5AF0, "8")
    d = p["figuras"]
    tab, blq, pz = p["bloques"], [], []
    fin_letras = 0x5CC8
    son = {"a": 0x6400, "b": 0x60E0}[cara]
    lista = {"a": 0x61A8, "b": 0x6464}[cara]
    fin_lista = {"a": 0x6300, "b": 0x65D6}[cara]
    resto = "Trozo de un dibujo grande con mascara que no es de ninguna pieza: nadie lo lee. En las dos partes es el mismo"
    if cara == "a":
        D(fin_letras, lista, "resto_5CC8", resto)
        F(fin_letras, "14")
        D(lista, fin_lista, "listaFondo", "Jugando, la lista de lo que tapan las figuras; delante, un cero. En la cinta, mas del mismo dibujo")
        F(lista, "16")
        D(0x6300, 0x6400, "tablaMedioByte", "Al arrancar, cada numero con sus dos mitades cambiadas. En la cinta, mas del mismo dibujo")
        F(0x6300, "16")
    else:
        D(fin_letras, son, "resto_5CC8", resto)
        F(fin_letras, "14")
    q = son
    tabla = {"a": 0xBAC5, "b": 0xB9E8}[cara]
    for i, (n, t) in enumerate(SONIDOS[cara]):
        a = c.w(tabla + 2 * i) & 0x7FFF
        assert a in (q, q + 1), (hex(a), hex(q))
        if a == q + 1:                                         # detras de cada uno va otro 0xFF
            out[-1] = out[-1].replace("0x%04x" % q, "0x%04x" % a, 1) if out[-1].split()[2] == "0x%04x" % q else out[-1]
        q = a + largo_sonido(c.m, a)
        if c.m[q] == 0xFF and i < 7:
            q += 1
        D(a, q, n, t)
        F(a, "16")
    if cara == "a":
        D(q, tab, "resto_%04X" % q, "Restos del mismo dibujo que hay en 0x5CC8")
        F(q, "14")
    else:
        D(q, 0x6200, "resto_%04X" % q, "Restos del mismo dibujo que hay en 0x5CC8")
        F(q, "14")
        D(0x6200, 0x6300, "tablaEspejo", "Al arrancar, cada numero con los ocho bits al reves. En la cinta, mas del mismo dibujo")
        F(0x6200, "16")
        D(0x6300, 0x6400, "tablaMedioByte", "Al arrancar, cada numero con sus dos mitades cambiadas")
        F(0x6300, "16")
        D(0x6400, 0x6464, "resto_6400", "Mas del mismo dibujo")
        F(0x6400, "14")
        D(0x6464, 0x65D6, "listaFondo", "Jugando, la lista de lo que tapan las figuras; delante, un cero. En la cinta, mas del mismo dibujo")
        F(0x6464, "16")
        D(p["piezas"], p["piezas"] + 2 * p["n_piezas"], "piezasTabla", "Donde empieza cada una de las 163 piezas")
        F(p["piezas"], "w8")
        D(0x671C, 0x672A, "resto_671C", "Catorce bytes a cero")
        D(0x672A, 0x676A, "fichas", "Las cuatro fichas de enemigos, de 16 bytes")
        F(0x672A, "16")
        D(0x676A, 0x678E, "resto_676A", "Sitio libre, a cero")
        D(0x678E, 0x67BE, "explosionesFichas", "Las dieciseis explosiones: figura, columna y linea")
        F(0x678E, "3")
        D(0x67BE, 0x67C0, "resto_67BE", "Dos bytes libres")
        D(0x67C0, 0x67E8, "balasFichas", "Las ocho balas de los enemigos: clase, columna, linea y avance en columnas y en lineas")
        F(0x67C0, "5")
        D(0x67E8, 0x682E, "blancos", "Los catorce blancos: lo que aguanta, columna y linea de una esquina, y de la otra. Los cuatro primeros son del robot")
        F(0x67E8, "5")
        z = p["zonas"]
        for i in range(3):
            fin = z[i + 1][1] if i < 2 else 0x6978
            D(z[i][1], fin, "decoradoFase%d" % (i + 1), "El decorado de la fase %d: columna del recorrido y numero de bloque" % (i + 1))
            F(z[i][1], "3")
    # ---- bloques
    qs = []
    for i in range(p["n_bloques"]):
        a = (c.w(tab + 2 * i) - p["resta"]) & 0xFFFF
        qs.append(a)
    D(tab, min(qs), "bloquesTabla", "Donde empieza cada bloque de decorado%s" % (", contado desde 0x2B5C. Los diez ultimos huecos van vacios" if cara == "a" else ", mas 0x3E8. Los seis ultimos huecos van vacios"))
    F(tab, "w8")
    orden = sorted(set(qs))
    for a in orden:
        n = qs.index(a)
        lar = 1 + 5 * c.m[a]
        blq.append((a, a + lar, n))
    for i, (a, b, n) in enumerate(blq):
        D(a, b, "bloque_%02d" % n, ("Cuantas piezas y, de cada una, numero, columna, linea y veces a lo ancho y a lo alto. " if not i else "")
          + ("Piezas " + ", ".join("%02X" % z[0] for z in c.bloque(n)) if c.bloque(n) else "Vacio"))
        F(a, "1,5")
    for (_z, a, n), (b, _f, _n) in zip(blq, blq[1:]):
        if a < b:
            D(a, b, "resto_%04X" % a, "Piezas que le sobran al bloque %d: su cuenta no llega a ellas" % n)
            F(a, "5")
    ultimo = blq[-1][1]
    if cara == "a":
        assert ultimo <= p["piezas"], hex(ultimo)
        if ultimo < p["piezas"]:
            D(ultimo, p["piezas"], "resto_%04X" % ultimo, "Sin uso")
        D(p["piezas"], p["piezas"] + 2 * p["n_piezas"], "piezasTabla", "Donde empieza cada una de las 146 piezas")
        F(p["piezas"], "w8")
        D(0x6970, 0x6991, "resto_6970", "Treinta y tres bytes sin uso, casi todos a cero")
        z = p["zonas"]
        for i in range(3):
            fin = z[i + 1][1] if i < 2 else 0x6F54
            D(z[i][1], fin, "decoradoFase%d" % (i + 1), "El decorado de la fase %d: columna del recorrido, linea, desplazamiento y numero de bloque" % (i + 1))
            F(z[i][1], "5")
    else:
        D(ultimo, d, "resto_%04X" % ultimo, "Sin uso, entre los bloques y las figuras")
        F(ultimo, "16")
        D(d, d + 2 * p["n_figuras"], "figurasTabla", "Las 86 figuras")
        F(d, "w8")
        D(d + 2 * p["n_figuras"], 0x6F54, "figurasDatos", "Las piezas de cada figura: numero de pieza (desde la 0x31), columna y linea; 0xFF acaba")
        F(d + 2 * p["n_figuras"], "16")
    # ---- piezas
    nom = [x for ln in PIEZAS[cara].split("\n") for x in ln.split("|")]
    assert len(nom) == p["n_piezas"], (cara, len(nom), p["n_piezas"])
    for i, t in enumerate(nom):
        a = c.w(p["piezas"] + 2 * i)
        an, al, masc, _f = c.pieza(i)
        fin = a + 2 + an * al * (2 if masc else 1)
        pz.append(fin)
        D(a, fin, "pieza_%02X" % i, "%s. %d x %d puntos%s" % (t[0].upper() + t[1:], an * 8, al, ", con mascara" if masc else ""))
        F(a, "2,%d" % (an * (2 if masc else 1)))
    out.append("B 0x6f54 ===== LAS PIEZAS ===== Alto en lineas, ancho en caracteres (bit 4: con mascara%s) y sus lineas" % ("; bit 7: esta guardada al reves" if cara == "b" else ""))
    if cara == "a":
        out.append("B 0xb500 Un trozo de la rutina de los sonidos (la de 0xD31D) ensamblada para otro sitio, 0xD77A, y para otro ordenador: donde esta llama a la")
        out.append("B 0xb500 BIOS del MSX, aqui escribe en los puertos 0xF4xx y 0xF6xx, que es como se habla con el chip de sonido en un Amstrad CPC")
        D(max(pz), fin_datos, "restoAmstrad", "Codigo que nadie llama, cortado a la mitad por el principio del programa")
    else:
        D(max(pz), fin_datos, "resto_%04X" % max(pz), "Sin uso, hasta el principio del programa")
    F(max(pz), "16")
    with open(os.path.join(RAIZ, "src", "datos_%s.mano" % cara), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")


def nombres(cara):
    return [x for ln in PIEZAS[cara].split("\n") for x in ln.split("|")]


if __name__ == "__main__":
    hace("a")
    hace("b")
