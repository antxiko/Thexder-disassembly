#!/usr/bin/env python3
"""Situaciones montadas a mano sobre el cartucho en marcha, para los GIF y para tests/test_juego.py: el estado se pone en la memoria."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from maquina import CLASE, ENERGIA, ESCUDO, FALTA, FORMA, LISTA, MAPA, NIVEL, NUMERO, SX, SY, TOPE, VUELTA, XX, YY, Maquina  # noqa: E402,F401

M = Maquina()
M.enciende()
M.cuadros(4)
E0 = M.guarda()
_N = {}


def nuevo(n=0):
    """El nivel n (0 a 9) recien empezado, con el numero puesto en F2D8 antes de que se cargue."""
    if n not in _N:
        M.recupera(E0)
        M.empieza(n)
        M.vueltas(2)                                                   # Thexder se coloca en la primera vuelta
        _N[n] = M.guarda()
    M.recupera(_N[n])
    return M


def pon(x, y, avion=None, lado=0):
    """Thexder en la columna x y la fila y del plano, con la pantalla donde la tendria. `avion`: el rumbo, de 0 a 7."""
    m = M
    m.pw(XX, x)
    m.mem[YY] = y
    m.pw(SX, max(0, min(x - 15, 0x3B if m.mem[NIVEL] == 9 else 447)))
    m.mem[SY] = max(0, min(23, y - 9))
    if avion is not None:
        m.mem[CLASE], m.mem[0xE30D], m.mem[0xE316] = 7, 7, 0x33
        m.mem[FORMA] = m.mem[0xF2B5] = avion
        m.mem[0xF2C6] = 0x48
        m.mem[0xE301] = m.mem[0xE301] & ~2 | (2 if avion in (3, 4, 5) else 0)
        m.mem[0xF2D0] = 7
    elif lado:
        m.mem[0xE301] |= 2
        m.pw(0xE30E, 0x546E)
        m.mem[FORMA] = 0x0E
        m.mem[0xF2D0] = 7
    return m


def sin_enemigos(*menos):
    """Fuera de la lista (FD, como los destruidos) todos menos esos, y su sitio del plano, en blanco."""
    a, k = LISTA, 0
    while M.mem[a] != 0xFF:
        if k not in menos and M.mem[a] < 0xFD:
            x, y = M.mem[a + 1] | (M.mem[a + 2] & 1) << 8, M.mem[a] & 63
            for f in (y, y + 1):
                for c in (x, x + 1):
                    if f < F.ALTO:
                        M.mem[MAPA + 120 * f + (c >> 2)] &= ~(3 << (6 - 2 * (c & 3))) & 0xFF
            M.mem[a] = 0xFD
        a, k = a + 4, k + 1
    for i in range(42):
        M.mem[0xE320 + 32 * i] = M.mem[0xE321 + 32 * i] = 0


def fichas(tipo=None):
    """Las fichas de enemigo en marcha: sus direcciones."""
    return [a for a in range(0xE320, 0xE860, 32) if M.mem[a] in (5, 9) and tipo in (None, M.mem[a + 0x1D])]


def indice(n, tipo, cual=0):
    return [i for i, e in enumerate(F.enemigos(n)[0]) if e["tipo"] == tipo][cual]


def recarga(n, tiempo=False):
    """Vuelve a cargar el nivel n como lo hace el juego (0x46EC) sin tocar lo demas."""
    M.mem[NIVEL] = n
    M.z.sp -= 2
    M.pw(M.z.sp, VUELTA)
    M.z.pc = 0x46EC
    assert M.hasta(VUELTA) is not None
