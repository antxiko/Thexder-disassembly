"""Lo que dice el listado, comprobado contra la ROM. Sin numpy ni PIL ni emulador."""
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402

with open(os.path.join(RAIZ, "src", "thexder.asm"), encoding="utf-8") as _f:
    ASM = _f.read()


class LosNiveles(unittest.TestCase):
    def test_llenan_su_sitio_sin_huecos(self):
        r = []
        for n in range(10):
            h = F.cabecera(n)
            r += [(h[2], F.columnas(n)[1]), (h[4], F.trozos(n)[1]), (h[3], F.enemigos(n)[1])]
        r.sort()
        self.assertEqual((r[0][0], r[-1][1]), (0x8E1F, 0xBA9C))
        self.assertEqual([(hex(a[1]), hex(b[0])) for a, b in zip(r, r[1:]) if a[1] != b[0]], [("0x95f9", "0x95fa")])

    def test_913_enemigos_y_todos_de_los_que_carga_su_nivel(self):
        self.assertEqual([len(F.enemigos(n)[0]) for n in range(10)], [138, 97, 107, 141, 50, 73, 118, 89, 63, 37])
        for n in range(10):
            self.assertLessEqual({e["tipo"] for e in F.enemigos(n)[0]}, set(F.tipos(n)), n + 1)

    def test_dos_tipos_no_salen(self):
        self.assertEqual(set(range(F.TIPOS)) - {e["tipo"] for n in range(10) for e in F.enemigos(n)[0]}, {0x0C, 0x18})

    def test_el_tiempo(self):
        self.assertEqual([F.tiempo(n) for n in range(10)], [0xFFFF] + [0xC00] * 7 + [0x900, 0xFFFF])
        self.assertEqual((round(0xC00 / 15), round(0x900 / 15)), (205, 154))

    def test_disfraces_y_fortalezas(self):
        d = [t for t in range(F.TIPOS) if F.b(0x5A73 + 2 * t) & 16]
        self.assertEqual(d, [0x09, 0x17, 0x1A, 0x1B, 0x1C])
        self.assertEqual([F.premio(t)[:2] for t in d], [(15, 7), (15, 1), (15, 7), (15, 7), (15, 7)])
        nave = [e for e in F.enemigos(9)[0] if e["tipo"] != 9]
        self.assertEqual(len(nave), 35)
        self.assertEqual([e["tipo"] for e in nave if e["anda"] != 2], [0x1D])
        self.assertEqual(max(nave, key=lambda e: e["y"])["tipo"], 0x1D)

    def test_el_pasillo_de_salida_tiene_tres_filas(self):
        for n in range(10):
            p, x = F.plano(n), 74 if n == 9 else 462
            self.assertEqual([p[f][x] for f in (33, 34, 35)], [0, 0, 0], n + 1)
            self.assertTrue(p[32][x] and p[36][x], n + 1)


class LosDatos(unittest.TestCase):
    def test_los_puntos(self):
        self.assertEqual([F.puntos(k) for k in range(17)], [10, 100, 160, 200, 300, 400, 500, 700, 1000, 1500, 2000, 3000, 4000, 5000, 7000, 10000, 100000])

    def test_quien_firma(self):
        self.assertEqual(F.B(0x4006, 81), b" MADE BY WAO ISEE   SPECIAL THANKS - M.MIYAMOTO JEMINI JAN  LUNARIAN PAL PAC MOO ")
        self.assertNotIn(b"COMPILE", F.ROM.upper().replace(b"\0", b""))
        for t in (b"GODAI", b"UESAKA", b"GAME\0ARTS"):
            self.assertIn(t, F.ROM)

    def test_el_saludo_no_lo_lee_nadie(self):
        for v in re.findall(r"\t(?:ld|jp|call|jr)[^;\n]*0(40[0-5][0-9a-f])h", ASM):
            self.assertGreaterEqual(int(v, 16), 0x4057)

    def test_game_over_es_el_claro_de_luna(self):
        """El arpegio de los cuatro primeros compases: los mismos semitonos que el original, sol# do# mi, la do# mi, la re fa#, sol# si# fa#..."""
        rom = [F.b(0xBF98)] + list(F.B(0xBF9A, 2))                     # 15 1A 1D: ocho veces, dos compases
        a, seguidas = 0xBF9F, []
        while len(seguidas) < 24:
            if F.b(a) < 0x80:
                seguidas.append(F.b(a))
            a += 1
        toca = rom * 8 + seguidas
        gis, a_, his, cis, d, dis, e, fis, fis4 = 56, 57, 60, 61, 62, 63, 64, 66, 54
        pide = [gis, cis, e] * 8 + [a_, cis, e] * 2 + [a_, d, fis] * 2 + [gis, his, fis] + [gis, cis, e] + [gis, cis, dis] + [fis4, his, dis]
        self.assertEqual({p - t for p, t in zip(pide, toca)}, {pide[0] - toca[0]})
        # la nota 1 es un la de 54,7 Hz (MIDI 33): sale tres semitonos por debajo
        self.assertEqual(pide[0] - (toca[0] + 32), 3)

    def test_la_trampa(self):
        self.assertEqual(F.B(0x48AF, 3), bytes([0x36, 0x00, 0xE9]))


class ElCodigoQueNadieLlama(unittest.TestCase):
    def test_ninguna_direccion_ni_salto_va_a_ellas(self):
        for a, nombre in ((0x4662, "lee_vram"), (0x4BBC, "manda_otra_cosa")):
            self.assertRegex(ASM, r"(?m)^%s:" % nombre)
            self.assertEqual(re.findall(r"(?m)^\t(?:jp|jr|call|djnz) (?:\w+,)?%s\b" % nombre, ASM), [], nombre)
            self.assertNotRegex(ASM, r"(?m)^\t[^;]*0%04xh" % a)


class LosComentarios(unittest.TestCase):
    def test_al_menos_el_40_por_ciento(self):
        ins = com = 0
        for ln in ASM.splitlines():
            m = re.match(r"^\t(?!def)[^;]+;([0-9a-f]{4})(.*)$", ln)
            if m:
                ins += 1
                com += ";" in m.group(2)
        self.assertGreater(com / ins, 0.40)

    def test_ninguna_rutina_sin_nombre(self):
        self.assertNotRegex(ASM, r"(?m)^L_[0-9A-F]{4}:")


if __name__ == "__main__":
    unittest.main()
