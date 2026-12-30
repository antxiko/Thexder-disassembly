#!/usr/bin/env python3
"""El cartucho ejecutado: un MSX1 (tools/maquina.c, compilado y manejado con ctypes) con la BIOS de un ordenador japones de verdad, 32 KB
que no se distribuyen (variable MSX_BIOS, o la de la carpeta de abajo).

    m = Maquina(); m.enciende(); m.empieza(nivel)
"""
import ctypes as ct
import hashlib
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402

FUENTE = os.path.join(AQUI, "maquina.c")
with open(FUENTE, "rb") as _f:
    DLL = os.path.join(RAIZ, "work", "maquina_%s.dll" % hashlib.md5(_f.read()).hexdigest()[:8])
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
JAPONESA = "FERPECT/FERPECT MSX1/MSX MSX - Firmware/National Matsushita CF-3300 MSX BIOS + BASIC v1.0 (1984)(Matsushita Electric Industrial)(JP)[MSX1.rom].rom"
TECLAS = {"esc": (7, 2), "return": (7, 7), "stop": (7, 4), "select": (7, 6), "tab": (7, 3), "espacio": (8, 0), "shift": (6, 0), "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "derecha": (8, 7)}
TECLAS.update({chr(0x41 + i): (2 + (6 + i) // 8, (6 + i) % 8) for i in range(26)})

VUELTA, PORTADA = 0x40C7, 0x6685                                       # una vuelta del juego: cuatro interrupciones
ROBOT, CLASE, SX, SY, XX, YY = 0xE300, 0xE300, 0xF2B1, 0xF2B3, 0xE312, 0xE314
ENERGIA, TOPE, NIVEL, NUMERO, ESCUDO, FORMA, FALTA = 0xF2D4, 0xF2D6, 0xF2D8, 0xF2ED, 0xF2DD, 0xF2B4, 0xF2EB
MAPA, LISTA, BUFER, CARGA = 0xCE58, 0xEF70, 0xEAD8, 0x46EC


def bios():
    # bajo make, "~" puede ser otra carpeta: se busca tambien tres por encima del proyecto
    for r in (os.environ.get("MSX_BIOS"), os.path.join(os.path.expanduser("~/Documents"), JAPONESA), os.path.join(RAIZ, "..", "..", "..", JAPONESA)):
        if r and os.path.exists(r):
            with open(r, "rb") as f:
                return f.read()[:0x8000]
    return None


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]


class Maquina:
    def __init__(self, rom=None, copiado=False):
        if not os.path.exists(DLL):
            subprocess.check_call([GCC, "-O3", "-march=native", "-shared", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
        d = self.d = ct.CDLL(DLL)                                      # una maquina por proceso
        v = lambda n, t: t.in_dll(d, n)                                # noqa: E731
        self.mem, self.vram, self.vr = v("ram", ct.c_uint8 * 65536), v("vram", ct.c_uint8 * 16384), v("vr", ct.c_uint8 * 8)
        self.teclas, self.z, self.psg = v("teclas", ct.c_uint8 * 16), v("z", Z), v("psg", ct.c_uint8 * 16)
        self.visto = v("visto", ct.c_uint8 * 65536)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._cuadro = v("cuadro", ct.c_int64)
        self._para, self._parado, self._veces = v("para", ct.c_uint8 * 65536), v("parado", ct.c_int), v("veces", ct.c_int)
        self.azar, self.palanca = v("azar", ct.c_int), v("palanca", ct.c_uint8)
        self.azar.value = -1
        v("copiado", ct.c_int).value = int(copiado)
        b = bios()
        assert b, "hace falta la ROM de una BIOS japonesa de MSX1 (variable MSX_BIOS)"
        ct.memmove(v("bios", ct.c_uint8 * 0x8000), b, 0x8000)
        self.cartucho = v("cartucho", ct.c_uint8 * 0x8000)
        ct.memmove(self.cartucho, (rom or F.ROM)[:0x8000], 0x8000)
        d.prepara()
        self.palanca.value = 0x3F

    cuadro = property(lambda s: s._cuadro.value)

    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    def pw(self, a, v):
        self.mem[a], self.mem[a + 1] = v & 255, v >> 8 & 255

    def cuadros(self, n):
        self.d.corre(n)

    def hasta(self, *dirs, tope=20000):
        """Corre hasta que toque ejecutar una de esas direcciones (si ya esta en ella, hasta la proxima vez) y devuelve cual, o None."""
        for n in dirs:
            self._para[n] = 1
        self.d.corre(tope)
        for n in dirs:
            self._para[n] = 0
        return self._parado.value if self._parado.value >= 0 else None

    def vueltas(self, n, *finales):
        for _ in range(n):
            q = self.hasta(VUELTA, *finales)
            if q != VUELTA:
                return q
        return VUELTA

    def pulsa(self, *que):
        """Esas teclas apretadas, y ninguna mas."""
        for i in range(16):
            self.teclas[i] = 0xFF
        for q in que:
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    def enciende(self):
        """Hasta la portada, con el logotipo ya en su sitio."""
        assert self.hasta(F.W(0x4002)) is not None                     # la BIOS encuentra el cartucho y salta a INIT
        self._ns.value = 0
        assert self.hasta(PORTADA) is not None

    def empieza(self, nivel=0):
        """Una partida, con el espacio. `nivel` (0 a 9): su numero puesto en la memoria justo antes de que el juego lo cargue."""
        self.cuadros(4)
        self.pulsa("espacio")
        assert self.hasta(0x668A) is not None
        self.pulsa()
        assert self.hasta(CARGA) is not None
        self.mem[NIVEL] = self.mem[NUMERO] = nivel
        assert self.hasta(VUELTA) is not None

    def guarda(self):
        b = (ct.c_uint8 * self.d.estado(None, 1))()
        self.d.estado(b, 1)
        return b

    def recupera(self, e):
        self.d.estado(e, 0)

    def indices(self, sprites=True):
        b = (ct.c_uint8 * (256 * 192))()
        self.d.pantalla(b, int(sprites))
        return bytes(b)

    def puntos(self):
        return int("".join("%02x" % self.mem[0xF285 - i] for i in range(4))) * 10


def imagen(indices, ancho=256):
    import vdp
    from PIL import Image
    im = Image.frombytes("P", (ancho, len(indices) // ancho), bytes(indices))
    im.putpalette([v for c in vdp.PALETA for v in c] + [0] * (768 - 48))
    return im
