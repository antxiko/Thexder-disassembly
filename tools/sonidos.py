#!/usr/bin/env python3
"""Los siete sonidos, sacados ejecutando la rutina que los pide (0xBCA9) y la de cada cuadro (0xBA9C) sesenta veces por segundo. Lo que
escriben en el PSG va a tools/psg_sintesis.py.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
from bios import Msx  # noqa: E402

VOCES, VOZ = 0xEEEB, 22
# (nombre, numero)
PIEZAS = [("musica_partida", 1), ("fx_laser", 2), ("fx_golpe", 4), ("musica_game_over", 5), ("fx_escudo", 6), ("fx_golpe_con_escudo", 7)]
CALLA = [(8, 0), (9, 0), (10, 0)]


class Motor(Msx):
    def __init__(self):
        super().__init__(F.ROM, 0x4000)
        self.escr = []
        self.llama(0xBC79)

    def _bios(self):
        if self.pc == 0x0093:
            self.escr.append((self.a & 15, self.e))
        super()._bios()

    def pide(self, n):
        self.a = n
        self.llama(0xBCA9)

    def cuadro(self):
        self.escr = []
        self.llama(0xBA9C)
        return self.escr

    def voces(self):
        return bytes(self.mem[VOCES + i] for i in range(5 * VOZ))


def captura(n, tope=12000):
    """Los cuadros hasta que callan todas las voces o hasta que se repite el estado, y donde empieza lo que se repite (None si acaba sola)."""
    m = Motor()
    m.pide(n)
    out, visto = [], {}
    while len(out) < tope:
        v = m.voces()
        if not any(v[VOZ * k] for k in range(5)):
            return out, None
        if v in visto:
            return out, visto[v]
        visto[v] = len(out)
        out.append(m.cuadro())
    raise AssertionError("sonido %d: no acaba" % n)


def notas(a):
    """Las notas de una partitura sin ordenes, hasta la primera."""
    o = []
    while F.b(a) < 0x80 or F.b(a) >= 0xDF:
        if F.b(a) < 0x80:
            o.append(F.b(a))
        a += 1
    return o


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for nombre, n in PIEZAS:
        c, bucle = captura(n)
        assert not ps.sonido_mudo(c), nombre
        print("%-22s %d %5d cuadros, %.2f s, se repite desde %s" % (nombre, n, len(c), len(c) / 60, bucle), flush=True)
        ps.a_mp3(ps.sintetiza(c + [CALLA] + [[]] * 20, 60, {7: 0xB8}), os.path.join(carpeta, nombre + ".mp3"))


if __name__ == "__main__":
    mp3s(sys.argv[1])
