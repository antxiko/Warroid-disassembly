#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Warroid'
EDITOR = 'ASCII'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/Warroid-disassembly'
SHA1 = 'de6db54cef2cc4cbcc09c57c8ed0a1ff01347b6e'
TAM = 32768
CODIGO = 10371
DATOS = 22397
RUTINAS = 486
INSTRUCCIONES = 5146
COMENTARIOS = 2242


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Warroid</em> es un juego de ASCII de 1985 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Warroid</em> is a 1985 ASCII game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Warroid - desensamblado comentado',
        'claim': 'Dos robots a tiros, con un fusil que apunta solo. Aqu&iacute; est&aacute;n <b>sus diecis&eacute;is escenas y '
                 'las cuatro escondidas</b>, qu&eacute; cifra las abre y <b>c&oacute;mo convertir a los robots en bolas</b>.',
        'ficha': ['<b>ASCII, 1985</b>',
                  '<b>De Y. Takata</b>',
                  '20 escenas',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>de6db54c...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Warroid - commented disassembly',
        'claim': 'Two robots shooting it out, with a rifle that aims by itself. Here are <b>its sixteen scenes and the four '
                 'hidden ones</b>, which digit opens them and <b>how to turn the robots into balls</b>.',
        'ficha': ['<b>ASCII, 1985</b>',
                  '<b>By Y. Takata</b>',
                  '20 scenes',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>de6db54c...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'energy, kicks and the marker',
   'la energ&iacute;a, las patadas y el marcador'),
  ('THE-SCENES.html',
   'LAS-ESCENAS.html',
   'The scenes',
   'Las escenas',
   'all sixteen, and the computer',
   'las diecis&eacute;is, y el ordenador'),
  ('THE-SETTINGS.html',
   'LOS-AJUSTES.html',
   'The settings',
   'Los ajustes',
   'jump, walk, beam and kick',
   'salto, paso, rayo y patada'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'twelve, in MP3', 'doce, en MP3')],
 [('SECRETS.html',
   'SECRETOS.html',
   'Secrets',
   'Secretos',
   'four hidden scenes and more',
   'cuatro escenas escondidas y m&aacute;s')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'how the rifle aims',
   'c&oacute;mo apunta el fusil')]]

VIEJAS = {}

LOGOTIPO = 'rotulo.png'
