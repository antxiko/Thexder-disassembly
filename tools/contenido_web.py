#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Thexder'
EDITOR = 'Game Arts'
ANIO = 1986
REPOSITORIO = 'https://github.com/antxiko/Thexder-disassembly'
SHA1 = 'a2109da08b1921c4b3b47c6847598d424581b508'
TAM = 32768
CODIGO = 10651
DATOS = 22117
RUTINAS = 671
INSTRUCCIONES = 5272
COMENTARIOS = 2291


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Thexder</em> es un juego de Game Arts de 1986 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Thexder</em> is a Game Arts (1986) game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Thexder - desensamblado comentado',
        'claim': 'Un robot que se convierte en avi&oacute;n, un l&aacute;ser que apunta solo y diez niveles de los que hay que '
                 'salir volando. Aqu&iacute; est&aacute;n <b>los diez niveles enteros en mapa</b> y <b>todos los enemigos '
                 'animados</b>. Y lo que no se cuenta jugando: <b>un truco con las teclas W, A, O y SELECT</b>, enemigos '
                 '<b>disfrazados de pared</b> y <b>un cero que solo estropea las copias</b>.',
        'ficha': ['<b>Game Arts</b>', '<b>1986</b>', '<b>32 KB</b>', '<b>MSX</b>', 'Volcado <b>a2109da0...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Thexder - commented disassembly',
        'claim': 'A robot that turns into a plane, a laser that aims by itself and ten levels you must fly out of. Here are '
                 '<b>the ten whole levels as maps</b> and <b>every enemy, animated</b>. And what you never learn by playing: '
                 '<b>a cheat with the W, A, O and SELECT keys</b>, enemies <b>disguised as walls</b> and <b>a zero that only '
                 'breaks copies</b>.',
        'ficha': ['<b>Game Arts</b>', '<b>1986</b>', '<b>32 KB</b>', '<b>MSX</b>', 'Dump <b>a2109da0...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'how it is played, the controls, the energy and the shield',
   'c&oacute;mo se juega, los mandos, la energ&iacute;a y el escudo'),
  ('THE-LEVELS.html',
   'LOS-NIVELES.html',
   'The levels',
   'Los niveles',
   'all ten, whole, with every enemy and the way out',
   'los diez, enteros, con todos sus enemigos y la salida'),
  ('THE-ENEMIES.html',
   'LOS-ENEMIGOS.html',
   'The enemies',
   'Los enemigos',
   'all 46 types, animated, and how they move',
   'los 46 tipos, animados, y c&oacute;mo se mueven'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   "the title, Thexder's figures and the walls",
   'la portada, las figuras de Thexder y las paredes'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'its music and effects, in MP3',
   'su m&uacute;sica y sus efectos, en MP3'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'everything it says, translated, and who signs it',
   'todo lo que dice, traducido, y qui&eacute;n lo firma')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the cheat, the trap for copies, the disguises and the blind spot',
   'el truco, la trampa para copias, los disfraces y el punto ciego'),
  ('OTHER-EDITIONS.html',
   'OTRAS-EDICIONES.html',
   'Other editions',
   'Otras ediciones',
   'the European tapes, the Italian magazines and what they changed',
   'las cintas europeas, las revistas italianas y lo que cambiaron')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'rebuilding the ROM, how a level is stored and the memory',
   'rehacer la ROM, c&oacute;mo se guarda un nivel y la memoria')]]

VIEJAS = {}

LOGOTIPO = 'logotipo.png'
