#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'After the War'
EDITOR = 'Dinamic'
ANIO = 1989
REPOSITORIO = 'https://github.com/antxiko/AfterTheWar-disassembly'
SHA1 = '82ba0195fade2d8b0716ff03bf396269972e3576'
TAM = 87635
CODIGO = 16401
DATOS = 71234
RUTINAS = 1019
INSTRUCCIONES = 8625
COMENTARIOS = 3902


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>After the War</em> es un juego de Dinamic de 1989 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>After the War</em> is a 1989 Dinamic game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'After the War - desensamblado comentado',
        'claim': 'Dos juegos en una cinta: uno a golpes y otro con un arma pesada. Aqu&iacute; est&aacute;n <b>los dos '
                 'mapas</b>, con cada enemigo en su sitio, y las seis fases <b>jugadas de principio a fin</b>. Y sus secretos: '
                 'una carga que <b>se borra a s&iacute; misma y sigue</b>, y un final que dice <b>&laquo;se acab&oacute; el '
                 'tiempo&raquo;</b> a quien acaba de ganar.',
        'ficha': ['Dinamic - <b>1989</b>',
                  'programa de <b>Enrique Cervera</b>',
                  'versi&oacute;n MSX de <b>Marcos Jour&oacute;n</b>',
                  'gr&aacute;ficos de <b>Snatcho</b>',
                  'cinta de <b>dos caras</b>',
                  '<b>MSX</b>, 64 KB',
                  'Volcado <b>82ba0195...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la cinta</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro, y las partidas est&aacute;n jugadas con las teclas.'},
 'en': {'titulo': 'After the War - commented disassembly',
        'claim': 'Two games on one tape: one with your fists and one with a heavy weapon. Here are <b>both maps</b>, with every '
                 'enemy in its place, and the six stages <b>played from beginning to end</b>. And its secrets: a loader that '
                 '<b>wipes itself out and carries on</b>, and an ending that says <b>"time is up"</b> to whoever has just won.',
        'ficha': ['Dinamic - <b>1989</b>',
                  'program by <b>Enrique Cervera</b>',
                  'MSX version by <b>Marcos Jour&oacute;n</b>',
                  'graphics by <b>Snatcho</b>',
                  '<b>two-sided</b> tape',
                  '<b>MSX</b>, 64 KB',
                  'Dump <b>82ba0195...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the tape's own "
                 'data</b> or from <b>running it</b> on an emulator of ours, and the games are played with the keys.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the keys, the time and the two parts',
   'las teclas, el tiempo y las dos partes'),
  ('PART-ONE.html',
   'PRIMERA-PARTE.html',
   'Part one',
   'La primera parte',
   'the blows, the giants, the map and the stages played',
   'los golpes, los gigantes, el mapa y las fases jugadas'),
  ('PART-TWO.html',
   'SEGUNDA-PARTE.html',
   'Part two',
   'La segunda parte',
   'the weapon, the robots, the map and the stages played',
   'el arma, los robots, el mapa y las fases jugadas'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'every figure of both parts, moving',
   'todos los mu&ntilde;ecos de las dos partes, en movimiento'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'nine effects in MP3, and no music',
   'nueve efectos en MP3, y ninguna m&uacute;sica'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'everything it writes, translated, and the other editions',
   'todo lo que escribe, traducido, y las otras ediciones')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the loader that wipes itself out and points without firing',
   'la carga que se borra a s&iacute; misma y puntos sin disparar')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'the tapes, the program and a game loaded on top of BASIC',
   'las cintas, el programa y un juego cargado encima del BASIC')]]

VIEJAS = {}

LOGOTIPO = 'portada.png'
