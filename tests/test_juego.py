"""El cartucho ejecutado: lo que cuenta la web, comprobado. Necesita la BIOS de un MSX japones (MSX_BIOS), numpy no y gcc si."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import pruebas as Q  # noqa: E402
from maquina import CARGA, ENERGIA, ESCUDO, FALTA, LISTA, MAPA, NIVEL, NUMERO, SY, TOPE, VUELTA, YY, Maquina  # noqa: E402

M = Q.M


def recien_cargado(n):
    M.recupera(Q.E0)
    M.pulsa("espacio")
    assert M.hasta(0x668A)
    M.pulsa()
    assert M.hasta(CARGA)
    M.mem[NIVEL] = M.mem[NUMERO] = n
    assert M.hasta(0x4749)


def sala(y=39, lado=0):
    Q.nuevo(0)
    Q.sin_enemigos()
    M.vueltas(1)
    Q.pon(300, y, None, lado)
    M.vueltas(2)


def pon_enemigo(x, y, tipo, golpes=0, anda=0):
    M.mem[LISTA], M.mem[LISTA + 1], M.mem[LISTA + 2], M.mem[LISTA + 3] = y, x & 255, x >> 8 | tipo << 1, anda << 4 | golpes


def en_pausa(m, *teclas):
    m.pulsa("stop")
    m.hasta(0x40F8)
    m.cuadros(3)
    m.pulsa()
    m.cuadros(5)
    m.pulsa(*teclas)
    m.cuadros(8)
    m.pulsa()
    m.cuadros(5)
    m.pulsa("stop")
    m.cuadros(6)
    m.pulsa()
    m.vueltas(3)


class LosPlanos(unittest.TestCase):
    def test_planos_enemigos_y_dibujos_iguales_a_los_del_juego(self):
        for n in range(10):
            recien_cargado(n)
            p = F.plano(n)
            self.assertEqual(sum(p[f][c] != M.mem[MAPA + 120 * f + (c >> 2)] >> (6 - 2 * (c & 3)) & 3 for f in range(44) for c in range(480)), 0, n + 1)
            e = F.enemigos(n)[0]
            for i, x in enumerate(e):
                y, xl, h, q = M.mem[LISTA + 4 * i:LISTA + 4 * i + 4]
                self.assertEqual((y & 63, xl | (h & 1) << 8, h >> 1), (x["y"], x["x"], x["tipo"]))
                self.assertEqual(q if x["fuerte"] else q & 15, x["aguante"])
            self.assertEqual(M.mem[LISTA + 4 * len(e)], 0xFF)
            for t, c in F.tipos(n).items():
                self.assertEqual(M.mem[0xEEA0 + t], c)
                for k, (d, q) in enumerate(F.bloques(n, t)):
                    for z in range(3):
                        v = 0x800 * z + 8 * c + 32 * k
                        self.assertEqual((bytes(M.vram[v:v + 32]), bytes(M.vram[0x2000 + v:0x2020 + v])), (d, q), (n + 1, t, k))


class ElJuego(unittest.TestCase):
    def test_quince_vueltas_por_segundo(self):
        Q.nuevo(0)
        c = M.cuadro
        M.vueltas(60)
        self.assertEqual(M.cuadro - c, 240)

    def test_el_salto(self):
        sala()
        y, r = M.mem[YY], []
        M.pulsa("arriba")
        for _ in range(20):
            M.vueltas(1)
            r.append(M.mem[YY])
        self.assertEqual(y - min(r), 16)

    def test_17_disparos_un_punto(self):
        sala()
        M.pulsa("espacio")
        a = []
        for _ in range(52):
            M.vueltas(1)
            a.append(M.w(ENERGIA))
        self.assertEqual([i for i in range(1, 52) if a[i] != a[i - 1]], [16, 33, 50])

    def test_el_escudo(self):
        for hay, queda, dura in ((19, 19, 0), (20, 10, 72), (100, 90, 72)):
            sala()
            M.pw(ENERGIA, hay)
            M.pulsa("shift")
            M.vueltas(2)
            M.pulsa()
            self.assertEqual(M.w(ENERGIA), queda)
            self.assertIn(M.mem[ESCUDO], (dura, max(0, dura - 1)))        # segun en que vuelta caiga
        k = 0
        while M.mem[ESCUDO]:
            M.vueltas(1)
            k += 1
        self.assertAlmostEqual(k / 15, 38, delta=0.5)

    def test_lo_que_da_cada_enemigo(self):
        for t in range(F.TIPOS):
            sala()
            pon_enemigo(308, 40, t)
            M.mem[0xEEA0 + t] = M.mem[0xEEA0 + t] or 0x60              # el nivel 1 no carga los dibujos de todos
            M.pw(TOPE, 300)
            p = M.puntos()
            M.pulsa("espacio")
            M.vueltas(12)
            e, x, q = F.premio(t)
            self.assertEqual((M.puntos() - p, M.w(ENERGIA) - 100, M.w(TOPE) - 300), (0 if t == F.PARED else q, e, x), hex(t))

    def test_con_el_escudo_solo_puntos(self):
        sala()
        pon_enemigo(302, 40, 0x13)
        M.pw(TOPE, 300)
        M.mem[ESCUDO] = 72
        p = M.puntos()
        M.vueltas(6)
        self.assertEqual((M.puntos() - p, M.w(ENERGIA), M.w(TOPE)), (1000, 100, 300))

    def test_cien_golpes_uno_por_vuelta(self):
        sala()
        pon_enemigo(308, 41, 0x14, 5)
        M.vueltas(1)
        f = Q.fichas(0x14)[0]
        M.mem[f + 0x19] = 99
        M.pulsa("espacio")
        M.vueltas(99)
        self.assertTrue(M.mem[f])
        M.vueltas(1)
        self.assertFalse(M.mem[f])

    def test_al_lado_no_hace_nada_y_encima_si(self):
        for x, quita in ((303, 0), (301, 10)):
            sala()
            pon_enemigo(x, 40, 0x14, 5)
            M.vueltas(2)
            a = M.w(ENERGIA)
            M.vueltas(10)
            self.assertEqual(a - M.w(ENERGIA), quita, x)

    def test_los_pinchos(self):
        Q.nuevo(2)
        Q.sin_enemigos()
        self.assertEqual(F.plano(2)[22][200], 1)
        Q.pon(200, 18)
        M.vueltas(2)
        a = M.w(ENERGIA)
        M.vueltas(10)
        self.assertEqual(a - M.w(ENERGIA), 10)

    def test_los_perseguidores(self):
        Q.nuevo(1)
        Q.sin_enemigos()
        M.pw(FALTA, 5)
        M.vueltas(4)
        self.assertEqual(Q.fichas(), [])
        M.vueltas(60)
        self.assertEqual({(M.mem[f], M.mem[f + 0x19]) for f in Q.fichas()}, {(9, 13)})

    def test_el_punto_ciego(self):
        def da(dx, dy):
            sala(20)
            pon_enemigo(300 + dx, 20 + dy, 0x14, 14)
            M.vueltas(1)
            f = Q.fichas(0x14)[0]
            v = M.mem[f + 0x19]
            M.pulsa("espacio")
            for _ in range(12):
                M.mem[YY], M.mem[SY] = 20, 11
                M.vueltas(1)
            return v != M.mem[f + 0x19]
        self.assertEqual([da(d, 8) for d in range(7)], [False] * 4 + [True] * 3)
        self.assertEqual([da(d, -8) for d in range(1, 7)], [True] * 6)


class LaSalida(unittest.TestCase):
    def sale(self, n, escudo=0):
        Q.nuevo(n)
        Q.sin_enemigos()
        M.mem[0xF2EA] = escudo
        Q.pon((74 if n == 9 else 462) - 4, 33, 0)
        p = M.puntos()
        self.assertEqual(M.vueltas(12, 0x5E51), 0x5E51, n + 1)
        self.assertEqual(M.hasta(CARGA, tope=3000), CARGA)
        return M.puntos() - p, M.w(ENERGIA), M.w(TOPE), M.mem[NIVEL] + 1, M.mem[NUMERO] + 1

    def test_en_los_diez(self):
        for n in range(10):
            self.assertEqual(self.sale(n), (100000, 130, 130, n + 2 if n < 9 else 2, n + 2))

    def test_con_el_escudo_usado(self):
        self.assertEqual(self.sale(0, 72), (0, 100, 110, 2, 2))

    def test_la_segunda_vuelta(self):
        self.sale(9)
        self.assertEqual(M.hasta(0x4749), 0x4749)
        self.assertEqual({M.mem[LISTA + 4 * i + 3] & 15 for i in range(97)}, {15})
        self.assertEqual(M.w(FALTA), 0xC00 - 128)
        self.assertEqual(M.hasta(0x5F75, tope=2000), 0x5F75)           # la enhorabuena


class LosSecretos(unittest.TestCase):
    def test_wao(self):
        for teclas, tope, queda in ((("W", "A", "O", "select"), 100, 100), (("W", "A", "O", "select"), 320, 320), (("W", "A", "O"), 100, 30)):
            sala()
            M.pw(ENERGIA, 30)
            M.pw(TOPE, tope)
            en_pausa(M, *teclas)
            self.assertEqual(M.w(ENERGIA), queda)
        sala()
        for queda in (100, 30):                                        # la segunda vez no
            M.pw(ENERGIA, 30)
            en_pausa(M, "W", "A", "O", "select")
            self.assertEqual(M.w(ENERGIA), queda)

    def test_con_el_truco_no_hay_record(self):
        for truco, record in ((0, 120000), (1, 0)):
            sala()
            M.mem[0xF2E9], M.mem[0xF284] = truco, 0x01
            M.mem[0xF283] = 0x20
            M.pulsa("esc", "Q")
            self.assertEqual(M.hasta(0x6086, tope=3000), 0x6086)
            M.pulsa()
            M.cuadros(5)
            M.pulsa("espacio")
            self.assertEqual(M.hasta(0x6606, tope=2000), 0x6606)
            M.pulsa()
            self.assertEqual(M.hasta(0x6685, tope=3000), 0x6685)
            self.assertEqual(int("".join("%02x" % M.mem[0xF289 - i] for i in range(4))) * 10, record)


class LaTrampa(unittest.TestCase):
    """Al final: cada Maquina nueva pisa la anterior."""

    def tearDown(self):
        Maquina()

    def prueba(self, copiado, byte=0x36):
        rom = bytearray(F.ROM)
        rom[0x8AF] = byte
        x = Maquina(bytes(rom), copiado)
        x.enciende()
        x.empieza(0)
        return x.hasta(VUELTA, tope=600) == VUELTA

    def test_en_rom_y_en_ram(self):
        self.assertTrue(self.prueba(False))
        self.assertFalse(self.prueba(True))
        self.assertTrue(self.prueba(True, 0x00))
        self.assertTrue(self.prueba(True, 0x18))

    def test_el_volcado_con_un_truco_puesto(self):
        for byte, queda in ((0x28, 30), (0x20, 100)):
            rom = bytearray(F.ROM)
            self.assertEqual(rom[0x10B], 0x28)
            rom[0x10B] = byte
            x = Maquina(bytes(rom))
            x.enciende()
            x.empieza(0)
            x.vueltas(3)
            x.pw(ENERGIA, 30)
            en_pausa(x)
            self.assertEqual(x.w(ENERGIA), queda)


if __name__ == "__main__":
    unittest.main()
